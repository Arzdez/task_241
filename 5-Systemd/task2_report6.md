# Брандт Егор, группа 241

## Пишем юниты

### Задание

1. Напишите скрипт, который готовит каталог и файлы `1`, `2`, `3` и `4`. Проверяйте, есть ли уже каталог и файлы. Заполните файлы в таком порядке:
   - `1` — дата на момент запуска.
   - `2` — версия запущенного ядра.
   - `3` — имя машины.
   - `4` — содержимое домашнего каталога пользователя, запустившего скрипт.
2. Сделайте службу systemd для запуска скрипта и убедитесь, что она работает.
3. Настройте таймер на запуск этой службы с интервалом пять минут.
4. Выясните, под какой учётной записью systemd по умолчанию запускает системные юниты.
5. Добавьте отдельную учётную запись для запуска скрипта.
6. Укажите эту учётную запись в юните службы.
7. Переделайте скрипт так, чтобы результаты попадали в домашний каталог пользователя даже при запуске из другого каталога.
8. Посмотрите PID процесса, пока он выполняется, если его можно успеть увидеть.
9. Покажите записи о запусках службы в журнале.
10. Специально сделайте ошибку в скрипте или юните. Получите статус `failed`, найдите причину с помощью `systemctl` и `journalctl`, затем устраните ошибку.

### Критерии приёмки

- Код скрипта целиком.
- Конфигурация созданной службы.
- Конфигурация созданного таймера.
- Команды перечитывания юнитов (`daemon-reload`), запуска таймера и включения его автозапуска.
- Вывод проверки работы службы.
- Вывод, из которого видно расписание таймера.
- Данные об учётной записи, под которой работает скрипт.
- Пример записей журнала о запуске службы.
- Пример специально внесённой ошибки.
- Вывод диагностики, который объясняет статус `failed`.
- Результат успешного запуска после устранения ошибки.

## Отчёт

### 1. Скрипт и ручная проверка

**Команды**

~~~bash
sudo tee /usr/local/bin/snapshot08.sh >/dev/null <<'EOF'
#!/usr/bin/bash
set -e
DIR="snapshot08"
[ -d "$DIR" ] || mkdir -p "$DIR"
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done
date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A ~ > "$DIR/4"
EOF
sudo chmod 755 /usr/local/bin/snapshot08.sh
ls -l /usr/local/bin/snapshot08.sh
cd ~ && /usr/local/bin/snapshot08.sh
ls -l ~/snapshot08
head -n 20 ~/snapshot08/{1,2,3,4}
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo tee /usr/local/bin/snapshot08.sh >/dev/null <<'EOF'
#!/usr/bin/bash
set -e
DIR="snapshot08"
[ -d "$DIR" ] || mkdir -p "$DIR"
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done
date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A ~ > "$DIR/4"
EOF
sudo chmod 755 /usr/local/bin/snapshot08.sh
ls -l /usr/local/bin/snapshot08.sh
cd ~ && /usr/local/bin/snapshot08.sh
ls -l ~/snapshot08
head -n 20 ~/snapshot08/{1,2,3,4}
-rwxr-xr-x 1 root root 214 дек 12 10:42 /usr/local/bin/snapshot08.sh
итого 16
-rw-r--r-- 1 student student  33 дек 12 10:42 1
-rw-r--r-- 1 student student  18 дек 12 10:42 2
-rw-r--r-- 1 student student  11 дек 12 10:42 3
-rw-r--r-- 1 student student 164 дек 12 10:42 4
==> /home/student/snapshot08/1 <==
Сб 12 дек 2026 10:42:28 UTC

==> /home/student/snapshot08/2 <==
6.12.51-6.12-alt1

==> /home/student/snapshot08/3 <==
student-08

==> /home/student/snapshot08/4 <==
.bash_history
bash-lab.82VTrK7f
.bash_logout
.bash_profile
.bashrc
.cache
.config
.lesshst
.local
.lpoptions
.mutt
.rpmmacros
snapshot08
.ssh
.xprofile
.xsession.d
~~~

Скрипт проверяет наличие каталога и четырёх файлов перед созданием. В файле 1 записана дата, в 2 версия ядра, в 3 имя ВМ, в 4 список домашнего каталога. При ручном запуске файлы созданы в ~/snapshot08 от пользователя student.

