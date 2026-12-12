# Рассохацкий Вадим 241 группа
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

# Отчёт по практической работе: первое самостоятельное задание
---

## 1. Установка пакетов `samba`, `bind`, `bind-utils` и Python-модуля

Сначала проверяем, какие из пакетов уже установлены и какие версии доступны в репозитории. В качестве Python-модуля выбран `python3-module-requests` (HTTP-библиотека):

```bash
rpm -q samba bind bind-utils
apt-cache search python3-module-requests
```

```text
[student@student-25 ~]$ rpm -q samba bind bind-utils
samba-4.23.13-alt1.x86_64
пакет bind не установлен
пакет bind-utils не установлен
[student@student-25 ~]$ apt-cache search python3-module-requests
python3-module-requests+socks - Extra "socks" for python3-module-requests
python3-module-requests - HTTP library, written in Python, for human beings
python3-module-requests-cache - Persistent cache for requests library
python3-module-requests-credssp - An authentication handler for using CredSSP with Python Requests
python3-module-requests-facebook - A Python Library to interface with Facebook Graph API
python3-module-requests-file - Local filesystem access for Requests module
python3-module-requests-gssapi - A GSSAPI/SPNEGO authentication handler for python-requests
python3-module-requests-hawk - Hawk authentication strategy for the requests python library
python3-module-requests-kerberos - A Kerberos authentication handler for python-requests
python3-module-requests-mock - Mock out responses from the requests package
python3-module-requests-ntlm - NTLM authentication support for Requests
python3-module-requests-oauthlib - OAuthlib authentication support for Requests
python3-module-requests-ratelimiter - Easy rate-limiting for python requests
python3-module-requests-unixsocket2 - Use requests to talk HTTP via a UNIX domain socket
python3-module-requests-wsgi-adapter - WSGI Transport Adapter for Requests
python3-module-requests_toolbelt - A toolbelt of useful classes and functions to be used with python-module-requests
python3-module-requestsexceptions - Import exceptions from potentially bundled packages in requests
```

Устанавливаем недостающие пакеты. Менеджер сам подтянет зависимости:

```bash
sudo apt-get install -y samba bind bind-utils python3-module-requests
```

