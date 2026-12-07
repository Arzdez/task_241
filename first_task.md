# Первое самостоятельное задание с пары

## 1. Установка пакетов

Установлены следующие пакеты:

| Пакет | Версия |
|---|---|
| samba | 4.23.13-alt1 |
| bind | 9.18.50-alt3.8c198236bc |
| bind-utils | 9.18.50-alt3.8c198236bc |
| python3-module-requests | 2.32.5-alt1 |

Команда проверки версий:

```bash
rpm -q samba bind bind-utils python3-module-requests
```

Установка недостающих пакетов:

```bash
sudo apt-get install bind bind-utils
```

Установка завершилась успешно.

## 2. Список файлов пакетов

Для получения списка файлов использовалась команда `rpm -ql`.

```bash
rpm -ql samba
rpm -ql bind
rpm -ql bind-utils
rpm -ql python3-module-requests
```

Основные найденные файлы:

**Samba:**
- `/usr/lib/systemd/system/smb.service`
- `/usr/lib/systemd/system/nmb.service`
- `/usr/lib64/samba/sbin/smbd`
- `/usr/lib64/samba/sbin/nmbd`
- `/etc/samba/smbusers`

**BIND:**
- `/usr/lib/systemd/system/bind.service`
- `/usr/sbin/named`
- `/usr/bin/named-checkconf`
- `/etc/named.conf`
- `/etc/bind`
- `/etc/rndc.conf`

**bind-utils:**
- `/usr/bin/dig`
- `/usr/bin/host`
- `/usr/bin/nslookup`
- `/usr/bin/nsupdate`

**python3-module-requests:**
- `/usr/lib/python3/site-packages/requests`
- `/usr/lib/python3/site-packages/requests-2.32.5.dist-info`

## 3. Зависимости пакетов

Для просмотра зависимостей использовалась команда `rpm -qR`.

```bash
rpm -qR samba
rpm -qR bind
rpm -qR bind-utils
rpm -qR python3-module-requests
```

Основные зависимости:

- **samba:** `samba-common`, `samba-dcerpc`, `libtalloc`, `libtdb`, `libtevent`, `tdb-utils`.
- **bind:** `bind-control`, `libbind`, `libcap`, `libcrypto`, `libjemalloc`, `libjson-c`, `libnghttp2`.
- **bind-utils:** `libidn2`, `libkrb5`, `libbind`.
- **python3-module-requests:** `python3-module-charset-normalizer`, `python3-module-idna`, `python3-module-urllib3`.

## 4. Проверка и запуск служб

До изменений выполнена команда:

```bash
systemctl status smb.service nmb.service bind.service --no-pager
```

Результат до запуска:

| Служба | Состояние | Автозагрузка |
|---|---|---|
| smb.service | active (running) | enabled |
| nmb.service | active (running) | enabled |
| bind.service | inactive (dead) | disabled |

Службы Samba уже работали и были включены в автозагрузку.

Для запуска BIND и включения автозагрузки выполнена команда:

```bash
sudo systemctl enable --now bind.service
```

После выполнения проверено состояние:

```bash
systemctl status bind.service --no-pager
```

Результат: `Active: active (running)`, `Loaded: enabled`.

Проверка автозагрузки всех служб:

```bash
systemctl is-enabled smb.service nmb.service bind.service
```

Результат:

```text
enabled
enabled
enabled
```

Проверка текущей активности:

```bash
systemctl is-active smb.service nmb.service bind.service
```

Результат:

```text
active
active
active
```

**Ответ на вопрос 3.1:** да, запустить службу и включить её в автозагрузку можно одной командой:

```bash
sudo systemctl enable --now имя-службы
```

Параметр `enable` включает автозагрузку, а `--now` одновременно запускает службу.

## 5. Конфигурационные файлы

Для поиска конфигурационных файлов использовалась команда:

```bash
rpm -qc samba bind bind-utils python3-module-requests
```

Найдены, в частности:
- `/etc/samba/smbusers`
- `/etc/rndc.conf`
- `/etc/sysconfig/bind`
- `/var/lib/bind/etc/named.conf`
- `/var/lib/bind/etc/options.conf`
- `/var/lib/bind/etc/local.conf`

Основной конфигурационный файл BIND:

`/var/lib/bind/etc/named.conf`

Его содержимое:

```conf
// This is the primary configuration file for the BIND DNS server named.
//
// If you are just adding zones, please do that in /var/lib/bind/etc/bind/local.conf

include "/etc/bind/options.conf";
include "/etc/bind/rndc.conf";
include "/etc/bind/local.conf";
```

Файл подключает дополнительные настройки BIND.

## 6. Подробная проверка службы BIND

### 6.1. Текущий статус

```bash
systemctl status bind.service --no-pager
```

Результат:
- состояние: `active (running)`;
- автозагрузка: `enabled`;
- основной процесс: `named`;
- PID: `2426`.

### 6.2. Последние записи журнала

```bash
sudo journalctl -u bind.service -n 15 --no-pager
```

Примеры полученных сообщений:

```text
Dec 07 16:40:01 student-19 named[2426]: network unreachable resolving './DNSKEY/IN': 2001:500:a8::e#53
Dec 07 16:40:01 student-19 named[2426]: network unreachable resolving './NS/IN': 2001:500:a8::e#53
Dec 07 16:40:01 student-19 named[2426]: managed-keys-zone: Initializing automatic trust anchor management for zone '.'
```

Сообщения `network unreachable` связаны с недоступностью некоторых DNS-серверов по IPv6. При этом служба успешно запущена и работает.

### 6.3. Пользователь, от которого работает служба

Команда:

```bash
ps -o user,group,pid,comm -p 2426
```

Результат:

```text
USER     GROUP        PID COMMAND
named    named       2426 named
```

Процесс BIND работает от системного пользователя `named` и группы `named`, а не от имени root.

## 7. Различие между установкой, запуском и автозагрузкой

- **Установка пакета** - копирование программных файлов, библиотек и конфигураций в систему. Установка сама по себе не означает, что служба уже работает.
- **Запуск службы** - выполнение программы в данный момент. Для этого используется `systemctl start`.
- **Включение автозагрузки** - настройка автоматического запуска службы при загрузке операционной системы. Для этого используется `systemctl enable`.

Для одновременного запуска и включения автозагрузки применяется `systemctl enable --now`.

