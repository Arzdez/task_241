# Пишем юниты

## 1. Скрипт сбора системной информации (`/usr/local/bin/sysinfo_collector.sh`)

Скрипт определяет домашний каталог пользователя, от имени которого он запущен (`TARGET_HOME`), проверяет существование целевого каталога `sys_report` и файлов `1`, `2`, `3`, `4` (создавая их при необходимости), записывает в них текущую дату, версию ядра, имя хоста и список файлов домашнего каталога, а также делает паузу `sleep 3` для возможности отследить PID процесса во время работы.

Полный текст скрипта:

```bash
#!/usr/bin/env bash
set -euo pipefail

CURRENT_USER="$(id -un)"
TARGET_HOME="${HOME:-$(getent passwd "$CURRENT_USER" | cut -d: -f6)}"
OUT_DIR="${TARGET_HOME}/sys_report"

[[ -d "$OUT_DIR" ]] || mkdir -p "$OUT_DIR"

for f in 1 2 3 4; do
    [[ -f "${OUT_DIR}/${f}" ]] || touch "${OUT_DIR}/${f}"
done

date > "${OUT_DIR}/1"
uname -r > "${OUT_DIR}/2"
hostname > "${OUT_DIR}/3"
ls -la "$TARGET_HOME" > "${OUT_DIR}/4"

sleep 3
```

## 2–3, 5–6. Создание отдельного пользователя, service unit и timer unit

Создан отдельный пользователь `unitworker` с домашним каталогом `/home/unitworker`:

```bash
sudo useradd -m -s /bin/bash unitworker
```

### Содержимое service unit (`/etc/systemd/system/sysinfo-collector.service`):

```ini
[Unit]
Description=Collect system info into user home directory

[Service]
Type=oneshot
User=unitworker
Group=unitworker
ExecStart=/usr/local/bin/sysinfo_collector.sh
```

### Содержимое timer unit (`/etc/systemd/system/sysinfo-collector.timer`):

```ini
[Unit]
Description=Run sysinfo-collector every 5 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Unit=sysinfo-collector.service

[Install]
WantedBy=timers.target
```

### Команды перечитывания конфигурации `systemd`, включения и запуска таймера и сервиса:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now sysinfo-collector.timer
sudo systemctl start --no-block sysinfo-collector.service
```

Вывод при включении таймера:

```text
Created symlink '/etc/systemd/system/timers.target.wants/sysinfo-collector.timer' → '/etc/systemd/system/sysinfo-collector.timer'.
```

### Проверка работы сервиса, созданных файлов и расписания таймера:

```bash
sudo ls -la /home/unitworker/sys_report && sudo head -n 5 /home/unitworker/sys_report/1 /home/unitworker/sys_report/2 /home/unitworker/sys_report/3 /home/unitworker/sys_report/4 && systemctl list-timers sysinfo-collector.timer --no-pager
```

Полученный результат:

```text
total 24
drwxr-xr-x 2 unitworker unitworker 4096 Dec  8 12:51 .
drwx------ 9 unitworker unitworker 4096 Dec  8 12:51 ..
-rw-r--r-- 1 unitworker unitworker   32 Dec  8 12:51 1
-rw-r--r-- 1 unitworker unitworker   18 Dec  8 12:51 2
-rw-r--r-- 1 unitworker unitworker   11 Dec  8 12:51 3
-rw-r--r-- 1 unitworker unitworker  932 Dec  8 12:51 4
==> /home/unitworker/sys_report/1 <==
Tue Dec  8 12:51:23 PM UTC 2026

==> /home/unitworker/sys_report/2 <==
6.12.51-6.12-alt1

==> /home/unitworker/sys_report/3 <==
student-05

