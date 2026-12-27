# The Dart core in 1.3

Measured on 2026-12-27 on a MacBook Pro with an M3 Max, Dart 3.14, compiled
ahead of time. The released 1.0.0 and the working tree run the same source
in turns. Medians in microseconds:

| Case | 1.0.0 | 1.3.0 |
|---|---|---|
| Second short call to an OpenAI server over TLS | 17137 | 214 |
| The same with 1,000 deltas | 18656 | 2058 |
| Journal of 3 steps with 4 tool calls each, on disk | 2799 | 1290 |
| Loading an index of 10,000 vectors of 384 components | 25900 | 10717 |
| Exact search in that index | 3054 | 2407 |
| Writing 100 trace spans | 4456 | 3130 |
| Splitting 18,000 characters into chunks | 392 | 359 |
| Agent turn of 1,000 deltas, no network | 370 | 379 |
| Agent run of 8 tool steps, no network | 44 | 48 |
| Injection screen over 18,000 characters | 474 | 474 |
| Prompt of a local model with the UI tool | 23 | 23 |

The server runs on the same machine, so a call saves only the computing of
the handshakes. A distant server also saves their round trips.

The last five rows are the same within the noise of the runs. The agent
loop costs a fraction of a microsecond per delta, and the injection screen
was left alone because it is a security check.

Run it with `apps/jackdaw_core_bench/tool/compare.sh 1.0.0 2`.
