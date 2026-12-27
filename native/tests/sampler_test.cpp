#include <gtest/gtest.h>

#include <cstdlib>
#include <string>
#include <vector>

#include "batch.hpp"
#include "jackdaw.h"
#include "sampler.hpp"
#include "text.hpp"

namespace {

constexpr const char* kGrammar = R"(root ::= "{" pair ("," pair)* "}"
pair ::= "\"" [a-z]+ "\":" value
value ::= "\"" [A-Za-z ]* "\"" | [0-9]+ | "[" value ("," value)* "]"
)";

struct Loaded {
  llama_model* model = nullptr;
  llama_context* context = nullptr;
  ~Loaded() {
    llama_free(context);
    llama_model_free(model);
  }
};

/// Generates up to 60 tokens; whole makes every rejected token score the
/// whole vocabulary.
std::vector<llama_token> tokens(const Loaded& setup, float temperature, int32_t top_k, bool whole) {
  const auto* vocab = llama_model_get_vocab(setup.model);
  jackdaw::Job job;
  job.grammar = kGrammar;
  job.params.temperature = temperature;
  job.params.top_k = top_k;
  job.params.top_p = 0.95F;
  job.params.seed = 7;
  auto samplers = jackdaw::make_samplers(vocab, job);
  EXPECT_TRUE(samplers.has_value());
  if (whole) samplers->decisive = 0;
  llama_memory_clear(llama_get_memory(setup.context), true);
  jackdaw::Batch batch(setup.context);
  auto next = jackdaw::tokenize(vocab, "Describe a bird in one sentence, then as a table.\n");
  std::vector<llama_token> out;
  llama_pos position = 0;
  while (out.size() < 60) {
    batch.clear();
    for (std::size_t i = 0; i < next.size(); ++i) {
      batch.add(next[i], position++, 0, i + 1 == next.size());
    }
    EXPECT_EQ(batch.process(setup.context, LLAMA_PROCESS_TYPE_DECODE), 0);
    const auto token = jackdaw::sample(*samplers, setup.context, vocab);
    out.push_back(token);
    if (llama_vocab_is_eog(vocab, token)) break;
    next = {token};
  }
  return out;
}

}

TEST(SamplerTest, ScoringTheLikeliestTokensChoosesAsTheWholeVocabularyDoes) {
  const char* path = std::getenv("JACKDAW_TEST_MODEL");
  if (path == nullptr) GTEST_SKIP() << "set JACKDAW_TEST_MODEL to a GGUF file";
  llama_log_set([](ggml_log_level, const char*, void*) {}, nullptr);
  Loaded setup;
  auto model = llama_model_default_params();
  model.n_gpu_layers = 0;
  setup.model = llama_model_load_from_file(path, model);
  ASSERT_NE(setup.model, nullptr);
  auto context = llama_context_default_params();
  context.n_ctx = 512;
  setup.context = llama_init_from_model(setup.model, context);
  ASSERT_NE(setup.context, nullptr);
  for (const auto& [temperature, top_k] :
       std::vector<std::pair<float, int32_t>>{{0.0F, 0}, {1.0F, 40}, {1.5F, 200}, {1.0F, 0}}) {
    EXPECT_EQ(tokens(setup, temperature, top_k, false), tokens(setup, temperature, top_k, true))
        << "temperature " << temperature << ", top_k " << top_k;
  }
}
