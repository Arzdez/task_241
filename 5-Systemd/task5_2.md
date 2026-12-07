# Практическая работа №5 (Часть 2): Создание собственных юнитов и таймеров `systemd`

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Пользователь выполнения и разработанный скрипт (`/usr/local/bin/sysinfo_task.sh`)
* **От какого пользователя по умолчанию выполняются системные units?**
  Системные юниты (расположенные в `/etc/systemd/system/` и `/usr/lib/systemd/system/`) по умолчанию запускаются от имени суперпользователя **`root`** (если в секции `[Service]` не указаны директивы `User=` и `Group=`).
* Для безопасного выполнения задачи создана отдельная непривилегированная учётная запись **`unituser`** (`sudo useradd -m -s /bin/bash unituser`).
* Скрипт использует переменную окружения **`$HOME`**, благодаря чему независимо от текущего рабочего каталога (`WorkingDirectory`) выполняет работу строго в домашнем каталоге пользователя, от имени которого запущен (`/home/unituser/sysinfo_out`), предварительно проверяя существование целевой директории (`if [ ! -d "$TARGET_DIR" ]`).

### Полный текст скрипта `/usr/local/bin/sysinfo_task.sh`:
```bash
#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${HOME}/sysinfo_out"

if [ ! -d "$TARGET_DIR" ]; then
    mkdir -p "$TARGET_DIR"
fi

date > "${TARGET_DIR}/1"
uname -r > "${TARGET_DIR}/2"
hostname > "${TARGET_DIR}/3"
ls -la "$HOME" > "${TARGET_DIR}/4"
sleep 3
```

---

## 2. Созданные юниты `systemd` (`.service` и `.timer`)

### Содержимое `/etc/systemd/system/sysinfo_task.service`:
```ini
[Unit]
Description=Collect system info to user home directory

[Service]
Type=oneshot
User=unituser
Group=unituser
ExecStart=/usr/local/bin/sysinfo_task.sh

[Install]
WantedBy=multi-user.target
```

### Содержимое `/etc/systemd/system/sysinfo_task.timer`:
```ini
[Unit]
Description=Run sysinfo_task.service every 5 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Unit=sysinfo_task.service

[Install]
WantedBy=timers.target
```

---

## 3. Активация конфигурации, определение PID во время работы и проверка результатов
* После создания файлов юнитов выполнена перезагрузка конфигурации менеджера `systemd` (`sudo systemctl daemon-reload`), включение и запуск таймера (`sudo systemctl enable --now sysinfo_task.timer`), а также запуск сервиса (`sudo systemctl start --no-block sysinfo_task.service`).
* Во время выполнения скрипта (во время 3-секундной паузы) команда `systemctl status` зафиксировала состояние `Active: activating (start)` и основной идентификатор процесса **`Main PID: 1605 (bash)`** (с дочерним процессом `1617 sleep 3`).
* Все четыре файла (`1`, `2`, `3`, `4`) созданы в `/home/unituser/sysinfo_out` от имени владельца `unituser:unituser` и содержат дату, версию ядра (`6.12.51-6.12-alt1`), имя компьютера (`student-22`) и список файлов домашнего каталога.
* Вывод `systemctl list-timers` подтверждает активное расписание таймера со следующим срабатыванием через ~4 минуты (`LEFT: 4min 1s`).

```text
[student@student-22 ~]$ sudo systemctl daemon-reload && sudo systemctl enable --now sysinfo_task.timer && sudo systemctl start --no-block sysinfo_task.service && sleep 1 && systemctl status sysinfo_task.service --no-pager
Created symlink '/etc/systemd/system/timers.target.wants/sysinfo_task.timer' → '/etc/systemd/system/sysinfo_task.timer'.
● sysinfo_task.service - Collect system info to user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo_task.service; disabled; preset: disabled)
     Active: activating (start) since Sun 2026-12-06 10:57:29 UTC; 1s ago
        Job: 851
 Invocation: 30207c8c3b3449788f34012a9e6c743c
TriggeredBy: ● sysinfo_task.timer
   Main PID: 1605 (bash)
      Tasks: 2 (limit: 1728)
     Memory: 920K (peak: 1.1M)
        CPU: 33ms
     CGroup: /system.slice/sysinfo_task.service
             ├─1605 bash /usr/local/bin/sysinfo_task.sh
             └─1617 sleep 3

Dec 06 10:57:29 student-22 systemd[1]: Starting sysinfo_task.service - …y...

[student@student-22 ~]$ sudo ls -la /home/unituser/sysinfo_out && sudo head -n 5 /home/unituser/sysinfo_out/1 /home/unituser/sysinfo_out/2 /home/unituser/sysinfo_out/3 /home/unituser/sysinfo_out/4 && systemctl list-timers sysinfo_task.timer --no-pager
total 24
drwxr-xr-x 2 unituser unituser 4096 Dec  6 10:57 .
drwx------ 9 unituser unituser 4096 Dec  6 10:57 ..
-rw-r--r-- 1 unituser unituser   32 Dec  6 10:57 1
-rw-r--r-- 1 unituser unituser   18 Dec  6 10:57 2
-rw-r--r-- 1 unituser unituser   11 Dec  6 10:57 3
-rw-r--r-- 1 unituser unituser  873 Dec  6 10:57 4
==> /home/unituser/sysinfo_out/1 <==
Sun Dec  6 10:57:46 AM UTC 2026

==> /home/unituser/sysinfo_out/2 <==
6.12.51-6.12-alt1

==> /home/unituser/sysinfo_out/3 <==
student-22

==> /home/unituser/sysinfo_out/4 <==
total 60
drwx------ 9 unituser unituser 4096 Dec  6 10:57 .
drwxr-xr-x 6 root     root     4096 Dec  6 10:57 ..
-rw------- 1 unituser unituser  217 Jul 26  2021 .bash_logout
-rw------- 1 unituser unituser  259 Jul 26  2021 .bash_profile
NEXT             LEFT LAST                PASSED UNIT          ACTIVATES
Sun 2026-12-… 4min 1s Sun 2026-12-… 1min 15s ago sysinfo_task… sysinfo_task…

1 timers listed.
```

