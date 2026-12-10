# Первое самостоятельное задание с пары

1) Установить пакеты `samba`, `bind`, `bind-utils` и любой Python-модуль.

2) Для каждого установленного пакета вывести:
   2.1) версию;
   2.2) список файлов, принадлежащих пакету;
   2.3) зависимости пакета.

3) Проверить службы, относящиеся к установленным пакетам. Если нужная служба не запущена — запустить её и добавить в автозагрузку.
   3.1) Можно ли включить службу и добавить её в автозагрузку одной командой?

4) Найти и вывести конфигурационные файлы пакетов, у которых они есть.

5) Для одной из служб:
   5.1) показать её текущий статус;
   5.2) показать последние записи из журнала;
   5.3) определить, под каким пользователем она работает.

## Критерий приёмки

В отчёте должны быть:
- перечень установленных пакетов;
- команды и вывод, подтверждающие версии пакетов;
- команды и вывод со списком файлов, принадлежащих пакетам;
- команды и вывод с зависимостями пакетов;
- статус соответствующих служб до и после запуска;
- подтверждение включения служб в автозагрузку;
- путь и фрагмент конфигурационного файла хотя бы одной службы;
- фрагмент журнала выбранной службы;
- краткий вывод о различии между установкой пакета, запуском службы и включением автозапуска.

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

### 1. Исходное состояние и установка

На виртуальной машине уже был установлен модуль requests. Пакеты samba, bind и bind-utils отсутствовали.

```console
[student@student-21 ~]$ rpm -q samba bind bind-utils python3-module-requests
пакет samba не установлен
пакет bind не установлен
пакет bind-utils не установлен
python3-module-requests-2.32.5-alt1.noarch
```

Обновил индекс репозитория и установил три недостающих пакета.

```bash
sudo apt-get update
sudo apt-get install samba bind bind-utils
```

### 2. Проверка версий

```console
[student@student-21 ~]$ rpm -q samba bind bind-utils python3-module-requests
samba-4.23.13-alt1.x86_64
bind-9.18.50-alt3.8c198236bc.x86_64
bind-utils-9.18.50-alt3.8c198236bc.x86_64
python3-module-requests-2.32.5-alt1.noarch
```

### 3. Состав пакетов

Параметр -ql выводит список файлов пакета, -qR показывает зависимости, -qc выбирает конфигурационные файлы.

```bash
for p in samba bind bind-utils python3-module-requests; do
    echo "========== $p =========="
    echo "ФАЙЛЫ"
    rpm -ql "$p"
    echo "ЗАВИСИМОСТИ"
    rpm -qR "$p"
    echo "КОНФИГУРАЦИОННЫЕ ФАЙЛЫ"
    rpm -qc "$p"
done
```

### samba

<details>
<summary>Файлы, зависимости и конфигурация</summary>

```text
ФАЙЛЫ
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
/usr/share/doc/samba-4.23.13
/usr/share/doc/samba-4.23.13/COPYING
/usr/share/doc/samba-4.23.13/LDAP
/usr/share/doc/samba-4.23.13/LDAP/README
/usr/share/doc/samba-4.23.13/LDAP/get_next_oid
/usr/share/doc/samba-4.23.13/LDAP/ol-schema-migrate.pl
/usr/share/doc/samba-4.23.13/LDAP/samba-nds.schema
/usr/share/doc/samba-4.23.13/LDAP/samba-schema-FDS.ldif
/usr/share/doc/samba-4.23.13/LDAP/samba-schema-netscapeds5.x.README
/usr/share/doc/samba-4.23.13/LDAP/samba-schema.IBMSecureWay
/usr/share/doc/samba-4.23.13/LDAP/samba.ldif
/usr/share/doc/samba-4.23.13/LDAP/samba.schema
/usr/share/doc/samba-4.23.13/LDAP/samba.schema.at.IBM-DS
/usr/share/doc/samba-4.23.13/LDAP/samba.schema.oc.IBM-DS
/usr/share/doc/samba-4.23.13/README.downgrade
/usr/share/doc/samba-4.23.13/README.md
/usr/share/doc/samba-4.23.13/WHATSNEW\.txt
/usr/share/doc/samba-4.23.13/autofs
/usr/share/doc/samba-4.23.13/autofs/auto.smb
/usr/share/doc/samba-4.23.13/misc
/usr/share/doc/samba-4.23.13/misc/adssearch.pl
/usr/share/doc/samba-4.23.13/misc/check_multiple_LDAP_entries.pl
/usr/share/doc/samba-4.23.13/misc/cldap.pl
/usr/share/doc/samba-4.23.13/misc/extra_smbstatus
/usr/share/doc/samba-4.23.13/misc/wall.perl
/usr/share/doc/samba-4.23.13/printer-accounting
/usr/share/doc/samba-4.23.13/printer-accounting/README
/usr/share/doc/samba-4.23.13/printer-accounting/acct-all
/usr/share/doc/samba-4.23.13/printer-accounting/acct-sum
/usr/share/doc/samba-4.23.13/printer-accounting/hp5-redir
/usr/share/doc/samba-4.23.13/printer-accounting/lp-acct
/usr/share/doc/samba-4.23.13/printer-accounting/printcap
/usr/share/doc/samba-4.23.13/printing
/usr/share/doc/samba-4.23.13/printing/VampireDriversFunctions
/usr/share/doc/samba-4.23.13/printing/prtpub.c
/usr/share/doc/samba-4.23.13/printing/readme.prtpub
/usr/share/doc/samba-4.23.13/printing/smbprint.sysv
/var/lib/samba/drivers
ЗАВИСИМОСТИ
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
libtevent.so.0()(64bit) >= set:lg3zbkGQzCQjO2u7MamWvXFSrWMOgJ5zp8O5NKSBPC4Cq6VjlRVbScXfixQ
/usr/sbin/post_service
/usr/sbin/preun_service
samba-common = 4.23.13-alt1:sisyphus+408845.164.18.2
samba-dcerpc = 4.23.13-alt1:sisyphus+408845.164.18.2
samba-common = 4.23.13-alt1:sisyphus+408845.164.18.2
rpmlib(PayloadIsLzma)
КОНФИГУРАЦИОННЫЕ ФАЙЛЫ
/etc/samba/smbusers
```

