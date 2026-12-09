## 1. Установка пакетов

Установлены пакеты `samba`, `bind`, `bind-utils` и Python-модуль `python3-module-requests`:

```bash
sudo apt-get install -y samba bind bind-utils python3-module-requests
```

`samba` уже был установлен, `bind`, `bind-utils` и `python3-module-requests` установлены/обновлены вместе с зависимостями `bind-control`, `libbind`, `libjemalloc2`, `libnghttp2`, `libuv`.

## 2. Информация об установленных пакетах

### 2.1. Версии пакетов

Использованная команда:

```bash
rpm -q samba bind bind-utils python3-module-requests
```

Полученный результат:

```text
samba-4.23.13-alt1.x86_64
bind-9.18.50-alt3.8c198236bc.x86_64
bind-utils-9.18.50-alt3.8c198236bc.x86_64
python3-module-requests-2.34.2-alt3.noarch
```

### 2.2. Список файлов, принадлежащих пакетам

Использованная команда:

```bash
for p in samba bind bind-utils python3-module-requests; do echo "=== $p (files) ==="; rpm -ql $p | head -n 15; done
```

Полученный результат:

```text
=== samba (files) ===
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
=== bind (files) ===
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
=== bind-utils (files) ===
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
=== python3-module-requests (files) ===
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
```

### 2.3. Зависимости пакетов

Использованная команда:

```bash
for p in samba bind bind-utils python3-module-requests; do echo "=== $p (requires) ==="; rpm -qR $p | head -n 10; done
```

Полученный результат:

```text
=== samba (requires) ===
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
=== bind (requires) ===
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
=== bind-utils (requires) ===
/lib64/ld-linux-x86-64.so.2
libidn2.so.0()(64bit) >= set:ifaF4MxNtNuGyt21
libidn2.so.0(IDN2_0.0.0)(64bit)
libkrb5.so.3()(64bit) >= set:nk6RMYKtexZFP7MfOcRD55Qc
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
rpmlib(PayloadIsLzma)
=== python3-module-requests (requires) ===
python3 >= 3.10
python3-module-charset-normalizer >= 2
python3-module-idna >= 2.5
python3-module-urllib3 >= 1.26
rpmlib(FileDigests) <= 4.6.0-1
/usr/lib/python3/site-packages
rpmlib(PayloadIsLzma)
```

## 3. Проверка служб, запуск и добавление в автозагрузку

### 3.1. Можно ли включить службу и добавить её в автозагрузку одной командой?

Да, для этого в `systemctl` используется ключ `--now`: `sudo systemctl enable --now <имя_службы>`.

### Статус служб до и после

`smb.service` уже была запущена и включена в автозагрузку, а `bind.service` была остановлена и отключена:

```bash
systemctl status bind.service --no-pager
sudo systemctl enable --now bind.service
systemctl is-active smb.service && systemctl is-enabled smb.service
```

Статус `bind.service` до запуска:

```text
○ bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; disabled; preset: disabled)
     Active: inactive (dead)
```

Включение автозапуска и запуск одной командой:

```text
Synchronizing state of bind.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable bind
Created symlink '/etc/systemd/system/multi-user.target.wants/bind.service' → '/usr/lib/systemd/system/bind.service'.
```

Подтверждение состояния `smb.service`:

```text
active
enabled
```

## 4. Конфигурационные файлы пакетов

Поиск конфигурационных файлов:

```bash
for p in samba bind bind-utils python3-module-requests; do echo "=== $p (configs) ==="; rpm -qc $p; done
```

```text
=== samba (configs) ===
/etc/samba/smbusers
=== bind (configs) ===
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
=== bind-utils (configs) ===
=== python3-module-requests (configs) ===
```

Фрагменты конфигурационных файлов:

1. `/etc/samba/smbusers`:

```bash
cat /etc/samba/smbusers
```

```text
# Unix_name = SMB_name1 SMB_name2 ...
root = administrator admin
nobody = guest pcguest smbguest
```

2. `/etc/named.conf`:

```bash
sudo head -n 20 /etc/named.conf
```

```text
// This is the primary configuration file for the BIND DNS server named.
//
// If you are just adding zones, please do that in /var/lib/bind/etc/bind/local.conf

include "/etc/bind/options.conf";
include "/etc/bind/rndc.conf";
include "/etc/bind/local.conf";
```

## 5. Подробная проверка службы `bind.service`

### 5.1. Текущий статус

```bash
systemctl status bind.service --no-pager
```

```text
● bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; enabled; preset: disabled)
     Active: active (running) since Wed 2026-12-09 18:57:39 UTC; 3s ago
 Invocation: bead6632551e4471ab57cdd8e611409a
    Process: 2890 ExecStartPre=/etc/init.d/bind rndc_keygen (code=exited, status=0/SUCCESS)
    Process: 2896 ExecStartPre=/usr/bin/named-checkconf $CHROOT -z /etc/named.conf (code=exited, status=0/SUCCESS)
    Process: 2898 ExecStart=/usr/sbin/named -u named $CHROOT $RETAIN_CAPS $EXTRAOPTIONS (code=exited, status=0/SUCCESS)
      Tasks: 4 (limit: 1728)
     Memory: 30M (peak: 30.2M)
        CPU: 133ms
     CGroup: /system.slice/bind.service
             └─2899 /usr/sbin/named -u named
```

### 5.2. Последние записи из журнала

```bash
sudo journalctl -u bind.service -n 10 --no-pager
```

```text
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './DNSKEY/IN': 2001:dc3::35#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './NS/IN': 2001:dc3::35#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './DNSKEY/IN': 2001:500:1::53#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './NS/IN': 2001:500:1::53#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './DNSKEY/IN': 2001:500:2d::d#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './NS/IN': 2001:500:2d::d#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './DNSKEY/IN': 2001:7fe::53#53
Dec 09 18:57:39 student-10 named[2899]: network unreachable resolving './NS/IN': 2001:7fe::53#53
Dec 09 18:57:39 student-10 named[2899]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 20326 is now trusted, waiving the normal 30-day waiting period.
Dec 09 18:57:39 student-10 named[2899]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 38696 is now trusted, waiving the normal 30-day waiting period.
```

### 5.3. Пользователь, под которым работает служба

```bash
ps -eo user,pid,comm | grep named
```

```text
named       2899 named
```

Служба `bind.service` работает от непривилегированного системного пользователя **`named`**.

## Различие между установкой пакета, запуском службы и включением автозапуска

- **Установка пакета** лишь копирует программы, библиотеки, конфиги и unit-файлы на диск; сама служба при этом ещё не запущена и обычно не добавлена в автозагрузку.
- **Запуск службы** запускает процесс службы **в текущей сессии**.
- **Включение автозапуска** создаёт символическую ссылку в каталоге target-юнита, чтобы служба автоматически стартовала **при каждой следующей загрузке ОС**.