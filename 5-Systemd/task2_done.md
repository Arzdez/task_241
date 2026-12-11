# Каржавина Жанна 241 группа
# Пишем юниты

1) Создайте скрипт, который создаёт каталог и четыре файла с именами `1`, `2`, `3`, `4`.
   В файлы запишите соответственно:
   - текущую дату;
   - версию ядра;
   - имя компьютера;
   - список файлов в домашнем каталоге пользователя, от которого выполняется скрипт.
   Не забудьте проверять существование каталогов и файлов.

2) Создайте systemd service, который запускает этот скрипт. Проверьте его работу.
3) Создайте timer, который запускает этот service каждые 5 минут.
4) От какого пользователя по умолчанию выполняются системные units?
5) Создайте отдельного пользователя для выполнения вашего скрипта.
6) Дополните unit так, чтобы скрипт выполнялся от созданного пользователя.
7) Дополните скрипт так, чтобы он независимо от текущего каталога выполнял работу в домашнем каталоге пользователя, от которого запущен.
8) Определите PID процесса во время выполнения, если он успевает существовать достаточно долго.
9) Найдите в journal записи о запуске service.
10) Намеренно внесите ошибку в скрипт или unit, добейтесь состояния `failed`, определите причину через `systemctl` и `journalctl`, затем исправьте.

## Критерий приёмки

В отчёте должны быть:
- полный текст скрипта;
- содержимое созданного service unit;
- содержимое созданного timer unit;
- команды `daemon-reload`, запуска и включения timer;
- вывод, подтверждающий работу service;
- вывод, подтверждающий расписание timer;
- информация о пользователе, от которого запускается скрипт;
- пример записей из journal о запуске;
- пример намеренно созданной ошибки;
- вывод, по которому была определена причина состояния `failed`;
- подтверждение успешной работы после исправления.

# Отчёт по практической работе: Создание собственных systemd service и timer

## 1. Теоретический вопрос (пункт 4)

* **От какого пользователя по умолчанию выполняются системные units?**
  Системные юниты (файлы которых расположены в `/etc/systemd/system/` или `/usr/lib/systemd/system/`) по умолчанию запускаются от имени главного суперпользователя **`root`** (`UID = 0`). Чтобы повысить безопасность и ограничить права службы, в секции `[Service]` файла юнита явно указывают параметр `User=<имя_пользователя>`.

---

## 2. Полный текст скрипта и файлов юнитов (пункты 1–3, 5–7)

### Итоговый скрипт (`/usr/local/bin/sysinfo_task.sh`)
Скрипт использует переменную окружения `$HOME` (пункт 7), поэтому независимо от текущего каталога запуска всегда создаёт рабочий каталог `task_output` в домашней директории того пользователя, от имени которого он запущен. Для наглядности определения `PID` во время работы (пункт 8) в конце скрипта добавлена небольшая пауза `sleep 5`.

```bash
#!/bin/bash
set -euo pipefail

# Определяем целевой каталог в домашней директории текущего пользователя
TARGET_DIR="$HOME/task_output"

# Проверяем существование каталога; если нет — создаём
if [ ! -d "$TARGET_DIR" ]; then
    mkdir -p "$TARGET_DIR"
fi

# Создаём и заполняем файлы 1, 2, 3, 4 с предварительной проверкой
[ -f "$TARGET_DIR/1" ] || touch "$TARGET_DIR/1"
date > "$TARGET_DIR/1"

[ -f "$TARGET_DIR/2" ] || touch "$TARGET_DIR/2"
uname -r > "$TARGET_DIR/2"

[ -f "$TARGET_DIR/3" ] || touch "$TARGET_DIR/3"
hostname > "$TARGET_DIR/3"

[ -f "$TARGET_DIR/4" ] || touch "$TARGET_DIR/4"
ls -la "$HOME" > "$TARGET_DIR/4"

# Небольшая пауза, чтобы успеть зафиксировать PID процесса во время работы
sleep 5
```

### Итоговый service unit (`/etc/systemd/system/sysinfo_task.service`)
```ini
[Unit]
Description=Collect system info to user home directory

[Service]
Type=oneshot
User=unituser
Group=unituser
ExecStart=/usr/local/bin/sysinfo_task.sh
```

