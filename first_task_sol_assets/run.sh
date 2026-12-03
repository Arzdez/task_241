#!/usr/bin/env bash
# To be executed as root only in the dedicated Debian 13 lab VM.
set -euo pipefail
export LC_ALL=C DEBIAN_FRONTEND=noninteractive SYSTEMD_PAGER=cat
[[ $EUID == 0 && "$(ps -p 1 -o comm=)" == systemd ]]
set -x
if [[ -n ${LAB_OFFLINE_APT_DIR:-} ]]; then
    install -d /var/cache/apt/archives
    cp -- "$LAB_OFFLINE_APT_DIR"/*.deb /var/cache/apt/archives/
    apt-get install --no-download -y samba bind9 bind9-utils bind9-dnsutils python3-yaml
else
    apt-get install --no-download -y samba bind9 bind9-utils bind9-dnsutils python3-yaml
fi
for p in samba bind9 bind9-utils bind9-dnsutils python3-yaml; do
    dpkg-query -W -f='${binary:Package} ${Version}\n' "$p"
    echo "FILES: $p"
    dpkg-query --listfiles "$p"
    dpkg-query -W -f='Depends: ${Depends}\nPre-Depends: ${Pre-Depends}\n' "$p"
done
python3 -c 'import yaml; print("PyYAML:", yaml.__version__); print(yaml.safe_load("ready: true"))'
for unit in smbd.service named.service; do
    systemctl stop "$unit"
    systemctl disable "$unit"
    systemctl is-active "$unit" || :
    systemctl is-enabled "$unit" || :
    systemctl enable --now "$unit"
    systemctl is-active "$unit"
    systemctl is-enabled "$unit"
done
grep -nE '^\[(global|homes|printers)|workgroup|server role' /etc/samba/smb.conf
sed -n '1,55p' /etc/bind/named.conf.options
systemctl status smbd.service --no-pager
journalctl -b -u smbd.service -n 10 --no-pager
pid=$(systemctl show smbd.service -p MainPID --value)
[[ $pid =~ ^[1-9][0-9]*$ ]]
ps -p "$pid" -o user=,group=,pid=,args=
printf '\nLAB PASS: packages\n'
