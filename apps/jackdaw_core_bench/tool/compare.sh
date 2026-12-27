#!/usr/bin/env bash
# Compares the working tree with a release from pub.dev, 1.0.0 by default.
# Both are compiled ahead of time from the same source and take turns.
set -euo pipefail

release=${1:-1.0.0}
turns=${2:-3}
app=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir "$work/old"
cp -R "$app/bin" "$app/lib" "$work/old/"
sed -e '/dependency_overrides:/,$d' \
  -e "s#^    path: ../../packages/.*##" \
  -e "s#^  jackdaw\(_openai\)\{0,1\}:#  jackdaw\1: $release#" \
  "$app/pubspec.yaml" > "$work/old/pubspec.yaml"

build() {
  (cd "$1" && dart pub get > /dev/null && dart compile exe bin/core_bench.dart -o "$2" > /dev/null)
}
build "$work/old" "$work/old.exe" &
first=$!
build "$app" "$work/new.exe" &
wait "$first"
wait "$!"

for turn in $(seq "$turns"); do
  "$work/old.exe" | sed "s/^/old,$turn,/"
  "$work/new.exe" | sed "s/^/new,$turn,/"
done | python3 "$app/tool/summary.py" "$release"
