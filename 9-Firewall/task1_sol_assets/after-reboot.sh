#!/bin/bash
set -euo pipefail
export LAB_ISOLATED_GUEST=1
source /opt/course-kit/lab.sh
lab_console
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$here/firewall_common.sh"
trap 'rc=$?; lab_done "$rc"' EXIT
mkdir -p "$FWD/logs"
(
  show cat "$FWD/boot-before"
  show cat /proc/sys/kernel/random/boot_id
  test "$(cat "$FWD/boot-before")" != "$(cat /proc/sys/kernel/random/boot_id)"
  show systemctl is-active lab9-iptables-restore.service
  show iptables -S COURSE_LAB9_IN
  show iptables -C INPUT -j COURSE_LAB9_IN
  make_veth
  make_ssh
  ssh_check 'id -un'
  echo 'PASS: persisted firewall rules detected after real reboot'
) 2>&1 | tee "$FWD/logs/iptables-post-reboot.log"
lab_snap IPTABLES_REBOOT "$FWD/logs/iptables-post-reboot.log"
# Don't mix two firewall managers. Restore the pre-demo configuration first.
# An empty pre-test table yields an empty iptables-save, so an empty restore
# would not remove the lab-only rules. Remove only our jump and chain.
show iptables -D INPUT -j COURSE_LAB9_IN
show iptables -F COURSE_LAB9_IN
show iptables -X COURSE_LAB9_IN
if [[ -s "$FWD/initial.rules" ]]; then iptables-restore < "$FWD/initial.rules"; fi
systemctl disable lab9-iptables-restore.service lab9-resume.service
"$here/guest_firewalld.sh" 2>&1 | tee "$FWD/logs/firewalld.log"
grep -A18 '=== runtime after reload ===' "$FWD/logs/firewalld.log" > "$FWD/logs/firewalld-reload.log"
lab_snap FIREWALLD_RELOAD "$FWD/logs/firewalld-reload.log"
lab_snap FIREWALLD_BACKEND "$FWD/logs/firewalld.log"
