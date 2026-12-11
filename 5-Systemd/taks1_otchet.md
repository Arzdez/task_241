<img width="1470" height="956" alt="image" src="https://github.com/user-attachments/assets/b22ae303-2ddc-466b-9f71-e6b5d5f05363" /># Рассохацкий Вадим 241 группа
# Юниты

1) Что такое systemd unit?
2) Проверьте статус любого systemd unit. Какую информацию выводит эта команда?
3) Остановите выбранный сервис.
4) Запустите его снова.
5) Уберите сервис из автозагрузки.
6) Верните его в автозагрузку.
7) Чем отличаются состояния `active`, `enabled`, `disabled`, `failed`?
8) Что такое systemd timers?
9) Найдите хотя бы один существующий timer в системе и определите, какой unit он запускает.

## Критерий приёмки

В отчёте должны быть:
- имя выбранного unit;
- вывод его состояния до изменений;
- команды остановки и запуска;
- вывод, подтверждающий отключение и повторное включение автозапуска;
- примеры состояний `active`, `enabled`, `disabled`, `failed`;
- список доступных timers;
- имя одного timer и unit, который он запускает;
- краткое пояснение разницы между текущим состоянием сервиса и настройкой автозапуска.


# Отчёт по практической работе: юниты systemd
---

## 1. Что такое systemd unit

**systemd unit** это объект, которым управляет systemd. Он описывается в конфигурационном файле (unit-файле) и представляет службу, точку монтирования, сокет, таймер, группу других юнитов и т. п. Тип юнита определяется расширением файла:

| Тип | Назначение |
|-----|-----------|
| `.service` | служба (демон или одноразовая задача) |
| `.timer` | запуск другого юнита по расписанию |
| `.socket` | сокет, при обращении к которому запускается служба |
| `.mount` | точка монтирования |
| `.target` | группа юнитов (аналог уровня запуска) |

Unit-файлы, поставляемые пакетами, лежат в `/usr/lib/systemd/system/`, а настройки администратора и ссылки автозапуска в `/etc/systemd/system/`.

**Версия systemd в системе:**

```bash
systemctl --version | head -n 1
```

**Результат:**

```text
[student@student-25 ~]$ systemctl --version | head -n 1
systemd 257 (257.9-alt1)
```

---

## 2. Статус unit и выбор сервиса

**Список запущенных служб:**

```bash
systemctl list-units --type=service --state=running --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ systemctl list-units --type=service --state=running --no-pager
  UNIT                     LOAD   ACTIVE SUB     DESCRIPTION                                   
  crond.service            loaded active running Vixie Cron Daemon
  dbus.service             loaded active running D-Bus System Message Bus
  getty@tty1.service       loaded active running Getty on tty1
  qemu-guest-agent.service loaded active running QEMU Guest Agent
  sshd.service             loaded active running OpenSSH server daemon
  systemd-journald.service loaded active running Journal Service
  systemd-logind.service   loaded active running User Login Management
  systemd-networkd.service loaded active running Network Configuration
  systemd-resolved.service loaded active running Network Name Resolution
  systemd-udevd.service    loaded active running Rule-based Manager for Device Events and Files
  systemd-userdbd.service  loaded active running User Database Manager
  user@1000.service        loaded active running User Manager for UID 1000

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

12 loaded units listed.
```

Для экспериментов выбран unit **`crond.service`**. Его кратковременная остановка безопасна, а `sshd` и другие системные службы не трогаем, чтобы не потерять доступ к серверу.

**Состояние выбранного unit до изменений:**

```bash
systemctl status crond.service --no-pager
systemctl is-active crond.service
systemctl is-enabled crond.service
```

**Результат:**

