<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/jackdaw-logo-dark.svg">
    <img src="docs/brand/jackdaw-logo.svg" alt="jackdaw" width="360">
  </picture>
</h1>

An agent framework for Dart and Flutter that runs the same agent against
cloud models, models on the device and models in the browser.

- One `Agent` with typed tools, human approval, durable sessions that
  survive a killed process, sub-agents, context budgets and tracing.
- Cloud models from OpenAI and compatible servers, Anthropic, Gemini and
  Ollama, through small adapters over `package:http`.
- GGUF models on the device through a C++ core on llama.cpp, with
  grammar-constrained JSON and tool calls, cancellation within
  milliseconds and prompt reuse across turns. Prebuilt libraries cover
  Android, iOS, macOS, Linux and Windows, so no C++ toolchain is needed.
- The same local models in the browser through wllama, with the same
  prompt format, grammars and tool calling as on the device.
- Embeddings and an exact int8 vector index on the device, which searches
  100k vectors in under 3 ms on a Pixel 7 Pro.
- Tools from MCP servers and tool output are treated as untrusted,
  secrets are redacted from traces, and calls that would leak a secret
  can be blocked.
- The agent can answer with forms, cards and screens on A2UI v1.0, built
  from a catalog of components. Local models are held to the catalog by
  a grammar, every message is checked again before it reaches the
  screen, and what the user does goes back to the agent.
  `jackdaw_flutter` draws it in Flutter and `jackdaw_dom` as plain HTML
  in a web page, or it goes to genui, an a2ui_core renderer or any other
  UI library through a `UiTarget`. An app can skip the checks for
  messages from a source it fully trusts.

The design and its reasoning are in
[docs/adr/0001-scope-and-architecture.md](docs/adr/0001-scope-and-architecture.md),
[docs/adr/0002-generative-ui.md](docs/adr/0002-generative-ui.md) and
[docs/gap-analysis.md](docs/gap-analysis.md). To work on the code, start
with [docs/architecture.md](docs/architecture.md).

## Install

