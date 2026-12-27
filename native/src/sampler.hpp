#pragma once

#include <cstddef>
#include <memory>
#include <optional>
#include <vector>

#include "llama.h"
#include "session.hpp"

namespace jackdaw {

struct SamplerDeleter {
  void operator()(llama_sampler* sampler) const { llama_sampler_free(sampler); }
};

using Sampler = std::unique_ptr<llama_sampler, SamplerDeleter>;

/// The sampling chain for a job plus its optional grammar.
struct Samplers {
  Sampler chain;
  Sampler grammar;
  /// How many allowed candidates decide the choice of the chain, or 0 when
  /// it depends on all of them.
  std::size_t decisive = 0;
  std::vector<llama_token_data> candidates;
};

/// Builds the samplers for job, or returns nothing when its grammar does
/// not parse.
std::optional<Samplers> make_samplers(const llama_vocab* vocab, const Job& job);

/// Picks the next token. The grammar only checks the token the chain chose
/// and, when that token is rejected, the likeliest ones. It scores the whole
/// vocabulary only when too few of those are allowed, so the choice is the
/// same as if it always did, at close to the speed of free text.
llama_token sample(Samplers& samplers, llama_context* context, const llama_vocab* vocab);

}
