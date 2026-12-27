#!/usr/bin/env bash
# Builds the programs that compare models on this machine: jackdaw_native,
# the release of it given (1.0.0 by default) and llamadart.
# Usage: tool/build_local.sh folder [release]
set -euo pipefail

mkdir -p "$1"
work=$(cd "$1" && pwd)
release=${2:-1.0.0}
app=$(cd "$(dirname "$0")/.." && pwd)

rm -rf "$work/old"
mkdir "$work/old"
cp -R "$app/native/bin" "$app/native/lib" "$work/old/"
sed -e '/^hooks:/,$d' \
  -e "s#^    path: ../kit#    path: $app/kit#" \
  -e '/^    path: .*packages/d' \
  -e "s#^  jackdaw\(_native\)\{0,1\}:#  jackdaw\1: $release#" \
  "$app/native/pubspec.yaml" > "$work/old/pubspec.yaml"

build() {
  (cd "$1" && dart pub get > /dev/null && dart build cli -t bin/bench.dart -o "$work/$2" > "$work/$2.log" 2>&1) \
    || { cat "$work/$2.log"; return 1; }
}
build "$app/llamadart" llamadart &
first=$!
build "$work/old" released &
second=$!
build "$app/native" jackdaw
wait "$first"
wait "$second"
