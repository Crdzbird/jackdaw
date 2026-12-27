# Examples for jackdaw_web

The examples are web pages in `web/`:

- `main.dart` streams an answer and then asks for JSON that matches a
  schema.
- `tools.dart` lets the model call a tool.
- `embed.dart` embeds texts for retrieval.

```dart
const wllama = 'https://cdn.jsdelivr.net/npm/@wllama/wllama@4.1.0/esm';
final model = await WebLocalModel.open(
  modelUrl: '/model.gguf',
  moduleUrl: '$wllama/index.js',
  wasmUrl: '$wllama/wasm/wllama.wasm',
);
final request = ModelRequest(
  messages: [Message.user('What is a jackdaw?')],
);
await for (final event in model.generate(request)) {
  if (event case TextDelta(:final text)) print(text);
}
```

To run the first one from this folder, compile it, put a GGUF model in
`web/` as `model.gguf`, and serve `web/` with any web server:

```bash
dart compile js web/main.dart -o web/main.dart.js
```
