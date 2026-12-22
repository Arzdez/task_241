# Брандт Егор, 241 группа

## Первое самостоятельное задание с пары

1. Установить пакеты `samba`, `bind`, `bind-utils` и любой Python-модуль.
2. Для каждого установленного пакета вывести:
   - 2.1) версию;
   - 2.2) список файлов, принадлежащих пакету;
   - 2.3) зависимости пакета.
3. Проверить службы, относящиеся к установленным пакетам. Если нужная служба не запущена — запустить её и добавить в автозагрузку.
   - 3.1) Можно ли включить службу и добавить её в автозагрузку одной командой?
4. Найти и вывести конфигурационные файлы пакетов, у которых они есть.
5. Для одной из служб:
   - 5.1) показать её текущий статус;
   - 5.2) показать последние записи из журнала;
   - 5.3) определить, под каким пользователем она работает.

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

## Выполнение

### 1. Установка пакетов

Для работы выбрал модуль Python `requests`. Сначала проверил, какие пакеты уже есть на виртуальной машине.

```bash
hostname
rpm -q samba bind bind-utils python3-module-requests
```

```text
student-08
samba-4.23.13-alt1.x86_64
пакет bind не установлен
пакет bind-utils не установлен
python3-module-requests-2.32.5-alt1.noarch
```

На student-08 уже были установлены Samba и requests версии 2.32.5. Пакеты bind и bind-utils отсутствовали.

```bash
systemctl is-active smb nmb bind
systemctl is-enabled smb nmb bind
```

```text
active
inactive
inactive
enabled
disabled
not-found
```

В каждом блоке строки идут в порядке smb, nmb, bind. До установки работала только smb. Ответ `not-found` для bind означает, что systemd ещё не нашёл эту службу.

```bash
sudo apt-get update
sudo apt-get install samba bind bind-utils python3-module-requests
```

```text
Последняя версия samba уже установлена.
Следующие дополнительные пакеты будут установлены:
bind-control  libbind  libjemalloc2  libnghttp2  libuv
Следующие пакеты будут ОБНОВЛЕНЫ:
python3-module-requests
Следующие НОВЫЕ пакеты будут установлены:
bind  bind-control  bind-utils  libbind  libjemalloc2  libnghttp2  libuv
1 будет обновлено, 7 новых установлено, 0 пакетов будет удалено и 170 не будет обновлено.
Необходимо получить 2288kB архивов.
После распаковки потребуется дополнительно 6997kB дискового пространства.
```

Привёл фрагмент вывода пакетного менеджера. Вместе с bind и bind-utils установились пять дополнительных пакетов. Samba осталась прежней версии, а requests обновился.

### 2.1. Версии пакетов

```bash
rpm -q samba bind bind-utils python3-module-requests
python3 -c "import requests; print(requests.__version__)"
```

```text
samba-4.23.13-alt1.x86_64
bind-9.18.50-alt3.8c198236bc.x86_64
bind-utils-9.18.50-alt3.8c198236bc.x86_64
python3-module-requests-2.34.2-alt3.noarch
2.34.2
```

Команда `rpm -q` показала установленные версии и сборки. Последняя строка — версия requests, которую вывел Python после успешного импорта.

### 2.2–2.3. Файлы и зависимости

Ключ `-ql` выводит пути, принадлежащие пакету, включая каталоги. Ключ `-qR` показывает требования пакета. В них встречаются имена других пакетов, библиотеки, пути к программам и ограничения версий.

#### samba

```bash
rpm -ql samba
```

<details>
<summary>Файлы и каталоги samba · 92 строк</summary>

```text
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
/usr/share/doc/samba-4.23.13/WHATSNEW.txt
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
```

</details>

```bash
rpm -qR samba
```

<details>
<summary>Зависимости samba · 25 строк</summary>

```text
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
```

</details>

#### bind

```bash
rpm -ql bind
```

<details>
<summary>Файлы и каталоги bind · 91 строк</summary>

