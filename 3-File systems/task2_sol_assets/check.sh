#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
run() { printf '$'; printf ' %q' "$@"; printf '\n'; "$@"; }
run ls -a /
run ls -ld /bin /sbin /usr/bin /usr/sbin /etc /var /tmp /home /root /proc /sys
run getent passwd root
run readlink -f /bin /sbin
printf '$ command -v ls\n'
command -v ls
printf '$ readlink -f "$(command -v ls)"\n'
readlink -f "$(command -v ls)"