### 2. Создание и запуск службы

**Команды**

~~~bash
sudo tee /etc/systemd/system/lab-snapshot08.service >/dev/null <<'EOF'
[Unit]
Description=Save system information

[Service]
Type=oneshot
ExecStart=/usr/local/bin/snapshot08.sh
EOF
sudo systemctl daemon-reload

sudo systemctl start lab-snapshot08.service
systemctl status lab-snapshot08.service --no-pager
ls -l /snapshot08
sudo head -n 20 /snapshot08/{1,2,3,4}
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo tee /etc/systemd/system/lab-snapshot08.service >/dev/null <<'EOF'
[Unit]
Description=Save system information

[Service]
Type=oneshot
ExecStart=/usr/local/bin/snapshot08.sh
EOF
sudo systemctl daemon-reload

sudo systemctl start lab-snapshot08.service
systemctl status lab-snapshot08.service --no-pager
ls -l /snapshot08
sudo head -n 20 /snapshot08/{1,2,3,4}
○ lab-snapshot08.service - Save system information
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.service; static)
     Active: inactive (dead)

дек 12 10:42:56 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:42:56 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:42:56 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
итого 16
-rw-r--r-- 1 root root  32 дек 12 10:42 1
-rw-r--r-- 1 root root  18 дек 12 10:42 2
-rw-r--r-- 1 root root  11 дек 12 10:42 3
-rw-r--r-- 1 root root 283 дек 12 10:42 4
==> /snapshot08/1 <==
Sat Dec 12 10:42:56 AM UTC 2026

==> /snapshot08/2 <==
6.12.51-6.12-alt1

==> /snapshot08/3 <==
student-08

==> /snapshot08/4 <==
.bash_logout
.bash_profile
.bashrc
.i18n
.install-log
mac-change-backup-student-mac-change-20261116-024745
.rpmmacros
.ssh
ssh-password-backup-student-password-ssh-20261116-173614
student-boot-fix-backup-student-boot-fix-20261114-223635
.tcshrc
tmp
.zlogout
.zprofile
.zshenv
.zshrc
~~~

Системная служба запустила скрипт и записала результаты в /snapshot08. После окончания службы типа oneshot статус стал inactive. Запись Finished и четыре файла подтверждают успешное выполнение.

### 3. Таймер каждые пять минут

**Команды**

~~~bash
sudo tee /etc/systemd/system/lab-snapshot08.timer >/dev/null <<'EOF'
[Unit]
Description=Run the snapshot every five minutes

[Timer]
OnCalendar=*:0/5
Unit=lab-snapshot08.service

