#!/usr/bin/env bash
# Конфигурация штатной службы ssh не изменяется. Запускать только внутри
# отдельной VM без внешнего сетевого доступа.
set -euo pipefail
export LC_ALL=C
[[ ! -r /opt/course-kit/lab.sh ]] || source /opt/course-kit/lab.sh
snap() { if declare -F lab_snap >/dev/null; then lab_snap "$1"; fi; }
if [[ $EUID != 0 || $(systemd-detect-virt 2>/dev/null || true) != qemu ]]; then
  echo 'Отказ: требуется root внутри отдельной QEMU VM.' >&2; exit 2
fi
for cmd in ip ss ping ssh ssh-keygen getent python3; do command -v "$cmd" >/dev/null; done
[[ -x /usr/sbin/sshd ]]
[[ $(getent passwd ssh-user || true) == '' ]] || { echo 'ssh-user уже существует; отказ.' >&2; exit 3; }
work=$(mktemp -d /opt/course-lab/ssh-private.XXXXXXXX)
cfg="$work/sshd_config"
port=22222
user_created=0
sshd_pid=
dns_pid=
secondary=
iface=
added_gw=
stop_sshd() {
  if [[ -n $sshd_pid ]]; then kill "$sshd_pid" 2>/dev/null || true; wait "$sshd_pid" 2>/dev/null || true; sshd_pid=; fi
}
cleanup() {
  if [[ -n $dns_pid ]]; then kill "$dns_pid" 2>/dev/null || true; wait "$dns_pid" 2>/dev/null || true; fi
  if [[ -n $secondary && -n $iface ]]; then ip addr del "$secondary" dev "$iface" 2>/dev/null || true; fi
  if [[ -n $added_gw && -n $iface ]]; then ip route del default via "$added_gw" dev "$iface" 2>/dev/null || true; fi
  stop_sshd
  if ((user_created)); then userdel -r ssh-user >/dev/null 2>&1 || true; fi
  rm -rf -- "$work"
}
trap cleanup EXIT
show() { printf '$'; printf ' %q' "$@"; printf '\n'; "$@"; }
step() { printf '\n====== %s ======\n' "$*"; }
assert_refusal() {
  local status=0 out
  out=$("$@" 2>&1) || status=$?
  printf '%s\nexit=%d\n' "$out" "$status"
  [[ $status == 255 && $out == *'Permission denied'* ]]
}
mkdir -p /run/sshd
install -d -m 0755 "$work/server-keys"
chmod 0755 "$work"  # allows each UID to reach its own file; leaves private keys mode 600.
ssh-keygen -q -t ed25519 -N '' -f "$work/lab-host"
write_config() {
  local root=$1 tries=$2 passwords=$3 deny=${4:-}
  cat > "$cfg" <<CFG
AddressFamily inet
ListenAddress 127.0.0.1
Port $port
HostKey $work/lab-host
PidFile $work/sshd.pid
AuthorizedKeysFile $work/server-keys/%u
StrictModes yes
UsePAM yes
PubkeyAuthentication yes
PasswordAuthentication $passwords
KbdInteractiveAuthentication no
PermitEmptyPasswords no
AuthenticationMethods publickey
PermitRootLogin $root
MaxAuthTries $tries
LogLevel VERBOSE
PrintMotd no
CFG
  [[ -z $deny ]] || printf 'DenyUsers %s\n' "$deny" >> "$cfg"
}
refresh() {
  show /usr/sbin/sshd -t -f "$cfg"
  stop_sshd
  /usr/sbin/sshd -D -e -f "$cfg" > "$work/sshd.log" 2>&1 &
  sshd_pid=$!
  for _ in {1..30}; do
    if ss -ltn "( sport = :$port )" | grep -q ":$port"; then return 0; fi
    kill -0 "$sshd_pid" 2>/dev/null || { cat "$work/sshd.log"; return 1; }
    sleep .1
  done
  cat "$work/sshd.log"; return 1
}
effective() {
  /usr/sbin/sshd -T -f "$cfg" | grep -E '^(port|permitrootlogin|maxauthtries|denyusers|passwordauthentication|kbdinteractiveauthentication|authenticationmethods) '
}
step '7-SSH/task1: /etc/ssh/sshd_config, настройка и проверка'
ls -l /etc/ssh/sshd_config
printf 'Тестовая служба sshd, 127.0.0.1:%s; штатный сервер не изменён.\n' "$port"
show useradd -m -s /bin/bash ssh-user
user_created=1
show ssh-keygen -q -t ed25519 -N '' -f "$work/lab_key"
show install -m 0600 "$work/lab_key.pub" "$work/server-keys/root"
show install -o ssh-user -g ssh-user -m 0600 "$work/lab_key.pub" "$work/server-keys/ssh-user"
printf '[127.0.0.1]:%s %s\n' "$port" "$(cut -d ' ' -f1-2 "$work/lab-host.pub")" > "$work/known_hosts"
args=(-F /dev/null -p "$port" -i "$work/lab_key" -o BatchMode=yes -o IdentitiesOnly=yes
  -o "UserKnownHostsFile=$work/known_hosts" -o StrictHostKeyChecking=yes -o ConnectTimeout=4)
