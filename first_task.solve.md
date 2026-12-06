# Первое самостоятельное задание с пары

**Выполнил:** Глушков Ярослав Алексеевич.

## Задание

1) Установить пакеты samba, bind, bind-utils и любой Python-модуль.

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

## Критерии приёмки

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

## Выполнение задания

### 1. Установка пакетов

Проверил наличие четырёх пакетов. В качестве Python-модуля выбрал requests. Пакеты samba и python3-module-requests уже были установлены. Через APT установил bind и bind-utils вместе с пятью зависимостями.

~~~console
[student@student-12 ~]$ rpm -q samba bind bind-utils python3-module-requests
samba-4.23.13-alt1.x86_64
package bind is not installed
package bind-utils is not installed
python3-module-requests-2.32.5-alt1.noarch
~~~

Фрагмент вывода установки и последующей проверки:

~~~console
[student@student-12 ~]$ sudo apt-get install bind bind-utils && rpm -q samba bind bind-utils python3-module-requests
Reading Package Lists... Done
Building Dependency Tree... Done
The following extra packages will be installed:
  bind-control  libbind  libjemalloc2  libnghttp2  libuv
The following NEW packages will be installed:
  bind  bind-control  bind-utils  libbind  libjemalloc2  libnghttp2  libuv
0 upgraded, 7 newly installed, 0 removed and 162 not upgraded.
Need to get 2128kB of archives.
After unpacking 6721kB of additional disk space will be used.
Do you want to continue? [Y/n] y
~~~

~~~text
6: bind-9.18.50-alt3.8c198236bc         ######################################################################### [ 86%]
7: bind-utils-9.18.50-alt3.8c198236bc   ######################################################################### [100%]
Done.
samba-4.23.13-alt1.x86_64
bind-9.18.50-alt3.8c198236bc.x86_64
bind-utils-9.18.50-alt3.8c198236bc.x86_64
python3-module-requests-2.32.5-alt1.noarch
~~~

### 2. Версии, файлы и зависимости пакетов

#### 2.1. Версии пакетов

Команда rpm -q из пункта 1 после установки вывела версии всех четырёх пакетов.

| Пакет | Версия и сборка | Архитектура |
| --- | --- | --- |
| samba | 4.23.13-alt1 | x86_64 |
| bind | 9.18.50-alt3.8c198236bc | x86_64 |
| bind-utils | 9.18.50-alt3.8c198236bc | x86_64 |
| python3-module-requests | 2.32.5-alt1 | noarch |

#### 2.2. Файлы пакетов

Одним циклом запросил списки файлов через rpm -ql, а зависимости через rpm -qR. Ниже блоки вывода сгруппированы по подпунктам. В списках есть как файлы, так и каталоги, принадлежащие пакетам.

~~~console
[student@student-12 ~]$ for pkg in samba bind bind-utils python3-module-requests; do printf '\n=== %s: файлы ===\n' "$pkg"; rpm -ql "$pkg"; printf '\n=== %s: зависимости ===\n' "$pkg"; rpm -qR "$pkg"; done
~~~

~~~text
=== samba: файлы ===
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
~~~

~~~text
=== bind: файлы ===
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
~~~

~~~text
=== bind-utils: файлы ===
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
~~~

~~~text
=== python3-module-requests: файлы ===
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
~~~

#### 2.3. Зависимости пакетов

Вывод rpm -qR содержит требования пакетов: имена других пакетов, пути, библиотеки и возможности RPM.

~~~text
=== samba: зависимости ===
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
~~~

~~~text
=== bind: зависимости ===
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
~~~

~~~text
=== bind-utils: зависимости ===
/lib64/ld-linux-x86-64.so.2
libidn2.so.0()(64bit) >= set:ifaF4MxNtNuGyt21
libidn2.so.0(IDN2_0.0.0)(64bit)
libkrb5.so.3()(64bit) >= set:nk6RMYKtexZFP7MfOcRD55Qc
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
rpmlib(PayloadIsLzma)
~~~

~~~text
=== python3-module-requests: зависимости ===
python3-module-charset-normalizer
python3-module-idna
python3-module-urllib3
/usr/lib/python3/site-packages
rpmlib(PayloadIsLzma)
~~~

### 3. Состояние, запуск и автозагрузка служб

