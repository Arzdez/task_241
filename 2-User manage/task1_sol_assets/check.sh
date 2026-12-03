#!/usr/bin/env bash
set -euo pipefail
[[ ${LAB_BASIC_DISPOSABLE_GUEST:-} == 1 && $(id -u) == 0 ]] ||
    { echo 'This test requires a fresh disposable guest and root.' >&2; exit 64; }
for entry in user1 user2; do
    if getent passwd "$entry" >/dev/null; then
        echo "Existing account: $entry; refusing modifications." >&2
        exit 65
    fi
done
if getent group labusers >/dev/null; then
    echo 'Existing labusers group; refusing modifications.' >&2
    exit 65
fi
getent group sudo >/dev/null
PS4='+ '
set -x
useradd -m -s /bin/bash user1
useradd -m -s /bin/sh user2
set +x
# Random throwaway credentials: plain text and hashes are not written to logs.
{
    printf 'user1:%s\n' "$(openssl rand -hex 20)"
    printf 'user2:%s\n' "$(openssl rand -hex 20)"
} | chpasswd
printf 'Two generated test passwords set. Status P means usable password.\n'
set -x
passwd -S user1
passwd -S user2
groupadd labusers
usermod -aG sudo,labusers user1
usermod -aG labusers user2
getent passwd user1 user2
getent group sudo labusers
id user1
sudo -l -U user1
test "$(getent passwd user1 | cut -d: -f7)" = /bin/bash
test "$(getent passwd user2 | cut -d: -f7)" = /bin/sh
id -nG user1 | grep -qw sudo
id -nG user1 | grep -qw labusers
id -nG user2 | grep -qw labusers
ls -la /home/user1
testfile=$(mktemp /var/tmp/lab2-permissions.XXXXXX)
printf 'permissions demo\n' > "$testfile"
chmod 644 "$testfile"
stat -c '%a %A %U:%G %n' "$testfile"
chmod 777 "$testfile"
stat -c '%a %A %U:%G %n' "$testfile"
chmod 644 "$testfile"
stat -c '%a %A %U:%G %n' "$testfile"
chown user1:labusers "$testfile"
stat -c '%a %A %U:%G %n' "$testfile"
runuser -u user1 -- bash -c 'test -w "$1" && echo "owner can write"' _ "$testfile"
runuser -u user2 -- sh -c 'test -r "$1" && ! test -w "$1" && echo "another user can read, but cannot write"' _ "$testfile"
userdel user2
if getent passwd user2; then
    echo 'user2 still exists' >&2
    exit 1
else
    echo 'user2 absent from account database'
fi
ls -ld /home/user2
rm -- "$testfile"
