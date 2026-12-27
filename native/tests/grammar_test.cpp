#include <gtest/gtest.h>

#include <cstdlib>
#include <string>

#include "grammar.hpp"
#include "sampler.hpp"
#include "text.hpp"

namespace {

jackdaw::Forced forced(const std::string& text) {
  const auto grammar = jackdaw::Grammar::parse(nullptr, text);
  EXPECT_NE(grammar, nullptr);
  return grammar ? grammar->forced() : jackdaw::Forced{};
}

}

TEST(GrammarTest, RefusesTextThatIsNoGrammar) {
  EXPECT_EQ(jackdaw::Grammar::parse(nullptr, "root ::= ("), nullptr);
}

TEST(GrammarTest, ForcedTextStopsWhereThereIsAChoice) {
  EXPECT_EQ(forced("root ::= \"{\\\"name\\\":\" value\nvalue ::= [0-9]+ | \"null\"\n").text,
            "{\"name\":");
  EXPECT_EQ(forced("root ::= \"ab\" | \"ac\"\n").text, "a");
  EXPECT_EQ(forced("root ::= \"ab\" \"cd\"?\n").text, "ab");
  EXPECT_EQ(forced("root ::= \"ab\" \"cd\"?\n").completes, false);
  EXPECT_EQ(forced("root ::= [ab] \"c\"\n").text, "");
  EXPECT_EQ(forced("root ::= [^a] \"c\"\n").text, "");
  EXPECT_EQ(forced("root ::= . \"c\"\n").text, "");
}

TEST(GrammarTest, ForcedTextKnowsWhenItCompletesTheAnswer) {
  const auto run = forced("root ::= \"yes\"\n");
  EXPECT_EQ(run.text, "yes");
  EXPECT_TRUE(run.completes);
}

TEST(GrammarTest, ForcedTextIsUtf8AndComesInParts) {
  EXPECT_EQ(forced("root ::= \"\\u00e9\\u20ac\\U0001F426\"\n").text,
            "\xC3\xA9\xE2\x82\xAC\xF0\x9F\x90\xA6");
  EXPECT_EQ(forced("root ::= \"" + std::string(400, 'a') + "\"\n").text.size(), 256U);
}

TEST(GrammarTest, LookingAheadLeavesThePlaceAlone) {
  const auto grammar = jackdaw::Grammar::parse(nullptr, "root ::= \"yes\"\n");
  EXPECT_EQ(grammar->forced().text, "yes");
  EXPECT_EQ(grammar->forced().text, "yes");
  EXPECT_FALSE(grammar->finished());
}

TEST(GrammarTest, ForcedTokensSpellTheTextAndLeaveTheLastToTheModel) {
  const char* path = std::getenv("JACKDAW_TEST_MODEL");
  if (path == nullptr) GTEST_SKIP() << "set JACKDAW_TEST_MODEL to a GGUF file";
  auto params = llama_model_default_params();
  params.vocab_only = true;
  auto* model = llama_model_load_from_file(path, params);
  ASSERT_NE(model, nullptr);
  const auto* vocab = llama_model_get_vocab(model);
  const auto spelled = [&](const std::string& grammar, std::size_t most) {
    jackdaw::Job job;
    job.grammar = grammar;
    auto samplers = jackdaw::make_samplers(vocab, job);
    std::string text;
    for (const auto token : jackdaw::forced(*samplers, vocab, most)) {
      text += jackdaw::piece(vocab, token);
    }
    return std::pair{text, samplers->grammar->finished()};
  };
  EXPECT_EQ(spelled("root ::= \"{\\\"component\\\":\\\"Text\\\"}\"\n", 100),
            (std::pair{std::string("{\"component\":\"Text\"}"), true}));
  const auto [open, done] = spelled("root ::= \"{\\\"component\\\":\\\"\" [a-z]*\n", 100);
  EXPECT_FALSE(done);
  EXPECT_FALSE(open.empty());
  EXPECT_LT(open.size(), std::string("{\"component\":\"").size());
  EXPECT_TRUE(std::string("{\"component\":\"").starts_with(open));
  EXPECT_EQ(spelled("root ::= \"yes\"\n", 0).first, "");
  llama_model_free(model);
}
