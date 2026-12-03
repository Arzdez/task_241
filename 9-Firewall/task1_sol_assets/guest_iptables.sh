#!/bin/bash
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$here/firewall_common.sh"
test ! -e "$FWD"
install -d -m 0700 "$FWD"
systemctl stop firewalld.service 2>/dev/null || :
systemctl disable firewalld.service 2>/dev/null || :
show dpkg-query -W iptables
make_veth
make_ssh
show iptables -S
iptables-save > "$FWD/initial.rules"
rollback() {
  iptables -D INPUT -j COURSE_LAB9_IN 2>/dev/null || :
  iptables -F COURSE_LAB9_IN 2>/dev/null || :
  iptables -X COURSE_LAB9_IN 2>/dev/null || :
  if [[ -s $FWD/initial.rules ]]; then iptables-restore < "$FWD/initial.rules" || :; fi
}
trap rollback ERR
# Already-open SSH session plus our guest's console are separate access paths.
ssh_check 'echo SSH-session-1-open; sleep 12; echo SSH-session-1-retained' > "$FWD/session1.txt" &
session=$!
for i in {1..25}; do grep -q '^SSH-session-1-open' "$FWD/session1.txt" && break; sleep .2; done
grep -q '^SSH-session-1-open' "$FWD/session1.txt"
show cat "$FWD/session1.txt"
show iptables -N COURSE_LAB9_IN
show iptables -A COURSE_LAB9_IN -i lo -j ACCEPT
show iptables -A COURSE_LAB9_IN -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
show iptables -A COURSE_LAB9_IN -p tcp --dport "$SSHPORT" -j ACCEPT
show iptables -A COURSE_LAB9_IN -p icmp --icmp-type echo-request -j ACCEPT
show iptables -A COURSE_LAB9_IN -j DROP
show iptables -I INPUT 1 -j COURSE_LAB9_IN
echo '=== independent second SSH session ==='
ssh_check 'id -un'
wait "$session"
grep -q '^SSH-session-1-retained' "$FWD/session1.txt"
show cat "$FWD/session1.txt"
if command -v ping >/dev/null; then show ip netns exec lab9client ping -c 1 -W 2 "$TARGET"; fi
start_test_tcp 18089
if check_tcp 18089; then echo 'ERROR: port unexpectedly reachable' >&2; exit 1; fi
show iptables -I COURSE_LAB9_IN 4 -p tcp --dport 18089 -j ACCEPT
check_tcp 18089
show iptables -D COURSE_LAB9_IN -p tcp --dport 18089 -j ACCEPT
if check_tcp 18089; then echo 'ERROR: port unexpectedly reachable after cleanup' >&2; exit 1; fi
kill "$test_http_pid"
show iptables -S
iptables-save > "$FWD/persistent.rules"
show grep -E '^-A (INPUT|COURSE_LAB9_IN)' "$FWD/persistent.rules"
cat /proc/sys/kernel/random/boot_id > "$FWD/boot-before"
cat > /etc/systemd/system/lab9-iptables-restore.service <<'UNIT'
[Unit]
Description=Restore iptables rules in isolated course VM
After=local-fs.target
Before=lab9-resume.service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c '/usr/sbin/iptables-restore < /var/lib/course-firewall/persistent.rules'
[Install]
WantedBy=multi-user.target
UNIT
cat > /etc/systemd/system/lab9-resume.service <<'UNIT'
[Unit]
Description=Resume course firewall verification after reboot
Requires=lab9-iptables-restore.service
After=lab9-iptables-restore.service
ConditionPathExists=/var/lib/course-firewall/boot-before
[Service]
Type=oneshot
Environment=LAB_ISOLATED_GUEST=1
ExecStart=/opt/course-lab/after-reboot.sh
[Install]
WantedBy=multi-user.target
UNIT
show systemctl daemon-reload
show systemctl enable lab9-iptables-restore.service lab9-resume.service
printf 'REBOOT_REQUIRED: iptables verification continues in lab9-resume.service\n'