==> /home/unitworker/sys_report/4 <==
total 60
drwx------ 9 unitworker unitworker 4096 Dec  8 12:51 .
drwxr-xr-x 6 root       root       4096 Dec  8 12:49 ..
-rw------- 1 unitworker unitworker  217 Jul 26  2021 .bash_logout
-rw------- 1 unitworker unitworker  259 Jul 26  2021 .bash_profile
NEXT                      LEFT LAST                   PASSED UNIT                   ACTIVATES
Tue 2026-12-08 12:56… 4min 55s Tue 2026-12-08 12:51:… 4s ago sysinfo-collector.tim… sysinfo-collector.ser…
1 timers listed.
```

## 4. От какого пользователя по умолчанию выполняются системные units?

По умолчанию системные юниты `systemd` (размещённые в `/etc/systemd/system/` и `/usr/lib/systemd/system/`) выполняются от имени суперпользователя **`root`** (`UID = 0`), если в секции `[Service]` явно не заданы директивы `User=` и `Group=`.

## 7. Работа скрипта в домашнем каталоге пользователя независимо от текущего рабочего каталога

В скрипте не используются относительные пути (вроде `./sys_report`). Вместо этого скрипт автоматически определяет домашний каталог текущего пользователя через переменную окружения `HOME` с резервным получением из базы учётных записей `getent passwd`:

```bash
CURRENT_USER="$(id -un)"
TARGET_HOME="${HOME:-$(getent passwd "$CURRENT_USER" | cut -d: -f6)}"
OUT_DIR="${TARGET_HOME}/sys_report"
```

Благодаря этому все файлы (`1`..`4`) гарантированно создаются в `/home/unitworker/sys_report` независимо от того, какой каталог задан в `WorkingDirectory=` юнита.

## 8. Определение PID процесса во время выполнения

Во время трёхсекундной работы сервиса выполнен поиск активного процесса:

```bash
ps -ef | grep sysinfo_collector | grep -v grep
```

Полученный результат:

```text
unitwor+    1619       1  0 12:51 ?        00:00:00 bash /usr/local/bin/sysinfo_collector.sh
```

Краткое пояснение результата: во время выполнения скрипту присвоен **`PID = 1619`**, родительский процесс — `PID = 1` (`systemd`), владелец процесса — пользователь `unitworker`.

## 9. Записи о запуске service в `journald`

Использованная команда:

```bash
sudo journalctl -u sysinfo-collector.service -n 10 --no-pager
```

Полученный результат:

```text
Dec 08 12:51:22 student-05 systemd[1]: Starting sysinfo-collector.service - Collect system info into user home directory...
Dec 08 12:51:26 student-05 systemd[1]: sysinfo-collector.service: Deactivated successfully.
Dec 08 12:51:26 student-05 systemd[1]: Finished sysinfo-collector.service - Collect system info into user home directory.
```

## 10. Имитация ошибки, диагностика состояния `failed` и исправление

### 10.1) Внесение ошибки в unit-файл и запуск сервиса

В директиве `ExecStart` указан путь к несуществующему файлу `/usr/local/bin/non_existent_script.sh`, после чего выполнены `daemon-reload` и попытка запуска:

```bash
sudo sed -i 's|ExecStart=/usr/local/bin/sysinfo_collector.sh|ExecStart=/usr/local/bin/non_existent_script.sh|' /etc/systemd/system/sysinfo-collector.service
sudo systemctl daemon-reload
sudo systemctl start sysinfo-collector.service
```

Результат запуска:

```text
Job for sysinfo-collector.service failed because the control process exited with error code.
See "systemctl status sysinfo-collector.service" and "journalctl -xeu sysinfo-collector.service" for details.
```

### 10.2) Диагностика причины через `systemctl status` и `journalctl`

Использованные команды:

```bash
systemctl status sysinfo-collector.service --no-pager
sudo journalctl -u sysinfo-collector.service -n 5 --no-pager
```

Полученный результат:

```text
× sysinfo-collector.service - Collect system info into user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo-collector.service; static)
     Active: failed (Result: exit-code) since Tue 2026-12-08 12:53:21 UTC; 25ms ago
 Invocation: f45250202a0a4e56b5b5aaafff27ec98
TriggeredBy: ● sysinfo-collector.timer
    Process: 1706 ExecStart=/usr/local/bin/non_existent_script.sh (code=exited, status=203/EXEC)
   Main PID: 1706 (code=exited, status=203/EXEC)

