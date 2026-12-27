# The native core and wllama in 1.2

Measured on 2026-12-27 on a MacBook Pro with an M3 Max, on the CPU with
four threads, against the core of jackdaw 1.0.0. The two took turns, so
heat and other work affect both the same.

## Generation

Qwen2.5-1.5B-Instruct Q4_K_M, a prompt of 245 tokens, up to 128 new ones,
three turns of two runs. The median:

| | 1.0.0, llama.cpp 0.6 | 1.2.0, llama.cpp 1.2 |
|---|---|---|
| Prompt | 298 tokens/s | 297 tokens/s |
| Free text | 88 tokens/s | 88 tokens/s |
| JSON held to a grammar | 70 tokens/s | 78 tokens/s |
| First JSON token, after the prompt | 7 ms | under 1 ms |

When the grammar rejects a token, the core now scores the 128 likeliest
ones and falls back to the whole vocabulary of 151,936 only when too few
of them are allowed. The choice is the same: `sampler_test.cpp` compares
both ways token by token, greedy and with three kinds of sampling.

```bash
cmake -S native -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DJACKDAW_BUILD_BENCH=ON
cmake --build build
build/jackdaw_speed model.gguf prompt.txt 128 4 grammar.gbnf 2
```

## Embeddings

An encoder with the shape of all-MiniLM-L6 (6 layers, 384 dimensions) and
random weights, since the values do not change the speed. 256 texts,
two turns:

| Words a text | 1.0.0 | 1.2.0 |
|---|---|---|
| 20 | 443 texts/s | 1430 texts/s |
| 120 | 198 texts/s | 269 texts/s |

Texts now share a computation until they fill the token limit, up to 16
at a time. `embedder_test.cpp` checks that they get the vectors they get
alone. A 1.5B language model used as an embedder gains 2 to 8 percent,
since almost all of its time is the model itself.

```bash
build/jackdaw_embed encoder.gguf 256 20
```

## In the browser

The same Qwen model in headless Chrome, a prompt of about 260 tokens and
40 new ones, one run each:

| | wllama 3.8.1 | wllama 4.1.0 |
|---|---|---|
| Load | 3.3 s | 1.6 s |
| Prompt, 7 threads | 5.1 s | 1.8 s |
| Generation, 7 threads | 35 tokens/s | 82 tokens/s |
| Prompt, 1 thread | 32.8 s | 11.5 s |
| Generation, 1 thread | 6.5 tokens/s | 18.4 tokens/s |

## Dropped

Nothing in this phase measured without a gain. Thread pinning, more
threads, flash attention, an 8-bit cache and speculation by prompt lookup
were measured and dropped earlier; see
[performance-analysis.md](performance-analysis.md).
