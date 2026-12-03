#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C SYSTEMD_PAGER=cat
[[ $EUID == 0 && "$(ps -p 1 -o comm=)" == systemd ]]
u=ssh.service
account=lab241journal
! getent passwd "$account" >/dev/null
set -x
command -v sshd >/dev/null
ssh-keygen -A
systemctl start "$u"
systemctl is-active "$u"
journalctl -u "$u" -n 12 --no-pager
journalctl -b -u "$u" -n 12 --no-pager
useradd --create-home --shell /bin/bash "$account"
# Unlock with a transient randomized password; neither password nor hash is printed.
set +x
printf '%s:%s\n' "$account" "$(cat /proc/sys/kernel/random/uuid)" | chpasswd
set -x
home=$(getent passwd "$account" | cut -d: -f6)
client=$(mktemp -d /run/lab241-journal.XXXXXX)
trap 'rm -r -- "$client"' EXIT
ssh-keygen -q -t ed25519 -N "" -f "$client/id_ed25519"
install -d -m 700 -o "$account" -g "$account" "$home/.ssh"
install -m 600 -o "$account" -g "$account" "$client/id_ed25519.pub" "$home/.ssh/authorized_keys"
timeout 7 journalctl -n 0 -f --no-pager >"$client/follow-all" & a=$!
timeout 7 journalctl -n 0 -f -u "$u" --no-pager >"$client/follow-ssh" & b=$!
sleep 1
logger -t lab241-journal -p user.warning 'Controlled warning for the systemd journal lab'
ssh -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new \
    -o UserKnownHostsFile="$client/known_hosts" -i "$client/id_ed25519" \
    "$account@127.0.0.1" 'id -un'
wait "$a" || [[ $? == 124 ]]
wait "$b" || [[ $? == 124 ]]
grep -F 'Controlled warning' "$client/follow-all"
grep -F "Accepted publickey for $account from 127.0.0.1" "$client/follow-ssh"
journalctl -b -u "$u" --no-pager | grep -F "Accepted publickey for $account from 127.0.0.1"
journalctl -b -p warning -t lab241-journal --no-pager
journalctl -b -p warning -n 8 --no-pager
ls -ld /run/log/journal /var/log/journal 2>/dev/null || :
# End the only enrollment without racing PAM teardown: remove the temporary key and lock.
rm -- "$home/.ssh/authorized_keys"
usermod --lock --expiredate 1 "$account"
printf '\nLAB PASS: journal\n'
