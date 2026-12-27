# jackdaw against other Dart libraries

Measured on 2026-12-27 on a MacBook Pro with an M3 Max, Dart 3.14, compiled
ahead of time. Every library runs the same case in its own program and
every answer is checked. The programs take turns, each turn starting with
another one, so heat and other work affect all of them the same. The tables
show medians. Other programs were running on the machine, so read
differences of a few percent as equal.

## Models behind an API

An OpenAI-compatible server on the same machine, over TLS, answers at once,
so the times are the time of the library. Three turns of 200 short answers,
60 long ones and 60 agent runs. Times in milliseconds:

| | jackdaw 1.6 | jackdaw 1.0 | Genkit 1.0.3 | Dartantic 3.4.2 | LangChain.dart 0.9 |
|---|---|---|---|---|---|
| Short answer | 0.18 | 17.5 | 17.9 | 17.1 | 0.20 |
| Answer of 1,000 deltas | 5.0 | 22.4 | 25.4 | 26.4 | 23.4 |
| Agent run with 8 tool calls | 2.0 | 161.8 | 161.7 | 19.6 | 2.0 |
| Memory at its peak, MB | 24.8 | 25.9 | 61.1 | 54.4 | 25.0 |
| Compiled program, MB | 6.6 | 6.6 | 7.7 | 6.9 | 7.1 |

Most of the difference is the TLS handshake, about 17 ms of computing.
jackdaw 1.0 and Genkit do it for every call and Dartantic for every run,
while jackdaw since 1.3 and LangChain.dart keep the connection. An app can
do the same in Genkit by passing its own HTTP client: a short answer then
takes 0.19 ms and the agent run 2.1 ms, the same as jackdaw. The long answer
stays at 25.1 ms.

A real model takes from a tenth of a second to many seconds for an answer,
so against a distant server the handshakes are what a person can notice,
and they also cost round trips there. The rest matters on a server with
many users.

```bash
cd apps/jackdaw_libs_bench && ./tool/compare.sh 1.0.0 3
```

## Models on the device

Qwen2.5-1.5B-Instruct Q4_K_M, against jackdaw 1.0 and llamadart 0.37, which
runs the same llama.cpp 1.2 as jackdaw 1.6. A prompt of about 280 tokens, a
follow-up question, an answer of 128 tokens, and a JSON object held to a
schema. Six turns of three runs on the GPU and two on the CPU with four
threads. Times in milliseconds:

| GPU | jackdaw 1.6 | jackdaw 1.0 | llamadart 0.37 |
|---|---|---|---|
| Open the model and make a token | 200 | 251 | 234 |
| First text | 106 | 125 | 106 |
| First text of the next turn | 15 | 22 | 74 |
| Each token of a free answer | 6.1 | 6.3 | 6.1 |
| Each token of the JSON | 6.2 | 6.4 | 6.4 |
| First text of the JSON | 169 | 197 | 109 |
| Memory at its peak, MB | 1342 | 1354 | 1369 |

| CPU | jackdaw 1.6 | jackdaw 1.0 | llamadart 0.37 |
|---|---|---|---|
| Open the model and make a token | 1019 | 1071 | 1090 |
| First text | 864 | 868 | 857 |
| First text of the next turn | 74 | 65 | 511 |
| Each token of a free answer | 11.0 | 10.8 | 11.0 |
| Each token of the JSON | 11.2 | 10.9 | 11.2 |
| First text of the JSON | 1309 | 1330 | 827 |
| Memory at its peak, MB | 2150 | 2137 | 2157 |

What the numbers say:

- The next turn of a chat starts 5 to 7 times sooner than in llamadart,
  since jackdaw keeps the part of the conversation the model has read.
- Tokens come at the same speed, because both run the same llama.cpp. On
  the CPU that version is 2 to 3 percent slower for each token than the one
  in jackdaw 1.0, and the next turn starts 9 ms later. On the GPU it is
  faster.
- The first text of JSON comes later in jackdaw because it also describes
  the schema in the prompt, and llamadart only holds the answer to it. The
  two then write different objects, of 139 tokens in jackdaw and 101 to 182
  in llamadart, so the total times do not compare.
- The gain for JSON in [native-1.2.md](native-1.2.md) comes from tokens
  that the grammar rejects. This schema leads to few of them.

```bash
cd apps/jackdaw_libs_bench
./tool/build_local.sh /tmp/local_bench 1.0.0
./tool/compare_local.sh /tmp/local_bench model.gguf gpu 6 3
./tool/compare_local.sh /tmp/local_bench model.gguf cpu 6 2
```

## Generated UI

For Flutter's genui see [c14-ui-frames.md](c14-ui-frames.md), and for
genui_jaspr [web-ui.md](web-ui.md).
