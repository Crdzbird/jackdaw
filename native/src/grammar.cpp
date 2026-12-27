#include "grammar.hpp"

#include <algorithm>
#include <cmath>
#include <optional>
#include <utility>

#include "llama-grammar.h"

namespace jackdaw {

namespace {

void append_utf8(std::string& out, uint32_t c) {
  const auto tail = [&](int shift) {
    out.push_back(static_cast<char>(0x80U | ((c >> shift) & 0x3FU)));
  };
  if (c < 0x80) {
    out.push_back(static_cast<char>(c));
  } else if (c < 0x800) {
    out.push_back(static_cast<char>(0xC0U | (c >> 6)));
    tail(0);
  } else if (c < 0x10000) {
    out.push_back(static_cast<char>(0xE0U | (c >> 12)));
    tail(6);
    tail(0);
  } else {
    out.push_back(static_cast<char>(0xF0U | (c >> 18)));
    tail(12);
    tail(6);
    tail(0);
  }
}

/// The one character every stack expects, if there is just one.
std::optional<uint32_t> only_character(const llama_grammar_stacks& stacks) {
  std::optional<uint32_t> only;
  for (const auto& stack : stacks) {
    if (stack.empty()) return std::nullopt;
    const auto* element = stack.back();
    const auto after = element[1].type;
    if (element->type != LLAMA_GRETYPE_CHAR || after == LLAMA_GRETYPE_CHAR_ALT ||
        after == LLAMA_GRETYPE_CHAR_RNG_UPPER || only.value_or(element->value) != element->value) {
      return std::nullopt;
    }
    only = element->value;
  }
  return only;
}

}

void Grammar::Deleter::operator()(llama_grammar* grammar) const {
  llama_grammar_free_impl(grammar);
}

std::unique_ptr<Grammar> Grammar::parse(const llama_vocab* vocab, const std::string& text) {
  auto* grammar =
      llama_grammar_init_impl(vocab, text.c_str(), "root", false, nullptr, 0, nullptr, 0);
  if (grammar == nullptr) return nullptr;
  return std::unique_ptr<Grammar>(new Grammar(grammar));
}

void Grammar::apply(llama_token_data_array& candidates) const {
  llama_grammar_apply_impl(*grammar_, &candidates);
}

bool Grammar::allows(llama_token token) const {
  llama_token_data single{token, 1.0F, 0.0F};
  llama_token_data_array one{&single, 1, -1, false};
  apply(one);
  return std::isfinite(single.logit);
}

void Grammar::accept(llama_token token) { llama_grammar_accept_impl(*grammar_, token); }

Forced Grammar::forced() {
  constexpr std::size_t kLongest = 256;
  Forced run;
  if (grammar_->partial_utf8.n_remain != 0) return run;
  auto next = only_character(grammar_->stacks);
  if (!next) return run;
  auto place = grammar_->stacks;
  while (next && *next != 0 && run.text.size() < kLongest) {
    append_utf8(run.text, *next);
    llama_grammar_accept(grammar_.get(), *next);
    next = only_character(grammar_->stacks);
  }
  run.completes = finished();
  grammar_->stacks = std::move(place);
  return run;
}

bool Grammar::finished() const {
  const auto& stacks = grammar_->stacks;
  return grammar_->partial_utf8.n_remain == 0 && !stacks.empty() &&
         std::all_of(stacks.begin(), stacks.end(), [](const auto& s) { return s.empty(); });
}

}
