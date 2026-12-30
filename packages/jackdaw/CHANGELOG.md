## 1.8.0

- Local models write JSON with a space after each colon and comma, the way
  they learned it. Without the spaces, which 1.6 and 1.7 left out, a list
  of texts could go on as `":",":",` until the token limit, and screens came
  out with about half of what was asked for. `jsonText` writes a value that
  way.
- Screens are more complete: the model lists the parts first, then builds
  them. See `docs/benchmarks/complete-ui-1.8.md`.
- A surface accepts up to 500 components in a message, where it refused
  more than 40.
- An input that the model gave a plain value, such as `"value": 5` on a
  slider, is bound to the data model, so the user can change it.
- `UiTarget.genui` sends rows that genui can lay out. Inputs in a row made
  it fail before, and rows too full for a phone are stacked.
- `Schema.summarized` takes a `local` schema that holds local models to less
  than the full one.

## 1.7.1

- No changes. Released together with the other packages.

## 1.7.0

- `Agent.prepare` has a model that runs on the device read the
  instructions, the tools and a saved session before the user writes, so
  the first answer starts sooner. Models implement `PreparableModel` to
  take part.
- Local prompts describe a schema with fewer tokens: what the grammar
  enforces anyway is left out.

## 1.6.0

- `sharedSchemaJson` also shares equal parts that were built separately. The
  schema of a UI tool takes 41 KB where it took 300 KB. `inlineUpTo` writes
  small schemas out in full.

## 1.5.0

- An example that runs without a key: a tool that waits for a person, and a
  session that continues in a new agent.
- `UiPlaced`, a mixin for renderers of agent-built UI. It reads a
  component's props, expands templates and stops at cycles, so a renderer
  you write behaves like jackdaw's own.

## 1.4.0

- Follows the final A2UI v1.0. Messages carry the version `1.0`, and
  components use `@checks` and `@accessibility`. Messages of the drafts,
  as in sessions saved by earlier versions, are still read.
- In your own catalog, name the checks of an input `@checks`. A prop named
  `checks` keeps working.
- TextField requires a `value`, as in the final specification.
- Messages from other agents may nest function calls eight deep, not two.
- `UiTarget.forward` names the catalog of every new surface, which other
  renderers need.
- A message that does not match the schemas is reported with the field that
  is wrong. Some were reported as a missing `createSurface`.

## 1.3.0

- Requests made without a `client` share connections: 0.2 ms for a second
  short call to a local TLS server, where 1.0.0 took 17 ms. Against a
  distant server it saves the round trips of the handshakes. Connections
  close after a second without a request, so a command line program may
  end up to a second later; pass a `client` and close it to avoid that.
- `FileSessionStore` writes the records of a tool round together, which
  halves the time spent on the journal. Your own store can do so too by
  implementing the new `BatchSessionStore`.
- Fixed: after a crash in the middle of a write, the next record was put on
  the torn line and the session could not be loaded later. A write torn
  inside a character also kept the session from loading.
- `JsonlTracer` no longer waits for the disk after every span. Spans still
  survive a crash of the program, though not a power cut.
- `decodeFlatIndex` takes less than half the time, and `FlatVectorIndex`
  searches about 20 percent faster.
- `endBefore`, for decoders whose protocol marks its last event.

## 1.2.0

- No changes. Released together with the other packages.

## 1.1.0

- Tested on Dart 3.14 with current dependencies. No changes to the API.

## 1.0.0

First stable release.

- Codegen-free schemas that serialize for providers and validate
  offline, and typed tools whose arguments are checked before they run.
- An agent loop with a step limit, concurrent tool calls, human
  approval, sub-agents, context budgets and summed usage.
- Durable sessions that survive a killed process, policies that treat
  tools from MCP servers and tool output as untrusted, and traces that
  redact secrets.
- Streaming everywhere; cancelling a stream cancels the underlying call.
- Retrieval: embeddings, chunking and an exact vector index.
- Generative UI on A2UI v1.0: catalogs, schemas, grammars for local
  models, and UiSurfaces, which checks every message against the
  catalog and the component tree before it applies; `trusted` skips the
  checks for messages from a source the app fully trusts.
- Runs on the Dart VM, Flutter and the web, compiled to JavaScript or
  WebAssembly.