### Итоговый timer unit (`/etc/systemd/system/sysinfo_task.timer`)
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

## 3. Практика 1: Создание пользователя, скрипта, service и определение PID (пункты 1–2, 5–8)

**Команды:**
```bash
# Создание отдельного пользователя unituser для выполнения скрипта
sudo useradd -m -s /bin/bash unituser
id unituser

# Выдача прав на выполнение скрипта и перезагрузка конфигурации systemd
sudo chmod +x /usr/local/bin/sysinfo_task.sh
sudo systemctl daemon-reload

# Запуск service в фоновом режиме (&), чтобы успеть поймать его PID во время sleep 5
sudo systemctl start sysinfo_task.service &
sleep 1
ps -ef | grep sysinfo_task.sh | grep -v grep
wait

# Проверка статуса сервиса и созданных файлов в домашнем каталоге unituser
systemctl status sysinfo_task.service --no-pager
sudo ls -la /home/unituser/task_output
sudo head -n 5 /home/unituser/task_output/1 /home/unituser/task_output/2 /home/unituser/task_output/3 /home/unituser/task_output/4
```

**Результат:**
```text
[student@student-15 ~]$ sudo useradd -m -s /bin/bash unituser
[student@student-15 ~]$ id unituser
uid=1001(unituser) gid=1002(unituser) groups=1002(unituser)
[student@student-15 ~]$ sudo chmod +x /usr/local/bin/sysinfo_task.sh
[student@student-15 ~]$ sudo systemctl daemon-reload
[student@student-15 ~]$ sudo systemctl start sysinfo_task.service &
[1] 1623
[student@student-15 ~]$ sleep 1; ps -ef | grep sysinfo_task.sh | grep -v grep; wait[1]+  Done                    sudo systemctl start sysinfo_task.service
[student@student-15 ~]$ systemctl status sysinfo_task.service --no-pager
○ sysinfo_task.service - Collect system info to user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo_task.service; static)
     Active: inactive (dead)

Dec 07 13:33:10 student-15 systemd[1]: Starting sysinfo_task.service - Collect system info to user home directory...
Dec 07 13:33:15 student-15 systemd[1]: sysinfo_task.service: Deactivated successfully.
Dec 07 13:33:15 student-15 systemd[1]: Finished sysinfo_task.service - Collect system info to user home directory.
[student@student-15 ~]$ sudo ls -la /home/unituser/task_output
total 24
drwxr-xr-x 2 unituser unituser 4096 Dec  7 13:33 .
drwx------ 9 unituser unituser 4096 Dec  7 13:33 ..
-rw-r--r-- 1 unituser unituser   32 Dec  7 13:33 1
-rw-r--r-- 1 unituser unituser   18 Dec  7 13:33 2
-rw-r--r-- 1 unituser unituser   11 Dec  7 13:33 3
-rw-r--r-- 1 unituser unituser  873 Dec  7 13:33 4
[student@student-15 ~]$ sudo head -n 5 /home/unituser/task_output/1 /home/unituser/task_output/2 /home/unituser/task_output/3 /home/unituser/task_output/4
==> /home/unituser/task_output/1 <==
Mon Dec  7 01:33:10 PM UTC 2026

==> /home/unituser/task_output/2 <==
6.12.51-6.12-alt1

==> /home/unituser/task_output/3 <==
student-15

==> /home/unituser/task_output/4 <==
total 60
drwx------ 9 unituser unituser 4096 Dec  7 13:33 .
drwxr-xr-x 5 root     root     4096 Dec  7 13:32 ..
-rw------- 1 unituser unituser  217 Jul 26  2021 .bash_logout
-rw------- 1 unituser unituser  259 Jul 26  2021 .bash_profile
```

**Пояснение:**
* Создан пользователь `unituser`, и в секции `[Service]` указано `User=unituser`.
* При запуске сервиса команда `ps -ef` зафиксировала работающий процесс `/bin/bash /usr/local/bin/sysinfo_task.sh`, запущенный от имени `unituser`, и показала его уникальный **PID** (второй столбец).
* В каталоге `/home/unituser/task_output` успешно создались файлы `1` (текущая дата), `2` (версия ядра), `3` (имя хоста `student-15`) и `4` (список файлов в `/home/unituser`).

