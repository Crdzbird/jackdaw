# jackdaw_libs_bench

Compares jackdaw with other Dart libraries and with its own releases. The
results are in docs/benchmarks/libraries-1.6.md.

- `tool/compare.sh [release] [turns]` times the libraries that call a model
  behind an API, against a server in `kit/bin/server.dart`.
- `tool/build_local.sh folder [release]` and then
  `tool/compare_local.sh folder model.gguf gpu|cpu [turns] [rounds]` time
  the ones that run a model on this machine.

Every library has its own folder and package, since their dependencies do
not resolve together. `kit/` holds the cases and the checks of the answers.
