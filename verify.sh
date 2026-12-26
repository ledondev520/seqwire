#!/bin/sh
# Local release smoke test. No downloads, accounts or registry writes.
set -eu
cd "$(dirname "$0")"
moon fmt --check
expected='accept {"id":9007199254740993}
id starts at input byte 11
reject byte 33: possible truncation: missing whitespace after scalar
accept {"ok":true}'
for target in wasm-gc js native wasm
do
  printf '\nTesting %s\n' "$target"
  moon check --target "$target" --deny-warn
  moon test --target "$target" --deny-warn
  result=$(moon run cmd/recover --target "$target")
  printf '%s\n' "$result"
  if [ "$expected" != "$result" ]; then
    echo "Unexpected recovery output on $target" >&2
    exit 1
  fi
done
