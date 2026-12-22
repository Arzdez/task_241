# Первое самостоятельное задание с пары

## 1. Установка пакетов
Установил samba, bind и bind-utils. Для Python выбрал requests, который уже был установлен на ВМ.

```bash
sudo apt-get -c ~/apt-lab/apt.conf install samba bind bind-utils
```

```text
0 upgraded, 27 newly installed, 0 removed and 0 not upgraded.
Need to get 20.5MB of archives.
After unpacking 77.7MB of additional disk space will be used.
Do you want to continue? [Y/n] y
```
Установка завершилась сообщением `Done.`

==`sudo` дает права root, `apt-get install` устанавливает пакеты с зависимостями, `-c` задает отдельный файл настроек APT, `~` - домашний каталог==

## 2. Информация о пакетах

### 2.1. Версии

```bash
rpm -q samba bind bind-utils python3-module-requests
```

```text
samba-4.21.8-alt3.x86_64
bind-9.18.39-alt1.x86_64
bind-utils-9.18.39-alt1.x86_64
python3-module-requests-2.32.5-alt1.noarch
[student@student-02 ~]$ python3 -c 'import requests; print(requests.__version__)'
2.32.5
```

==`rpm -q` запрашивает сведения об установленных пакетах. `python3 -c` выполняет переданный код; `import requests` загружает модуль, `__version__` содержит версию, `print` выводит ее==

### 2.2. Список файлов

```bash
rpm -ql samba
```