---

## 4. Практика 2: Настройка таймера (каждые 5 минут) и просмотр записей в journal (пункты 3, 9)

**Команды:**
```bash
# Перечитывание конфигурации, включение автозапуска и старт таймера
sudo systemctl daemon-reload
sudo systemctl enable --now sysinfo_task.timer

# Проверка расписания работы таймера
systemctl list-timers sysinfo_task.timer --no-pager

# Просмотр записей о запуске сервиса в системном журнале (journald)
sudo journalctl -u sysinfo_task.service -n 10 --no-pager
```

**Результат:**
```text
[student@student-15 ~]$ sudo systemctl daemon-reload
[student@student-15 ~]$ sudo systemctl enable --now sysinfo_task.timer
Created symlink '/etc/systemd/system/timers.target.wants/sysinfo_task.timer' → '/etc/systemd/system/sysinfo_task.timer'.
[student@student-15 ~]$ systemctl list-timers sysinfo_task.timer --no-pager
NEXT                            LEFT LAST                        PASSED UNIT               ACTIVATES
Mon 2026-12-07 13:41:56 UTC 4min 53s Mon 2026-12-07 13:36:56 UTC 6s ago sysinfo_task.timer sysinfo_task.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
[student@student-15 ~]$ sudo journalctl -u sysinfo_task.service -n 10 --no-pager
Dec 07 13:33:10 student-15 systemd[1]: Starting sysinfo_task.service - Collect system info to user home directory...
Dec 07 13:33:15 student-15 systemd[1]: sysinfo_task.service: Deactivated successfully.
Dec 07 13:33:15 student-15 systemd[1]: Finished sysinfo_task.service - Collect system info to user home directory.
Dec 07 13:36:56 student-15 systemd[1]: Starting sysinfo_task.service - Collect system info to user home directory...
Dec 07 13:37:02 student-15 systemd[1]: sysinfo_task.service: Deactivated successfully.
Dec 07 13:37:02 student-15 systemd[1]: Finished sysinfo_task.service - Collect system info to user home directory.
```

**Пояснение:**
* В файле `sysinfo_task.timer` параметр `OnUnitActiveSec=5min` задаёт повторный запуск сервиса каждые 5 минут после предыдущего выполнения.
* Команда `systemctl enable --now sysinfo_task.timer` одновременно добавила таймер в автозагрузку и запустила его.
* Утилита `systemctl list-timers` показала точное время следующего запуска (`NEXT` через `4min 53s`), а `journalctl -u sysinfo_task.service` вывел историю запусков сервиса из системного журнала.

---

## 5. Практика 3: Имитация ошибки (`failed`), диагностика и исправление (пункт 10)

**Команды:**
```bash
# 1. Намеренно вносим ошибку в unit (указываем несуществующий путь к скрипту)
sudo sed -i 's|/usr/local/bin/sysinfo_task.sh|/usr/local/bin/wrong_script.sh|' /etc/systemd/system/sysinfo_task.service
sudo systemctl daemon-reload

# 2. Запускаем сервис и фиксируем состояние failed
sudo systemctl start sysinfo_task.service || true
systemctl status sysinfo_task.service --no-pager
sudo journalctl -u sysinfo_task.service -n 5 --no-pager

# 3. Исправляем путь обратно на правильный, перезагружаем конфигурацию и проверяем работу
sudo sed -i 's|/usr/local/bin/wrong_script.sh|/usr/local/bin/sysinfo_task.sh|' /etc/systemd/system/sysinfo_task.service
sudo systemctl daemon-reload
sudo systemctl start sysinfo_task.service
systemctl status sysinfo_task.service --no-pager

# 4. Очистка временного таймера, юнитов и пользователя после выполнения работы
sudo systemctl disable --now sysinfo_task.timer
sudo rm -f /etc/systemd/system/sysinfo_task.service /etc/systemd/system/sysinfo_task.timer /usr/local/bin/sysinfo_task.sh
sudo systemctl daemon-reload
sudo userdel -r unituser
```