```text
[student@student-25 ~]$ systemctl status crond.service --no-pager
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Mon 2026-11-30 18:03:28 UTC; 1 day 19h ago
 Invocation: faaf880447484041a68619ac00748699
   Main PID: 631 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 436K (peak: 1.1M)
        CPU: 572ms
     CGroup: /system.slice/crond.service
             └─631 /usr/sbin/crond -n

дек 02 09:01:01 student-25 crond[3282]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 09:01:01 student-25 crond[3282]: pam_tcb(crond:session): Session closed for root
дек 02 10:01:01 student-25 crond[3346]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 10:01:01 student-25 crond[3346]: pam_tcb(crond:session): Session closed for root
дек 02 11:01:01 student-25 crond[3410]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 11:01:01 student-25 crond[3410]: pam_tcb(crond:session): Session closed for root
дек 02 12:01:01 student-25 crond[3474]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 12:01:02 student-25 crond[3474]: pam_tcb(crond:session): Session closed for root
дек 02 13:01:01 student-25 crond[3585]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 13:01:01 student-25 crond[3585]: pam_tcb(crond:session): Session closed for root
Hint: Some lines were ellipsized, use -l to show in full.
[student@student-25 ~]$ systemctl is-active crond.service
active
[student@student-25 ~]$ systemctl is-enabled crond.service
enabled
```

**Какую информацию выводит `systemctl status`:**
- **описание юнита** и значок состояния (`●` активен, `○` неактивен, `×` ошибка);
- **Loaded**: загружен ли unit-файл, путь к нему, включён ли автозапуск (`enabled`/`disabled`) и предустановка дистрибутива (`preset`);
- **Active**: текущее состояние (`active (running)`) и время, с которого оно действует;
- **Invocation**: идентификатор текущего запуска юнита;
- **Main PID**: идентификатор главного процесса и команда его запуска;
- **Tasks, Memory, CPU**: число задач, расход памяти и процессорное время;
- **CGroup**: контрольная группа и дерево процессов службы;
- **последние строки журнала** (journal) этого юнита.

**Пояснение:** исходное состояние выбранной службы `crond.service`: `active (running)` (работает) и `enabled` (автозапуск включён).

---

## 3. Остановка сервиса

**Команды:**

```bash
sudo systemctl stop crond.service
systemctl is-active crond.service
systemctl status crond.service --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ sudo systemctl stop crond.service
[student@student-25 ~]$ systemctl is-active crond.service
inactive
[student@student-25 ~]$ systemctl status crond.service --no-pager
○ crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: inactive (dead) since Wed 2026-12-02 13:48:22 UTC; 7s ago
   Duration: 1d 19h 44min 53.650s
 Invocation: faaf880447484041a68619ac00748699
    Process: 631 ExecStart=/usr/sbin/crond -n (code=exited, status=0/SUCCESS)
   Main PID: 631 (code=exited, status=0/SUCCESS)
   Mem peak: 1.1M
        CPU: 572ms

дек 02 10:01:01 student-25 crond[3346]: pam_tcb(crond:session): Session closed for root
дек 02 11:01:01 student-25 crond[3410]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 11:01:01 student-25 crond[3410]: pam_tcb(crond:session): Session closed for root
дек 02 12:01:01 student-25 crond[3474]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 12:01:02 student-25 crond[3474]: pam_tcb(crond:session): Session closed for root
дек 02 13:01:01 student-25 crond[3585]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 02 13:01:01 student-25 crond[3585]: pam_tcb(crond:session): Session closed for root
дек 02 13:48:22 student-25 systemd[1]: Stopping crond.service - Vixie Cron Daemon...
дек 02 13:48:22 student-25 systemd[1]: crond.service: Deactivated successfully.
дек 02 13:48:22 student-25 systemd[1]: Stopped crond.service - Vixie Cron Daemon.
Hint: Some lines were ellipsized, use -l to show in full.
```

**Пояснение:** после остановки служба в состоянии `inactive (dead)`. При этом в строке `Loaded` по-прежнему указано `enabled`: остановка не влияет на автозапуск.

---

## 4. Запуск сервиса

**Команды:**

```bash
sudo systemctl start crond.service
systemctl is-active crond.service
systemctl status crond.service --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ sudo systemctl start crond.service
[student@student-25 ~]$ systemctl is-active crond.service
active
[student@student-25 ~]$ systemctl status crond.service --no-pager
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-12-02 13:48:47 UTC; 6s ago
 Invocation: a7e7e4ea5668475ea778b37a1a88a7e3
   Main PID: 4471 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 292K (peak: 1M)
        CPU: 10ms
     CGroup: /system.slice/crond.service
             └─4471 /usr/sbin/crond -n

дек 02 13:48:47 student-25 systemd[1]: Started crond.service - Vixie Cron Daemon.
```