```text
rpm -ql bind
rpm -ql bind-utils
rpm -ql python3-module-requests
/etc/alternatives/packages.d/samba-mit
/etc/rc.d/init.d/nmb
/etc/rc.d/init.d/smb
/etc/samba/smbusers
/usr/lib/samba/samba-bgqd
/usr/lib/systemd/system/nmb.service
/usr/lib/systemd/system/samba-bgqd.service
/usr/lib/systemd/system/smb.service
/usr/lib64/samba/auth
/usr/lib64/samba/auth/unix.so
/usr/lib64/samba/sbin/eventlogadm
/usr/lib64/samba/sbin/nmbd
/usr/lib64/samba/sbin/smbd
/usr/lib64/samba/vfs
/usr/lib64/samba/vfs/acl_tdb.so
/usr/lib64/samba/vfs/acl_xattr.so
/usr/lib64/samba/vfs/aio_fork.so
/usr/lib64/samba/vfs/aio_pthread.so
/usr/lib64/samba/vfs/audit.so
/usr/lib64/samba/vfs/btrfs.so
/usr/lib64/samba/vfs/cap.so
/usr/lib64/samba/vfs/catia.so
/usr/lib64/samba/vfs/commit.so
/usr/lib64/samba/vfs/crossrename.so
/usr/lib64/samba/vfs/default_quota.so
/usr/lib64/samba/vfs/dirsort.so
/usr/lib64/samba/vfs/expand_msdfs.so
/usr/lib64/samba/vfs/extd_audit.so
/usr/lib64/samba/vfs/fake_perms.so
/usr/lib64/samba/vfs/fileid.so
/usr/lib64/samba/vfs/fruit.so
/usr/lib64/samba/vfs/full_audit.so
/usr/lib64/samba/vfs/glusterfs_fuse.so
/usr/lib64/samba/vfs/gpfs.so
/usr/lib64/samba/vfs/linux_xfs_sgid.so
/usr/lib64/samba/vfs/media_harmony.so
/usr/lib64/samba/vfs/offline.so
/usr/lib64/samba/vfs/posix_eadb.so
/usr/lib64/samba/vfs/preopen.so
/usr/lib64/samba/vfs/readahead.so
/usr/lib64/samba/vfs/readonly.so
/usr/lib64/samba/vfs/recycle.so
/usr/lib64/samba/vfs/shadow_copy.so
/usr/lib64/samba/vfs/shadow_copy2.so
/usr/lib64/samba/vfs/shell_snap.so
/usr/lib64/samba/vfs/streams_depot.so
/usr/lib64/samba/vfs/streams_xattr.so
/usr/lib64/samba/vfs/syncops.so
/usr/lib64/samba/vfs/time_audit.so
/usr/lib64/samba/vfs/unityed_media.so
/usr/lib64/samba/vfs/virusfilter.so
/usr/lib64/samba/vfs/widelinks.so
/usr/lib64/samba/vfs/worm.so
/usr/lib64/samba/vfs/xattr_tdb.so
/usr/share/doc/samba-4.21.8
/usr/share/doc/samba-4.21.8/COPYING
/usr/share/doc/samba-4.21.8/LDAP
/usr/share/doc/samba-4.21.8/LDAP/README
/usr/share/doc/samba-4.21.8/LDAP/get_next_oid
/usr/share/doc/samba-4.21.8/LDAP/ol-schema-migrate.pl
/usr/share/doc/samba-4.21.8/LDAP/samba-nds.schema
/usr/share/doc/samba-4.21.8/LDAP/samba-schema-FDS.ldif
/usr/share/doc/samba-4.21.8/LDAP/samba-schema-netscapeds5.x.README
/usr/share/doc/samba-4.21.8/LDAP/samba-schema.IBMSecureWay
/usr/share/doc/samba-4.21.8/LDAP/samba.ldif
/usr/share/doc/samba-4.21.8/LDAP/samba.schema
/usr/share/doc/samba-4.21.8/LDAP/samba.schema.at.IBM-DS
/usr/share/doc/samba-4.21.8/LDAP/samba.schema.oc.IBM-DS
/usr/share/doc/samba-4.21.8/README.downgrade
/usr/share/doc/samba-4.21.8/README.md
/usr/share/doc/samba-4.21.8/WHATSNEW.txt
/usr/share/doc/samba-4.21.8/autofs
/usr/share/doc/samba-4.21.8/autofs/auto.smb
/usr/share/doc/samba-4.21.8/misc
/usr/share/doc/samba-4.21.8/misc/adssearch.pl
/usr/share/doc/samba-4.21.8/misc/check_multiple_LDAP_entries.pl
/usr/share/doc/samba-4.21.8/misc/cldap.pl
/usr/share/doc/samba-4.21.8/misc/extra_smbstatus
/usr/share/doc/samba-4.21.8/misc/wall.perl
/usr/share/doc/samba-4.21.8/printer-accounting
/usr/share/doc/samba-4.21.8/printer-accounting/README
/usr/share/doc/samba-4.21.8/printer-accounting/acct-all
/usr/share/doc/samba-4.21.8/printer-accounting/acct-sum
/usr/share/doc/samba-4.21.8/printer-accounting/hp5-redir
/usr/share/doc/samba-4.21.8/printer-accounting/lp-acct
/usr/share/doc/samba-4.21.8/printer-accounting/printcap
/usr/share/doc/samba-4.21.8/printing
/usr/share/doc/samba-4.21.8/printing/VampireDriversFunctions
/usr/share/doc/samba-4.21.8/printing/prtpub.c
/usr/share/doc/samba-4.21.8/printing/readme.prtpub
/usr/share/doc/samba-4.21.8/printing/smbprint.sysv
/var/lib/samba/drivers
/etc/bind
/etc/bind.keys
/etc/named.conf
/etc/rc.d/init.d/bind
/etc/rndc.conf
/etc/sysconfig/bind
/etc/syslog.d/bind
/run/named
/usr/bin/arpaname
/usr/bin/dnssec-cds
/usr/bin/dnssec-dsfromkey
/usr/bin/dnssec-importkey
/usr/bin/dnssec-keyfromlabel
/usr/bin/dnssec-keygen
/usr/bin/dnssec-revoke
/usr/bin/dnssec-settime
/usr/bin/dnssec-signzone
/usr/bin/dnssec-verify
/usr/bin/named-checkconf
/usr/bin/named-checkzone
/usr/bin/named-compilezone
/usr/bin/named-journalprint
/usr/bin/named-rrchecker
/usr/bin/nsec3hash
/usr/lib/rpm/bind-restart.filetrigger
/usr/lib/systemd/system/bind.service
/usr/lib/tmpfiles.d/bind.conf
/usr/lib64/bind
/usr/lib64/bind/filter-a.so
/usr/lib64/bind/filter-aaaa.so
/usr/lib64/named
/usr/sbin/ddns-confgen
/usr/sbin/named
/usr/sbin/rndc
/usr/sbin/rndc-confgen
/usr/sbin/tsig-keygen
/usr/share/doc/bind-9.18.39
/usr/share/doc/bind-9.18.39/README.ALT
/usr/share/doc/bind-9.18.39/README.md
/usr/share/man/man1/arpaname.1.xz
/usr/share/man/man1/dnssec-cds.1.xz
/usr/share/man/man1/dnssec-dsfromkey.1.xz
/usr/share/man/man1/dnssec-importkey.1.xz
/usr/share/man/man1/dnssec-keyfromlabel.1.xz
/usr/share/man/man1/dnssec-keygen.1.xz
/usr/share/man/man1/dnssec-revoke.1.xz
/usr/share/man/man1/dnssec-settime.1.xz
/usr/share/man/man1/dnssec-signzone.1.xz
/usr/share/man/man1/dnssec-verify.1.xz
/usr/share/man/man1/named-checkconf.1.xz
/usr/share/man/man1/named-checkzone.1.xz
/usr/share/man/man1/named-compilezone.1.xz
/usr/share/man/man1/named-journalprint.1.xz
/usr/share/man/man1/named-rrchecker.1.xz
/usr/share/man/man1/nsec3hash.1.xz
/usr/share/man/man5/named.conf.5.xz
/usr/share/man/man5/rndc.conf.5.xz
/usr/share/man/man8/ddns-confgen.8.xz
/usr/share/man/man8/filter-a.8.xz
/usr/share/man/man8/filter-aaaa.8.xz
/usr/share/man/man8/named.8.xz
/usr/share/man/man8/rndc-confgen.8.xz
/usr/share/man/man8/rndc.8.xz
/usr/share/man/man8/tsig-keygen.8.xz
/var/lib/bind
/var/lib/bind/dev
/var/lib/bind/dev/log
/var/lib/bind/etc
/var/lib/bind/etc/bind
/var/lib/bind/etc/bind.keys
/var/lib/bind/etc/local.conf
/var/lib/bind/etc/named.conf
/var/lib/bind/etc/options.conf
/var/lib/bind/etc/rfc1912.conf
/var/lib/bind/etc/rfc1918.conf
/var/lib/bind/etc/rndc.conf
/var/lib/bind/etc/rndc.key
/var/lib/bind/etc/zone
/var/lib/bind/session
/var/lib/bind/var
/var/lib/bind/var/log
/var/lib/bind/var/log/named
/var/lib/bind/var/run
/var/lib/bind/var/run/named
/var/lib/bind/zone
/var/lib/bind/zone/127.in-addr.arpa
/var/lib/bind/zone/empty
/var/lib/bind/zone/localdomain
/var/lib/bind/zone/localhost
/var/lib/bind/zone/slave
/var/log/named
/usr/bin/delv
/usr/bin/dig
/usr/bin/host
/usr/bin/mdig
/usr/bin/nslookup
/usr/bin/nsupdate
/usr/share/man/man1/delv.1.xz
/usr/share/man/man1/dig.1.xz
/usr/share/man/man1/host.1.xz
/usr/share/man/man1/mdig.1.xz
/usr/share/man/man1/nslookup.1.xz
/usr/share/man/man1/nsupdate.1.xz
/usr/lib/python3/site-packages/requests
/usr/lib/python3/site-packages/requests-2.32.5.dist-info
/usr/lib/python3/site-packages/requests-2.32.5.dist-info/METADATA
/usr/lib/python3/site-packages/requests/__init__.py
/usr/lib/python3/site-packages/requests/__pycache__
/usr/lib/python3/site-packages/requests/__pycache__/__init__.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__init__.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__init__.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__version__.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__version__.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__version__.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_internal_utils.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_internal_utils.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_internal_utils.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/adapters.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/adapters.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/adapters.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/api.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/api.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/api.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/auth.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/auth.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/auth.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/certs.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/certs.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/certs.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/compat.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/compat.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/compat.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/cookies.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/cookies.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/cookies.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/exceptions.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/exceptions.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/exceptions.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/help.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/help.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/help.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/hooks.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/hooks.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/hooks.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/models.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/models.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/models.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/packages.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/packages.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/packages.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/sessions.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/sessions.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/sessions.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/status_codes.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/status_codes.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/status_codes.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/structures.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/structures.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/structures.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__pycache__/utils.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/utils.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/utils.cpython-312.pyc
/usr/lib/python3/site-packages/requests/__version__.py
/usr/lib/python3/site-packages/requests/_internal_utils.py
/usr/lib/python3/site-packages/requests/adapters.py
/usr/lib/python3/site-packages/requests/api.py
/usr/lib/python3/site-packages/requests/auth.py
/usr/lib/python3/site-packages/requests/certs.py
/usr/lib/python3/site-packages/requests/compat.py
/usr/lib/python3/site-packages/requests/cookies.py
/usr/lib/python3/site-packages/requests/exceptions.py
/usr/lib/python3/site-packages/requests/help.py
/usr/lib/python3/site-packages/requests/hooks.py
/usr/lib/python3/site-packages/requests/models.py
/usr/lib/python3/site-packages/requests/packages.py
/usr/lib/python3/site-packages/requests/sessions.py
/usr/lib/python3/site-packages/requests/status_codes.py
/usr/lib/python3/site-packages/requests/structures.py
/usr/lib/python3/site-packages/requests/utils.py
/usr/share/doc/python3-module-requests-2.32.5
/usr/share/doc/python3-module-requests-2.32.5/README.md
```

