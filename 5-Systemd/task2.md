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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

### Скрипт и описание юнитов

Скрипт определяет домашний каталог через UID процесса. В reports21 он записывает дату, версию ядра, имя узла и список файлов домашнего каталога. Перед записью проверяет типы существующих объектов.

```console
$ sudo useradd -m -s /usr/sbin/nologin lab21
$ id lab21
uid=1001(lab21) gid=1002(lab21) группы=1002(lab21)
$ sudo install -d /usr/local/bin
```

Файл `/usr/local/bin/lab21.sh`

```bash
#!/bin/bash
set -eu
cd "$(getent passwd "$(id -u)" | cut -d: -f6)"
mkdir -p reports21
cd reports21
for n in 1 2 3 4; do
 if [[ -L $n || ( -e $n && ! -f $n ) ]]; then exit 1; fi
done
date > 1
uname -r > 2
hostname > 3
ls -la .. > 4
echo "User=$(id -un) PID=$$ Directory=$PWD"
sleep 4
```

```console
$ sudo chmod 755 /usr/local/bin/lab21.sh
```

Файл `/etc/systemd/system/lab21.service`

```ini
[Unit]
Description=Lab 21 system report
[Service]
Type=oneshot
ExecStart=/usr/local/bin/lab21.sh
[Install]
WantedBy=multi-user.target
```

Файл `/etc/systemd/system/lab21.timer`

```ini
[Unit]
Description=Lab 21 timer
[Timer]
OnActiveSec=15s
OnUnitActiveSec=5min
AccuracySec=1s
Unit=lab21.service
[Install]
WantedBy=timers.target
```

### Запуск с разными правами

Системный сервис без `User=` по умолчанию запускается от root. Это подтвердилось при первом запуске. После добавления User=lab21 процесс с PID 40304 запустился от отдельного пользователя.

```console
$ sudo systemctl daemon-reload
$ sudo systemctl start lab21.service
$ sudo journalctl -u lab21.service -n 6 --no-pager
дек 10 15:09:34 student-21 systemd[1]: Starting lab21.service - Lab 21 system report...
дек 10 15:09:35 student-21 lab21.sh[40237]: User=root PID=40237 Directory=/root/reports21
дек 10 15:09:39 student-21 systemd[1]: lab21.service: Deactivated successfully.
дек 10 15:09:39 student-21 systemd[1]: Finished lab21.service - Lab 21 system report.
$ sudo sed -i '/^Type=oneshot/a User=lab21' /etc/systemd/system/lab21.service
$ sudo systemctl daemon-reload
$ systemctl cat lab21.service
# /etc/systemd/system/lab21.service
[Unit]
Description=Lab 21 system report
[Service]
Type=oneshot
User=lab21
ExecStart=/usr/local/bin/lab21.sh
[Install]
WantedBy=multi-user.target
$ sudo systemctl start --no-block lab21.service
$ sleep 1
$ systemctl show lab21.service -p MainPID -p User
MainPID=40304
User=lab21
$ sudo cat /home/lab21/reports21/1 /home/lab21/reports21/2 /home/lab21/reports21/3 /home/lab21/reports21/4
Thu Dec 10 03:09:40 PM UTC 2026
6.12.51-6.12-alt1
student-21
total 60
drwx------ 9 lab21 lab21 4096 Dec 10 15:09 .
drwxr-xr-x 4 root  root  4096 Dec 10 15:09 ..
-rw------- 1 lab21 lab21  217 Jul 26  2021 .bash_logout
-rw------- 1 lab21 lab21  259 Jul 26  2021 .bash_profile
-rw------- 1 lab21 lab21  188 Jul 26  2021 .bashrc
drwx------ 2 lab21 lab21 4096 Jul 26  2021 .cache
drwx------ 2 lab21 lab21 4096 Jul 26  2021 .config
drwx------ 3 lab21 lab21 4096 Oct  7  2025 .local
-rw------- 1 lab21 lab21   17 Jul 26  2021 .lpoptions
drwx------ 3 lab21 lab21 4096 Oct  7  2025 .mutt
drwxr-xr-x 2 lab21 lab21 4096 Dec 10 15:09 reports21
-rw------- 1 lab21 lab21  121 Jul 26  2021 .rpmmacros
drwx------ 2 lab21 lab21 4096 Oct  7  2025 .ssh
-rwx------ 1 lab21 lab21  319 Jul 26  2021 .xprofile
drwx------ 2 lab21 lab21 4096 Jul 26  2021 .xsession.d
$ sleep 4
```

### Ошибка и исправление

Для демонстрации ошибки заменил ExecStart на /bin/false. Команда возвращает код 1. После диагностики вернул путь к скрипту и перечитал конфигурацию.