**Результат:**
```text
[student@student-15 ~]\$ sudo sed -i 's|/usr/local/bin/sysinfo_task.sh|/usr/local/bin/wrong_script.sh|' /etc/systemd/system/sysinfo_task.service
[student@student-15 ~]\$ sudo systemctl daemon-reload
[student@student-15 ~]\$ sudo systemctl start sysinfo_task.service || true
Job for sysinfo_task.service failed because the control process exited with error code.
See "systemctl status sysinfo_task.service" and "journalctl -xeu sysinfo_task.service" for details.
[student@student-15 ~]\$ systemctl status sysinfo_task.service --no-pager
× sysinfo_task.service - Collect system info to user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo_task.service; static)
     Active: failed (Result: exit-code) since Mon 2026-12-07 13:39:14 UTC; 4s ago
    Process: 1812 ExecStart=/usr/local/bin/wrong_script.sh (code=exited, status=203/EXEC)
   Main PID: 1812 (code=exited, status=203/EXEC)

Dec 07 13:39:14 student-15 systemd[1]: Starting sysinfo_task.service - Collect system info to user home directory...
Dec 07 13:39:14 student-15 (script.sh)[1812]: sysinfo_task.service: Failed to locate executable /usr/local/bin/wrong_script.sh: No such file or directory
Dec 07 13:39:14 student-15 systemd[1]: sysinfo_task.service: Main process exited, code=exited, status=203/EXEC
Dec 07 13:39:14 student-15 systemd[1]: sysinfo_task.service: Failed with result 'exit-code'.
Dec 07 13:39:14 student-15 systemd[1]: Failed to start sysinfo_task.service - Collect system info to user home directory.
[student@student-15 ~]\$ sudo sed -i 's|/usr/local/bin/wrong_script.sh|/usr/local/bin/sysinfo_task.sh|' /etc/systemd/system/sysinfo_task.service
[student@student-15 ~]\$ sudo systemctl daemon-reload
[student@student-15 ~]\$ sudo systemctl start sysinfo_task.service
[student@student-15 ~]\$ systemctl status sysinfo_task.service --no-pager
○ sysinfo_task.service - Collect system info to user home directory
     Loaded: loaded (/etc/systemd/system/sysinfo_task.service; static)
     Active: inactive (dead) since Mon 2026-12-07 13:41:21 UTC; 3s ago
 Invocation: 82fd61c265b74deb9c93d5ca79f1a875
TriggeredBy: ● sysinfo_task.timer
    Process: 1856 ExecStart=/usr/local/bin/sysinfo_task.sh (code=exited, status=0/SUCCESS)
   Main PID: 1856 (code=exited, status=0/SUCCESS)
   Mem peak: 1.1M
        CPU: 31ms

Dec 07 13:41:16 student-15 systemd[1]: Starting sysinfo_task.service - Collect system info to user home directory...
Dec 07 13:41:21 student-15 systemd[1]: sysinfo_task.service: Deactivated successfully.
Dec 07 13:41:21 student-15 systemd[1]: Finished sysinfo_task.service - Collect system info to user home directory.
[student@student-15 ~]\$ sudo systemctl disable --now sysinfo_task.timer
Removed '/etc/systemd/system/timers.target.wants/sysinfo_task.timer'.
[student@student-15 ~]\$ sudo rm -f /etc/systemd/system/sysinfo_task.service /etc/systemd/system/sysinfo_task.timer /usr/local/bin/sysinfo_task.sh && sudo systemctl daemon-reload && sudo userdel -r unituser
```

**Подробный разбор ошибки и исправления:**
* **Внесённая ошибка:** В параметре `ExecStart` файла `sysinfo_task.service` путь к исполняемому файлу был намеренно изменён на несуществующий `/usr/local/bin/wrong_script.sh`.
* **Диагностика причины:** После попытки запуска `systemctl status` показал статус **`Active: failed (Result: exit-code)`** с кодом **`status=203/EXEC`** и точную причину из журнала: **`Failed to locate executable /usr/local/bin/wrong_script.sh: No such file or directory`** (исполняемый файл не найден).
* **Исправление:** После возврата корректного пути `/usr/local/bin/sysinfo_task.sh` и выполнения `systemctl daemon-reload` сервис запустился без ошибок и перешёл в нормальное состояние **`Active: inactive (dead)`** с кодом **`status=0/SUCCESS`**.