==`rpm -ql` показывает полный список файлов, принадлежащих установленному пакету (`-q` запрос, `-l` список)==

### 2.3. Зависимости

```bash
rpm -qR samba
```

```text
rpm -qR bind
rpm -qR bind-utils
rpm -qR python3-module-requests
tdb-utils
/bin/sh
/bin/kill
/bin/sh
/etc/alternatives/packages.d
/etc/rc.d/init.d
/etc/rc.d/init.d(SourceIfNotEmpty)
/etc/rc.d/init.d(is_yes)
/etc/rc.d/init.d(msg_reloading)
/etc/rc.d/init.d(msg_starting)
/etc/rc.d/init.d(msg_stopping)
/etc/rc.d/init.d(msg_usage)
/etc/rc.d/init.d(start_daemon)
/etc/rc.d/init.d(status)
/etc/rc.d/init.d(stop_daemon)
/etc/rc.d/init.d/functions
libtalloc.so.2()(64bit) >= set:kfUrxAnXaOTGSosxKXSVLwqsa78TkZlQPFQ3zWTz56hOa1A89EoGyRnNddviHp
libtdb.so.1()(64bit) >= set:kfcmIl2Mp8l89Vmmgka3Qj9iMmbXrBcQZGqx8qAusrTkE3
libtevent.so.0()(64bit) >= set:lg3zbkGQzCQXGEVyZe0mNiZHZ4JTQxBxqb6PgAbytJbDd9cRcODGGPnIpSvA2F1
/usr/sbin/post_service
/usr/sbin/preun_service
samba-common = 4.21.8-alt3:sisyphus+394752.100.1.1
samba-dcerpc = 4.21.8-alt3:sisyphus+394752.100.1.1
samba-common = 4.21.8-alt3:sisyphus+394752.100.1.1
rpmlib(PayloadIsLzma)
bind-control >= 1.3
/bin/sh
/bin/sh
/etc/rc.d/init.d
/etc/rc.d/init.d(SourceIfNotEmpty)
/etc/rc.d/init.d(action)
/etc/rc.d/init.d(failure)
/etc/rc.d/init.d(is_yes)
/etc/rc.d/init.d(msg_reloading)
/etc/rc.d/init.d(msg_usage)
/etc/rc.d/init.d(start_daemon)
/etc/rc.d/init.d(status)
/etc/rc.d/init.d(stop_daemon)
/etc/rc.d/init.d(success)
/etc/rc.d/init.d/functions
/lib64/ld-linux-x86-64.so.2
coreutils
grep
libcap.so.2()(64bit) >= set:kgzEnqa243uKaZoevXMvRH1
libcap.so.2(LIBCAP_1.10)(64bit)
libcap.so.2(LIBCAP_2.21)(64bit)
libcrypto.so.3()(64bit) >= set:qpdXyh
libjemalloc.so.2()(64bit) >= set:jgo00eJYaC870
libjson-c.so.5()(64bit) >= set:lhaJLNNHpDhhnQpG3JrrIq7k7gBMslQ
libnghttp2.so.14()(64bit) >= set:lk6bf0
rpmlib(PosttransFiletriggers)
service
/etc/rc.d/init.d/bind
/sbin/chkconfig
/usr/sbin/control-dump
/usr/sbin/groupadd
/usr/sbin/useradd
coreutils
/usr/sbin/control
/usr/sbin/control-restore
chkconfig
grep
service
sed
/usr/sbin/preun_service
libbind = 9.18.39-alt1:sisyphus+393737.100.1.1
rpmlib(PayloadIsLzma)
/lib64/ld-linux-x86-64.so.2
libidn2.so.0()(64bit) >= set:ifaF4MxNtNuGyt21
libidn2.so.0(IDN2_0.0.0)(64bit)
libkrb5.so.3()(64bit) >= set:nk6RMYKtexZFP7MfOcRD55Qc
libbind = 9.18.39-alt1:sisyphus+393737.100.1.1
rpmlib(PayloadIsLzma)
python3-module-charset-normalizer
python3-module-idna
python3-module-urllib3
/usr/lib/python3/site-packages
rpmlib(PayloadIsLzma)
```