```text
[student@student-25 ~]$ sudo apt-get install -y samba bind bind-utils python3-module-requests
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
Последняя версия samba уже установлена.
Следующие дополнительные пакеты будут установлены:
  bind-control  libbind  libcrypto3  libjemalloc2  libnghttp2  libssl3  libuv
Следующие пакеты будут ОБНОВЛЕНЫ:
  libcrypto3  libssl3  python3-module-requests
Следующие НОВЫЕ пакеты будут установлены:
  bind  bind-control  bind-utils  libbind  libjemalloc2  libnghttp2  libuv
3 будет обновлено, 7 новых установлено, 0 пакетов будет удалено и 174 не будет обновлено.
Необходимо получить 4713kB архивов.
После распаковки потребуется дополнительно 7853kB дискового пространства.
Получено: 1 http://ftp.altlinux.org Sisyphus/noarch/classic bind-control 1.3-alt1:sisyphus+252433.440.3.1@1591341818 [3431B]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic libssl3 3.5.9-alt1:sisyphus+438842.100.1.1@1793182941 [389kB]
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64/classic libcrypto3 3.5.9-alt1:sisyphus+438842.100.1.1@1793182941 [2041kB]
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64/classic libjemalloc2 5.4.0-alt1:sisyphus+434807.100.1.1@1790696435 [191kB]
Получено: 5 http://ftp.altlinux.org Sisyphus/x86_64/classic libnghttp2 1.70.0-alt1:sisyphus+428572.100.1.1@1786002363 [63,7kB]
Получено: 6 http://ftp.altlinux.org Sisyphus/x86_64/classic libuv 1.53.0-alt1:sisyphus+435668.40.3.1@1791320248 [80,6kB]
Получено: 7 http://ftp.altlinux.org Sisyphus/x86_64/classic libbind 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1@1793022303 [1202kB]
Получено: 8 http://ftp.altlinux.org Sisyphus/x86_64/classic bind-utils 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1@1793022303 [186kB]
Получено: 9 http://ftp.altlinux.org Sisyphus/noarch/classic python3-module-requests 2.34.2-alt3:sisyphus+442000.4400.16.1@1796026017 [160kB]
Получено: 10 http://ftp.altlinux.org Sisyphus/x86_64/classic bind 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1@1793022303 [396kB]
Получено 4713kB за 0s (6735kB/s).
Совершаем изменения...
Подготовка...                           ####################################################### [100%]
Обновление / установка...
 1: libcrypto3-3.5.9-alt1               ####################################################### [  8%]
 2: libnghttp2-1.70.0-alt1              ####################################################### [ 15%]
 3: libjemalloc2-5.4.0-alt1             ####################################################### [ 23%]
 4: libssl3-3.5.9-alt1                  ####################################################### [ 31%]
 5: libuv-1.53.0-alt1                   ####################################################### [ 38%]
 6: libbind-9.18.50-alt3.8c198236bc     ####################################################### [ 46%]
 7: bind-control-1.3-alt1               ####################################################### [ 54%]
 8: bind-9.18.50-alt3.8c198236bc        ####################################################### [ 62%]
 9: bind-utils-9.18.50-alt3.8c198236bc  ####################################################### [ 69%]
10: python3-module-requests-2.34.2-alt3 ####################################################### [ 77%]
Очистка / удаление... 
11: libssl3-3.3.3-alt1                  ####################################################### [ 85%]
12: libcrypto3-3.3.3-alt1               ####################################################### [ 92%]
13: python3-module-requests-2.32.5-alt1 ####################################################### [100%]
Завершено.
```
**Пояснение:** `samba` уже была установлена в работе «Шарим» (менеджер сообщил «Последняя версия samba уже установлена»). Python-модуль `python3-module-requests` тоже уже стоял (версия 2.32.5) и был обновлён до 2.34.2, а `libssl3` и `libcrypto3` обновились как его зависимости. Новыми поставлены `bind`, `bind-utils` и их зависимости (`libbind`, `bind-control`, `libuv`, `libjemalloc2`, `libnghttp2`).

Проверяем результат:

```bash
rpm -q samba bind bind-utils python3-module-requests
```

```text
[student@student-25 ~]$ rpm -q samba bind bind-utils python3-module-requests
samba-4.23.13-alt1.x86_64
bind-9.18.50-alt3.8c198236bc.x86_64
bind-utils-9.18.50-alt3.8c198236bc.x86_64
python3-module-requests-2.34.2-alt3.noarch
```

**Перечень пакетов:**

| Пакет | Назначение |
|-------|------------|
| `samba` | файловый сервер SMB/CIFS (был установлен ранее) |
| `bind` | DNS-сервер `named` |
| `bind-utils` | клиентские утилиты для работы с DNS (`dig`, `host`, `nslookup`) |
| `python3-module-requests` | Python-библиотека для HTTP-запросов |

## 2. Версия, файлы и зависимости пакетов

### 2.1. Версии пакетов

```bash
rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' samba bind bind-utils python3-module-requests
```

```text
[student@student-25 ~]$ rpm -q --qf '%{NAME} %{VERSION}-%{RELEASE}\n' samba bind bind-utils python3-module-requests
samba 4.23.13-alt1
bind 9.18.50-alt3.8c198236bc
bind-utils 9.18.50-alt3.8c198236bc
python3-module-requests 2.34.2-alt3
```

### 2.2. Список файлов, принадлежащих пакетам

Для каждого пакета выводим количество файлов и первые 15 строк списка (полный список слишком длинный):

```bash
for p in samba bind bind-utils python3-module-requests; do echo "== $p: файлов $(rpm -ql $p | wc -l)"; rpm -ql $p | head -n 15; done
```