В пакетах обнаружил bind.service, smb.service, nmb.service и samba-bgqd.service. У bind-utils и python3-module-requests собственных юнитов в списках файлов не было. Для этой проверки использовал DNS-службу bind и основную SMB-службу smb. Юниты nmb и samba-bgqd нужны для отдельных функций NetBIOS и обработки заданий печати.

До изменений bind была остановлена и отключена в автозагрузке. smb уже работала, но тоже была отключена в автозагрузке. Порт 53 использовал systemd-resolved на адресах 127.0.0.53 и 127.0.0.54. Ниже фрагменты вывода проверки.

~~~console
[student@student-12 ~]$ systemctl status bind.service smb.service nmb.service samba-bgqd.service --no-pager -l; sudo ss -lntup 'sport = :53'
○ bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; disabled; preset: disabled)
     Active: inactive (dead)
~~~

~~~text
● smb.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smb.service; disabled; preset: disabled)
     Active: active (running) since Sun 2026-12-06 16:40:50 UTC; 30min ago
~~~

~~~text
○ nmb.service - Samba NMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/nmb.service; disabled; preset: disabled)
     Active: inactive (dead)
~~~

~~~text
○ samba-bgqd.service - Samba Background Queue Daemon for printing-related jobs
     Loaded: loaded (/usr/lib/systemd/system/samba-bgqd.service; disabled; preset: disabled)
     Active: inactive (dead)
~~~

Перед запуском проверил адреса в настройках BIND. Для него были заданы свободные адреса 127.0.0.1 и ::1 на порту 53. Команда и результат проверки файла приведены в пункте 4.

#### 3.1. Запуск и включение автозагрузки одной командой

Да. Команда systemctl enable --now включает автозагрузку и одновременно запускает службу, если она остановлена. Запустил BIND и включил автозагрузку для обоих юнитов. Команды is-active и is-enabled вывели по одному ответу для bind.service и smb.service, в указанном порядке.

~~~console
[student@student-12 ~]$ sudo systemctl enable --now bind.service smb.service && systemctl is-active bind.service smb.service && systemctl is-enabled bind.service smb.service && sudo ss -lntup 'sport = :53'
Synchronizing state of bind.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable bind
Synchronizing state of smb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smb
Created symlink '/etc/systemd/system/multi-user.target.wants/bind.service' → '/usr/lib/systemd/system/bind.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/smb.service' → '/usr/lib/systemd/system/smb.service'.
active
active
enabled
enabled
Netid  State   Recv-Q  Send-Q     Local Address:Port     Peer Address:Port  Process
udp    UNCONN  0       0              127.0.0.1:53            0.0.0.0:*      users:(("named",pid=2618,fd=19))
udp    UNCONN  0       0             127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=546,fd=21))
udp    UNCONN  0       0          127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=546,fd=19))
udp    UNCONN  0       0                  [::1]:53               [::]:*      users:(("named",pid=2618,fd=21))
tcp    LISTEN  0       4096       127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=546,fd=20))
tcp    LISTEN  0       4096          127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=546,fd=22))
tcp    LISTEN  0       10             127.0.0.1:53            0.0.0.0:*      users:(("named",pid=2618,fd=20))
tcp    LISTEN  0       10                 [::1]:53               [::]:*      users:(("named",pid=2618,fd=22))
~~~

Установка пакета размещает файлы и регистрирует пакет в RPM. Запуск службы создаёт работающий процесс в текущей загрузке. Включение автозагрузки настраивает запуск службы при последующих загрузках.

### 4. Конфигурационные файлы пакетов

Команда rpm -qc показала файлы, помеченные в RPM как конфигурационные. В bind найдены named.conf, options.conf и другие файлы. У пакета samba в списке был smbusers. Принадлежность рабочего smb.conf проверил отдельно через rpm -qf. Этот файл входит в samba-common-client. Для bind-utils и python3-module-requests команда rpm -qc не вывела файлов.

~~~console
[student@student-12 ~]$ for pkg in samba bind bind-utils python3-module-requests; do printf '\n=== %s ===\n' "$pkg"; rpm -qc "$pkg"; done; printf '\n=== BIND ===\n'; sudo grep -nE '^[[:space:]]*(options[[:space:]]*\{|directory[[:space:]]|listen-on(-v6)?[[:space:]])' /var/lib/bind/etc/options.conf; printf '\n=== Samba ===\n'; rpm -qf /etc/samba/smb.conf; sudo grep -nE '^\[(global|lab-guest|lab-auth|lab-group|lab-course)\]|^[[:space:]]*(path|read only|guest ok)[[:space:]]*=' /etc/samba/smb.conf