```console
$ sudo sed -i 's|^ExecStart=.*|ExecStart=/bin/false|' /etc/systemd/system/lab21.service
$ sudo systemctl daemon-reload
$ sudo systemctl start lab21.service
Job for lab21.service failed because the control process exited with error code.
See "systemctl status lab21.service" and "journalctl -xeu lab21.service" for details.
$ systemctl status lab21.service --no-pager -l
× lab21.service - Lab 21 system report
     Loaded: loaded (/etc/systemd/system/lab21.service; disabled; preset: disabled)
     Active: failed (Result: exit-code) since Thu 2026-12-10 15:09:45 UTC; 24ms ago
 Invocation: bcce897a9dd84172968222c3e81ed7fb
    Process: 40374 ExecStart=/bin/false (code=exited, status=1/FAILURE)
   Main PID: 40374 (code=exited, status=1/FAILURE)
   Mem peak: 1.2M
        CPU: 6ms

дек 10 15:09:45 student-21 systemd[1]: Starting lab21.service - Lab 21 system report...
дек 10 15:09:45 student-21 systemd[1]: lab21.service: Main process exited, code=exited, status=1/FAILURE
дек 10 15:09:45 student-21 systemd[1]: lab21.service: Failed with result 'exit-code'.
дек 10 15:09:45 student-21 systemd[1]: Failed to start lab21.service - Lab 21 system report.
$ sudo journalctl -u lab21.service -n 10 --no-pager
дек 10 15:09:39 student-21 systemd[1]: lab21.service: Deactivated successfully.
дек 10 15:09:39 student-21 systemd[1]: Finished lab21.service - Lab 21 system report.
дек 10 15:09:39 student-21 systemd[1]: Starting lab21.service - Lab 21 system report...
дек 10 15:09:40 student-21 lab21.sh[40304]: User=lab21 PID=40304 Directory=/home/lab21/reports21
дек 10 15:09:44 student-21 systemd[1]: lab21.service: Deactivated successfully.
дек 10 15:09:44 student-21 systemd[1]: Finished lab21.service - Lab 21 system report.
дек 10 15:09:45 student-21 systemd[1]: Starting lab21.service - Lab 21 system report...
дек 10 15:09:45 student-21 systemd[1]: lab21.service: Main process exited, code=exited, status=1/FAILURE
дек 10 15:09:45 student-21 systemd[1]: lab21.service: Failed with result 'exit-code'.
дек 10 15:09:45 student-21 systemd[1]: Failed to start lab21.service - Lab 21 system report.
$ sudo sed -i 's|^ExecStart=.*|ExecStart=/usr/local/bin/lab21.sh|' /etc/systemd/system/lab21.service
$ sudo systemctl daemon-reload
$ sudo systemctl start lab21.service
$ systemctl show lab21.service -p Result -p ExecMainStatus
Result=success
ExecMainStatus=0
```

### Проверка таймера

```console
$ sudo systemctl enable --now lab21.timer
Created symlink '/etc/systemd/system/timers.target.wants/lab21.timer' → '/etc/systemd/system/lab21.timer'.
$ systemctl show lab21.timer -p Triggers
Triggers=lab21.service
$ systemctl list-timers --all --no-pager --full
NEXT                        LEFT LAST                         PASSED UNIT                         ACTIVATES
Thu 2026-12-10 15:10:13 UTC  14s -                                 - lab21.timer                  lab21.service
Thu 2026-12-10 23:28:27 UTC   8h Wed 2026-12-09 23:28:27 UTC 15h ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

2 timers listed.
$ sleep 21
$ systemctl status lab21.timer --no-pager -l
● lab21.timer - Lab 21 timer
     Loaded: loaded (/etc/systemd/system/lab21.timer; enabled; preset: disabled)
     Active: active (waiting) since Thu 2026-12-10 15:09:58 UTC; 21s ago
 Invocation: c9f1894ca2dd457185c84d292acd5c28
    Trigger: Thu 2026-12-10 15:15:13 UTC; 4min 54s left
   Triggers: ● lab21.service

дек 10 15:09:58 student-21 systemd[1]: Started lab21.timer - Lab 21 timer.
дек 10 15:10:13 student-21 systemd[1]: Starting lab21.service - Lab 21 system report...
дек 10 15:10:13 student-21 lab21.sh[40696]: User=lab21 PID=40696 Directory=/home/lab21/reports21
дек 10 15:10:17 student-21 systemd[1]: lab21.service: Deactivated successfully.
дек 10 15:10:17 student-21 systemd[1]: Finished lab21.service - Lab 21 system report.
```

### Результат запуска

После исправления сервис завершился с кодом 0. Таймер впервые вызвал службу в 15:10:13 UTC. Следующий вызов был назначен на 15:15:13 UTC. Журнал показал повторный запуск в 15:15:14 UTC.

### Повторное срабатывание по таймеру

```console
дек 10 15:15:14 student-21 systemd[1]: Starting lab21.service - Lab 21 system report...
дек 10 15:15:14 student-21 lab21.sh[40721]: User=lab21 PID=40721 Directory=/home/lab21/reports21
дек 10 15:15:18 student-21 systemd[1]: lab21.service: Deactivated successfully.
дек 10 15:15:18 student-21 systemd[1]: Finished lab21.service - Lab 21 system report.
```
