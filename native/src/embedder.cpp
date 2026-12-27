#include "embedder.hpp"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <utility>
#include <vector>

#include "batch.hpp"
#include "error.hpp"
#include "jackdaw.h"
#include "model.hpp"

namespace {

void normalize(float* values, int32_t count) {
  double sum = 0;
  for (int32_t i = 0; i < count; ++i) sum += static_cast<double>(values[i]) * values[i];
  if (sum == 0) return;
  const auto scale = static_cast<float>(1.0 / std::sqrt(sum));
  for (int32_t i = 0; i < count; ++i) values[i] *= scale;
}

}

jackdaw_embedder::jackdaw_embedder(jackdaw_model& owner, llama_context* ctx, int32_t tokens,
                                   int32_t threads)
    : model(owner),
      pool(threads),
      context(ctx),
      dimensions(llama_model_n_embd_out(owner.model)),
      max_tokens(tokens) {
  pool.attach(context);
}

jackdaw_embedder::~jackdaw_embedder() { llama_free(context); }

std::vector<llama_token> jackdaw_embedder::tokenize(const char* text, int32_t length) const {
  const int32_t needed = -llama_tokenize(model.vocab, text, length, nullptr, 0, true, true);
  std::vector<llama_token> tokens(static_cast<std::size_t>(std::max(needed, 0)));
  if (needed > 0) {
    llama_tokenize(model.vocab, text, length, tokens.data(), needed, true, true);
  }
  tokens.resize(std::min(tokens.size(), static_cast<std::size_t>(max_tokens)));
  return tokens;
}

int32_t jackdaw_embedder::embed(const char* const* texts, const int32_t* lengths, int32_t count,
                                float* out) {
  std::lock_guard lock(mutex);
  const auto sequences = static_cast<std::size_t>(llama_n_seq_max(context));
  std::vector<Entry> entries;
  std::size_t used = 0;
  for (int32_t i = 0; i < count; ++i) {
    float* row = out + static_cast<std::ptrdiff_t>(i) * dimensions;
    std::fill(row, row + dimensions, 0.0F);
    auto tokens = tokenize(texts[i], lengths[i]);
    if (tokens.empty()) continue;
    const bool full = used + tokens.size() > static_cast<std::size_t>(max_tokens);
    if (full || entries.size() == sequences) {
      if (const auto status = compute(entries); status != JACKDAW_OK) return status;
      entries.clear();
      used = 0;
    }
    used += tokens.size();
    entries.push_back({std::move(tokens), row});
  }
  return entries.empty() ? JACKDAW_OK : compute(entries);
}

int32_t jackdaw_embedder::compute(const std::vector<Entry>& entries) {
  jackdaw::Batch batch(context);
  batch.clear();
  for (std::size_t s = 0; s < entries.size(); ++s) {
    const auto& tokens = entries[s].tokens;
    for (std::size_t i = 0; i < tokens.size(); ++i) {
      batch.add(tokens[i], static_cast<llama_pos>(i), static_cast<llama_seq_id>(s), true);
    }
  }
  llama_memory_clear(llama_get_memory(context), true);
  const bool encoder_only =
      llama_model_has_encoder(model.model) && !llama_model_has_decoder(model.model);
  const auto status = batch.process(
      context, encoder_only ? LLAMA_PROCESS_TYPE_ENCODE : LLAMA_PROCESS_TYPE_DECODE);
  if (status != 0) return jackdaw::fail(JACKDAW_ERR_MODEL, "embedding failed");
  const bool pooled = llama_pooling_type(context) != LLAMA_POOLING_TYPE_NONE;
  int32_t first = 0;
  for (std::size_t s = 0; s < entries.size(); ++s) {
    const auto& [tokens, out] = entries[s];
    const auto rows = pooled ? 1 : static_cast<int32_t>(tokens.size());
    for (int32_t i = 0; i < rows; ++i) {
      const float* row = pooled ? llama_get_embeddings_seq(context, static_cast<llama_seq_id>(s))
                                : llama_get_embeddings_ith(context, first + i);
      if (row == nullptr) return jackdaw::fail(JACKDAW_ERR_MODEL, "model returned no embedding");
      for (int32_t d = 0; d < dimensions; ++d) out[d] += row[d];
    }
    normalize(out, dimensions);
    first += static_cast<int32_t>(tokens.size());
  }
  return JACKDAW_OK;
}