==`rpm -qR` выводит требования пакета: другие пакеты, библиотеки, файлы и возможности. Большая `R` важна, регистр параметров различается==

## 3. Проверка и запуск служб

```bash
systemctl list-unit-files | grep -E
```

```text
'smb|nmb|samba|named|bind'
bind.service                                 disabled        disabled
nmb.service                                  disabled        disabled
samba-bgqd.service                           disabled        disabled
smb.service                                  disabled        disabled
systemd-hostnamed.service                    static          -
systemd-hostnamed.socket                     static          -
rpcbind.target                               static          -
```

```bash
systemctl status smb nmb bind samba-bgqd --no-pager
```

```text
○ smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)

○ nmb.service - Samba NMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/nmb.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:nmbd(8)
             man:samba(7)
             man:smb.conf(5)

○ bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; disabled; preset: disabled)
     Active: inactive (dead)

○ samba-bgqd.service - Samba Background Queue Daemon for printing-related jobs
     Loaded: loaded (/usr/lib/systemd/system/samba-bgqd.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:samba-bgqd(8)
             man:smb.conf(5)
```

```bash
sudo systemctl start bind
systemctl status bind --no-pager
```

```text
● bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; disabled; preset: disabled)
     Active: active (running) since Sat 2026-12-12 19:36:35 UTC; 27ms ago
 Invocation: 800e461f377b4db4aaece274c75e2fc6
    Process: 2388 ExecStartPre=/etc/init.d/bind rndc_keygen (code=exited, status=0/SUCCESS)
    Process: 2394 ExecStartPre=/usr/bin/named-checkconf $CHROOT -z /etc/named.conf (code=exited, status=0/SUCCESS)
    Process: 2396 ExecStart=/usr/sbin/named -u named $CHROOT $RETAIN_CAPS $EXTRAOPTIONS (code=exited, status=0/SUCCESS)
      Tasks: 4 (limit: 1728)
     Memory: 29.7M (peak: 30.3M)
        CPU: 117ms
     CGroup: /system.slice/bind.service
             └─2397 /usr/sbin/named -u named
```
При запуске автоматически сгенерировался ключ rndc и прошла проверка конфигурации. Запрос `dig @127.0.0.1 localhost` вернул статус NOERROR и адрес 127.0.0.1. В журнале были сообщения об отсутствии маршрута к внешним IPv6-адресам, но локальный запрос прошёл.

