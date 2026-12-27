#!/usr/bin/env bash
# Times jackdaw, the release of it given (1.0.0 by default), Genkit,
# Dartantic and LangChain.dart against one server on this machine. Every
# program is compiled ahead of time, and they take turns
# that start with another one each time.
# Usage: tool/compare.sh [release] [turns]
set -euo pipefail

release=${1:-1.0.0}
turns=${2:-3}
app=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
server=
trap '[ -z "$server" ] || kill "$server"; rm -rf "$work"' EXIT

mkdir "$work/old"
cp -R "$app/jackdaw/bin" "$work/old/"
sed -e '/^dependency_overrides:/,$d' \
  -e "s#^    path: ../kit#    path: $app/kit#" \
  -e '/^    path: .*packages/d' \
  -e "s#^  jackdaw\(_openai\)\{0,1\}:#  jackdaw\1: $release#" \
  "$app/jackdaw/pubspec.yaml" > "$work/old/pubspec.yaml"

build() {
  (cd "$1" && dart pub get > /dev/null && dart compile exe "bin/$2.dart" -o "$work/$3" > /dev/null)
}
libraries="jackdaw old genkit dartantic langchain"
build "$app/kit" server server &
pids=$!
for library in $libraries; do
  folder="$app/$library"
  [ "$library" != old ] || folder="$work/old"
  build "$folder" bench "$library.exe" &
  pids="$pids $!"
done
for pid in $pids; do wait "$pid"; done

openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj /CN=localhost \
  -keyout "$work/key.pem" -out "$work/cert.pem" 2> /dev/null
"$work/server" "$work" > "$work/port" &
server=$!
disown
until [ -s "$work/port" ]; do sleep 0.1; done
port=$(cat "$work/port")

{
  for library in $libraries; do
    echo "$library,0,size,$(($(wc -c < "$work/$library.exe") / 1024)),0"
    [ "$library" != genkit ] || echo "shared,0,size,$(($(wc -c < "$work/genkit.exe") / 1024)),0"
  done
  order=($libraries)
  for turn in $(seq "$turns"); do
    for library in "${order[@]}"; do
      "$work/$library.exe" "$port" | sed "s/^/$library,$turn,/"
    done
    SHARED_CLIENT=1 "$work/genkit.exe" "$port" | sed "s/^/shared,$turn,/"
    order=("${order[@]:1}" "${order[0]}")
  done
} | tee "${RAW:-/dev/null}" | python3 "$app/tool/summary.py" "$release"
