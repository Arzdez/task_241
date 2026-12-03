#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C SYSTEMD_PAGER=cat
[[ $EUID == 0 && "$(ps -p 1 -o comm=)" == systemd ]]
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
u=lab241-collect.service
t=lab241-collect.timer
account=lab241collector
! getent passwd "$account" >/dev/null
set -x
useradd --create-home --shell /usr/sbin/nologin "$account"
install -d /usr/local/libexec
install -m 755 collect.sh /usr/local/libexec/lab241-collect
# Capture the implicit root identity before enabling the explicit User setting.
sed '/^User=/d' "$u" > "/etc/systemd/system/$u"
systemctl daemon-reload
systemctl start "$u"
journalctl -b -u "$u" -n 6 --no-pager
install -m 644 "$u" "$t" /etc/systemd/system/
systemctl daemon-reload
systemctl start --no-block "$u"
for i in {1..30}; do
    pid=$(systemctl show "$u" -p MainPID --value)
    if [[ $pid =~ ^[1-9][0-9]*$ ]]; then break; fi
    sleep .1
done
[[ $pid =~ ^[1-9][0-9]*$ ]]
ps -p "$pid" -o user:24,pid,comm,args
for i in {1..75}; do
    [[ $(systemctl show "$u" -p ActiveState --value) != activating ]] && break
    sleep .1
done
systemctl show "$u" -p User -p WorkingDirectory -p Result
home=$(getent passwd "$account" | cut -d: -f6)
for n in 1 2 3 4; do ls -l "$home/lab241-systemd/$n"; cat "$home/lab241-systemd/$n"; done
systemctl enable --now "$t"
systemctl is-active "$t"
systemctl is-enabled "$t"
systemctl show "$t" -p Triggers -p NextElapseUSecRealtime -p TimersCalendar
systemctl list-timers "$t" --all --no-pager
systemd-analyze calendar --iterations=3 '*-*-* *:00/5:00'
# Stop the timer briefly so it cannot race the controlled failure.
systemctl stop "$t"
runuser -u "$account" -- touch "$home/lab241-systemd/fail"
if systemctl start "$u"; then exit 1; fi
[[ $(systemctl is-active "$u" || :) == failed ]]
systemctl status "$u" --no-pager || :
journalctl -b -u "$u" -n 14 --no-pager
rm -- "$home/lab241-systemd/fail"
systemctl reset-failed "$u"
systemctl start "$u"
[[ $(systemctl show "$u" -p Result --value) == success ]]
systemctl show "$u" -p ActiveState -p Result
journalctl -b -u "$u" -n 8 --no-pager
systemctl start "$t"
printf '\nLAB PASS: service-timer\n'