```text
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
```

</details>

```bash
rpm -qR bind
```

<details>
<summary>Зависимости bind · 42 строк</summary>

```text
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
```

</details>

#### bind-utils

```bash
rpm -ql bind-utils
```

<details>
<summary>Файлы и каталоги bind-utils · 12 строк</summary>

```text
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
```

</details>

```bash
rpm -qR bind-utils
```

<details>
<summary>Зависимости bind-utils · 6 строк</summary>

```text
/lib64/ld-linux-x86-64.so.2
libidn2.so.0()(64bit) >= set:ifaF4MxNtNuGyt21
libidn2.so.0(IDN2_0.0.0)(64bit)
libkrb5.so.3()(64bit) >= set:nk6RMYKtexZFP7MfOcRD55Qc
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
rpmlib(PayloadIsLzma)
```

</details>

#### python3-module-requests

```bash
rpm -ql python3-module-requests
```

<details>
<summary>Файлы и каталоги python3-module-requests · 81 строк</summary>

```text
/usr/lib/python3/site-packages/requests
/usr/lib/python3/site-packages/requests-2.34.2.dist-info
/usr/lib/python3/site-packages/requests-2.34.2.dist-info/METADATA
/usr/lib/python3/site-packages/requests/__init__.py
/usr/lib/python3/site-packages/requests/__pycache__
/usr/lib/python3/site-packages/requests/__pycache__/__init__.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__init__.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__init__.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__version__.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__version__.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/__version__.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_internal_utils.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_internal_utils.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_internal_utils.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_types.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_types.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/_types.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/adapters.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/adapters.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/adapters.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/api.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/api.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/api.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/auth.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/auth.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/auth.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/certs.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/certs.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/certs.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/compat.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/compat.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/compat.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/cookies.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/cookies.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/cookies.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/exceptions.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/exceptions.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/exceptions.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/help.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/help.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/help.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/hooks.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/hooks.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/hooks.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/models.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/models.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/models.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/packages.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/packages.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/packages.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/sessions.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/sessions.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/sessions.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/status_codes.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/status_codes.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/status_codes.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/structures.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/structures.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/structures.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__pycache__/utils.cpython-314.opt-1.pyc
/usr/lib/python3/site-packages/requests/__pycache__/utils.cpython-314.opt-2.pyc
/usr/lib/python3/site-packages/requests/__pycache__/utils.cpython-314.pyc
/usr/lib/python3/site-packages/requests/__version__.py
/usr/lib/python3/site-packages/requests/_internal_utils.py
/usr/lib/python3/site-packages/requests/_types.py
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
/usr/lib/python3/site-packages/requests/py.typed
/usr/lib/python3/site-packages/requests/sessions.py
/usr/lib/python3/site-packages/requests/status_codes.py
/usr/lib/python3/site-packages/requests/structures.py
/usr/lib/python3/site-packages/requests/utils.py
```

</details>

```bash
rpm -qR python3-module-requests
```

<details>
<summary>Зависимости python3-module-requests · 7 строк</summary>

```text
python3 >= 3.10
python3-module-charset-normalizer >= 2
python3-module-idna >= 2.5
python3-module-urllib3 >= 1.26
rpmlib(FileDigests) <= 4.6.0-1
/usr/lib/python3/site-packages
rpmlib(PayloadIsLzma)
```

</details>

### 3. Проверка служб

Для Samba проверил службы smb и nmb. Первая отвечает за доступ к общим ресурсам, вторая — за работу с именами NetBIOS. Для DNS-сервера проверил bind. Набор утилит bind-utils и библиотека requests не требуют запуска отдельных служб.

```bash
systemctl list-unit-files --no-pager | grep -E "^(smb|nmb|bind|named|samba)\."
systemctl is-active smb nmb bind
systemctl is-enabled smb nmb bind
sudo ss -luntp "sport = :53"
```

