# Plan: faster, current and easier to maintain

Date: 2026-12-27. Baseline: jackdaw 1.0.0, as published on pub.dev.

Each phase is one branch and one pull request with its own version,
changelog and docs. It is merged when CI is green and its tests pass on
the iOS simulator and the Android emulator. A change stays only if a
measurement shows a gain; the ones that do not are listed as dropped.

## What the analysis found

| Area | In 1.0.0 | Cause | Phase |
|---|---|---|---|
| Cloud calls | 16 ms a call on loopback, more on a real network | every call opens a new connection and TLS handshake | 3 |
| JSON from a local model | 71 tokens/s against 82 for free text on an M3 Max | a rejected token copies and scores the whole vocabulary | 2 |
| llama.cpp | v0.6.0 | v1.2.0 is out and replaced the batch API the core uses | 2 |
| Local embeddings | one text per model run | the core never batches texts | 2 |
| Local models in the browser | wllama 3.8 | wllama 4 reports up to 2.5 times faster generation | 2 |
| Tracing to a file | 45 us a span on the calling isolate | each span waits for the disk | 3 |
| Session journal | one open, write and sync per record | records of one tool round are written one by one | 3 |
| Vector search in Dart | 3.1 ms for 10,000 vectors of 384 | scalar loop | 3 |
| Streamed tokens | two native calls and three copies a token | the size is asked for before the bytes | 3 |
| Dependencies | a2ui_core 0.2, Flutter 3.47 in CI, 23 packages behind | time | 1 |
| Agent-built UI | follows a draft of A2UI v1.0 | the final v1.0 renamed the wire version and several keys after 1.0.0 shipped | 4 |

## Phases

1. Toolchain: Dart and Flutter dependencies, a2ui_core, CI actions, the
   Android, iOS and macOS projects, and a benchmark of the Dart core that
   runs against any release.
2. Native: llama.cpp 1.2 and wllama 4 on every platform, cheaper grammar
   sampling and batched embeddings. The C ABI only grows, so the pinned
   prebuilt libraries keep working.
3. Dart core: connection reuse, journal, tracing, streaming and search.
4. A2UI: speak the final v1.0, read the draft as before, and send v1.0 to
   a2ui_core without dropping props.
5. Upkeep: a guide to the code, a runnable example for the core package
   and simpler code where the analysis found it hard to follow.
6. Benchmarks: against 1.0.0 and against other Dart agent libraries.
7. Speed of local answers, before the release: fewer model steps for JSON,
   tools and UI, shorter prompts and reading ahead.

## Results

- 1.1.0, toolchain: done. jackdaw_flutter stays on the Material library of
  the Flutter SDK, since `material_ui` widgets fail in apps that have not
  moved to it.
- 1.2.0, native: done. Constrained output 10 percent faster, embeddings up
  to 3.2 times, the browser 2.4 to 2.8 times. See
  [native-1.2.md](../benchmarks/native-1.2.md).
- 1.3.0, Dart core: done. A second call to a provider starts without the
  handshakes, journals take half the time and indexes load in less than
  half. Two bugs that broke a journal after a crash are fixed. See
  [core-1.3.md](../benchmarks/core-1.3.md).
- 1.4.0, A2UI: done. jackdaw writes the final v1.0 and still reads the
  drafts, and a2ui_core receives v1.0. The 43 examples A2UI publishes for
  the basic catalog all apply. The web renderer now passes on labels for
  screen readers.
- 1.5.0, upkeep: done. [A guide to the code](../architecture.md), an
  example for the core package that runs without a key, one command for
  the checks of a package, and one implementation of how renderers read a
  component where there were two.
- 1.6.0, comparison: done. jackdaw against Genkit, Dartantic,
  LangChain.dart, llamadart and its own 1.0.0, in
  [libraries-1.6.md](../benchmarks/libraries-1.6.md). Running the demo in a
  browser showed that a UI tool froze the app with every cloud provider and
  in the browser, since 1.0.0; it is fixed.
- 1.7.0, local answers: done. A tool call takes 41 percent less time, a
  JSON object 27 and a UI screen 20, and more UI answers are complete. See
  [speed-1.7.md](../benchmarks/speed-1.7.md).
