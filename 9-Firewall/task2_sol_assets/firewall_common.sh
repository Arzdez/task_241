#!/bin/bash
# Sourced by both guest phases; never use on the host.
set -euo pipefail
export LC_ALL=C
test "${LAB_ISOLATED_GUEST:-}" = 1
test "$(id -u)" = 0
systemd-detect-virt --vm --quiet
export FWD=/var/lib/course-firewall
export TARGET=10.203.19.1 CLIENT=10.203.19.2 SSHPORT=22292
show() { printf '+ '; printf '%q ' "$@"; printf '\n'; "$@"; }
make_veth() {
  if ip netns list | grep -q '^lab9client'; then return; fi
  show ip netns add lab9client
  show ip link add labfw0 type veth peer name labfw1
  show ip link set labfw1 netns lab9client
  show ip addr add "$TARGET/30" dev labfw0
  show ip link set labfw0 up
  show ip netns exec lab9client ip addr add "$CLIENT/30" dev labfw1
  show ip netns exec lab9client ip link set labfw1 up
  show ip netns exec lab9client ip link set lo up
}
make_ssh() {
  install -d -m 0755 /run/sshd
  if ! id lab9ssh >/dev/null 2>&1; then
    show useradd -m -s /bin/bash lab9ssh
    printf 'lab9ssh:%s\n' "$(openssl rand -hex 16)" | chpasswd
  fi
  install -d -m 0700 /home/lab9ssh/.ssh
  [[ -f $FWD/client_key ]] || ssh-keygen -q -t ed25519 -N '' -f "$FWD/client_key"
  install -m 0600 "$FWD/client_key.pub" /home/lab9ssh/.ssh/authorized_keys
  chown -R lab9ssh:lab9ssh /home/lab9ssh/.ssh
  [[ -f $FWD/host_key ]] || ssh-keygen -q -t ed25519 -N '' -f "$FWD/host_key"
  local key_name="$TARGET"
  if [[ "$SSHPORT" != 22 ]]; then key_name="[$TARGET]:$SSHPORT"; fi
  printf '%s %s\n' "$key_name" "$(cut -d' ' -f1,2 "$FWD/host_key.pub")" > "$FWD/known_hosts"
  cat > "$FWD/sshd_config" <<CFG
Port $SSHPORT
ListenAddress $TARGET
HostKey $FWD/host_key
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
AllowUsers lab9ssh
AuthorizedKeysFile .ssh/authorized_keys
PidFile /run/lab9-sshd.pid
CFG
  show /usr/sbin/sshd -t -f "$FWD/sshd_config"
  /usr/sbin/sshd -f "$FWD/sshd_config"
}
ssh_check() {
  show ip netns exec lab9client ssh -F /dev/null -p "$SSHPORT"    -o BatchMode=yes -o ConnectTimeout=4 -o UserKnownHostsFile="$FWD/known_hosts"    -o StrictHostKeyChecking=yes -i "$FWD/client_key" "lab9ssh@$TARGET" "$@"
}
check_tcp() {
  local port=$1
  show ip netns exec lab9client python3 -c 'import socket,sys
with socket.create_connection((sys.argv[1], int(sys.argv[2])), timeout=2):
 print("TCP connected:",sys.argv[1],sys.argv[2])' "$TARGET" "$port"
}
start_test_tcp() {
  python3 -m http.server "$1" --bind "$TARGET" --directory /run > /run/lab9-http.log 2>&1 &
  test_http_pid=$!
  sleep .3
  kill -0 "$test_http_pid"
}
