## 1.8.0

- In Safari a request no longer waits until text that is read ahead is read
  to its end: a first answer came after 4 seconds instead of 16.
- JSON and UI from the model are more reliable, see the changelog of
  jackdaw.

## 1.7.1

- Long prompts, such as those of an agent that builds UI, work in Safari.
  There the GPU did not finish a step in time and wllama stopped, after
  half a minute without an answer. Safari now reads prompts in smaller
  steps.
- A guide to the examples.

## 1.7.0

- `WebLocalModel.prepare` reads the start of a conversation ahead of time.

## 1.6.0

- Fixes a page that froze when a request had a UI tool: its schema was
  written out in full and then not used.
- Replies report how many tokens they used.
- Without a temperature the likeliest token is picked, as on the device,
  where the browser used to choose at random. Set
  `GenerationOptions.temperature` for varied answers.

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