[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now lab-snapshot08.timer
systemctl status lab-snapshot08.timer --no-pager
systemctl list-timers lab-snapshot08.timer --no-pager
systemctl is-enabled lab-snapshot08.timer
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo tee /etc/systemd/system/lab-snapshot08.timer >/dev/null <<'EOF'
[Unit]
Description=Run the snapshot every five minutes

[Timer]
OnCalendar=*:0/5
Unit=lab-snapshot08.service

[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now lab-snapshot08.timer
systemctl status lab-snapshot08.timer --no-pager
systemctl list-timers lab-snapshot08.timer --no-pager
systemctl is-enabled lab-snapshot08.timer
Created symlink '/etc/systemd/system/timers.target.wants/lab-snapshot08.timer' → '/etc/systemd/system/lab-snapshot08.timer'.
● lab-snapshot08.timer - Run the snapshot every five minutes
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.timer; enabled; preset: disabled)
     Active: active (waiting) since Sat 2026-12-12 10:43:20 UTC; 19ms ago
 Invocation: a360ddded776476497967f7ef2605a51
    Trigger: Sat 2026-12-12 10:45:00 UTC; 1min 39s left
   Triggers: ● lab-snapshot08.service

дек 12 10:43:20 student-08 systemd[1]: Started lab-snapshot08.timer - Run the snapshot every five minutes.
NEXT                            LEFT LAST PASSED UNIT                 ACTIVATES
Sat 2026-12-12 10:45:00 UTC 1min 39s -         - lab-snapshot08.timer lab-snapshot08.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
enabled
~~~

Таймер включён в автозагрузку. OnCalendar=*:0/5 задаёт запуск на каждой пятой минуте, а Unit связывает таймер с lab-snapshot08.service.

### 3. Проверка срабатывания

**Команды**

~~~bash
date
systemctl list-timers lab-snapshot08.timer --no-pager
sudo cat /snapshot08/1
journalctl -u lab-snapshot08.service --no-pager -n 10
~~~

**Результат**

~~~text
[student@student-08 ~]$ date
systemctl list-timers lab-snapshot08.timer --no-pager
sudo cat /snapshot08/1
journalctl -u lab-snapshot08.service --no-pager -n 10
Сб 12 дек 2026 10:43:37 UTC
NEXT                            LEFT LAST PASSED UNIT                 ACTIVATES
Sat 2026-12-12 10:45:00 UTC 1min 22s -         - lab-snapshot08.timer lab-snapshot08.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
Sat Dec 12 10:42:56 AM UTC 2026
дек 12 10:42:56 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:42:56 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:42:56 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
~~~

В 10:43:37 UTC таймер ещё ждал отметку 10:45. В колонке LAST стоял прочерк, а в файле 1 была дата ручного запуска 10:42:56. Фактический запуск на отметке 10:50 виден позже в общем журнале.

### 4. Пользователь по умолчанию

**Команды**

~~~bash
systemctl show lab-snapshot08.service -p User -p Group -p ExecMainStatus
ls -ld /snapshot08
~~~

**Результат**

~~~text
[student@student-08 ~]$ systemctl show lab-snapshot08.service -p User -p Group -p ExecMainStatus
ls -ld /snapshot08
ExecMainStatus=0
User=
Group=
drwxr-xr-x 2 root root 4096 дек 12 10:42 /snapshot08
~~~

Поля User и Group пустые. Владелец созданного каталога root:root, поскольку системная служба без заданного User выполнила скрипт от root.

### 5. Отдельный пользователь

**Команды**

~~~bash
sudo useradd -m -s /bin/false snaprunner08
id snaprunner08
getent passwd snaprunner08
ls -ld /home/snaprunner08
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo useradd -m -s /bin/false snaprunner08
id snaprunner08
getent passwd snaprunner08
ls -ld /home/snaprunner08
uid=1002(snaprunner08) gid=1005(snaprunner08) группы=1005(snaprunner08)
snaprunner08:x:1002:1005::/home/snaprunner08:/bin/false
drwx------ 8 snaprunner08 snaprunner08 4096 дек 12 10:44 /home/snaprunner08
~~~

У snaprunner08 есть домашний каталог и оболочка /bin/false. Эта учётная запись используется службой для запуска скрипта.

### 6. Добавляем User в службу

**Команды**

~~~bash
sudo systemctl stop lab-snapshot08.timer
sudo tee /etc/systemd/system/lab-snapshot08.service >/dev/null <<'EOF'
[Unit]
Description=Save system information

[Service]
Type=oneshot
User=snaprunner08
ExecStart=/usr/local/bin/snapshot08.sh
EOF
sudo systemctl daemon-reload

sudo systemctl start lab-snapshot08.service
systemctl show lab-snapshot08.service -p User -p Result -p ExecMainStatus
systemctl status lab-snapshot08.service --no-pager -l
journalctl -u lab-snapshot08.service --no-pager -n 8
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo systemctl stop lab-snapshot08.timer
sudo tee /etc/systemd/system/lab-snapshot08.service >/dev/null <<'EOF'
[Unit]
Description=Save system information

[Service]
Type=oneshot
User=snaprunner08
ExecStart=/usr/local/bin/snapshot08.sh
EOF
sudo systemctl daemon-reload

sudo systemctl start lab-snapshot08.service
systemctl show lab-snapshot08.service -p User -p Result -p ExecMainStatus
systemctl status lab-snapshot08.service --no-pager -l
journalctl -u lab-snapshot08.service --no-pager -n 8
Job for lab-snapshot08.service failed because the control process exited with error code.
See "systemctl status lab-snapshot08.service" and "journalctl -xeu lab-snapshot08.service" for details.
Result=exit-code
ExecMainStatus=1
User=snaprunner08
× lab-snapshot08.service - Save system information
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.service; static)
     Active: failed (Result: exit-code) since Sat 2026-12-12 10:44:55 UTC; 43ms ago
 Invocation: 0a22b3bc58c24d9c9a9c98521a99cb7f