</details>

### bind

<details>
<summary>Файлы, зависимости и конфигурация</summary>

```text
ФАЙЛЫ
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
/usr/share/doc/bind-9.18.50
/usr/share/doc/bind-9.18.50/README.ALT
/usr/share/doc/bind-9.18.50/README.md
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
ЗАВИСИМОСТИ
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
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
rpmlib(PayloadIsLzma)
КОНФИГУРАЦИОННЫЕ ФАЙЛЫ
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

</details>

### bind-utils

<details>
<summary>Файлы, зависимости и конфигурация</summary>

```text
ФАЙЛЫ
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
ЗАВИСИМОСТИ
/lib64/ld-linux-x86-64.so.2
libidn2.so.0()(64bit) >= set:ifaF4MxNtNuGyt21
libidn2.so.0(IDN2_0.0.0)(64bit)
libkrb5.so.3()(64bit) >= set:nk6RMYKtexZFP7MfOcRD55Qc
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
rpmlib(PayloadIsLzma)
КОНФИГУРАЦИОННЫЕ ФАЙЛЫ
```

</details>

### python3-module-requests

<details>
<summary>Файлы, зависимости и конфигурация</summary>

```text
ФАЙЛЫ
/usr/lib/python3/site-packages/requests
/usr/lib/python3/site-packages/requests-2.32.5.dist-info
/usr/lib/python3/site-packages/requests-2.32.5.dist-info/METADATA
/usr/lib/python3/site-packages/requests/\_\_init\_\_.py
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_\_init\_\_.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_\_init\_\_.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_\_init\_\_.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_\_version\_\_.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_\_version\_\_.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_\_version\_\_.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_internal_utils.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_internal_utils.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/\_internal_utils.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/adapters.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/adapters.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/adapters.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/api.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/api.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/api.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/auth.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/auth.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/auth.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/certs.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/certs.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/certs.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/compat.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/compat.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/compat.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/cookies.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/cookies.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/cookies.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/exceptions.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/exceptions.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/exceptions.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/help.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/help.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/help.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/hooks.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/hooks.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/hooks.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/models.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/models.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/models.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/packages.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/packages.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/packages.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/sessions.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/sessions.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/sessions.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/status_codes.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/status_codes.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/status_codes.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/structures.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/structures.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/structures.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/utils.cpython-312.opt-1.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/utils.cpython-312.opt-2.pyc
/usr/lib/python3/site-packages/requests/\_\_pycache\_\_/utils.cpython-312.pyc
/usr/lib/python3/site-packages/requests/\_\_version\_\_.py
/usr/lib/python3/site-packages/requests/\_internal_utils.py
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
ЗАВИСИМОСТИ
python3-module-charset-normalizer
python3-module-idna
python3-module-urllib3
/usr/lib/python3/site-packages
rpmlib(PayloadIsLzma)
КОНФИГУРАЦИОННЫЕ ФАЙЛЫ
```

</details>

### 4. Исходное состояние служб

```bash
systemctl list-unit-files --no-pager | grep -E 'smb|nmb|named|bind|samba'
systemctl status smb named --no-pager
```

```text
bind.service                                 disabled        disabled
nmb.service                                  disabled        disabled
samba-bgqd.service                           disabled        disabled
smb.service                                  disabled        disabled
systemd-hostnamed.service                    static          -
systemd-hostnamed.socket                     static          -
rpcbind.target                               static          -
○ smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)
Unit named.service could not be found.
```

Служба smb.service была остановлена, автозапуск отключён. В ALT Linux для BIND зарегистрирован юнит bind.service. Запрос `named.service` вернул ошибку. Поэтому BIND проверил через `bind.service`.

### 5. Настройки и запуск

До запуска обе службы имели состояние inactive и были отключены в автозагрузке. В конфигурации Samba указан режим security = user. В основном файле BIND подключаются дополнительные файлы настроек.

```console
$ systemctl status smb bind nmb samba-bgqd --no-pager -l
○ smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)

○ bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; disabled; preset: disabled)
     Active: inactive (dead)

○ nmb.service - Samba NMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/nmb.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:nmbd(8)
             man:samba(7)
             man:smb.conf(5)

○ samba-bgqd.service - Samba Background Queue Daemon for printing-related jobs
     Loaded: loaded (/usr/lib/systemd/system/samba-bgqd.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:samba-bgqd(8)
             man:smb.conf(5)
$ systemctl is-enabled smb bind
disabled
disabled
$ sudo ls -l /etc/samba/smb.conf /etc/named.conf
lrwxrwxrwx 1 root root  15 окт 26 13:39 /etc/named.conf -> bind/named.conf
-rw-r--r-- 1 root root 940 ноя 11 02:56 /etc/samba/smb.conf
$ sudo grep -E '^[[:space:]]*(include|options|zone|directory)' /etc/named.conf | head -15
include "/etc/bind/options.conf";
include "/etc/bind/rndc.conf";
include "/etc/bind/local.conf";
$ sudo grep -Ei '^[[:space:]]*(\[|workgroup|security|server string|log file|printing|path)' /etc/samba/smb.conf | head -15
[global]
	workgroup = SAMBA
	security = user
	printing = cups
[homes]
[printers]
	path = /var/tmp
[print$]
```

Запустил основные службы BIND и Samba и включил автозапуск каждой из них. После штатного запуска BIND команда named-checkconf завершилась успешно. Ниже приведены фрагменты вывода.

```console
$ sudo systemctl start bind
$ sudo systemctl enable bind
Synchronizing state of bind.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable bind
Created symlink '/etc/systemd/system/multi-user.target.wants/bind.service' → '/usr/lib/systemd/system/bind.service'.
$ systemctl is-enabled bind
enabled
$ systemctl status bind --no-pager -l
● bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; enabled; preset: disabled)
     Active: active (running) since Thu 2026-12-10 15:09:17 UTC; 1s ago
 Invocation: 0d1159849ae34e069128581f077f95c4
      Tasks: 4 (limit: 1728)
     Memory: 30M (peak: 30.3M)
        CPU: 143ms
     CGroup: /system.slice/bind.service
             └─39896 /usr/sbin/named -u named

дек 10 15:09:17 student-21 named[39896]: network unreachable resolving './DNSKEY/IN': 2001:7fd::1#53
$ sudo systemctl start smb
$ sudo systemctl enable smb
Synchronizing state of smb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smb
Created symlink '/etc/systemd/system/multi-user.target.wants/smb.service' → '/usr/lib/systemd/system/smb.service'.
$ systemctl is-enabled smb
enabled
$ systemctl status smb --no-pager -l
● smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; enabled; preset: disabled)
     Active: active (running) since Thu 2026-12-10 15:09:19 UTC; 1s ago
 Invocation: bb647d39add54726977b46cac1bd89f6
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)
   Main PID: 39998 (smbd)
     Status: "smbd: ready to serve connections..."
      Tasks: 3 (limit: 1728)
     Memory: 10.6M (peak: 10.9M)
        CPU: 114ms
     CGroup: /system.slice/smb.service
             ├─39998 /usr/sbin/smbd --foreground --no-process-group
             ├─40001 /usr/sbin/smbd --foreground --no-process-group
             └─40002 /usr/sbin/smbd --foreground --no-process-group

дек 10 15:09:18 student-21 systemd[1]: Starting smb.service - Samba SMB Daemon...
дек 10 15:09:19 student-21 systemd[1]: Started smb.service - Samba SMB Daemon.
$ sudo journalctl -u smb --no-pager -n 16
дек 10 15:09:18 student-21 systemd[1]: Starting smb.service - Samba SMB Daemon...
дек 10 15:09:19 student-21 systemd[1]: Started smb.service - Samba SMB Daemon.
$ sudo named-checkconf /etc/named.conf
$ echo 'BIND OK'
BIND OK
$ ps -C smbd,named -o user,pid,comm
USER         PID COMMAND
named      39896 named
root       39998 smbd
```

### Вывод

Обе службы перешли в active (running) и enabled. Процесс named с PID 39896 работает от пользователя named, главный процесс smbd с PID 39998 — от root. В журнале BIND были сообщения о недоступности внешних IPv6-адресов.

Установка добавляет программу и её файлы. Для немедленного запуска службы подходит `systemctl start`, для запуска при загрузке — `systemctl enable`. Если нужны оба действия, их можно объединить командой `systemctl enable --now`.
