# Практическая работа №5 (Часть 1): Управление юнитами и таймерами `systemd`

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Понятие `systemd unit` и проверка статуса сервиса
**`systemd unit` (юнит)** — это базовый объект управления в системе инициализации `systemd`, описывающий определённый системный ресурс и правила работы с ним в конфигурационном текстовом файле (с расширением, соответствующим типу юнита: `.service` — фоновая служба/демон, `.timer` — планировщик запуска по расписанию, `.socket` — сетевой или IPC-сокет, `.mount` — точка монтирования, `.target` — группа юнитов для синхронизации этапов загрузки).

### Информация, которую выводит команда `systemctl status`:
* **Имя и описание юнита** (`crond.service - Vixie Cron Daemon`).
* **`Loaded:`** путь к unit-файлу на диске (`/usr/lib/systemd/system/crond.service`) и состояние автозапуска (`enabled` / `disabled`).
* **`Active:`** текущее состояние работы службы (`active (running)`), точное время запуска и длительность работы.
* **`Main PID:`** идентификатор основного процесса службы в системе (`664 (crond)`).
* **`Tasks`, `Memory`, `CPU`, `CGroup`:** количество потоков, потребление оперативной памяти и процессорного времени, а также контрольная группа (`cgroup`), в которой изолирован процесс.
* **Последние строки системного журнала (`journald`):** свежие события запуска, перезапуска или ошибок данного сервиса.

```text
[student@student-22 ~]$ systemctl status crond.service --no-pager
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-06 10:35:45 UTC; 20min ago
 Invocation: 3e2fe29e09bd487f9e24bc98174477a6
   Main PID: 664 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 404K (peak: 1.1M)
        CPU: 12ms
     CGroup: /system.slice/crond.service
             └─664 /usr/sbin/crond -n

Dec 06 10:35:45 student-22 systemd[1]: Started crond.service - Vixie Cr…mon.
```

---

## 2. Остановка, повторный запуск и управление автозагрузкой сервиса
В качестве исследуемого юнита выбран сервис планировщика задач **`crond.service`**.
* Остановка сервиса выполнена командой `sudo systemctl stop crond.service` (состояние сменилось на `inactive`).
* Повторный запуск выполнен командой `sudo systemctl start crond.service` (состояние вернулось в `active`).
* Удаление из автозагрузки выполнено командой `sudo systemctl disable crond.service` (удалена символическая ссылка из `/etc/systemd/system/multi-user.target.wants/`, статус — `disabled`).
* Возврат в автозагрузку выполнен командой `sudo systemctl enable crond.service` (символическая ссылка создана повторно, статус — `enabled`).

```text
[student@student-22 ~]$ sudo systemctl stop crond.service && systemctl is-active crond.service; sudo systemctl start crond.service && systemctl is-active crond.service && sudo systemctl disable crond.service && systemctl is-enabled crond.service; sudo systemctl enable crond.service && systemctl is-enabled crond.service
inactive
active
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
disabled
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
enabled
```

---

## 3. Различия между состояниями `active`, `enabled`, `disabled`, `failed` и разница между текущим состоянием и автозапуском

| Состояние | К чему относится | Значение |
| :--- | :--- | :--- |
| **`active`** | Текущее состояние выполнения | Юнит запущен и работает в данный момент (например, `active (running)` для демонов или `active (exited)` для разовых задач). |
| **`failed`** | Текущее состояние выполнения | Юнит завершился с ошибкой (ненулевой код возврата, падение процесса или превышение таймаута запуска). |
| **`enabled`** | Настройка автозагрузки | Юнит добавлен в автозагрузку (создана символическая ссылка в каталоге целевого уровня загрузки `.wants/`) и будет автоматически запущен при старте ОС. |
| **`disabled`** | Настройка автозагрузки | Юнит исключён из автозагрузки и не запустится сам при перезагрузке системы (но может быть запущен вручную или по зависимости). |

### Краткое пояснение разницы между текущим состоянием и автозапуском
**Текущее состояние** (`active`, `inactive`, `failed`) отражает, работает ли процесс сервиса **прямо сейчас в оперативной памяти**, а **настройка автозапуска** (`enabled`, `disabled`) определяет только поведение при **будущей загрузке системы**. Эти параметры независимы друг от друга: сервис можно остановить прямо сейчас (`inactive`), но он останется в автозагрузке (`enabled`) и запустится после перезагрузки; и наоборот — сервис можно убрать из автозагрузки (`disabled`), но он продолжит работать в текущей сессии (`active`), пока его не остановят вручную.

---

## 4. Таймеры `systemd` (`systemd timers`)
**`systemd timers`** — это специальный тип юнитов (с расширением `.timer`), выполняющий роль встроенного планировщика задач в `systemd` (современная альтернатива классическому демону `cron`). Таймеры позволяют запускать другие юниты (обычно `.service`) по календарному расписанию (`OnCalendar=`) или относительно момента загрузки системы (`OnBootSec=`, `OnUnitActiveSec=`), поддерживают логирование через `journald` и запуск пропущенных задач после простоя (`Persistent=true`).

### Список таймеров в системе и связанный с ним unit
В системе обнаружен активный таймер **`systemd-tmpfiles-clean.timer`**, который согласно столбцу `ACTIVATES` и правилам `systemd` (по умолчанию таймер `<имя>.timer` активирует одноимённый сервис `<имя>.service`, если не указано иное в параметре `Unit=`) запускает сервис **`systemd-tmpfiles-clean.service`** (ежедневная очистка временных каталогов через 15 минут после загрузки и далее каждые 24 часа):

```text
[student@student-22 ~]\$ systemctl list-timers --all --no-pager && systemctl cat systemd-tmpfiles-clean.timer --no-pager
NEXT           LEFT LAST              PASSED UNIT            ACTIVATES
Mon 2026-12-0…  23h Sun 2026-12-06… 5min ago systemd-tmpfil… systemd-tmpfil…

1 timers listed.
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
```