```bash
sudo systemctl enable bind
systemctl is-enabled bind
systemctl is-active bind
```

```text
Synchronizing state of bind.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable bind
Created symlink '/etc/systemd/system/multi-user.target.wants/bind.service' → '/usr/lib/systemd/system/bind.service'.
enabled
active
```

```bash
sudo systemctl start smb nmb
systemctl status smb nmb --no-pager
```

```text
● smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; disabled; preset: disabled)
     Active: active (running) since Sat 2026-12-12 19:37:24 UTC; 31ms ago
 Invocation: 52d3636b5dcf473d9614bf235c9bc42a
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)
   Main PID: 2510 (smbd)
     Status: "smbd: ready to serve connections..."
      Tasks: 3 (limit: 1728)
     Memory: 8.8M (peak: 9M)
        CPU: 87ms
     CGroup: /system.slice/smb.service
             ├─2510 /usr/sbin/smbd --foreground --no-process-group
             ├─2513 /usr/sbin/smbd --foreground --no-process-group
             └─2514 /usr/sbin/smbd --foreground --no-process-group

Dec 12 19:37:23 student-02 systemd[1]: Starting smb.service - Samba SMB Daemon...
Dec 12 19:37:24 student-02 systemd[1]: Started smb.service - Samba SMB Daemon.

● nmb.service - Samba NMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/nmb.service; disabled; preset: disabled)
     Active: active (running) since Sat 2026-12-12 19:37:23 UTC; 856ms ago
 Invocation: 239de4b7c9294bcfb373b0b9c1cc969a
       Docs: man:nmbd(8)
             man:samba(7)
             man:smb.conf(5)
   Main PID: 2508 (nmbd)
     Status: "nmbd: ready to serve connections..."
      Tasks: 1 (limit: 1728)
     Memory: 4.6M (peak: 4.9M)
        CPU: 50ms
     CGroup: /system.slice/nmb.service
             └─2508 /usr/sbin/nmbd --foreground --no-process-group

Dec 12 19:37:23 student-02 systemd[1]: Starting nmb.service - Samba NMB Daemon...
Dec 12 19:37:23 student-02 systemd[1]: Started nmb.service - Samba NMB Daemon.
```