```text
bind.service                                 disabled        disabled
nmb.service                                  disabled        disabled
smb.service                                  enabled         disabled
active
inactive
inactive
enabled
disabled
disabled
Netid  State   Recv-Q  Send-Q     Local Address:Port     Peer Address:Port  Process
udp    UNCONN  0       0             127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=21))
udp    UNCONN  0       0          127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=19))
tcp    LISTEN  0       4096          127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=22))
tcp    LISTEN  0       4096       127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=20))
```

После установки служба bind появилась в системе, но ещё не была запущена. На порту 53 уже работал systemd-resolved. Для сравнения сохранил адреса его сокетов.

### 3.1. Запуск и добавление в автозагрузку

Да, оба действия можно выполнить одной командой. В `systemctl enable --now` действие enable включает автозагрузку, а параметр --now запускает службу сразу.

```bash
sudo systemctl enable --now smb
sudo systemctl enable --now nmb
sudo systemctl enable --now bind
```

```text
Synchronizing state of smb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smb
Synchronizing state of nmb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nmb
Created symlink '/etc/systemd/system/multi-user.target.wants/nmb.service' → '/usr/lib/systemd/system/nmb.service'.
Synchronizing state of bind.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable bind
Created symlink '/etc/systemd/system/multi-user.target.wants/bind.service' → '/usr/lib/systemd/system/bind.service'.
```

```bash
systemctl is-active smb nmb bind
systemctl is-enabled smb nmb bind
sudo ss -luntp "sport = :53"
```

```text
active
active
active
enabled
enabled
enabled
Netid  State   Recv-Q  Send-Q     Local Address:Port     Peer Address:Port  Process
udp    UNCONN  0       0              127.0.0.1:53            0.0.0.0:*      users:(("named",pid=3818,fd=19))
udp    UNCONN  0       0             127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=21))
udp    UNCONN  0       0          127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=19))
udp    UNCONN  0       0                  [::1]:53               [::]:*      users:(("named",pid=3818,fd=21))
tcp    LISTEN  0       10             127.0.0.1:53            0.0.0.0:*      users:(("named",pid=3818,fd=20))
tcp    LISTEN  0       4096          127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=22))
tcp    LISTEN  0       4096       127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=20))
tcp    LISTEN  0       10                 [::1]:53               [::]:*      users:(("named",pid=3818,fd=22))
```

| Служба | До запуска | Автозагрузка до | После запуска | Автозагрузка после |
| --- | --- | --- | --- | --- |
| smb | active | enabled | active | enabled |
| nmb | inactive | disabled | active | enabled |
| bind | inactive | disabled | active | enabled |

Служба smb уже работала. У nmb и bind изменились оба состояния. В выводе `ss` видно, что процесс named занял порт 53 на адресах `127.0.0.1` и `::1`. Процесс systemd-resolved продолжил использовать `127.0.0.53` и `127.0.0.54`. Конфликта при запуске не возникло.

### 4. Конфигурационные файлы

Командой `rpm -qc` проверил, какие файлы RPM отмечает как конфигурационные для каждого пакета.

```bash
rpm -qc samba
rpm -qc bind
rpm -qc bind-utils
rpm -qc python3-module-requests
```

