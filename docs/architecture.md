# A guide to the code

Where things are and how a request travels through them. The reasons
behind the design are in the decision records,
[0001](adr/0001-scope-and-architecture.md) and
[0002](adr/0002-generative-ui.md).

## The packages

`jackdaw` holds everything that does not depend on a platform or a
provider. Every other package depends on it. Among themselves they do not
depend on each other, with one exception: `jackdaw_web` uses the wire
format of `jackdaw_openai`, which wllama also speaks.

| Package | Implements |
|---|---|
| jackdaw_openai, jackdaw_anthropic, jackdaw_gemini, jackdaw_ollama | `LanguageModel` over HTTP, and `Embedder` where the provider has one |
| jackdaw_native | `LanguageModel`, `Embedder` and a vector index over the C++ core in `native/` |
| jackdaw_web | `LanguageModel` and `Embedder` over wllama in the browser |
| jackdaw_flutter, jackdaw_dom | the renderers of agent-built UI; Flutter also has the chat widgets |
| jackdaw_a2ui | a `UiTarget` for renderers built on a2ui_core |
| jackdaw_mcp | `Tool`s from MCP servers |
| jackdaw_cli | a command line over journals, traces and grammars |
| jackdaw_test | `ScriptedModel` and the contract every `LanguageModel` must pass |

## Inside jackdaw

Each folder of `packages/jackdaw/lib/src` is one subject:

| Folder | What is in it |
|---|---|
| `message`, `model` | what goes to a model and the events that come back |
| `schema`, `structured`, `grammar` | schemas, JSON answers and the grammars that force them |
| `tool`, `policy`, `security` | tools, who may run them, and the screening of their output |
| `agent`, `session`, `context` | the loop, its journal and the limit on the transcript |
| `trace` | spans, and the redaction of secrets in them |
| `http`, `sse`, `stream` | what the providers over HTTP share |
| `local` | prompts and tool calls for models that run on the device |
| `retrieval` | embeddings, chunks and vector search |
| `ui` | agent-built UI: `catalog`, `schema`, `surface`, `eval`, `agent`, `target` |
| `io` | the parts that need `dart:io`, exported by `io.dart` |

## One turn of an agent

1. `Agent.send` writes the user's message to the journal and starts an
   `AgentEngine` ([agent_engine.dart](../packages/jackdaw/lib/src/agent/agent_engine.dart)).
2. The engine loads the journal into a `SessionState`. Everything it does
   next follows from that state, which is why a session continues after a
   crash as if nothing had happened.
3. With no open tool calls, it asks the model. `AgentTurn` passes each
   event on as it arrives and collects the message for the journal.
4. With open tool calls, a `ToolRound`
   ([tool_round.dart](../packages/jackdaw/lib/src/agent/tool_round.dart))
   asks the policy about each. Allowed calls run together. A call that
   needs a person ends the run until `Agent.decide`.
5. Every step is in the journal before it is reported. A tool that was
   interrupted is not run again unless it is marked `idempotent`.
6. The loop ends with an answer, a wait for approval or the step limit.

## One answer of a local model

1. `local/local_prompt.dart` writes the messages, the tools and the schema
   of the answer as text for each role, and the tools or the schema become
   a grammar.
2. `jackdaw_native` passes both to the C++ core through the C functions in
   [jackdaw.h](../native/include/jackdaw.h). A worker thread of the session
   applies the chat template of the model and generates. The pieces wait in
   `native/src/piece_ring.hpp` until Dart reads them.
3. `native/src/generator.cpp` compares the prompt with the tokens of the
   previous one and computes only what comes after their common start.
4. `native/src/sampler.cpp` picks each token. With a grammar it first
   checks the token it would pick, and scores the whole vocabulary only
   when the grammar rejects it. When `native/src/grammar.cpp` finds text
   the grammar leaves no choice about, its tokens are added at once and
   the model reads them together with the token before.
5. `local/tool_call_decoder.dart` turns the text into text and tool call
   events, the same ones a provider over HTTP produces.

`Agent.prepare` runs steps 1 to 3 before there is a question, so the first
answer only has to read the question. `local/preparation.dart` stops it
when a request comes that needs something else.

In the browser wllama takes the place of the C++ core, with the same
prompt text and the same grammar.

## One screen built by an agent

1. `uiTool` gives the model a tool whose schema comes from the catalog.
   The model lists the parts of the screen, then writes it as a tree, and
   `uiTreeMessages` turns it into A2UI messages.
2. `UiSurfaces.applyAll` reads drafts of A2UI v1.0 as the final version,
   checks each message against the schemas, applies it and then checks the
   tree of components. A problem goes back to the model.
3. A renderer draws the surface from nodes that mix in `UiPlaced`, which
   reads bindings, expands templates and stops at cycles. Data written
   later redraws only the components that read it.
4. A press becomes a `UiAction`, and `uiActionMessage` makes it the next
   message to the agent.

Another library draws the same screens by implementing `UiTarget`, or
through `UiTarget.forward`.

## Common changes

- **A provider.** Implement `LanguageModel`: an encoder for the request
  and a decoder for its events, over `HttpTransport`. `jackdaw_ollama` is
  the smallest to start from. Then run `languageModelContract` from
  `jackdaw_test` on it.
- **A store for sessions.** Implement `SessionStore`, or
  `BatchSessionStore` when the store can write several records at once.
- **A component for agent-built UI.** Add a `UiComponentDefinition` to a
  catalog and a builder with the same name to the renderer.
- **A function in the C++ core.** Add it to `jackdaw.h` and
  `native/src/api*.cpp`, then to the bindings of `jackdaw_native`. Only
  add: the released libraries must keep working with newer Dart code.

## Checks

`tool/check_house_rules.sh` checks the style that the analyzer cannot: one
class a file, at most 100 lines a file, no comments inside code.
`tool/check_package.sh` runs what CI runs for a package, with full line
coverage:

```bash
./tool/check_package.sh jackdaw jackdaw_openai
```

Versions move together: `tool/set_version.sh` sets the version of every
package.
