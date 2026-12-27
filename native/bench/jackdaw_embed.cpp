/// Measures how many short texts a second the jackdaw core embeds.
///
/// Usage: jackdaw_embed <model.gguf> [texts] [words per text] [threads]

#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

#include "jackdaw.h"

int main(int argc, char** argv) {
  if (argc < 2) return std::fprintf(stderr, "usage: jackdaw_embed <model.gguf> [texts] [words]\n"), 2;
  const int count = argc > 2 ? std::atoi(argv[2]) : 64;
  const int words = argc > 3 ? std::atoi(argv[3]) : 30;
  jackdaw_model_params settings{};
  settings.use_mmap = 1;
  jackdaw_model* model = nullptr;
  jackdaw_embedder* embedder = nullptr;
  jackdaw_embedder_params params{};
  params.threads = argc > 4 ? std::atoi(argv[4]) : 0;
  if (jackdaw_model_load(argv[1], &settings, &model) != JACKDAW_OK ||
      jackdaw_embedder_create(model, &params, &embedder) != JACKDAW_OK) {
    return std::fprintf(stderr, "%s\n", jackdaw_last_error()), 1;
  }
  std::vector<std::string> texts;
  for (int i = 0; i < count; ++i) {
    std::string text = "Note " + std::to_string(i) + ":";
    for (int w = 0; w < words; ++w) text += w % 2 == 0 ? " bird" : " river";
    texts.push_back(text);
  }
  std::vector<const char*> pointers;
  std::vector<int32_t> lengths;
  for (const auto& text : texts) {
    pointers.push_back(text.c_str());
    lengths.push_back(static_cast<int32_t>(text.size()));
  }
  std::vector<float> out(texts.size() *
                         static_cast<std::size_t>(jackdaw_embedder_dimensions(embedder)));
  for (int run = 0; run < 3; ++run) {
    const auto start = std::chrono::steady_clock::now();
    const auto status = jackdaw_embedder_embed(embedder, pointers.data(), lengths.data(), count,
                                               out.data(), static_cast<int64_t>(out.size()));
    const std::chrono::duration<double> time = std::chrono::steady_clock::now() - start;
    if (status != JACKDAW_OK) return std::fprintf(stderr, "%s\n", jackdaw_last_error()), 1;
    std::printf("run %d texts of %d words, %.1f texts/s\n", count, words, count / time.count());
  }
  jackdaw_embedder_free(embedder);
  jackdaw_model_free(model);
  return 0;
}