```bash
sudo systemctl enable smb nmb
systemctl is-enabled smb nmb
```

```text
Synchronizing state of smb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smb
Synchronizing state of nmb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nmb
Created symlink '/etc/systemd/system/multi-user.target.wants/smb.service' → '/usr/lib/systemd/system/smb.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/nmb.service' → '/usr/lib/systemd/system/nmb.service'.
enabled
enabled
```

```bash
systemctl status samba-bgqd --no-pager
```

```text
○ samba-bgqd.service - Samba Background Queue Daemon for printing-related jobs
     Loaded: loaded (/usr/lib/systemd/system/samba-bgqd.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:samba-bgqd(8)
             man:smb.conf(5)
```
samba-bgqd не запускал, так как служба нужна для фоновых задач печати. У bind-utils и requests нет собственных служб.

```bash
systemctl is-active smb nmb bind
systemctl is-enabled smb nmb bind
```

```text
active
active
active
enabled
enabled
enabled
```

==`systemctl list-unit-files` показывает юниты и автозагрузку, `grep -E` фильтрует по нескольким шаблонам. `status` показывает состояние службы, `--no-pager` отключает просмотрщик. `start` запускает службу сейчас, `enable` добавляет в автозагрузку, `is-active` и `is-enabled` проверяют эти состояния отдельно. `samba-bgqd` связан с печатью и отдельно не запускался==

### 3.1. Можно ли запустить службу и добавить в автозагрузку одной командой?
Да, например `sudo systemctl enable --now bind`. Параметр `--now` позволяет сразу запустить службу.

==`systemctl enable --now имя` включает автозагрузку и сразу запускает службу; `--now` добавляет действие запуска==

## 4. Конфигурационные файлы

```text
[student@student-02 ~]$ rpm -qc samba
rpm -qc samba-common
rpm -qc bind
rpm -qc bind-utils
rpm -qc python3-module-requests
/etc/samba/smbusers
/etc/logrotate.d/samba
/etc/security/limits.d/90-samba.conf
/etc/sysconfig/samba
/etc/rc.d/init.d/bind
/etc/rndc.conf
/etc/sysconfig/bind
/var/lib/bind/etc/local.conf
/var/lib/bind/etc/named.conf
/var/lib/bind/etc/options.conf
/var/lib/bind/etc/rfc1912.conf
/var/lib/bind/etc/rfc1918.conf
/var/lib/bind/etc/rndc.conf
/var/lib/bind/etc/rndc.key
/var/lib/bind/zone/127.in-addr.arpa
/var/lib/bind/zone/empty
/var/lib/bind/zone/localdomain
/var/lib/bind/zone/localhost
```
Основной конфигурационный файл Samba - `/etc/samba/smb.conf`.

