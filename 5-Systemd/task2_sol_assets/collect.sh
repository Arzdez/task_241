#!/usr/bin/env bash
set -euo pipefail
umask 077
home=$(getent passwd "$(id -u)" | cut -d: -f6)
[[ -n $home && -d $home ]]
base=$home/lab241-systemd
if [[ -L $base || ( -e $base && ! -d $base ) ]]; then
    printf '%s\n' 'Refusing unexpected output directory' >&2
    exit 1
fi
mkdir -p -- "$base"
for n in 1 2 3 4; do
    if [[ -L $base/$n || ( -e $base/$n && ! -f $base/$n ) ]]; then
        printf 'Refusing unexpected output file: %s\n' "$base/$n" >&2
        exit 1
    fi
done
if [[ -e $base/fail ]]; then
    printf '%s\n' 'Intentional lab failure: fail marker exists' >&2
    exit 42
fi
tmpdir=$(mktemp -d -- "$base/.new.XXXXXX")
trap 'rm -r -- "$tmpdir"' EXIT
date --iso-8601=seconds >"$tmpdir/1"
uname -r >"$tmpdir/2"
hostname >"$tmpdir/3"
ls -la -- "$home" >"$tmpdir/4"
for n in 1 2 3 4; do mv -T -- "$tmpdir/$n" "$base/$n"; done
printf 'uid=%s user=%s home=%s pid=%s\n' "$(id -u)" "$(id -un)" "$home" "$$"
# Keep the lab service observable long enough to read MainPID.
sleep 4
