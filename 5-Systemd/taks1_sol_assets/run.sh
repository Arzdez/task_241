#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C SYSTEMD_PAGER=cat
[[ $EUID == 0 && "$(ps -p 1 -o comm=)" == systemd ]]
service=lab241-state-demo.service
unit=/etc/systemd/system/$service
failure=/run/lab241-state-demo.fail
[[ ! -e $unit && ! -e $failure ]]
set -x
cat > "$unit" <<'UNIT'
[Unit]
Description=Lab 241 service-state demonstration

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'test ! -e /run/lab241-state-demo.fail'

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now "$service"
systemctl status "$service" --no-pager
systemctl stop "$service"
systemctl is-active "$service" || :
systemctl start "$service"
systemctl is-active "$service"
systemctl disable "$service"
systemctl is-enabled "$service" || :
systemctl is-active "$service"
systemctl enable "$service"
systemctl is-enabled "$service"
systemctl stop "$service"
touch "$failure"
if systemctl start "$service"; then exit 1; fi
[[ $(systemctl is-active "$service" || :) == failed ]]
systemctl status "$service" --no-pager || :
rm -- "$failure"
systemctl reset-failed "$service"
systemctl start "$service"
systemctl is-active "$service"
systemctl list-timers --all --no-pager
timer=$(systemctl list-unit-files --type=timer --no-legend | awk 'NR==1{print $1}')
[[ -n $timer ]]
systemctl show "$timer" -p Id -p Triggers -p TimersCalendar
printf '\nLAB PASS: units\n'