write_config no 6 no
refresh
effective
show ssh "${args[@]}" ssh-user@127.0.0.1 'id -un'
write_config yes 3 no
refresh
effective
show ssh "${args[@]}" root@127.0.0.1 'id -un'
snap SSH_ROOT_ALLOWED
write_config no 3 no
refresh
effective
printf 'Проверка возврата PermitRootLogin no:\n'
assert_refusal ssh "${args[@]}" root@127.0.0.1 true
write_config no 3 no ssh-user
refresh
effective
printf 'Проверка DenyUsers ssh-user:\n'
assert_refusal ssh "${args[@]}" ssh-user@127.0.0.1 true
show ssh-keygen -F "[127.0.0.1]:$port" -f "$work/known_hosts"
snap SSH_ROOT_RESTORED
write_config no 3 no
refresh

step '7-SSH/task2: отдельный файл SSH-клиента и подключение по псевдониму'
install -d -m 0700 "$work/client/.ssh"
clientcfg="$work/client/.ssh/config"
cat > "$clientcfg" <<CFG
Host local-lab
    HostName 127.0.0.1
    User ssh-user
    Port $port
    IdentityFile $work/lab_key
    UserKnownHostsFile $work/known_hosts
    StrictHostKeyChecking yes
    IdentitiesOnly yes
    BatchMode yes
CFG
chmod 0600 "$clientcfg"
show cat "$clientcfg"
show ssh -F "$clientcfg" local-lab 'id -un'
snap SSH_ALIAS

step '7-SSH/task3: ключ, права и запрет парольной аутентификации'
home=$(getent passwd ssh-user | cut -d: -f6)
show install -d -o ssh-user -g ssh-user -m 0700 "$home/.ssh"
show install -o ssh-user -g ssh-user -m 0600 "$work/lab_key.pub" "$home/.ssh/authorized_keys"
show stat -c '%a %U:%G %n' "$home/.ssh" "$home/.ssh/authorized_keys"
sed -i 's@^AuthorizedKeysFile .*@AuthorizedKeysFile .ssh/authorized_keys@' "$cfg"
refresh
effective
ssh -F "$clientcfg" -o ControlMaster=yes -o "ControlPath=$work/master" -o ControlPersist=10s -Nf local-lab
show ssh -F "$clientcfg" -o ControlMaster=no -o ControlPath=none local-lab 'id -un'
ssh -F "$clientcfg" -S "$work/master" -O exit local-lab
status=0
diagnostic=$(ssh -vv -F "$clientcfg" -o PubkeyAuthentication=no -o PreferredAuthentications=password -o NumberOfPasswordPrompts=0 local-lab true 2>&1) || status=$?
printf '%s\n' "$diagnostic" | grep -E 'Authentications that can continue:|Permission denied'
printf 'exit=%d\n' "$status"
snap SSH_KEYS
[[ $status == 255 && $diagnostic == *'Authentications that can continue: publickey'* ]]

step 'Network/task1: адреса, маршруты и проверки'
show ip -br link
show ls /sys/class/net
show ip -br -4 addr
show ip -4 route
iface=$(ip -4 route show default | awk 'NR==1{for(i=1;i<=NF;i++)if($i=="dev"){print $(i+1);exit}}')
gw=$(ip -4 route show default | awk 'NR==1{for(i=1;i<=NF;i++)if($i=="via"){print $(i+1);exit}}')
if [[ -z $iface || -z $gw ]]; then
  # Restricted QEMU slirp supplies the address but may omit the router DHCP
  # option. Only install the gateway for the known isolated lab subnet.
  iface=$(ip -br -4 addr | awk '$3 ~ /^10[.]0[.]2[.]15\/24$/ {print $1; exit}')
  [[ -n $iface ]]
  gw=10.0.2.2
  echo 'Restricted guest: adding the QEMU virtual gateway temporarily.'
  show ip route add default via "$gw" dev "$iface"
  added_gw=$gw
  show ip -4 route
fi
show ip -4 addr show dev "$iface"
show cat "/sys/class/net/$iface/address"
secondary=192.0.2.50/32
show ip -4 addr add "$secondary" dev "$iface"
show ip -br -4 addr show dev "$iface"
show ip -4 addr del "$secondary" dev "$iface"
secondary=
show ip -br -4 addr show dev "$iface"
snap NETWORK_ADDRESS
printf 'Маршрут до демонстрационного адреса (без сетевого запроса):\n'
show ip -4 route get 192.0.2.20
printf 'Проверка доступности шлюза:\n'
status=0; show ping -c 2 -W 2 "$gw" || status=$?
printf 'ping exit=%d\n' "$status"
show ip -4 neigh
show ip -4 neigh show to "$gw" dev "$iface"
printf 'DNS-настройка гостя:\n'
show cat /etc/resolv.conf
printf 'Настроенный broadcast показан как brd в ip -4 addr show.\n'
printf 'Проверка DNS в локальном контуре: lab.test → 192.0.2.10.\n'
python3 /opt/course-lab/scripts/dns_fixture.py server &
dns_pid=$!
sleep .2
show python3 /opt/course-lab/scripts/dns_fixture.py query
show ss -lntup
printf 'Отдельная проверка доступа к тестовому SSH:\n'
show ssh -F "$clientcfg" local-lab 'id -un'
snap NETWORK_CHECKS
printf '\nNETWORK_SSH_PASS\n'
