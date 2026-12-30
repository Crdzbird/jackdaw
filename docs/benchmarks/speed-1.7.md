# Local answers in 1.7

Date: 2026-12-27. Machine: MacBook Pro with an M3 Max. Model:
Qwen2.5-1.5B-Instruct Q4_K_M unless noted. 1.6.0 and 1.7.0 use the same
llama.cpp and ran in turns, each run in a new process.

The UI figures under Quality count screens that could be shown, not how
complete they were. See [complete-ui-1.8.md](complete-ui-1.8.md).

## Whole answers

Milliseconds from the request to the last token on the GPU, median of
three runs:

| Answer | 1.6.0 | 1.7.0 |
|---|---|---|
| A tool call | 308 | 180 |
| A small JSON object | 509 | 371 |
| A sign-up form as UI | 2187 | 1760 |
| 100 tokens of free text | 851 | 829 |

The answers differ by a few tokens, since the prompts do. Free text takes
the same path in both; the difference there is noise.

On the CPU with four threads, `jackdaw_speed` with the same prompt for both,
two runs each, tokens per second after the prompt:

| Answer | 1.6.0 | 1.7.0 |
|---|---|---|
| A tool call | 85, 88 | 156, 159 |
| A JSON object | 96, 94 | 110, 109 |
| A sign-up form as UI | 77, 78 | 87, 86 |
| Free text | 96, 95 | 96, 94 |

## What changed

- When the grammar allows only one way to go on, as in `","unit":"`, the
  tokens of that text are added at once and go through the model in one
  batch with the token before. The last token of such a run is still picked
  by the model, which may join it with what follows.
- The JSON Schema in the prompt leaves out what the grammar enforces. The
  JSON object above needs 118 prompt tokens where it needed 148, and the
  tool 227 where it needed 240.
- An answer the grammar has completed ends without asking the model for an
  end token.
- `Agent.prepare` reads the instructions and tools before there is a
  question. With the UI tool in the prompt, the first event of an answer
  came after 0.52 to 0.63 seconds on the GPU, against 1.70 to 1.78 without.

## Quality

The benchmarks of [C1](c1-structured.md) and [C2](c2-tool-calls.md) and the
UI cases, with the grammar and at temperature 0. Llama and Gemma ran on
part of the cases:

| Model | Check | 1.6.0 | 1.7.0 |
|---|---|---|---|
| Qwen2.5 1.5B | Valid JSON | 199 / 200 | 200 / 200 |
| Qwen2.5 1.5B | UI shown without errors | 166 / 200 | 192 / 200 |
| Qwen2.5 1.5B | Right tool and arguments | 23 / 24 | 23 / 24 |
| Llama 3.2 3B | Valid JSON | 59 / 60 | 60 / 60 |
| Llama 3.2 3B | UI shown without errors | 34 / 40 | 32 / 40 |
| Llama 3.2 3B | Right tool and arguments | 16 / 24 | 16 / 24 |
| Gemma 2 2B | Valid JSON | 60 / 60 | 60 / 60 |
| Gemma 2 2B | UI shown without errors | 34 / 40 | 37 / 40 |
| Gemma 2 2B | Right tool and arguments | 14 / 24 | 14 / 24 |

Almost every failure is an answer that reached its token limit before the
JSON closed. Two cases more or less in 40 is within what a small change of
the prompt does.

## Tried and dropped

| Idea | Result |
|---|---|
| Describe the schema as a shape, `{"name": string, "tags": [string, ...]}` | 91 prompt tokens where the schema had 157, but 192 of 200 valid: the model copied the dots |
| Describe the schema as TypeScript types | 194 of 200 valid |
| Build for `i8mm`, the matrix instructions of newer phones | No gain on the M3 without Accelerate: 280 to 283 prompt tokens/s against 293 to 302 |
| Link-time optimization | Larger: 5.5 MB against 5.3 on Android, 11.5 against 11.1 on macOS |

## Repeat it

```bash
cmake -S native -B build -DCMAKE_BUILD_TYPE=Release -DJACKDAW_BUILD_BENCH=ON
cmake --build build --target jackdaw_speed
./build/jackdaw_speed model.gguf prompt.txt 256 4 grammar.gbnf 3
```

The last argument may be followed by the number of layers to put on the
GPU.
