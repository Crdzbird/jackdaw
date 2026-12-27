#pragma once

#include <cstdint>
#include <memory>
#include <stdexcept>

#include "llama.h"

namespace jackdaw {

/// The tokens of one computation, reused between computations of a context.
class Batch {
 public:
  explicit Batch(llama_context* context) : batch_(llama_batch_ext_init(context)) {}

  /// Empties the batch.
  void clear() { llama_batch_ext_clear(batch_.get()); }

  /// Adds token at position of sequence; output keeps its logits or
  /// embedding. Throws when the context takes no more tokens at once.
  void add(llama_token token, llama_pos position, llama_seq_id sequence, bool output) {
    const auto index = llama_batch_ext_add_token(batch_.get(), sequence, token);
    if (index < 0) throw std::runtime_error("token does not fit the batch");
    llama_batch_ext_set_pos(batch_.get(), index, &position);
    if (output) llama_batch_ext_set_output_logits(batch_.get(), index, true);
  }

  /// Computes the batch on context and returns its status, 0 on success.
  int32_t process(llama_context* context, llama_process_type type) {
    return llama_process(context, type, batch_.get());
  }

 private:
  struct Deleter {
    void operator()(llama_batch_ext* batch) const { llama_batch_ext_free(batch); }
  };

  std::unique_ptr<llama_batch_ext, Deleter> batch_;
};

}