---

## 4. Записи в журнале `journald`, моделирование ошибки (`failed`) и восстановление
1. **Записи о запуске в `journalctl`:** просмотр журнала командой `sudo journalctl -u sysinfo_task.service` отображает события запуска (`Starting...`), деактивации и успешного завершения (`Finished sysinfo_task.service`).
2. **Намеренное внесение ошибки:** в скрипте `/usr/local/bin/sysinfo_task.sh` команда `hostname` была заменена на несуществующую команду `broken_command_error`. При запуске сервис перешёл в состояние **`Active: failed (Result: exit-code)`**, а `systemctl status` указал причину — код возврата **`status=127`** (в командной оболочке Linux код `127` означает *«command not found»*).
3. **Исправление и восстановление:** после возврата команды `hostname`, сброса флага сбоя (`sudo systemctl reset-failed sysinfo_task.service`) и повторного запуска `systemctl status` подтвердил успешное выполнение (**`code=exited, status=0/SUCCESS`**).

```text
[student@student-22 ~]\$ sudo journalctl -u sysinfo_task.service -n 10 --no-pager && sudo sed -i 's/hostname/broken_command_error/' /usr/local/bin/sysinfo_task.sh && sudo systemctl start sysinfo_task.service; systemctl status sysinfo_task.service --no-pager
Dec 06 10:57:29 student-22 systemd[1]: Starting sysinfo_task.service - Collect system info to user home directory...
Dec 06 10:57:32 student-22 systemd[1]: sysinfo_task.service: Deactivated successfully.
Dec 06 10:57:32 student-22 systemd[1]: Finished sysinfo_task.service - Collect system info to user home directory.
Job for sysinfo_task.service failed because the control process exited with error code.
See "systemctl status sysinfo_task.service" and "journalctl -xeu sysinfo_task.service" for details.
× sysinfo_task.service - Collect system info to user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo_task.service; disabled; preset: disabled)
     Active: failed (Result: exit-code) since Sun 2026-12-06 10:57:37 UTC; 18ms ago
 Invocation: 75d03c49b0e5447196e977500cf33762
TriggeredBy: ● sysinfo_task.timer
    Process: 1633 ExecStart=/usr/local/bin/sysinfo_task.sh (code=exited, status=127)
   Main PID: 1633 (code=exited, status=127)
   Mem peak: 1.1M
        CPU: 21ms

Dec 06 10:57:37 student-22 systemd[1]: Starting sysinfo_task.service - …y...

[student@student-22 ~]\$ sudo sed -i 's/broken_command_error/hostname/' /usr/local/bin/sysinfo_task.sh && sudo systemctl reset-failed sysinfo_task.service && sudo systemctl start sysinfo_task.service && systemctl status sysinfo_task.service --no-pager
○ sysinfo_task.service - Collect system info to user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo_task.service; disabled; preset: disabled)
     Active: inactive (dead) since Sun 2026-12-06 10:57:49 UTC; 20ms ago
 Invocation: 62df7b57f74b40cc9b2dcf187815768c
TriggeredBy: ● sysinfo_task.timer
    Process: 1656 ExecStart=/usr/local/bin/sysinfo_task.sh (code=exited, status=0/SUCCESS)
   Main PID: 1656 (code=exited, status=0/SUCCESS)
   Mem peak: 1.1M
        CPU: 33ms

Dec 06 10:57:46 student-22 systemd[1]: Starting sysinfo_task.service - …y...
Dec 06 10:57:49 student-22 systemd[1]: sysinfo_task.service: Deactivate…lly.
Dec 06 10:57:49 student-22 systemd[1]: Finished sysinfo_task.service - …ory.
```