```text
[student@student-25 ~]$ for p in samba bind bind-utils python3-module-requests; do echo "== $p: файлов $(rpm -ql $p | wc -l)"; rpm -ql $p | head -n 15; done
== samba: файлов 92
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
== bind: файлов 91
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
== bind-utils: файлов 12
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
== python3-module-requests: файлов 81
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

В списках видно, что пакеты `samba` и `bind` приносят исполняемые файлы, юниты systemd или init-скрипты и конфигурационные файлы. Пакет `bind-utils` состоит из утилит и их man-страниц, а модуль Python устанавливается в каталог `site-packages`. Служб у `bind-utils` и `python3-module-requests` нет.

### 2.3. Зависимости пакетов

Для каждого пакета выводим количество зависимостей и первые 15 строк:

```bash
for p in samba bind bind-utils python3-module-requests; do echo "== $p: зависимостей $(rpm -qR $p | wc -l)"; rpm -qR $p | head -n 15; done
```

```text
[student@student-25 ~]$ for p in samba bind bind-utils python3-module-requests; do echo "== $p: зависимостей $(rpm -qR $p | wc -l)"; rpm -qR $p | head -n 15; done
== samba: зависимостей 25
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
== bind: зависимостей 42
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
== bind-utils: зависимостей 6
/lib64/ld-linux-x86-64.so.2
libidn2.so.0()(64bit) >= set:ifaF4MxNtNuGyt21
libidn2.so.0(IDN2_0.0.0)(64bit)
libkrb5.so.3()(64bit) >= set:nk6RMYKtexZFP7MfOcRD55Qc
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
rpmlib(PayloadIsLzma)
== python3-module-requests: зависимостей 7
python3 >= 3.10
python3-module-charset-normalizer >= 2
python3-module-idna >= 2.5
python3-module-urllib3 >= 1.26
rpmlib(FileDigests) <= 4.6.0-1
/usr/lib/python3/site-packages
rpmlib(PayloadIsLzma)
```

У `bind` и `samba` много служебных зависимостей от функций init-скриптов, поэтому для `bind` дополнительно выводим только пакетные и библиотечные зависимости (без путей и `rpmlib`):

```bash
rpm -qR bind | grep -v -E '^(/|rpmlib)' | sort -u
```

```text
[student@student-25 ~]$ rpm -qR bind | grep -v -E '^(/|rpmlib)' | sort -u
bind-control >= 1.3
chkconfig
coreutils
grep
libbind = 9.18.50-alt3.8c198236bc:sisyphus+438574.100.1.1
libcap.so.2()(64bit) >= set:kgzEnqa243uKaZoevXMvRH1
libcap.so.2(LIBCAP_1.10)(64bit)
libcap.so.2(LIBCAP_2.21)(64bit)
libcrypto.so.3()(64bit) >= set:qpdXyh
libjemalloc.so.2()(64bit) >= set:jgo00eJYaC870
libjson-c.so.5()(64bit) >= set:lhaJLNNHpDhhnQpG3JrrIq7k7gBMslQ
libnghttp2.so.14()(64bit) >= set:lk6bf0
sed
service
```

В списках видны два вида зависимостей: другие пакеты (например, библиотеки и вспомогательные утилиты) и конкретные библиотеки с версиями символов. Менеджер пакетов устанавливает их автоматически.

## 3. Службы установленных пакетов

### Состояние до запуска

Смотрим, какие юниты принесли пакеты и в каком они состоянии (в `list-unit-files` первая колонка — состояние, вторая — preset по умолчанию):

```bash
systemctl list-unit-files | grep -E 'smb|nmb|samba|bind|named'
for u in smb nmb bind; do echo "== $u: is-active=$(systemctl is-active $u) is-enabled=$(systemctl is-enabled $u)"; done
```

```text
[student@student-25 ~]$ systemctl list-unit-files | grep -E 'smb|nmb|samba|bind|named'
bind.service                                 disabled        disabled
nmb.service                                  enabled         disabled
samba-bgqd.service                           disabled        disabled
smb.service                                  enabled         disabled
systemd-hostnamed.service                    static          -
systemd-hostnamed.socket                     static          -
rpcbind.target                               static          -
[student@student-25 ~]$ for u in smb nmb bind; do echo "== $u: is-active=$(systemctl is-active $u) is-enabled=$(systemctl is-enabled $u)"; done
== smb: is-active=active is-enabled=enabled
== nmb: is-active=active is-enabled=enabled
== bind: is-active=inactive is-enabled=disabled
```

Установка пакета сама по себе службу не запускает и в автозагрузку не добавляет. По выводу `bind` после установки остановлен (`inactive`) и выключен из автозагрузки (`disabled`). Службы `smb` и `nmb` запущены и включены, потому что я сделал это в работе «Шарим», хотя в дистрибутиве по умолчанию они выключены (вторая колонка `list-unit-files` показывает `disabled`). Строки `systemd-hostnamed.*` и `rpcbind.target` попали в вывод случайно, из-за совпадения `named` и `bind` в названии, и к пакетам не относятся. Служба `samba-bgqd.service` принадлежит пакету `samba`, но отключена (`disabled`) и в этой работе не нужна.

### Запуск `bind` и включение в автозагрузку (п. 3.1)

Запускаем службу и добавляем её в автозагрузку одной командой:

```bash
sudo systemctl enable --now bind
```

```text
[student@student-25 ~]$ sudo systemctl enable --now bind
Synchronizing state of bind.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable bind
Created symlink '/etc/systemd/system/multi-user.target.wants/bind.service' → '/usr/lib/systemd/system/bind.service'.
```

Состояние после:

```bash
systemctl status bind --no-pager
echo "is-active=$(systemctl is-active bind) is-enabled=$(systemctl is-enabled bind)"
for u in smb nmb bind; do echo "== $u: is-active=$(systemctl is-active $u) is-enabled=$(systemctl is-enabled $u)"; done
```

```text
[student@student-25 ~]$ systemctl status bind --no-pager
● bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; enabled; preset: disabled)
     Active: active (running) since Fri 2026-12-04 20:07:54 UTC; 19s ago
 Invocation: 5bb65ca95ec94a68830d5db858bf09af
    Process: 12617 ExecStartPre=/etc/init.d/bind rndc_keygen (code=exited, status=0/SUCCESS)
    Process: 12623 ExecStartPre=/usr/bin/named-checkconf $CHROOT -z /etc/named.conf (code=exited, status=0/SUCCESS)
    Process: 12626 ExecStart=/usr/sbin/named -u named $CHROOT $RETAIN_CAPS $EXTRAOPTIONS (code=exited, status=0/SUCCESS)
      Tasks: 4 (limit: 1728)
     Memory: 30.1M (peak: 30.3M)
        CPU: 125ms
     CGroup: /system.slice/bind.service
             └─12627 /usr/sbin/named -u named

дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:1…d0d#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:5…::e#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:a8::e#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:5…::c#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:2::c#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:d…:35#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:dc3::35#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:1::53#53
дек 04 20:07:54 student-25 named[12627]: managed-keys-zone: Initializing automatic trust anc…eriod.
дек 04 20:07:54 student-25 named[12627]: managed-keys-zone: Initializing automatic trust anc…eriod.
Hint: Some lines were ellipsized, use -l to show in full.
[student@student-25 ~]$ echo "is-active=$(systemctl is-active bind) is-enabled=$(systemctl is-enabled bind)"
is-active=active is-enabled=enabled
[student@student-25 ~]$ for u in smb nmb bind; do echo "== $u: is-active=$(systemctl is-active $u) is-enabled=$(systemctl is-enabled $u)"; done
== smb: is-active=active is-enabled=enabled
== nmb: is-active=active is-enabled=enabled
== bind: is-active=active is-enabled=enabled
```

| Служба | До запуска | После запуска |
|--------|------------|---------------|
| `smb` | active, enabled (уже работала) | active, enabled (без изменений) |
| `nmb` | active, enabled (уже работала) | active, enabled (без изменений) |
| `bind` | inactive, disabled | active, enabled |

Служба	До запуска	После запуска
smb	active, enabled (уже работала)	active, enabled (без изменений)
nmb	active, enabled (уже работала)	active, enabled (без изменений)
bind	inactive, disabled	active, enabled

**Ответ на вопрос 3.1:** да, запустить службу и добавить её в автозагрузку можно одной командой `systemctl enable --now <служба>`. Ключ `enable` создаёт автозапуск при загрузке системы, а `--now` ещё и сразу запускает службу.

## 4. Конфигурационные файлы пакетов

Файлы, помеченные в пакетах как конфигурационные:

```bash
for p in samba bind bind-utils python3-module-requests; do echo "== $p"; rpm -qc $p; done
```

```text
[student@student-25 ~]$ for p in samba bind bind-utils python3-module-requests; do echo "== $p"; rpm -qc $p; done
== samba
/etc/samba/smbusers
== bind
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
== bind-utils
== python3-module-requests
```

У `bind-utils` и `python3-module-requests` конфигурационных файлов нет (под их именами пусто). Главные настройки служб лежат в других местах: `/etc/samba/smb.conf` принадлежит пакету `samba-common-client`, а `/etc/named.conf` является символической ссылкой на `bind/named.conf` из пакета `bind` (команда `rpm -qf` это показывает).

```bash
ls -l /etc/named.conf /etc/samba/smb.conf
rpm -qf /etc/named.conf /etc/samba/smb.conf
```

```text
[student@student-25 ~]$ ls -l /etc/named.conf /etc/samba/smb.conf
lrwxrwxrwx 1 root root   15 окт 26 13:39 /etc/named.conf -> bind/named.conf
-rw-r--r-- 1 root root 1844 дек  3 14:33 /etc/samba/smb.conf
[student@student-25 ~]$ rpm -qf /etc/named.conf /etc/samba/smb.conf
bind-9.18.50-alt3.8c198236bc.x86_64
samba-common-client-4.23.13-alt1.noarch
```

**Фрагмент `/etc/samba/smb.conf`** (без комментариев и пустых строк, первые 20 строк):

```bash
grep -v -E '^\s*(//|#|;|$)' /etc/samba/smb.conf | head -n 20
```

```text
[student@student-25 ~]$ grep -v -E '^\s*(//|#|;|$)' /etc/samba/smb.conf | head -n 20
[global]
	workgroup = SAMBA
	security = user
        map to guest = Bad User
	passdb backend = tdbsam
	printing = cups
	printcap name = cups
	load printers = yes
	cups options = raw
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
```

В `smb.conf` видны разделы `[global]`, `[homes]`, `[printers]`: это конфигурация по умолчанию, ниже в том же файле находятся ресурсы `[public]`, `[private]`, `[team]` и `[school]`, добавленные в работе «Шарим». Основной файл `named.conf` содержит только три строки `include`: настройки DNS-сервера лежат в подключаемых файлах `/etc/bind/options.conf`, `rndc.conf` и `local.conf`.

**Фрагмент `/etc/named.conf`.** Обычному пользователю файл может быть недоступен для чтения, поэтому команда выполняется с `sudo`:

```bash
sudo grep -v -E '^\s*(//|#|;|$)' /etc/named.conf | head -n 20
```

```text
[student@student-25 ~]$ sudo grep -v -E '^\s*(//|#|;|$)' /etc/named.conf | head -n 20
include "/etc/bind/options.conf";
include "/etc/bind/rndc.conf";
include "/etc/bind/local.conf";
```

## 5. Служба `bind`: статус, журнал, пользователь

Для п. 5 выбрана служба `bind.service`.

### 5.1. Текущий статус

```bash
systemctl status bind --no-pager -l
```

```text
[student@student-25 ~]$ systemctl status bind --no-pager -l
● bind.service - Berkeley Internet Name Domain (DNS)
     Loaded: loaded (/usr/lib/systemd/system/bind.service; enabled; preset: disabled)
     Active: active (running) since Fri 2026-12-04 20:07:54 UTC; 1min 49s ago
 Invocation: 5bb65ca95ec94a68830d5db858bf09af
    Process: 12617 ExecStartPre=/etc/init.d/bind rndc_keygen (code=exited, status=0/SUCCESS)
    Process: 12623 ExecStartPre=/usr/bin/named-checkconf $CHROOT -z /etc/named.conf (code=exited, status=0/SUCCESS)
    Process: 12626 ExecStart=/usr/sbin/named -u named $CHROOT $RETAIN_CAPS $EXTRAOPTIONS (code=exited, status=0/SUCCESS)
      Tasks: 5 (limit: 1728)
     Memory: 28.2M (peak: 32.1M)
        CPU: 126ms
     CGroup: /system.slice/bind.service
             └─12627 /usr/sbin/named -u named

дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:12::d0d#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:500:a8::e#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:a8::e#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:500:2::c#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:2::c#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:dc3::35#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:dc3::35#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:1::53#53
дек 04 20:07:54 student-25 named[12627]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 20326 is now trusted, waiving the normal 30-day waiting period.
дек 04 20:07:54 student-25 named[12627]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 38696 is now trusted, waiving the normal 30-day waiting period.
```

**Пояснение:** служба называется `bind`, а её процесс `named` (главный PID 12627). В строке `Loaded` указаны путь к unit-файлу и `enabled; preset: disabled`: автозапуск включён мной, а по умолчанию в дистрибутиве он выключен. В `Active` видны `active (running)` и время запуска (20:07:54). Перед запуском systemd выполнил проверки `ExecStartPre` (создание ключа `rndc` и `named-checkconf -z`, обе с `status=0/SUCCESS`).

### 5.2. Последние записи журнала

```bash
journalctl -u bind -n 15 --no-pager
```

```text
[student@student-25 ~]$ journalctl -u bind -n 15 --no-pager
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:7fe::53#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:7fe::53#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:500:2d::d#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:2d::d#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:500:12::d0d#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:12::d0d#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:500:a8::e#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:a8::e#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:500:2::c#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:2::c#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './DNSKEY/IN': 2001:dc3::35#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:dc3::35#53
дек 04 20:07:54 student-25 named[12627]: network unreachable resolving './NS/IN': 2001:500:1::53#53
дек 04 20:07:54 student-25 named[12627]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 20326 is now trusted, waiving the normal 30-day waiting period.
дек 04 20:07:54 student-25 named[12627]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'; DNSKEY ID 38696 is now trusted, waiving the normal 30-day waiting period.
```

**Пояснение:** в журнале повторяются записи `network unreachable resolving './NS/IN': 2001:…`. Адреса вида `2001:…` это IPv6-адреса корневых DNS-серверов: сразу после старта `named` пытается связаться с ними, а сеть до них недоступна. Это не ошибка запуска, служба работает (`active (running)`). Записи `managed-keys-zone: Initializing automatic trust anchor management` относятся к DNSSEC (автоматическое управление доверенными ключами корневой зоны).

### 5.3. Пользователь, под которым работает служба

```bash
ps -o user,pid,ppid,cmd -C named
```

```text
[student@student-25 ~]$ ps -o user,pid,ppid,cmd -C named
USER         PID    PPID CMD
named      12627       1 /usr/sbin/named -u named
```

Процесс `named` должен работать от отдельного непривилегированного пользователя `named`: это видно в первой колонке и по ключу `-u named` в строке запуска. Родительским процессом служб обычно служит `systemd` (PID 1).

## Вывод: установка пакета, запуск службы и включение автозапуска

Это три разных действия.

В работе это видно на `bind`: после установки он был `inactive` и `disabled`, а после `systemctl enable --now bind` стал `active` и `enabled`. Для `smb` и `nmb` оба состояния были включены ещё раньше, когда я запускал их в работе «Шарим».

- **Установка пакета** только кладёт файлы на диск: программы, юниты, конфигурационные файлы. Служба при этом не запускается и в автозагрузку не добавляется.
- **Запуск службы** (`systemctl start`) создаёт работающий процесс прямо сейчас, но после перезагрузки службу придётся запускать снова.
- **Включение автозапуска** (`systemctl enable`) только создаёт настройку на будущее: служба будет стартовать при загрузке системы, но сейчас сама не запускается.

Эти состояния независимы: служба может быть `active`, но не `enabled`, и наоборот. Поэтому нужны обе проверки: `systemctl is-active` и `systemctl is-enabled`. Команда `systemctl enable --now` делает оба действия сразу.