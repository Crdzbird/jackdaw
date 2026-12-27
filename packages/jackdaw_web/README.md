# jackdaw_web

In-browser inference for `jackdaw`. Web only.

`WebLocalModel` runs a GGUF model with [wllama](https://github.com/ngxson/wllama) 4,
llama.cpp compiled to WebAssembly, behind the same `LanguageModel`
interface as every other jackdaw model.

```dart
final model = await WebLocalModel.open(
  modelUrl: '/models/qwen2.5-1.5b-instruct-q4_k_m.gguf',
  moduleUrl: '/wllama/esm/index.js',
  wasmUrl: '/wllama/esm/wasm/wllama.wasm',
);
final answer = await generateJson(model, [Message.user('Is it day?')], schema);
```

- Structured output uses the same GBNF grammar compiler as `jackdaw_native`.
- Tool calls, token usage and finish reasons arrive in the OpenAI format
  wllama emits, decoded by `jackdaw_openai`'s wire helpers.
- Cancelling the stream aborts generation through an `AbortSignal`.

The wllama JavaScript module and wasm binary are not bundled and are never
fetched implicitly: host them with your app, or pass URLs of a pinned CDN
copy such as `https://cdn.jsdelivr.net/npm/@wllama/wllama@4.1.0/esm/index.js`.
Multi-threading needs the page served with `Cross-Origin-Opener-Policy:
same-origin` and `Cross-Origin-Embedder-Policy: require-corp`; without them
wllama runs on one thread, about four times slower. wllama 3.8 still
works, at less than half the speed of 4.1, and needs model files above
2 GB split.

Safari works but is slower than Chrome: wllama uses a compatibility build
there, and a long first prompt, such as that of an agent that builds UI,
takes about half a minute on a recent Mac. Call `Agent.prepare` early.

`WebEmbedder` embeds text for retrieval with the pure Dart
`FlatVectorIndex`; see `example/web/embed.dart`. With all-minilm its
vectors match Ollama's for the same GGUF file (cosine 1.0).