```text
/etc/samba/smbusers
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

Для samba выведен путь `/etc/samba/smbusers`. Следующие строки относятся к bind. Для bind-utils и python3-module-requests команда не вывела путей.

```bash
ls -l /etc/named.conf /etc/samba/smb.conf
rpm -qf /etc/named.conf /etc/samba/smb.conf
sudo grep "^[[:space:]]*include" /etc/named.conf
sudo grep "^\[" /etc/samba/smb.conf
```

```text
lrwxrwxrwx 1 root root   15 окт 26 13:39 /etc/named.conf -> bind/named.conf
-rw-r--r-- 1 root root 1063 дек 22 21:51 /etc/samba/smb.conf
bind-9.18.50-alt3.8c198236bc.x86_64
samba-common-client-4.23.13-alt1.noarch
include "/etc/bind/options.conf";
include "/etc/bind/rndc.conf";
include "/etc/bind/local.conf";
[global]
[homes]
[printers]
[print$]
[public]
```

По выводу `rpm -qf` основной файл Samba `/etc/samba/smb.conf` принадлежит пакету samba-common-client. Поэтому в выдаче `rpm -qc samba` его не было. В конфигурации виден раздел общей папки `[public]`.

Файл `/etc/named.conf` — символическая ссылка на `bind/named.conf`. В нём три директивы include, которые подключают параметры сервера, настройки управления и локальные зоны.

### 5.1. Состояние службы bind

```bash
systemctl status bind --no-pager -l
```

```text
● bind.service - Berkeley Internet Name Domain (DNS)
Loaded: loaded (/usr/lib/systemd/system/bind.service; enabled; preset: disabled)
Active: active (running) since Tue 2026-12-22 22:31:21 UTC; 1min 0s ago
Invocation: b561e99d4afb4f0eb2332b1a76470ca9
Process: 3809 ExecStartPre=/etc/init.d/bind rndc_keygen (code=exited, status=0/SUCCESS)
Process: 3815 ExecStartPre=/usr/bin/named-checkconf $CHROOT -z /etc/named.conf (code=exited, status=0/SUCCESS)
Process: 3817 ExecStart=/usr/sbin/named -u named $CHROOT $RETAIN_CAPS $EXTRAOPTIONS (code=exited, status=0/SUCCESS)
Tasks: 5 (limit: 1728)
Memory: 27.8M (peak: 31.1M)
CPU: 125ms
CGroup: /system.slice/bind.service
└─3818 /usr/sbin/named -u named
```

Привёл начало вывода status. Служба находится в состоянии `active (running)`. Проверка конфигурации named-checkconf завершилась с кодом 0. В строке Loaded указано enabled, а preset: disabled описывает настройку по умолчанию.

### 5.2. Последние записи журнала

```bash
sudo journalctl -u bind -n 15 --no-pager
```

```text
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './NS/IN': 2001:503:c27::2:30#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2001:500:2f::f#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './NS/IN': 2001:500:2f::f#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2001:500:1::53#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './NS/IN': 2001:500:1::53#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2001:503:ba3e::2:30#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './NS/IN': 2001:503:ba3e::2:30#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2801:1b8:10::b#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './NS/IN': 2801:1b8:10::b#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2001:503:c27::2:30#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2001:7fd::1#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2001:500:12::d0d#53
дек 22 22:31:21 student-08 named[3818]: network unreachable resolving './DNSKEY/IN': 2801:1b8:10::b#53
дек 22 22:31:21 student-08 named[3818]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 20326 is now trusted, waiving the normal 30-day waiting period.
дек 22 22:31:21 student-08 named[3818]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 38696 is now trusted, waiving the normal 30-day waiting period.
```

В журнале есть сообщения `network unreachable` при обращении к внешним IPv6-адресам за записями NS и DNSKEY корневой зоны. В момент запросов эти адреса были недоступны. Служба при этом продолжала работать. В последних строках зафиксировано начало автоматического управления ключами доверия. По одному статусу службы нельзя определить, успешно ли она разрешает внешние имена.

### 5.3. Пользователь процесса

```bash
ps -o user,pid,ppid,comm -C named
```

```text
USER         PID    PPID COMMAND
named       3818       1 named
```

В столбце USER указан пользователь **named**. PID 3818 совпадает с номером процесса в статусе службы и записях журнала.

## Вывод

После установки bind файлы DNS-сервера уже были на диске, а служба оставалась в состоянии inactive. Запуск службы создал работающий процесс named. Включение автозагрузки настроило запуск службы при старте системы. Командой `systemctl enable --now` я выполнил оба действия для nmb и bind. В конце работы все три проверенные службы имели состояния active и enabled.