Dec 08 12:53:21 student-05 (cript.sh)[1706]: sysinfo-collector.service: Unable to locate executable '/usr/local/bin/non_existent_script.sh': No such file or directory
Dec 08 12:53:21 student-05 (cript.sh)[1706]: sysinfo-collector.service: Failed at step EXEC spawning /usr/local/bin/non_existent_script.sh: No such file or directory
Dec 08 12:53:21 student-05 systemd[1]: sysinfo-collector.service: Main process exited, code=exited, status=203/EXEC
Dec 08 12:53:21 student-05 systemd[1]: sysinfo-collector.service: Failed with result 'exit-code'.
Dec 08 12:53:21 student-05 systemd[1]: Failed to start sysinfo-collector.service - Collect system info into user home directory.
```

**Причина сбоя:** сервис перешёл в состояние `failed (Result: exit-code)` с кодом **`status=203/EXEC`**, так как `systemd` не смог обнаружить исполняемый файл `/usr/local/bin/non_existent_script.sh` (`No such file or directory`).

### 10.3) Исправление конфигурации и подтверждение успешной работы

Восстановлен корректный путь `ExecStart=/usr/local/bin/sysinfo_collector.sh`, перечитана конфигурация и выполнен повторный запуск:

```bash
sudo sed -i 's|ExecStart=/usr/local/bin/non_existent_script.sh|ExecStart=/usr/local/bin/sysinfo_collector.sh|' /etc/systemd/system/sysinfo-collector.service
sudo systemctl daemon-reload
sudo systemctl start sysinfo-collector.service
systemctl status sysinfo-collector.service --no-pager
```

Полученный результат:

```text
○ sysinfo-collector.service - Collect system info into user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo-collector.service; static)
     Active: inactive (dead) since Tue 2026-12-08 12:53:25 UTC; 23ms ago
 Invocation: 791fcfce89a743218bb08222cf7e53d1
TriggeredBy: ● sysinfo-collector.timer
    Process: 1761 ExecStart=/usr/local/bin/sysinfo_collector.sh (code=exited, status=0/SUCCESS)
   Main PID: 1761 (code=exited, status=0/SUCCESS)
   Mem peak: 1.2M
        CPU: 39ms

Dec 08 12:53:22 student-05 systemd[1]: Starting sysinfo-collector.service - Collect system info in…tory...
Dec 08 12:53:25 student-05 systemd[1]: sysinfo-collector.service: Deactivated successfully.
Dec 08 12:53:25 student-05 systemd[1]: Finished sysinfo-collector.service - Collect system info in…ectory.
```

Краткое пояснение результата: юнит `Type=oneshot` успешно выполнил скрипт (`status=0/SUCCESS`) и штатно завершился (`Finished sysinfo-collector.service`).

## Критерий приёмки

- **Полный текст скрипта:** приведён в пункте 1 (`/usr/local/bin/sysinfo_collector.sh`).
- **Содержимое созданного service unit:** приведено в пункте 2 (`/etc/systemd/system/sysinfo-collector.service`).
- **Содержимое созданного timer unit:** приведено в пункте 2 (`/etc/systemd/system/sysinfo-collector.timer`).
- **Команды `daemon-reload`, запуска и включения timer:** приведены (`sudo systemctl daemon-reload`, `sudo systemctl enable --now sysinfo-collector.timer`, пункт 2).
- **Вывод, подтверждающий работу service:** приведён (созданные файлы `1`..`4` с актуальным содержимым в `/home/unitworker/sys_report`, пункт 2).
- Вывод, подтверждающий расписание timer: приведён (systemctl list-timers sysinfo-collector.timer --no-pager, пункт 2).
- Информация о пользователе, от которого запускается скрипт: приведена (User=unitworker, владелец файлов и процесса unitworker, пункты 2, 4 и 8).
- Пример записей из journal о запуске: приведён вывод journalctl -u sysinfo-collector.service (пункт 9).
- Пример намеренно созданной ошибки и диагностика failed: приведены (status=203/EXEC, Unable to locate executable '/usr/local/bin/non_existent_script.sh', пункт 10).
- Подтверждение успешной работы после исправления: приведено (status=0/SUCCESS, Finished sysinfo-collector.service, пункт 10.3).