```text
[student@student-02 ~]$ sudo cat /etc/samba/smb.conf
# See smb.conf.example for a more detailed config file or
# read the smb.conf manpage.
# Run 'testparm' to verify the config is correct after
# you modified it.
#
# Note:
# SMB1 is disabled by default. This means clients without support for SMB2 or
# SMB3 are no longer able to connect to smbd (by default).

[global]
        workgroup = SAMBA
        security = user

        passdb backend = tdbsam

        printing = cups
        printcap name = cups
        load printers = yes
        cups options = raw

        # Install samba-usershares package for support
        include = /etc/samba/usershares.conf

[homes]
        comment = Home Directories
        valid users = %S, %D%w%S
        browseable = no
        read only = no
        inherit acls = yes

[printers]
        comment = All Printers
        path = /var/tmp
        printable = yes
        create mask = 0600
        browseable = no

[print$]
        comment = Printer Drivers
        path = /var/lib/samba/drivers
        write list = @printadmin root
        force group = @printadmin
        create mask = 0664
        directory mask = 0775
```
Конфигурация BIND: `/etc/named.conf`.

```text
// This is the primary configuration file for the BIND DNS server named.
//
// If you are just adding zones, please do that in /var/lib/bind/etc/bind/local.conf

include "/etc/bind/options.conf";
include "/etc/bind/rndc.conf";
include "/etc/bind/local.conf";
```
Фрагмент `/var/lib/bind/etc/options.conf`: сервер слушает локальные адреса IPv4 и IPv6.

```text
listen-on { 127.0.0.1; };
        listen-on-v6 { ::1; };
```

==`rpm -qc` показывает файлы, помеченные в RPM как конфигурационные; `cat` читает конфиг, `ls -l` показывает права и ссылки. `smb.conf`: `[global]` - общие настройки, `security = user` - вход по пользователю, `passdb backend` - база учетных записей, `valid users` - разрешенные пользователи, `read only` - режим записи. В BIND `include` подключает другие файлы, `listen-on`/`listen-on-v6` задают адреса IPv4/IPv6. Секрет rndc.key не выводим==

## 5. Информация о службе smb

### 5.1. Текущий статус

```bash
systemctl status smb --no-pager
sudo journalctl -u smb -n 10 --no-page
```

```text
ps -C smbd -o user,pid,comm
● smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; enabled; preset: disabled)
     Active: active (running) since Sat 2026-12-12 19:37:24 UTC; 46s ago
 Invocation: 52d3636b5dcf473d9614bf235c9bc42a
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)
   Main PID: 2510 (smbd)
     Status: "smbd: ready to serve connections..."
      Tasks: 3 (limit: 1728)
     Memory: 8.8M (peak: 9M)
        CPU: 88ms
     CGroup: /system.slice/smb.service
             ├─2510 /usr/sbin/smbd --foreground --no-process-group
             ├─2513 /usr/sbin/smbd --foreground --no-process-group
             └─2514 /usr/sbin/smbd --foreground --no-process-group

Dec 12 19:37:23 student-02 systemd[1]: Starting smb.service - Samba SMB Daemon...
Dec 12 19:37:24 student-02 systemd[1]: Started smb.service - Samba SMB Daemon.
```

==В выводе `status` Main PID - основной процесс, CGroup - процессы службы, Tasks/Memory/CPU - ресурсы; `active (running)` - служба работает==

### 5.2. Последние записи журнала
Вывод `sudo journalctl -u smb -n 10 --no-pager` из предыдущего блока команд:

```text
Dec 12 19:37:23 student-02 systemd[1]: Starting smb.service - Samba SMB Daemon...
Dec 12 19:37:24 student-02 systemd[1]: Started smb.service - Samba SMB Daemon.
```

==`journalctl -u smb` фильтрует журнал по юниту, `-n 10` выводит до десяти последних записей, `--no-pager` выводит их прямо в терминал==

### 5.3. Пользователь службы
Вывод `ps -C smbd -o user,pid,comm`:

```text
USER         PID COMMAND
root        2510 smbd
```
Основной процесс smbd работает от root.

==`ps -C smbd` выбирает процессы по имени, `-o user,pid,comm` задает колонки: пользователь, PID и имя команды. Здесь главный smbd работает от root==

