#!/usr/bin/env bash
set -euo pipefail
src=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
program="$src/file_lab.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
PS4='+ '
set -x
bash -n "$program"
code=0
bash "$program" "$tmp" || code=$?
printf 'exit=%s (valid argument)\n' "$code"
test "$code" = 0
printf 'outside data must stay\n' > "$tmp/preserved.txt"
before=$(sha256sum "$tmp/file-lab-run/actions.log" "$tmp/preserved.txt")
code=0
bash "$program" "$tmp" || code=$?
printf 'exit=%s (repeat run)\n' "$code"
test "$code" = 73
after=$(sha256sum "$tmp/file-lab-run/actions.log" "$tmp/preserved.txt")
test "$before" = "$after"
printf 'Existing log and sentinel: SHA-256 unchanged\n'
code=0
bash "$program" || code=$?
printf 'exit=%s (no argument)\n' "$code"
test "$code" = 64
printf '%s\n' 'Log snippet:'
cat "$tmp/file-lab-run/actions.log"
cat "$tmp/file-lab-run/ascending.txt" "$tmp/file-lab-run/descending.txt"
