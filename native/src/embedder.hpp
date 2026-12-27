#pragma once

#include <cstdint>
#include <mutex>
#include <vector>

#include "llama.h"
#include "threads.hpp"

struct jackdaw_model;

/// An embedding context on a model. Calls are serialized by a mutex.
struct jackdaw_embedder {
  jackdaw_embedder(jackdaw_model& owner, llama_context* ctx, int32_t tokens,
                   int32_t threads);
  ~jackdaw_embedder();
  jackdaw_embedder(const jackdaw_embedder&) = delete;
  jackdaw_embedder& operator=(const jackdaw_embedder&) = delete;

  /// Writes the unit-length embedding of each of the count texts into out,
  /// dimensions floats apart. Short texts share a computation. Text beyond
  /// max_tokens tokens is ignored.
  int32_t embed(const char* const* texts, const int32_t* lengths, int32_t count, float* out);

  jackdaw_model& model;
  jackdaw::Pool pool;
  llama_context* context;
  int32_t dimensions;
  int32_t max_tokens;
  std::mutex mutex;

 private:
  /// A text of the current computation: its tokens and where its embedding
  /// goes.
  struct Entry {
    std::vector<llama_token> tokens;
    float* out;
  };

  std::vector<llama_token> tokenize(const char* text, int32_t length) const;
  int32_t compute(const std::vector<Entry>& entries);
};