Every package is on [pub.dev](https://pub.dev/packages/jackdaw) and
needs Dart 3.13 or later; `jackdaw_flutter` needs Flutter 3.47 or later.
Add the core and the providers the app uses, for example a cloud model in
a Dart program:

```bash
dart pub add jackdaw jackdaw_openai
```

A model on the device, with the chat widgets, in a Flutter app:

```bash
flutter pub add jackdaw jackdaw_native jackdaw_flutter
```

Agent-built UI as plain HTML in a web page:

```bash
dart pub add jackdaw jackdaw_dom
```

`jackdaw_native` downloads the prebuilt library for the target when the
app builds and checks it against a pinned hash, so nothing else needs
installing.

## Quick start

A tool, then an agent that uses it:

```dart
final weather = Tool<String>(
  name: 'get_weather',
  description: 'Current weather for a city',
  input: const ObjectSchema(
    properties: {'city': Schema.string()},
    required: ['city'],
  ),
  decode: (json) => json['city']! as String,
  run: (city) => {'city': city, 'celsius': 21},
);

final agent = Agent(
  model: OpenAiModel(model: 'gpt-4o-mini', apiKey: Secret(apiKey)),
  tools: [weather],
);
final done = await agent.complete([Message.user('Weather in Lima?')]);
print(done.text);
```

The same agent on the device. The first run downloads and checks Qwen2.5
1.5B Instruct, about 1.1 GB; after that it needs no network:

```dart
final model = await LocalModel.download(appSupportFolder);
final agent = Agent(model: model, tools: [weather]);
await agent.prepare();
```

`prepare` is optional. It has the model read the instructions and the tools
while the user is still writing, so the first answer starts sooner.

In a Flutter app, with a session journal, tool approval and streaming:

```dart
final chat = ChatController(
  agent: Agent(model: model, tools: [weather], store: InMemorySessionStore()),
  sessionId: 'support',
);

ChatView(controller: chat);
```

The same chat with UI: the agent gets a `render_ui` tool for the A2UI
basic catalog, the surfaces it builds appear in the transcript, and
presses come back to it as messages:

```dart
final ui = UiSurfaceController(basicCatalog);
final chat = ChatController(
  agent: Agent(model: model, tools: [ui.tool()], store: InMemorySessionStore()),
  sessionId: 'support',
  ui: ui,
);
```

## Packages

| Package | Purpose | Platforms |
|---|---|---|
| [jackdaw](packages/jackdaw) | Messages, schemas, tools, the agent loop, sessions, policies, tracing, retrieval | All, including web |
| [jackdaw_openai](packages/jackdaw_openai) | OpenAI and OpenAI-compatible servers | All, including web |
| [jackdaw_anthropic](packages/jackdaw_anthropic) | Claude through the Messages API | All, including web |
| [jackdaw_gemini](packages/jackdaw_gemini) | Gemini through generateContent | All, including web |
| [jackdaw_ollama](packages/jackdaw_ollama) | Ollama's native `/api/chat` and `/api/embed` | All, including web |
| [jackdaw_native](packages/jackdaw_native) | On-device GGUF models, embeddings and vector index | Android, iOS, macOS, Linux, Windows |
| [jackdaw_web](packages/jackdaw_web) | GGUF models and embeddings in the browser through wllama | Web |
| [jackdaw_flutter](packages/jackdaw_flutter) | Chat controller and widgets, and the renderer of agent-built UI | Flutter |
| [jackdaw_dom](packages/jackdaw_dom) | Agent-built UI as plain HTML elements, with no framework | Web |
| [jackdaw_a2ui](packages/jackdaw_a2ui) | Agent-built UI on any renderer built on a2ui_core | All, including web |
| [jackdaw_mcp](packages/jackdaw_mcp) | MCP client over Streamable HTTP and stdio, plus a dart_mcp backend | All; stdio on desktop |
| [jackdaw_cli](packages/jackdaw_cli) | Inspect journals and traces, print grammars, validate JSON | Desktop |
| [jackdaw_test](packages/jackdaw_test) | Scripted model and the contract suite every model must pass | All, including web |

`apps/jackdaw_bench` is a demo app and the on-device benchmark runner;
open the repository in VS Code to run it from `.vscode/launch.json`.
`apps/jackdaw_web_bench` compares `jackdaw_dom` with genui_jaspr in
headless Chrome, and `apps/jackdaw_libs_bench` compares jackdaw with other
Dart libraries.

The demo also runs in a browser, with the model on your own machine:

```bash
cd apps/jackdaw_bench && flutter build web --no-web-resources-cdn
```

```bash
cd apps/jackdaw_bench && dart tool/serve_web.dart model.gguf 8080
```

## Speed

Time the library itself adds, against a server that answers at once
([method and more cases](docs/benchmarks/libraries-1.6.md)):

| Cloud models | jackdaw | Genkit | Dartantic | LangChain.dart |
|---|---|---|---|---|
| Short answer | 0.18 ms | 17.9 ms | 17.1 ms | 0.20 ms |
| Answer of 1,000 deltas | 5.0 ms | 25.4 ms | 26.4 ms | 23.4 ms |
| Agent run with 8 tool calls | 2.0 ms | 161.7 ms | 19.6 ms | 2.0 ms |

Most of it is the TLS handshake, which Genkit also skips for short answers
and tool calls when the app gives it an HTTP client to share.

On the device, jackdaw and llamadart run the same llama.cpp and write
free text at the same speed. The next turn of a chat starts after 15 ms on
the GPU in jackdaw and after 74 ms in llamadart. For JSON, tools and UI,
jackdaw skips the model where the schema leaves no choice, so a tool call
takes 180 ms where version 1.6 took 308
([method](docs/benchmarks/speed-1.7.md)). Version 1.8 gives some of that
back for more complete answers: on requests it was not tuned for, screens
from Qwen2.5 1.5B have 73% of what was asked for instead of 24%
([method](docs/benchmarks/complete-ui-1.8.md)).

## Drawing agent-built UI

The same screen of 40 components, drawn and then written to 120 times.
In Flutter, against Flutter's genui on a Pixel 7 Pro
([C14](docs/benchmarks/c14-ui-frames.md)), medians of 20 rounds:

| Flutter | jackdaw_flutter | genui |
|---|---|---|
| Screen fully drawn | 8.7 ms | 13.0 ms |
| Frame build during writes, p99 | 5.5 ms | 13.5 ms |
| Frames over the 8.3 ms budget, 20 rounds | 11 | 515 |
| Memory a component keeps | 33.2 KB | 40.4 KB |

In the browser, against Very Good Ventures' genui_jaspr in headless
Chrome ([web UI](docs/benchmarks/web-ui.md)), medians of 60 rounds:

| Browser, compiled to WebAssembly | jackdaw_dom | genui_jaspr |
|---|---|---|
| Messages to drawn DOM | 1.7 ms | 5.5 ms |
| Write to the DOM showing it, p99 | 0.59 ms | 0.80 ms |
| Memory the screen adds | 51 KB | 233 KB |
| Page script, gzipped | 68 KB | 161 KB |
| Applying the screen's messages | 0.41 ms, 0.14 ms trusted | 0.19 ms |

jackdaw checks every message against the catalog's schemas and the
component tree before it applies it, which genui_jaspr does not; that
is the whole difference in applying the messages, and an app can skip
it with `trusted: true` for messages from its own server.

## Development

The pure Dart packages form a pub workspace; run `dart pub get` once at the
root. `jackdaw_flutter` and the demo app use Flutter and resolve on their
own with `flutter pub get`.

```bash
dart pub get
```

House rules, and what CI runs for the packages named:

```bash
./tool/check_house_rules.sh
```

```bash
./tool/check_package.sh jackdaw jackdaw_openai
```

```bash
cd packages/jackdaw && dart test -p chrome && dart test -p chrome --compiler dart2wasm
```

The browser comparison builds with `dart compile` and runs headless
Chrome; `js` or `wasm`, and the number of runs of ten rounds:

```bash
cd apps/jackdaw_web_bench && dart pub get && python3 tool/run_bench.py wasm 2
```

`apps/jackdaw_core_bench` times the agent loop, sessions, search and
provider calls against any release on pub.dev, in under a minute:

```bash
cd apps/jackdaw_core_bench && ./tool/compare.sh 1.0.0
```

`apps/jackdaw_libs_bench` does the same against Genkit, Dartantic and
LangChain.dart, and has a second script for models on the device:

```bash
cd apps/jackdaw_libs_bench && ./tool/compare.sh 1.0.0
```

The device tests need a simulator or an emulator, and answer with a real
model when `JACKDAW_MODEL` names a GGUF file the app can read:

```bash
cd apps/jackdaw_bench && flutter test integration_test/smoke_test.dart -d <device>
```

Tests that need a model read its path from `JACKDAW_TEST_MODEL`, for
example a Qwen2.5-1.5B-Instruct Q4_K_M GGUF, and skip without it. The
offline check runs the whole agent loop with networking disabled:

```bash
./tool/check_offline.sh ~/.cache/jackdaw/models/qwen2.5-1.5b-instruct-q4_k_m.gguf
```

The C++ core lives in `native/` and builds with CMake; Dart builds it
from source when the root `pubspec.yaml` sets `build: source`, as this
repository does, and downloads pinned prebuilt libraries otherwise.

## License

MIT. See [LICENSE](LICENSE).
