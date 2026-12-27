# jackdaw_bench

On-device benchmarks for the jackdaw native core. See docs/benchmarks.

## The demo app

`lib/main.dart` is a demo with three tabs: an agent chat, a generative UI
tab and a raw playground. On first launch it downloads Qwen2.5 1.5B
Instruct, about 1.1 GB, with `LocalModel.download` and keeps it in the
app's files folder.

The UI tab turns a request into a screen, and later requests change that
screen. Its catalog is the A2UI basic catalog plus a `Panel` component
with a background color, in `lib/src/app/demo_catalog.dart`, to show how
an app adds its own components: the v1.0 basic catalog has no colors.

In a browser the same app runs on wllama, which it loads from jsDelivr.
The page and the model come from your own machine:

```bash
flutter build web --no-web-resources-cdn
dart tool/serve_web.dart model.gguf 8080
```

Then open http://localhost:8080. The chat and the notes last until the
page is closed, and the model has to fit in the memory of the tab.

Defines for development:

- `JACKDAW_MODEL=<path>` loads that GGUF file and downloads nothing; the
  benchmarks use it with `tool/push_model.sh`.
- `JACKDAW_MODEL_URL=<url>` downloads the default model from a mirror. The
  size and hash must still match.