**Пояснение:** служба снова `active (running)`. У неё другой PID и другой Invocation ID, потому что запущен новый процесс.

---

## 5. Отключение автозапуска

**Команды:**

```bash
sudo systemctl disable crond.service
systemctl is-enabled crond.service
systemctl is-active crond.service
```

**Результат:**

```text
[student@student-25 ~]$ sudo systemctl disable crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
[student@student-25 ~]$ systemctl is-enabled crond.service
disabled
[student@student-25 ~]$ systemctl is-active crond.service
active
```

**Пояснение:** `disable` удалил ссылку автозапуска (в выводе строка `Removed ...`), поэтому при следующей загрузке системы служба сама не запустится. Но **сейчас служба продолжает работать** (`active`): `disable` уже запущенную службу не останавливает.

---

## 6. Возврат в автозагрузку

**Команды:**

```bash
sudo systemctl enable crond.service
systemctl is-enabled crond.service
systemctl is-active crond.service
```

**Результат:**

```text
[student@student-25 ~]$ sudo systemctl enable crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
[student@student-25 ~]$ systemctl is-enabled crond.service
enabled
[student@student-25 ~]$ systemctl is-active crond.service
active
```

**Пояснение:** символическая ссылка создана заново (строка `Created symlink ...`), автозапуск включён, служба работает. Исходное состояние (`active` и `enabled`) восстановлено.

---

## 7. Состояния `active`, `enabled`, `disabled`, `failed`

Эти слова описывают два разных свойства юнита:
- **текущее состояние** (команда `systemctl is-active`): `active`, `inactive`, `failed`;
- **настройка автозапуска** (команда `systemctl is-enabled`): `enabled`, `disabled`, `static` и др.

| Состояние | Значение | Пример из этой системы |
|-----------|----------|------------------------|
| `active` | юнит сейчас запущен и работает | `crond.service` (`active (running)`) |
| `enabled` | автозапуск включён: юнит будет запущен при загрузке (есть ссылка в `*.wants`) | `crond.service` (`enabled`) |
| `disabled` | автозапуск выключен: сам при загрузке не запустится, но его можно запустить вручную | `crond.service` после `disable` (п. 5) |
| `failed` | юнит пытался запуститься или работал, но завершился с ошибкой | `mdmonitor.service` |

### Пример состояния `failed`

**Команды:**

```bash
systemctl --failed --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ systemctl --failed --no-pager
  UNIT              LOAD   ACTIVE SUB    DESCRIPTION     
● mdmonitor.service loaded failed failed MD array monitor

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

1 loaded units listed.
```

В списке есть упавший юнит `mdmonitor.service`. Смотрим его подробности и причину сбоя:

```bash
systemctl status <имя_юнита> --no-pager
systemctl is-active <имя_юнита>
systemctl is-enabled <имя_юнита>
```

**Результат:**

```text
[student@student-25 ~]$ systemctl status mdmonitor.service --no-pager
systemctl is-active mdmonitor.service
systemctl is-enabled mdmonitor.service
× mdmonitor.service - MD array monitor
     Loaded: loaded (/usr/lib/systemd/system/mdmonitor.service; static)
     Active: failed (Result: exit-code) since Wed 2026-12-02 13:22:32 UTC; 28min ago
   Duration: 12ms
 Invocation: 286daebae58c4a2e99b272be8072de6d
       Docs: man:mdadm(8)
   Main PID: 4133 (code=exited, status=1/FAILURE)
   Mem peak: 1M
        CPU: 5ms

дек 02 13:22:32 student-25 systemd[1]: Started mdmonitor.service - MD array monitor.
дек 02 13:22:32 student-25 mdadm[4133]: mdadm: No mail address or alert command - not monitoring.
дек 02 13:22:32 student-25 systemd[1]: mdmonitor.service: Main process exited, code=exited, …AILURE
дек 02 13:22:32 student-25 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Hint: Some lines were ellipsized, use -l to show in full.
failed
static
```
**Пояснение:** для демонстрации `failed` использован упавший юнит `mdmonitor.service` (монитор MD-массивов). Он завершился с кодом `1` (`status=1/FAILURE`), а причина видна в журнале: `mdadm: No mail address or alert command - not monitoring`, то есть для монитора не настроен адрес почты или команда оповещения. Автозапуск у юнита `static`: в его unit-файле нет секции `[Install]`, поэтому командой `enable` его включить нельзя. Для лабораторной работы сервис не исправлялся.