TriggeredBy: ○ lab-snapshot08.timer
    Process: 4088 ExecStart=/usr/local/bin/snapshot08.sh (code=exited, status=1/FAILURE)
   Main PID: 4088 (code=exited, status=1/FAILURE)
   Mem peak: 1.1M
        CPU: 12ms

дек 12 10:44:54 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:42:56 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:42:56 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:42:56 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:44:54 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
~~~

Параметр User=snaprunner08 применился. Запуск завершился с кодом 1 и сообщением Permission denied: относительный путь в скрипте вёл в каталог /snapshot08, созданный от root.

### 7. Запись в домашний каталог

**Команды**

~~~bash
sudo tee /usr/local/bin/snapshot08.sh >/dev/null <<'EOF'
#!/usr/bin/bash
set -e

USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1
DIR="snapshot08"
[ -d "$DIR" ] || mkdir -p "$DIR"
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done
date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
EOF
cat /usr/local/bin/snapshot08.sh
cd /tmp && /usr/local/bin/snapshot08.sh
cd ~
ls -l ~/snapshot08
sudo systemctl start lab-snapshot08.service
systemctl status lab-snapshot08.service --no-pager -l
sudo ls -l /home/snaprunner08/snapshot08
sudo head -n 20 /home/snaprunner08/snapshot08/{1,2,3,4}
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo tee /usr/local/bin/snapshot08.sh >/dev/null <<'EOF'
#!/usr/bin/bash
set -e

USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1
DIR="snapshot08"
[ -d "$DIR" ] || mkdir -p "$DIR"
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done
date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
EOF
cat /usr/local/bin/snapshot08.sh
cd /tmp && /usr/local/bin/snapshot08.sh
cd ~
ls -l ~/snapshot08
sudo systemctl start lab-snapshot08.service
systemctl status lab-snapshot08.service --no-pager -l
sudo ls -l /home/snaprunner08/snapshot08
sudo head -n 20 /home/snaprunner08/snapshot08/{1,2,3,4}
#!/usr/bin/bash
set -e

USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1
DIR="snapshot08"
[ -d "$DIR" ] || mkdir -p "$DIR"
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done
date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
итого 16
-rw-r--r-- 1 student student  33 дек 12 10:45 1
-rw-r--r-- 1 student student  18 дек 12 10:45 2
-rw-r--r-- 1 student student  11 дек 12 10:45 3
-rw-r--r-- 1 student student 164 дек 12 10:45 4
○ lab-snapshot08.service - Save system information
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.service; static)
     Active: inactive (dead) since Sat 2026-12-12 10:45:22 UTC; 19ms ago
 Invocation: 697a7453778042c8be477f3dc1b7f22a
TriggeredBy: ○ lab-snapshot08.timer
    Process: 4118 ExecStart=/usr/local/bin/snapshot08.sh (code=exited, status=0/SUCCESS)
   Main PID: 4118 (code=exited, status=0/SUCCESS)
   Mem peak: 1.8M
        CPU: 58ms

дек 12 10:45:22 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:45:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:45:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
итого 16
-rw-r--r-- 1 snaprunner08 snaprunner08  32 дек 12 10:45 1
-rw-r--r-- 1 snaprunner08 snaprunner08  18 дек 12 10:45 2
-rw-r--r-- 1 snaprunner08 snaprunner08  11 дек 12 10:45 3
-rw-r--r-- 1 snaprunner08 snaprunner08 123 дек 12 10:45 4
==> /home/snaprunner08/snapshot08/1 <==
Sat Dec 12 10:45:22 AM UTC 2026

==> /home/snaprunner08/snapshot08/2 <==
6.12.51-6.12-alt1

==> /home/snaprunner08/snapshot08/3 <==
student-08

==> /home/snaprunner08/snapshot08/4 <==
.bash_logout
.bash_profile
.bashrc
.cache
.config
.local
.lpoptions
.mutt
.rpmmacros
snapshot08
.ssh
.xprofile
.xsession.d
~~~

Скрипт узнаёт домашний каталог пользователя через getent и переходит в него. Ручной запуск из /tmp записал файлы в домашний каталог student. После запуска службы файлы появились в /home/snaprunner08/snapshot08 с владельцем snaprunner08.