=== samba ===
/etc/samba/smbusers

=== bind ===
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

=== bind-utils ===

=== python3-module-requests ===

=== BIND ===
1:options {
3:      directory "/etc/bind/zone";
16:     listen-on { 127.0.0.1; };
17:     listen-on-v6 { ::1; };

=== Samba ===
samba-common-client-4.23.13-alt1.noarch
10:[global]
29:     read only = no
34:     path = /var/tmp
41:     path = /var/lib/samba/drivers
47:[lab-guest]
48:        path = /srv/samba/lab-guest
49:        guest ok = yes
51:        read only = yes
53:[lab-auth]
54:        path = /srv/samba/lab-auth
55:        guest ok = no
57:        read only = no
59:[lab-group]
60:        path = /srv/samba/lab-group
61:        guest ok = no
63:        read only = no
69:[lab-course]
70:        path = /srv/samba/lab-courses/materials
71:        guest ok = no
73:        read only = yes
~~~

### 5. Проверка службы BIND

#### 5.1. Текущий статус

Проверил состояние bind.service. Статус active (running) подтверждает запуск, а enabled — включённую автозагрузку. Предварительная проверка named-checkconf завершилась успешно. Ниже фрагмент общего вывода команды.

~~~console
[student@student-12 ~]$ systemctl status bind.service --no-pager -l; sudo journalctl -b -u bind.service -n 12 --no-pager; ps -p "$(systemctl show -p MainPID --value bind.service)" -o pid,user,group,args
● bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; enabled; preset: disabled)
     Active: active (running) since Sun 2026-12-06 17:12:08 UTC; 46s ago
 Invocation: 4af7460a01a041dcbee199127afad202
    Process: 2609 ExecStartPre=/etc/init.d/bind rndc_keygen (code=exited, status=0/SUCCESS)
    Process: 2615 ExecStartPre=/usr/bin/named-checkconf $CHROOT -z /etc/named.conf (code=exited, status=0/SUCCESS)
    Process: 2617 ExecStart=/usr/sbin/named -u named $CHROOT $RETAIN_CAPS $EXTRAOPTIONS (code=exited, status=0/SUCCESS)
      Tasks: 5 (limit: 1728)
     Memory: 30M (peak: 30.2M)
        CPU: 113ms
     CGroup: /system.slice/bind.service
             └─2618 /usr/sbin/named -u named
~~~

#### 5.2. Последние записи журнала

Команда sudo journalctl -b -u bind.service -n 12 --no-pager вывела последние записи BIND за текущую загрузку. В журнале есть ошибки маршрутизации при обращении к внешним IPv6-адресам и сообщения об инициализации доверенных ключей DNSSEC. Служба при этом оставалась активной.

~~~text
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './DNSKEY/IN': 2001:500:2f::f#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './NS/IN': 2001:500:2f::f#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './DNSKEY/IN': 2001:500:2::c#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './NS/IN': 2001:500:2::c#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './DNSKEY/IN': 2001:7fd::1#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './NS/IN': 2001:7fd::1#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './DNSKEY/IN': 2001:7fe::53#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './NS/IN': 2001:7fe::53#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './DNSKEY/IN': 2001:503:c27::2:30#53
Dec 06 17:12:08 student-12 named[2618]: network unreachable resolving './DNSKEY/IN': 2001:500:2::c#53
Dec 06 17:12:08 student-12 named[2618]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 20326 is now trusted, waiving the normal 30-day waiting period.
Dec 06 17:12:08 student-12 named[2618]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 38696 is now trusted, waiving the normal 30-day waiting period.
~~~

#### 5.3. Пользователь процесса

Первый запрос через ps -p вернул ошибку process ID out of range, потому что systemctl show вернул MainPID=0. Нашёл процесс по имени. Вывод ps подтвердил, что процесс 2618 принадлежит пользователю и группе named.

~~~console
[student@student-12 ~]$ systemctl show bind.service -p Type -p GuessMainPID -p MainPID; ps -C named -o pid,user,group,args
Type=forking
GuessMainPID=no
MainPID=0
    PID USER     GROUP    COMMAND
   2618 named    named    /usr/sbin/named -u named
~~~
