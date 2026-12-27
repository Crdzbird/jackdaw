#!/usr/bin/env bash
# Times the programs of build_local.sh with one GGUF model, in turns that start
# with another one each time.
# Usage: tool/compare_local.sh folder model.gguf gpu|cpu [turns] [rounds]
set -euo pipefail

work=$1 model=$2 device=$3 turns=${4:-3} rounds=${5:-3}
app=$(cd "$(dirname "$0")/.." && pwd)
for turn in $(seq "$turns"); do
  case $((turn % 3)) in
    1) order="jackdaw released llamadart" ;;
    2) order="llamadart jackdaw released" ;;
    0) order="released llamadart jackdaw" ;;
  esac
  for library in $order; do
    "$work/$library/bundle/bin/bench" "$model" "$device" "$rounds" \
      2> "$work/$library-$device.txt" | sed "s/^/$library,$turn,/"
  done
done | tee "${RAW:-/dev/null}" | python3 "$app/tool/summary_local.py"
