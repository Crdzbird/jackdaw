## 1.8.0

- JSON, tool calls and UI from the model are more reliable, see the
  changelog of jackdaw. The prebuilt libraries stay those of
  `native-v1.7.0`.

## 1.7.1

- An example that chats with a model on this computer.

## 1.7.0

- Text that a schema or a tool leaves no choice about, such as the keys of
  a JSON object, goes through the model in one step instead of one token at
  a time. Tool calls, JSON and UI arrive sooner, and more of the long
  answers are complete.
- The prebuilt libraries are those of `native-v1.7.0`, on llama.cpp 1.2, so
  apps get the changes of 1.2.0 and of this version without a compiler.
- `LocalModel.prepare` reads the start of a conversation ahead of time.
- A cancelled prompt keeps the parts it has read, so asking again only
  reads the rest.

## 1.6.0

- No changes. Released together with the other packages.

## 1.5.0

- No changes. Released together with the other packages.

## 1.4.0

- No changes. Released together with the other packages.

## 1.3.0

- Each generated token is read with one native call, not two.

## 1.2.0

- llama.cpp 1.2.0 when built from source, and in the next prebuilt
  libraries.
- JSON and tool calls come about 10 percent faster: a token the grammar
  rejects no longer makes the core score the whole vocabulary, and the
  output is the same.
- `NativeEmbedder` computes several texts at once, up to three times faster
  for short texts and a small model.
- The user define `source` names the folder of the C++ sources, which
  packages on pub.dev do not hold. Without them `build: source` now says
  so; before, CMake failed.
- Building from source over the build folder of an older version compiles
  llama.cpp again. Its files kept the dates of the archive, so old objects
  could be reused and the library failed to link.
- The last token of a reply that reaches `maxTokens` is no longer computed
  in vain.

## 1.1.0

- Builds from source for the exact iOS and macOS version the app targets,
  minor version included, with code_assets 2.2.

## 1.0.0

First stable release.

- GGUF inference through a C++ core on llama.cpp, with prebuilt libraries
  for Android, iOS, macOS, Linux and Windows.
- Structured output and tool calls enforced while decoding, cancellation
  within milliseconds, and prompt prefix reuse across turns.
- Saving and loading a session's processed prompt, and downloading
  models with a hash check.
- On-device embeddings, and an exact int8 vector index in the C++ core.
