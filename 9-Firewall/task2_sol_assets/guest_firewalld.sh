#!/bin/bash
set -euo pipefail
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$here/firewall_common.sh"
# Use standard SSH port for the predefined service, bound to the private veth.
export SSHPORT=22
systemctl stop ssh.socket ssh.service smbd.service nmbd.service samba-ad-dc.service 2>/dev/null || :
if [[ -s /run/lab9-sshd.pid ]]; then kill "$(cat /run/lab9-sshd.pid)" || :; fi
make_ssh
show dpkg-query -W firewalld
show systemctl start firewalld
show firewall-cmd --state
show firewall-cmd --zone=public --change-interface=labfw0
show firewall-cmd --get-active-zones
show firewall-cmd --zone=public --list-all
if ! firewall-cmd --zone=public --query-service=ssh >/dev/null; then
  show firewall-cmd --zone=public --add-service=ssh
fi
echo '=== Standard SSH after ensuring service ssh is allowed ==='
ssh_check 'id -un'
install -d -m 0700 /run/lab8-samba /run/lab8-samba/private
sed 's@^    interfaces = .*@    interfaces = 127.0.0.1/8 labfw0@' /etc/samba/lab8-smb.conf >/run/lab8-samba/veth-smb.conf
show testparm -s /run/lab8-samba/veth-smb.conf
setsid smbd -F --no-process-group -s /run/lab8-samba/veth-smb.conf >/run/lab8-samba/foreground.log 2>&1 &
smb_pid=$!
trap 'kill "$smb_pid" 2>/dev/null || :' EXIT
for i in {1..30}; do ss -lnt 'sport = :445' | grep -q "$TARGET:445" && break; sleep .2; done
ss -lnt 'sport = :445' | grep -q "$TARGET:445"
if check_tcp 445; then echo 'ERROR: SMB was reachable before being explicitly allowed' >&2; exit 1; fi
show firewall-cmd --zone=public --add-service=samba
show ip netns exec lab9client smbclient //"$TARGET"/public -N -U LAB8-GUEST -c ls
show firewall-cmd --zone=public --add-port=18090/tcp
show firewall-cmd --zone=public --query-port=18090/tcp
show firewall-cmd --zone=public --list-ports
show firewall-cmd --zone=public --remove-port=18090/tcp
if firewall-cmd --zone=public --query-port=18090/tcp; then echo 'ERROR: temporary port still present' >&2; exit 1; fi
show firewall-cmd --permanent --zone=public --change-interface=labfw0
show firewall-cmd --permanent --zone=public --add-service=ssh
show firewall-cmd --permanent --zone=public --add-service=samba
echo '=== runtime before applying persistent configuration ==='
show firewall-cmd --zone=public --list-all
echo '=== persistent before reload ==='
show firewall-cmd --permanent --zone=public --list-all
show firewall-cmd --reload
echo '=== runtime after reload ==='
show firewall-cmd --zone=public --list-all
show firewall-cmd --zone=public --query-service=ssh
show firewall-cmd --zone=public --query-service=samba
show firewall-cmd --get-zone-of-interface=labfw0
ssh_check 'id -un'
show ip netns exec lab9client smbclient //"$TARGET"/public -N -U LAB8-GUEST -c ls
echo '=== backend ==='
# Query runtime kernel tables, not only the unpacked default config.
show nft list tables
nft list tables | grep -Eq 'table inet firewalld$'
echo 'backend=nftables (runtime table inet firewalld)'
printf 'PASS: firewalld runtime, reload, SSH and SMB verified\n'