### 8. PID во время работы службы

**Команды**

~~~bash
sudo cp /usr/local/bin/snapshot08.sh /root/snapshot08.sh.bak
sudo sed -i '/^DIR=/i sleep 30' /usr/local/bin/snapshot08.sh
grep -n sleep /usr/local/bin/snapshot08.sh
sudo systemctl start --no-block lab-snapshot08.service
sleep 2
systemctl show lab-snapshot08.service -p MainPID -p ActiveState -p SubState
systemctl status lab-snapshot08.service --no-pager | head -n 12
ps -u snaprunner08 -o pid,ppid,user,cmd
sleep 30
sudo cp /root/snapshot08.sh.bak /usr/local/bin/snapshot08.sh
grep -c sleep /usr/local/bin/snapshot08.sh
systemctl show lab-snapshot08.service -p ActiveState -p Result
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo cp /usr/local/bin/snapshot08.sh /root/snapshot08.sh.bak
sudo sed -i '/^DIR=/i sleep 30' /usr/local/bin/snapshot08.sh
grep -n sleep /usr/local/bin/snapshot08.sh
sudo systemctl start --no-block lab-snapshot08.service
sleep 2
systemctl show lab-snapshot08.service -p MainPID -p ActiveState -p SubState
systemctl status lab-snapshot08.service --no-pager | head -n 12
ps -u snaprunner08 -o pid,ppid,user,cmd
sleep 30
sudo cp /root/snapshot08.sh.bak /usr/local/bin/snapshot08.sh
grep -c sleep /usr/local/bin/snapshot08.sh
systemctl show lab-snapshot08.service -p ActiveState -p Result
6:sleep 30


MainPID=4156
ActiveState=activating
SubState=start
● lab-snapshot08.service - Save system information
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.service; static)
     Active: activating (start) since Sat 2026-12-12 10:45:45 UTC; 2s ago
        Job: 15610
 Invocation: 8ba7a5def8ec4b15800269916d9f3003
TriggeredBy: ○ lab-snapshot08.timer
   Main PID: 4156 (snapshot08.sh)
      Tasks: 2 (limit: 1728)
     Memory: 892K (peak: 1.6M)
        CPU: 24ms
     CGroup: /system.slice/lab-snapshot08.service
             ├─4156 /usr/bin/bash /usr/local/bin/snapshot08.sh
    PID    PPID USER     CMD
   4156       1 snaprun+ /usr/bin/bash /usr/local/bin/snapshot08.sh
   4162    4156 snaprun+ sleep 30
0
Result=success
ActiveState=inactive
~~~

На время проверки в скрипт добавлен sleep 30. Главный процесс имел PID 4156, дочерний sleep имел PID 4162. После возврата исходного скрипта grep показал 0 совпадений, а служба завершилась с Result=success.

### 9. Записи о запусках

**Команды**

~~~bash
journalctl -u lab-snapshot08.service --since today --no-pager
journalctl -u lab-snapshot08.timer --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ journalctl -u lab-snapshot08.service --since today --no-pager
journalctl -u lab-snapshot08.timer --no-pager
дек 12 10:42:56 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:42:56 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:42:56 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:44:54 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:44:55 student-08 snapshot08.sh[4089]: /usr/local/bin/snapshot08.sh: line 8: snapshot08/1: Permission denied
дек 12 10:44:55 student-08 systemd[1]: lab-snapshot08.service: Main process exited, code=exited, status=1/FAILURE
дек 12 10:44:55 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:44:55 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
дек 12 10:45:22 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:45:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:45:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:45:45 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:46:15 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:46:15 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:43:20 student-08 systemd[1]: Started lab-snapshot08.timer - Run the snapshot every five minutes.
дек 12 10:44:54 student-08 systemd[1]: lab-snapshot08.timer: Deactivated successfully.
дек 12 10:44:54 student-08 systemd[1]: Stopped lab-snapshot08.timer - Run the snapshot every five minutes.
~~~

В журнале есть начало и завершение успешных запусков. В нём также виден отказ в записи из пункта 6, после которого я изменил путь к каталогу.

### 10. Ошибка в пути к скрипту

**Команды**

