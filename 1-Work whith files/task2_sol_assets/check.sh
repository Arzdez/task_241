#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
emit() {
    printf 'data to stdout\n'
    printf 'diagnostic to stderr\n' >&2
}
exec 3>&1
BASH_XTRACEFD=3
PS4='+ '
set -x
printf '3\n1\n' > numbers.txt
printf '2\n1\n' >> numbers.txt
cat numbers.txt
emit > only-out.txt
cat only-out.txt
emit 2> only-err.txt
cat only-err.txt
emit > combined.txt 2>&1
cat combined.txt
emit > stdout.txt 2> stderr.txt
cat stdout.txt stderr.txt
test "$(cat only-out.txt)" = "data to stdout"
test "$(cat only-err.txt)" = "diagnostic to stderr"
cmp only-out.txt stdout.txt
cmp only-err.txt stderr.txt
{ cat only-out.txt only-err.txt; } | cmp - combined.txt
sort -n < numbers.txt
emit > /dev/null 2>&1
printf 'both streams discarded\n'
cat numbers.txt | sort -n | uniq -c
