## 1.5.0

- No changes. Released together with the other packages.

## 1.4.0

- No changes. Released together with the other packages.

## 1.3.0

- No changes. Released together with the other packages.

## 1.2.0

- Tested with wllama 4.1, which generates 2.4 to 2.8 times faster than 3.8
  and loads models of any size as one file. Point `moduleUrl` and `wasmUrl`
  at 4.1 to use it; 3.8 still works.
- `WebEmbedder` embeds a list of texts in one call.

## 1.1.0

- Tested on Dart 3.14 with current dependencies. No changes to the API.

## 1.0.0

- WebLocalModel over wllama 3.8 with streaming, cancellation and
  grammar-constrained structured output.
- WebEmbedder for in-browser embeddings, one text per wllama call.
