# Каржавина Жанна 241 группа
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

# Отчёт по практической работе: Управление службами и юнитами systemd

## 1. Теоретические вопросы (пункты 1, 7, 8 и критерий приёмки)

* **Что такое systemd unit (пункт 1):**
  **`systemd`** — это система инициализации и менеджер служб в современных дистрибутивах Linux. **Unit (юнит)** — это базовый объект (ресурс), которым управляет `systemd`, описанный в специальном конфигурационном файле. Типы юнитов определяются их расширением:
  * `.service` — фоновые службы и демоны (например, `sshd.service`, `crond.service`);
  * `.timer` — планировщики задач (замена классическому `cron`);
  * `.socket` — сетевые или межпроцессные сокеты;
  * `.mount` — точки монтирования файловых систем;
  * `.target` — логические группы юнитов (аналог уровней запуска).

* **Чем отличаются состояния `active`, `enabled`, `disabled`, `failed` (пункт 7):**
  * **`active` (`active (running)`)** — служба прямо сейчас запущена и работает в оперативной памяти.
  * **`failed`** — служба завершилась аварийно с ошибкой (например, неверный конфиг, занятый порт или нехватка прав).
  * **`enabled`** — служба добавлена в автозагрузку (в каталогах `/etc/systemd/system/...` создана символическая ссылка на файл юнита) и будет запущена автоматически при старте системы.
  * **`disabled`** — служба убрана из автозагрузки и не запустится сама после перезагрузки компьютера (но её по-прежнему можно запустить вручную).

* **Разница между текущим состоянием сервиса и настройкой автозапуска (критерий приёмки):**
  Текущее состояние (`active` / `inactive` / `failed`) и настройка автозагрузки (`enabled` / `disabled`) **независимы друг от друга**:
  * Сервис может быть **`active` + `disabled`** (его запустили вручную сейчас через `systemctl start`, но после перезагрузки он не включится).
  * Сервис может быть **`inactive` + `enabled`** (его остановили вручную через `systemctl stop`, но при следующей перезагрузке он запустится автоматически).

* **Что такое systemd timers (пункт 8):**
  **`systemd timers`** (таймеры) — это юниты с расширением `.timer`, предназначенные для запуска других юнитов (обычно одноимённых `.service`) по заданному расписанию (в определённое время/дату) или с задержкой после загрузки системы. Они являются современной альтернативой демону `cron` с поддержкой логирования через `journald` и гибкой настройкой зависимостей.

---

## 2. Практика 1: Проверка статуса, остановка и запуск сервиса (пункты 2–4)

**Выбранный unit:** `crond.service` *(если в твоём выводе ниже будет другое имя, например `atd.service`, мы поправим его здесь одной строкой)*.

**Команды:**
```bash
# Проверка статуса сервиса до изменений
systemctl status crond.service --no-pager

# Остановка сервиса и проверка состояния
sudo systemctl stop crond.service
systemctl is-active crond.service

# Повторный запуск сервиса и проверка состояния
sudo systemctl start crond.service
systemctl is-active crond.service
```

**Результат:**
```text
[student@student-15 ~]$ systemctl status crond.service --no-pager
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Mon 2026-12-07 12:49:28 UTC; 37min ago
 Invocation: fe6946dea1884b21a22e1f5e13e59766
   Main PID: 664 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 436K (peak: 1.1M)
        CPU: 19ms
     CGroup: /system.slice/crond.service
             └─664 /usr/sbin/crond -n

Dec 07 12:49:28 student-15 systemd[1]: Started crond.service - Vixie Cron Daemon.
Dec 07 13:01:01 student-15 crond[736]: pam_tcb(crond:session): Session opened for root by (uid=0)
Dec 07 13:01:01 student-15 crond[736]: pam_tcb(crond:session): Session closed for root
[student@student-15 ~]$ sudo systemctl stop crond.service
[student@student-15 ~]$ systemctl is-active crond.service
inactive
[student@student-15 ~]$ sudo systemctl start crond.service
[student@student-15 ~]$ systemctl is-active crond.service
active
```

**Какую информацию выводит `systemctl status` (пункт 2) и разбор результата:**
* Команда `systemctl status` выводит: название и описание службы, путь к файлу юнита и статус автозагрузки (`Loaded: ...; enabled`), текущее состояние и время работы (`Active: active (running) since ...`), главный идентификатор процесса (`Main PID`), объём потребляемой памяти/CPU и последние строки системного журнала (логов) этого сервиса.
* После команды `sudo systemctl stop` утилита `is-active` вернула **`inactive`** (служба остановлена), а после `sudo systemctl start` — снова **`active`** (служба запущена).

---

## 3. Практика 2: Управление автозагрузкой сервиса и пример состояния `failed` (пункты 5–7)

**Команды:**
```bash
# Проверка статуса автозагрузки до изменений
systemctl is-enabled crond.service

# Отключение автозагрузки и проверка
sudo systemctl disable crond.service
systemctl is-enabled crond.service

# Возврат сервиса в автозагрузку и проверка
sudo systemctl enable crond.service
systemctl is-enabled crond.service

# Проверка наличия юнитов в состоянии failed в системе
systemctl --failed --no-pager
```

**Результат:**
```text
[student@student-15 ~]$ systemctl is-enabled crond.service
enabled
[student@student-15 ~]$ sudo systemctl disable crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
[student@student-15 ~]$ systemctl is-enabled crond.service
disabled
[student@student-15 ~]$ sudo systemctl enable crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
[student@student-15 ~]$ systemctl is-enabled crond.service
enabled
[student@student-15 ~]$ systemctl --failed --no-pager
  UNIT              LOAD   ACTIVE SUB    DESCRIPTION
● mdmonitor.service loaded failed failed MD array monitor

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

1 loaded units listed.
```

**Пояснение:**
* Команда `sudo systemctl disable` удалила символическую ссылку автозапуска, и команда `is-enabled` подтвердила статус **`disabled`**.
* Команда `sudo systemctl enable` восстановила ссылку автозапуска, вернув статус **`enabled`**.
* Команда `systemctl --failed` показывает список юнитов, завершившихся с ошибкой `failed` (если таких нет, система выводит `0 loaded units listed`).

---

## 4. Практика 3: Поиск systemd timers и определение запускаемого юнита (пункт 9)

**Команды:**
```bash
# Список всех активных таймеров в системе
systemctl list-timers --all --no-pager

# Просмотр конфигурации конкретного таймера (на примере systemd-tmpfiles-clean.timer)
systemctl cat systemd-tmpfiles-clean.timer --no-pager
```

**Результат:**
```text
[student@student-15 ~]$ systemctl list-timers --all --no-pager
NEXT                      LEFT LAST                         PASSED UNIT                       ACTIVATES
Tue 2026-12-08 13:04:32 …  23h Mon 2026-12-07 13:04:32 … 26min ago systemd-tmpfiles-clean.ti… systemd-tmpfiles-clean.se…

1 timers listed.
[student@student-15 ~]$ systemctl cat systemd-tmpfiles-clean.timer --no-pager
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

**Пояснение:**
* Команда `systemctl list-timers --all` вывела таблицу всех таймеров в системе: время следующего срабатывания (`NEXT`), оставшееся время (`LEFT`), время последнего запуска (`LAST`), имя самого таймера (`UNIT`) и имя юнита, который он запускает (`ACTIVATES`).
* На примере таймера **`systemd-tmpfiles-clean.timer`** видно, что он запускает сервис **`systemd-tmpfiles-clean.service`** (регулярная очистка временных каталогов системы).
