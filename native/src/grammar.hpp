#pragma once

#include <memory>
#include <string>

#include "llama.h"

struct llama_grammar;

namespace jackdaw {

/// Text the grammar leaves no choice about, and whether it completes the
/// answer.
struct Forced {
  std::string text;
  bool completes = false;
};

/// A parsed GBNF grammar and the place the answer has reached in it.
class Grammar {
 public:
  /// Parses text, or returns nothing when it is not a valid grammar.
  static std::unique_ptr<Grammar> parse(const llama_vocab* vocab, const std::string& text);

  /// Rejects the candidates that may not come next, by setting their logits
  /// to negative infinity.
  void apply(llama_token_data_array& candidates) const;

  /// Whether token may come next.
  bool allows(llama_token token) const;

  /// Moves past token, which has to be allowed.
  void accept(llama_token token);

  /// The text that has to come next, empty when there is a choice. Long runs
  /// come in parts.
  Forced forced();

  /// Whether the answer is complete and nothing may follow.
  bool finished() const;

 private:
  struct Deleter {
    void operator()(llama_grammar* grammar) const;
  };

  explicit Grammar(llama_grammar* grammar) : grammar_(grammar) {}

  std::unique_ptr<llama_grammar, Deleter> grammar_;
};

}
