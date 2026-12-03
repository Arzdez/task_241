#!/bin/bash
set -euo pipefail
export LC_ALL=C
test "${LAB_ISOLATED_GUEST:-}" = 1
test "$(id -u)" = 0
systemd-detect-virt --vm --quiet
umask 077
show() { printf '+ '; printf '%q ' "$@"; printf '\n'; "$@"; }
must_fail() {
  local expected=$1 output rc=0
  shift
  printf '+ '; printf '%q ' "$@"; printf '\n'
  output=$("$@" 2>&1) || rc=$?
  printf '%s\n' "$output"
  if [[ $rc == 0 || "$output" != *"$expected"* ]]; then
    printf 'Unexpected denial: rc=%s expected=%s\n' "$rc" "$expected" >&2; return 1
  fi
}
command -v smbd; command -v smbclient; command -v testparm
show dpkg-query -W samba smbclient
# This demo never publishes on a network reachable from the host.
cfg=/etc/samba/lab8-smb.conf
state=/run/lab8-samba
root=/srv/lab8-samba
test ! -e "$cfg" && test ! -e "$root"
# Each script is intended for a clean snapshot or it stops before changes above.
install -d -m 0755 "$root" "$state"
install -d -m 0700 "$state/private" "$state/auth"
for g in lab8write teachers students; do show groupadd "$g"; done
show useradd -M -s /usr/sbin/nologin -G lab8write,teachers labteacher
show useradd -M -s /usr/sbin/nologin -G students labstudent
show useradd -M -s /usr/sbin/nologin laboutsider
for u in labteacher labstudent laboutsider; do
  pass=$(openssl rand -hex 16)
  printf 'username = %s\npassword = %s\n' "$u" "$pass" > "$state/auth/$u"
done
install -d -m 0755 "$root/public" "$root/private" "$root/group" "$root/school"
chown root:lab8write "$root/group"; chmod 2770 "$root/group"
chown root:teachers "$root/school"; chmod 2775 "$root/school"
chown labteacher:root "$root/private"; chmod 0700 "$root/private"
printf 'read-only guest\n' > "$root/public/notice.txt"
printf 'shared classroom\n' > "$root/school/notice.txt"
chmod 0644 "$root/public/notice.txt" "$root/school/notice.txt"
printf 'payload from Samba test\n' > "$state/auth/payload.txt"
cat > "$cfg" <<CFG
[global]
    server role = standalone server
    interfaces = 127.0.0.1/8
    bind interfaces only = yes
    smb ports = 445 139
    map to guest = Bad User
    guest account = nobody
    private dir = $state/private
    lock directory = $state
    pid directory = $state
    state directory = $state
    cache directory = $state
    log file = $state/smbd.log
    server min protocol = SMB2
[public]
    path = $root/public
    guest ok = yes
    read only = yes
[private]
    path = $root/private
    valid users = labteacher
    read only = no
[group]
    path = $root/group
    valid users = @lab8write
    read only = no
[school]
    path = $root/school
    valid users = @teachers @students
    read only = yes
    write list = @teachers
CFG
for u in labteacher labstudent laboutsider; do
  awk -F' = ' '$1=="password"{printf "%s\n%s\n",$2,$2}' "$state/auth/$u" | smbpasswd -s -a -c "$cfg" "$u"
  show id "$u"
done
printf '\n=== Configuration check before service start ===\n'
show testparm -s "$cfg"
# The package's system instance might occupy these ports; stop only in this guest.
systemctl stop smbd.service nmbd.service samba-ad-dc.service 2>/dev/null || true
setsid smbd -F --no-process-group -s "$cfg" > "$state/foreground.log" 2>&1 &
smb_pid=$!
cleanup() { rm -rf "$state/auth"; }
trap cleanup EXIT
for i in {1..30}; do
  ss -lnt 'sport = :445' | grep -q LISTEN && break
  sleep .2
done
ss -lnt 'sport = :445' | grep -q LISTEN
printf '\n=== Public: anonymous read; write denied ===\n'
show smbclient //127.0.0.1/public -N -U LAB8-GUEST -c ls
must_fail NT_STATUS_ACCESS_DENIED smbclient //127.0.0.1/public -N -U LAB8-GUEST -c "put $state/auth/payload.txt accidental.txt"
printf '\n=== Private and write-group ===\n'
show smbclient //127.0.0.1/private -A "$state/auth/labteacher" -c "put $state/auth/payload.txt private.txt; ls"
show smbclient //127.0.0.1/group -A "$state/auth/labteacher" -c "put $state/auth/payload.txt group.txt; ls"
test -s "$root/private/private.txt" && test -s "$root/group/group.txt"
printf '\n=== Three identities on [school] ===\n'
show smbclient //127.0.0.1/school -A "$state/auth/labteacher" -c "put $state/auth/payload.txt teacher.txt; ls"
test -s "$root/school/teacher.txt"
show smbclient //127.0.0.1/school -A "$state/auth/labstudent" -c ls
must_fail NT_STATUS_ACCESS_DENIED smbclient //127.0.0.1/school -A "$state/auth/labstudent" -c "put $state/auth/payload.txt forbidden.txt"
must_fail NT_STATUS_ACCESS_DENIED smbclient //127.0.0.1/school -A "$state/auth/laboutsider" -c ls
test ! -e "$root/school/forbidden.txt"
printf '\n=== Bound TCP/UDP sockets ===\n'
ss -tulnp | sed -n '1p;/smbd\|nmbd/p'
printf 'PASS: Samba policy and files verified\n'