Дополнительно, для наглядности, создан безопасный временный юнит `demo-fail`, который сразу завершается с ошибкой, и показано его состояние:

```bash
sudo systemd-run --unit=demo-fail /bin/false
systemctl is-active demo-fail.service
systemctl status demo-fail.service --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ sudo systemd-run --unit=demo-fail /bin/false
Running as unit: demo-fail.service; invocation ID: 1ef2066a8fed4c1d8af53cd8b25644c1
[student@student-25 ~]$ systemctl is-active demo-fail.service
failed
[student@student-25 ~]$ systemctl status demo-fail.service --no-pager
× demo-fail.service - [systemd-run] /bin/false
     Loaded: loaded (/run/systemd/transient/demo-fail.service; transient)
  Transient: yes
     Active: failed (Result: exit-code) since Wed 2026-12-02 13:51:44 UTC; 6s ago
   Duration: 23ms
 Invocation: 1ef2066a8fed4c1d8af53cd8b25644c1
    Process: 4654 ExecStart=/bin/false (code=exited, status=1/FAILURE)
   Main PID: 4654 (code=exited, status=1/FAILURE)
   Mem peak: 1M
        CPU: 4ms

дек 02 13:51:44 student-25 systemd[1]: Started demo-fail.service - [systemd-run] /bin/false.
дек 02 13:51:44 student-25 systemd[1]: demo-fail.service: Main process exited, code=exited, …AILURE
дек 02 13:51:44 student-25 systemd[1]: demo-fail.service: Failed with result 'exit-code'.
Hint: Some lines were ellipsized, use -l to show in full.
```

**Пояснение:** юнит `demo-fail.service` завершился с кодом `1` (`status=1/FAILURE`, `Result: exit-code`), потому что команда `/bin/false` всегда возвращает код `1`, и systemd пометил его как `failed`. Юнит временный (`transient`): он создан командой `systemd-run`, лежит в `/run/systemd/transient/` и исчезнет после перезагрузки.

### Пример `disabled` и `inactive`

Список служб с отключённым автозапуском (первые строки) и проверка одной из них:

```bash
systemctl list-unit-files --type=service --state=disabled --no-pager | head -n 10
systemctl is-enabled <имя_юнита>
systemctl is-active <имя_юнита>
```

**Результат:**

```text
[student@student-25 ~]$ systemctl list-unit-files --type=service --state=disabled --no-pager | head -n 10
UNIT FILE                                    STATE    PRESET
console-getty.service                        disabled disabled
debug-shell.service                          disabled disabled
qemu-guest-agent.service                     disabled enabled
serial-getty@.service                        disabled disabled
systemd-boot-check-no-failures.service       disabled disabled
systemd-networkd-wait-online@.service        disabled disabled
systemd-oomd.service                         disabled disabled
systemd-pcrlock-file-system.service          disabled disabled
systemd-pcrlock-firmware-code.service        disabled disabled
[student@student-25 ~]$ systemctl is-enabled systemd-oomd.service
systemctl is-active systemd-oomd.service
disabled
inactive
```

**Пояснение:** у `systemd-oomd.service` автозапуск выключен (`disabled`) и служба не запущена (`inactive`). Вместе с примером `crond.service` после `disable` (`disabled`, но `active`) это показывает, что автозапуск и текущее состояние независимы.

### Разница между текущим состоянием сервиса и настройкой автозапуска

