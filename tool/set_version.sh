#!/usr/bin/env bash
# Sets the version of every package and of the dependencies between them.
# Usage: tool/set_version.sh 1.1.0
set -euo pipefail

version="$1"
cd "$(dirname "$0")/.."
perl -pi -e "s/^version: .*/version: $version/; s/^(  jackdaw\w*): \^.*/\$1: ^$version/" \
  packages/*/pubspec.yaml
grep -H '^version:' packages/*/pubspec.yaml
