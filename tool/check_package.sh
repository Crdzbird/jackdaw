#!/usr/bin/env bash
# Runs what CI runs for the Dart packages given by name: formatting,
# analysis, tests and full line coverage.
# Usage: tool/check_package.sh jackdaw jackdaw_openai
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"

# In coverage mode the test runner sometimes loses its connection while it
# loads a file, before any test in it runs. Only that is tried again; a
# test that fails ends the check.
run_tests() {
  local log="$1" try
  shift
  for try in 1 2 3 4 5 6 7 8 9 10; do
    rm -rf coverage
    if dart test --coverage-path=coverage/lcov.info "$@" > "$log" 2>&1; then
      tail -1 "$log"
      return 0
    fi
    if grep '\[E\]' "$log" | grep -qv 'loading ' \
      || ! grep -q 'Connection closed before full header' "$log"; then
      break
    fi
  done
  cat "$log"
  return 1
}

log="$(mktemp)"
trap 'rm -f "$log"' EXIT
for package in "$@"; do
  echo "== $package"
  cd "$root/packages/$package"
  dart format --output=none --set-exit-if-changed .
  dart analyze --fatal-infos
  case "$package" in
    jackdaw_flutter)
      flutter test --coverage
      "$root/tool/check_coverage.sh" coverage/lcov.info
      ;;
    jackdaw_web | jackdaw_dom)
      run_tests "$log" -p chrome
      "$root/tool/check_coverage.sh" coverage/lcov.info "$package/lib/"
      ;;
    *)
      run_tests "$log" --coverage-package="^$package\$"
      "$root/tool/check_coverage.sh" coverage/lcov.info
      ;;
  esac
done