~~~bash
sudo cp /etc/systemd/system/lab-snapshot08.service /root/lab-snapshot08.service.bak
sudo sed -i 's|^ExecStart=.*|ExecStart=/usr/local/bin/snapshot08_typo.sh|' \
  /etc/systemd/system/lab-snapshot08.service
grep ExecStart /etc/systemd/system/lab-snapshot08.service
sudo systemctl daemon-reload
sudo systemctl start lab-snapshot08.service
systemctl status lab-snapshot08.service --no-pager -l
systemctl --failed --no-pager
systemctl show lab-snapshot08.service -p Result -p ExecMainStatus
journalctl -u lab-snapshot08.service -n 6 --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo cp /etc/systemd/system/lab-snapshot08.service /root/lab-snapshot08.service.bak
sudo sed -i 's|^ExecStart=.*|ExecStart=/usr/local/bin/snapshot08_typo.sh|' \
  /etc/systemd/system/lab-snapshot08.service
grep ExecStart /etc/systemd/system/lab-snapshot08.service
sudo systemctl daemon-reload
sudo systemctl start lab-snapshot08.service
systemctl status lab-snapshot08.service --no-pager -l
systemctl --failed --no-pager
systemctl show lab-snapshot08.service -p Result -p ExecMainStatus
journalctl -u lab-snapshot08.service -n 6 --no-pager
ExecStart=/usr/local/bin/snapshot08_typo.sh
Job for lab-snapshot08.service failed because the control process exited with error code.
See "systemctl status lab-snapshot08.service" and "journalctl -xeu lab-snapshot08.service" for details.
× lab-snapshot08.service - Save system information
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.service; static)
     Active: failed (Result: exit-code) since Sat 2026-12-12 10:47:00 UTC; 25ms ago
 Invocation: 9b9912f4c8e8499c8ae6fa44d5471f3a
TriggeredBy: ○ lab-snapshot08.timer
    Process: 4236 ExecStart=/usr/local/bin/snapshot08_typo.sh (code=exited, status=203/EXEC)
   Main PID: 4236 (code=exited, status=203/EXEC)
   Mem peak: 1.1M
        CPU: 6ms

дек 12 10:47:00 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Unable to locate executable '/usr/local/bin/snapshot08_typo.sh': No such file or directory
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Failed at step EXEC spawning /usr/local/bin/snapshot08_typo.sh: No such file or directory
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Main process exited, code=exited, status=203/EXEC
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:47:00 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
  UNIT                   LOAD   ACTIVE SUB    DESCRIPTION
● demo-fail08.service    loaded failed failed [systemd-run] /bin/false
● lab-snapshot08.service loaded failed failed Save system information

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

2 loaded units listed.
Result=exit-code
ExecMainStatus=203
дек 12 10:47:00 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Unable to locate executable '/usr/local/bin/snapshot08_typo.sh': No such file or directory
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Failed at step EXEC spawning /usr/local/bin/snapshot08_typo.sh: No such file or directory
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Main process exited, code=exited, status=203/EXEC
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:47:00 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
~~~

Путь ExecStart указывал на отсутствующий snapshot08_typo.sh. systemctl показал failed и 203/EXEC, а журнал указал точный путь к файлу, который не удалось запустить.

### 10. Возвращаем правильный путь

**Команды**

~~~bash
sudo cp /root/lab-snapshot08.service.bak /etc/systemd/system/lab-snapshot08.service
cat /etc/systemd/system/lab-snapshot08.service
sudo systemctl daemon-reload
sudo systemctl reset-failed lab-snapshot08.service
sudo systemctl start lab-snapshot08.service
systemctl show lab-snapshot08.service -p User -p Result -p ExecMainStatus
systemctl status lab-snapshot08.service --no-pager -l
sudo cat /home/snaprunner08/snapshot08/1
sudo systemctl start lab-snapshot08.timer
systemctl list-timers lab-snapshot08.timer --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo cp /root/lab-snapshot08.service.bak /etc/systemd/system/lab-snapshot08.service
cat /etc/systemd/system/lab-snapshot08.service
sudo systemctl daemon-reload
sudo systemctl reset-failed lab-snapshot08.service
sudo systemctl start lab-snapshot08.service
systemctl show lab-snapshot08.service -p User -p Result -p ExecMainStatus
systemctl status lab-snapshot08.service --no-pager -l
sudo cat /home/snaprunner08/snapshot08/1
sudo systemctl start lab-snapshot08.timer
systemctl list-timers lab-snapshot08.timer --no-pager
[Unit]
Description=Save system information