- **Текущее состояние** (`active` / `inactive` / `failed`) отвечает на вопрос «работает ли служба прямо сейчас». Его меняют команды `start` и `stop`.
- **Автозапуск** (`enabled` / `disabled`) отвечает на вопрос «запустится ли служба при загрузке системы». Его меняют команды `enable` и `disable`.

Эти свойства независимы, и в работе это подтверждено на практике: после `stop` служба была `inactive`, но оставалась `enabled` (п. 3), а после `disable` служба оставалась `active` (п. 5). Возможны все четыре сочетания.

---

## 8. Что такое systemd timers

**systemd timer** это юнит типа `.timer`, который запускает по расписанию другой юнит (обычно `.service`). По сути это встроенный в systemd аналог cron. По умолчанию таймер `имя.timer` запускает юнит с тем же именем `имя.service`, другой юнит можно указать параметром `Unit=`.

Расписание задаётся двумя способами:
- **по календарю**: параметр `OnCalendar=` (например, ежедневно в заданное время);
- **относительно событий** (монотонные таймеры): `OnBootSec=` (через заданное время после загрузки), `OnUnitActiveSec=` (через заданное время после последней активации).

Преимущества по сравнению с cron: таймер это обычный юнит, поэтому им управляют через `systemctl`, его работа пишется в журнал, у него есть зависимости, а запускаемая служба получает все возможности systemd.

---

## 9. Timers в системе

**Список таймеров:**

```bash
systemctl list-timers --all --no-pager --full
systemctl list-unit-files --type=timer --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ systemctl list-timers --all --no-pager --full
NEXT                            LEFT LAST                         PASSED UNIT                         ACTIVATES                     
Wed 2026-12-02 18:19:46 UTC 4h 25min Tue 2026-12-01 18:19:46 UTC 19h ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

1 timers listed.
[student@student-25 ~]$ systemctl list-unit-files --type=timer --no-pager
UNIT FILE                    STATE    PRESET  
fstrim.timer                 disabled disabled
mdadm-last-resort@.timer     static   -       
systemd-tmpfiles-clean.timer static   -       

3 unit files listed.
```

**Пояснение:** активен один таймер, `systemd-tmpfiles-clean.timer`, и он запускает `systemd-tmpfiles-clean.service` (колонка `ACTIVATES`). Остальные из второго списка не включены: `fstrim.timer` отключён (`disabled`), а `mdadm-last-resort@.timer` это шаблонный юнит (`static`).

**Выбранный timer и запускаемый им unit:**

```bash
systemctl cat systemd-tmpfiles-clean.timer --no-pager
systemctl show systemd-tmpfiles-clean.timer -p Unit
```

**Результат:**

```text
[student@student-25 ~]$ systemctl cat systemd-tmpfiles-clean.timer --no-pager
# /usr/lib/systemd/system/systemd-tmpfiles-clean.timer
#  SPDX-License-Identifier: LGPL-2.1-or-later
#
#  This file is part of systemd.
#
#  systemd is free software; you can redistribute it and/or modify it
#  under the terms of the GNU Lesser General Public License as published by
#  the Free Software Foundation; either version 2.1 of the License, or
#  (at your option) any later version.

[Unit]
Description=Daily Cleanup of Temporary Directories
Documentation=man:tmpfiles.d(5) man:systemd-tmpfiles(8)
ConditionPathExists=!/etc/initrd-release

[Timer]
OnBootSec=15min
OnUnitActiveSec=1d
[student@student-25 ~]$ systemctl show systemd-tmpfiles-clean.timer -p Unit
Unit=systemd-tmpfiles-clean.service

```

**Пояснение:** таймер `systemd-tmpfiles-clean.timer` запускает юнит `systemd-tmpfiles-clean.service` (колонка `ACTIVATES` и параметр `Unit` совпадают). По секции `[Timer]` расписание такое: `OnBootSec=15min` значит первый запуск через 15 минут после загрузки, а `OnUnitActiveSec=1d` значит повтор раз в сутки после предыдущего запуска. Служба выполняет ежедневную очистку временных каталогов (`Daily Cleanup of Temporary Directories`).

---
