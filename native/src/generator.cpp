#include "generator.hpp"

#include <algorithm>
#include <chrono>
#include <climits>
#include <exception>
#include <optional>
#include <string>

#include "batch.hpp"
#include "model.hpp"
#include "sampler.hpp"
#include "text.hpp"

namespace jackdaw {

namespace {

using Clock = std::chrono::steady_clock;

double elapsed_ms(Clock::time_point start) {
  return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}

/// Outcome of one generation step.
enum class Step { next, stop, length, cancelled, failed };

class Run {
 public:
  Run(jackdaw_session& session, const Job& job)
      : s_(session), job_(job), vocab_(session.model.vocab), batch_(session.context) {}

  void execute() {
    stats_ = {};
    const auto rendered = job_.chat.empty() ? std::optional<std::string>(job_.prompt)
                                            : render_chat(s_.model, job_.chat, true);
    if (!rendered) return fail(JACKDAW_ERR_NOT_FOUND, "chat template is not supported");
    auto tokens = tokenize(vocab_, *rendered);
    if (tokens.empty()) return fail(JACKDAW_ERR_INVALID_ARGUMENT, "prompt is empty");
    if (tokens.size() >= llama_n_ctx(s_.context)) {
      return fail(JACKDAW_ERR_CONTEXT_FULL, "prompt does not fit the context");
    }
    auto samplers = make_samplers(vocab_, job_);
    if (!samplers) return fail(JACKDAW_ERR_GRAMMAR, "grammar does not parse");
    stats_.prompt_tokens = static_cast<int32_t>(tokens.size());
    const auto lead = forced(*samplers, vocab_, room(tokens.size()));
    tokens.insert(tokens.end(), lead.begin(), lead.end());
    if (const auto step = ingest(tokens); step != Step::next) return end(step);
    stats_.prompt_ms = elapsed_ms(start_);
    if (const auto step = emit_all(lead); step != Step::next) return end(step);
    end(generate_tokens(*samplers));
  }

 private:
  Step ingest(const std::vector<llama_token>& tokens) {
    auto& cached = s_.cached;
    std::size_t prefix = 0;
    while (prefix < cached.size() && prefix < tokens.size() &&
           cached[prefix] == tokens[prefix]) {
      ++prefix;
    }
    prefix = std::min(prefix, tokens.size() - 1);
    auto* memory = llama_get_memory(s_.context);
    if (!llama_memory_seq_rm(memory, 0, static_cast<llama_pos>(prefix), -1)) {
      llama_memory_clear(memory, true);
      prefix = 0;
    }
    cached.resize(prefix);
    stats_.reused_tokens = static_cast<int32_t>(prefix);
    const auto batch = static_cast<std::size_t>(s_.batch_tokens);
    for (auto i = prefix; i < tokens.size(); i += batch) {
      const auto n = std::min(batch, tokens.size() - i);
      if (const auto step = decode(tokens.data() + i, n); step != Step::next) return step;
      cached.insert(cached.end(), tokens.begin() + static_cast<std::ptrdiff_t>(i),
                    tokens.begin() + static_cast<std::ptrdiff_t>(i + n));
    }
    return Step::next;
  }

  /// How many more tokens may follow count tokens in the context.
  std::size_t room(std::size_t count) const {
    const auto context = llama_n_ctx(s_.context);
    const auto left = static_cast<std::size_t>(limit() - stats_.generated_tokens);
    return count + 1 >= context ? 0 : std::min(left, context - count - 1);
  }

  int32_t limit() const {
    return job_.params.max_tokens > 0 ? job_.params.max_tokens : INT32_MAX;
  }

