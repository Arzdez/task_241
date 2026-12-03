#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
run() { printf '$'; printf ' %q' "$@"; printf '\n'; "$@"; }
run findmnt -t proc,sysfs,tmpfs -o TARGET,SOURCE,FSTYPE
printf '$ findmnt -t cifs\n'
if ! findmnt -t cifs -o TARGET,SOURCE,FSTYPE; then echo 'No CIFS mounts'; fi
run grep -m 1 '^model name' /proc/cpuinfo
run grep -E '^(MemTotal|MemAvailable|SwapTotal):' /proc/meminfo
run findmnt -r -o TARGET,SOURCE,FSTYPE
run cat /proc/mounts
run findmnt --target / -o TARGET,SOURCE,FSTYPE
run stat -f -c %T /proc
run stat -f -c %T /sys