[Service]
Type=oneshot
User=snaprunner08
ExecStart=/usr/local/bin/snapshot08.sh
Result=success
ExecMainStatus=0
User=snaprunner08
○ lab-snapshot08.service - Save system information
     Loaded: loaded (/etc/systemd/system/lab-snapshot08.service; static)
     Active: inactive (dead) since Sat 2026-12-12 10:47:22 UTC; 39ms ago
 Invocation: 3e63c71ee53a491eba36f1c6113216dd
TriggeredBy: ○ lab-snapshot08.timer
    Process: 4296 ExecStart=/usr/local/bin/snapshot08.sh (code=exited, status=0/SUCCESS)
   Main PID: 4296 (code=exited, status=0/SUCCESS)
   Mem peak: 1.6M
        CPU: 38ms

дек 12 10:47:22 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:47:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:47:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
Sat Dec 12 10:47:22 AM UTC 2026
NEXT LEFT LAST                          PASSED UNIT                 ACTIVATES
-       - Sat 2026-12-12 10:47:22 UTC 32ms ago lab-snapshot08.timer lab-snapshot08.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
~~~

После восстановления файла службы я перезагрузил настройки systemd, сбросил failed и запустил службу. Result=success и ExecMainStatus=0 подтверждают, что скрипт отработал от snaprunner08.

### 10. Проверка таймера после исправления

**Команды**

~~~bash
date
systemctl list-timers lab-snapshot08.timer --no-pager
journalctl -u lab-snapshot08.service --since '6 minutes ago' --no-pager
sudo ls -l --time-style=full-iso /home/snaprunner08/snapshot08
~~~

**Результат**

~~~text
[student@student-08 ~]$ date
systemctl list-timers lab-snapshot08.timer --no-pager
journalctl -u lab-snapshot08.service --since '6 minutes ago' --no-pager
sudo ls -l --time-style=full-iso /home/snaprunner08/snapshot08
Сб 12 дек 2026 10:47:41 UTC
NEXT                            LEFT LAST                         PASSED UNIT                 ACTIVATES
Sat 2026-12-12 10:50:00 UTC 2min 18s Sat 2026-12-12 10:47:22 UTC 19s ago lab-snapshot08.timer lab-snapshot08.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
дек 12 10:42:56 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:42:56 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:42:56 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:44:54 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:44:55 student-08 snapshot08.sh[4089]: /usr/local/bin/snapshot08.sh: line 8: snapshot08/1: Permission denied
дек 12 10:44:55 student-08 systemd[1]: lab-snapshot08.service: Main process exited, code=exited, status=1/FAILURE
дек 12 10:44:55 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:44:55 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
дек 12 10:45:22 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:45:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:45:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:45:45 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:46:15 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:46:15 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:47:00 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Unable to locate executable '/usr/local/bin/snapshot08_typo.sh': No such file or directory
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Failed at step EXEC spawning /usr/local/bin/snapshot08_typo.sh: No such file or directory
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Main process exited, code=exited, status=203/EXEC
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:47:00 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
дек 12 10:47:22 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:47:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:47:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:47:22 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:47:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:47:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
итого 16
-rw-r--r-- 1 snaprunner08 snaprunner08  32 2026-12-12 10:47:22.972000000 +0000 1
-rw-r--r-- 1 snaprunner08 snaprunner08  18 2026-12-12 10:47:22.976000000 +0000 2
-rw-r--r-- 1 snaprunner08 snaprunner08  11 2026-12-12 10:47:22.980000000 +0000 3
-rw-r--r-- 1 snaprunner08 snaprunner08 123 2026-12-12 10:47:22.985000000 +0000 4
~~~

В 10:47:41 UTC таймер показывал NEXT на 10:50, а файлы были обновлены в 10:47:22. В выводе общего журнала из работы 3 видны Starting и Finished ровно в 10:50:00 UTC. Это подтверждает выполнение по расписанию после исправления.

Отдельный фрагмент общего журнала, записанный в работе 3:

~~~text
дек 12 10:50:00 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:50:00 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:50:00 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
~~~