  /// Samples a token and adds the ones that have to follow it, so the model
  /// reads all of them at once.
  Step generate_tokens(Samplers& samplers) {
    const auto batch = static_cast<std::size_t>(s_.batch_tokens);
    for (;;) {
      if (samplers.grammar && samplers.grammar->finished()) return Step::stop;
      if (s_.cancelled.load()) return Step::cancelled;
      if (room(s_.cached.size() - 1) == 0) return Step::length;
      std::vector<llama_token> next{sample(samplers, s_.context, vocab_)};
      if (llama_vocab_is_eog(vocab_, next.front())) return Step::stop;
      if (const auto step = emit_all(next); step != Step::next) return step;
      const auto rest = forced(samplers, vocab_, std::min(room(s_.cached.size()), batch - 1));
      if (const auto step = emit_all(rest); step != Step::next) return step;
      if (samplers.grammar && samplers.grammar->finished()) return Step::stop;
      if (stats_.generated_tokens >= limit()) return Step::length;
      next.insert(next.end(), rest.begin(), rest.end());
      if (const auto step = decode(next.data(), next.size()); step != Step::next) return step;
      s_.cached.insert(s_.cached.end(), next.begin(), next.end());
    }
  }

  Step emit_all(const std::vector<llama_token>& tokens) {
    for (const auto token : tokens) {
      if (const auto step = emit(piece(vocab_, token)); step != Step::next) return step;
      ++stats_.generated_tokens;
    }
    return Step::next;
  }

  Step emit(const std::string& text) {
    if (stats_.generated_tokens == 0) stats_.first_token_ms = elapsed_ms(start_);
    if (text.empty()) return Step::next;
    const auto slot = s_.ring.push(text, s_.cancelled);
    if (slot < 0) return Step::cancelled;
    s_.callback(job_.id, JACKDAW_EVENT_PIECE, slot);
    return Step::next;
  }

  /// Computes count tokens that follow the cached ones, keeping the logits
  /// of the last.
  Step decode(const llama_token* tokens, std::size_t count) {
    batch_.clear();
    const auto first = static_cast<llama_pos>(s_.cached.size());
    for (std::size_t i = 0; i < count; ++i) {
      batch_.add(tokens[i], first + static_cast<llama_pos>(i), 0, i + 1 == count);
    }
    const auto status = batch_.process(s_.context, LLAMA_PROCESS_TYPE_DECODE);
    if (status == 0) return Step::next;
    auto* memory = llama_get_memory(s_.context);
    if ((status == 2 || s_.cancelled.load()) && llama_memory_seq_rm(memory, 0, first, -1)) {
      return Step::cancelled;
    }
    llama_memory_clear(memory, true);
    s_.cached.clear();
    if (status == 2 || s_.cancelled.load()) return Step::cancelled;
    error_ = "decode failed with status " + std::to_string(status);
    return Step::failed;
  }

  void end(Step step) {
    stats_.generate_ms = elapsed_ms(start_);
    publish_stats();
    switch (step) {
      case Step::stop:
        return s_.finish(job_.id, JACKDAW_EVENT_DONE, JACKDAW_FINISH_STOP);
      case Step::length:
        return s_.finish(job_.id, JACKDAW_EVENT_DONE, JACKDAW_FINISH_LENGTH);
      case Step::cancelled:
      case Step::next:
        return s_.finish(job_.id, JACKDAW_EVENT_DONE, JACKDAW_FINISH_CANCELLED);
      case Step::failed:
        return fail(JACKDAW_ERR_MODEL, error_);
    }
  }

  void fail(int32_t status, const std::string& message) {
    {
      std::lock_guard lock(s_.state_mutex);
      s_.error = message;
    }
    s_.finish(job_.id, JACKDAW_EVENT_ERROR, status);
  }

  void publish_stats() {
    std::lock_guard lock(s_.state_mutex);
    s_.stats = stats_;
  }

  jackdaw_session& s_;
  const Job& job_;
  const llama_vocab* vocab_;
  Batch batch_;
  Clock::time_point start_ = Clock::now();
  jackdaw_session_stats stats_{};
  std::string error_;
};

}

void generate(jackdaw_session& session, const Job& job) {
  session.ring.clear();
  try {
    Run(session, job).execute();
  } catch (const std::exception& error) {
    {
      std::lock_guard lock(session.state_mutex);
      session.error = error.what();
    }
    session.finish(job.id, JACKDAW_EVENT_ERROR, JACKDAW_ERR_INTERNAL);
  }
}

}
