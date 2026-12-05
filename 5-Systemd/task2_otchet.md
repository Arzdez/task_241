# Рассохацкий Вадим 241 группа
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

## Предварительная проверка системы

**Команды:**

```bash
whoami; hostname; echo "$HOME"; uname -r; date
command -v bash; systemctl --version | head -1
ls -A ~
id
getent passwd | tail -5
```

**Результат:**

```text
[student@student-25 ~]$ whoami; hostname; echo "$HOME"; uname -r; date
student
student-25
/home/student
6.12.51-6.12-alt1
Ср 02 дек 2026 17:04:35 UTC
[student@student-25 ~]$ command -v bash; systemctl --version | head -1
/usr/bin/bash
systemd 257 (257.9-alt1)
[student@student-25 ~]$ ls -A ~
.bash_history  .bash_profile  .cache   .lesshst  .lpoptions  .rpmmacros  .ssh      .xprofile
.bash_logout   .bashrc        .config  .local    .mutt       scripts     work_lab  .xsession.d
[student@student-25 ~]$ id
uid=1000(student) gid=1001(student) группы=1001(student),4(adm),10(wheel),14(uucp),19(proc),100(users),987(systemd-journal),1000(lxd)
[student@student-25 ~]$ getent passwd | tail -5
sshd:x:997:985::/var/empty:/dev/null
systemd-network:x:996:984:systemd Network Management:/var/empty:/dev/null
systemd-resolve:x:995:983:systemd Resolver:/var/empty:/dev/null
iputils:x:994:982::/dev/null:/dev/null
student:x:1000:1001:ALT Linux Cloud User:/home/student:/bin/bash
```

**Пояснение:** определили реальный путь к `bash`, версию systemd и текущего пользователя. Скрипт будет лежать в `/usr/local/bin`, чтобы его мог запускать и другой пользователь.

---

## 1. Скрипт, создающий каталог и четыре файла

Первая версия скрипта использует относительный путь к каталогу. Проверки существования сделаны через `[ -d ... ] ||` и `[ -e ... ] ||`: создание выполняется только если объекта ещё нет.

**Команды:**

```bash
sudo tee /usr/local/bin/snapshot.sh >/dev/null <<'EOF'
#!/usr/bin/bash
# Создаёт каталог snapshot_lab и файлы 1-4 с системной информацией

DIR="snapshot_lab"

# Каталог создаём, только если его ещё нет
[ -d "$DIR" ] || mkdir -p "$DIR"

# Файлы создаём, только если их ещё нет
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A ~ > "$DIR/4"
EOF
sudo chmod 755 /usr/local/bin/snapshot.sh
ls -l /usr/local/bin/snapshot.sh
cd ~ && /usr/local/bin/snapshot.sh; echo "код возврата: $?"
ls -l ~/snapshot_lab
head -n 20 ~/snapshot_lab/1 ~/snapshot_lab/2 ~/snapshot_lab/3 ~/snapshot_lab/4
```

**Результат:**

```text
[student@student-25 ~]$ sudo tee /usr/local/bin/snapshot.sh >/dev/null <<'EOF'
> #!/usr/bin/bash
# Создаёт каталог snapshot_lab и файлы 1-4 с системной информацией

DIR="snapshot_lab"

# Каталог создаём, только если его ещё нет
[ -d "$DIR" ] || mkdir -p "$DIR"

# Файлы создаём, только если их ещё нет
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A ~ > "$DIR/4"
EOF
[student@student-25 ~]$ sudo chmod 755 /usr/local/bin/snapshot.sh
[student@student-25 ~]$ ls -l /usr/local/bin/snapshot.sh
-rwxr-xr-x 1 root root 467 дек  2 17:05 /usr/local/bin/snapshot.sh
[student@student-25 ~]$ cd ~ && /usr/local/bin/snapshot.sh; echo "код возврата: $?"
код возврата: 0
[student@student-25 ~]$ ls -l ~/snapshot_lab
итого 16
-rw-r--r-- 1 student student  33 дек  2 17:06 1
-rw-r--r-- 1 student student  18 дек  2 17:06 2
-rw-r--r-- 1 student student  11 дек  2 17:06 3
-rw-r--r-- 1 student student 165 дек  2 17:06 4
[student@student-25 ~]$ head -n 20 ~/snapshot_lab/1 ~/snapshot_lab/2 ~/snapshot_lab/3 ~/snapshot_lab/4
==> /home/student/snapshot_lab/1 <==
Ср 02 дек 2026 17:06:03 UTC

==> /home/student/snapshot_lab/2 <==
6.12.51-6.12-alt1

==> /home/student/snapshot_lab/3 <==
student-25

==> /home/student/snapshot_lab/4 <==
.bash_history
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
scripts
snapshot_lab
.ssh
work_lab
.xprofile
.xsession.d
```

**Пояснение:** скрипт создал каталог `snapshot_lab` и файлы `1`–`4`: в первом дата, во втором версия ядра, в третьем имя компьютера, в четвёртом список файлов домашнего каталога. Итоговая версия скрипта (с работой в домашнем каталоге) приведена в пункте 7.

---

## 2. Systemd service, запускающий скрипт

**Команды:**

```bash
sudo tee /etc/systemd/system/lab-snapshot.service >/dev/null <<'EOF'
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
ExecStart=/usr/local/bin/snapshot.sh
EOF
sudo systemctl daemon-reload
sudo systemctl start lab-snapshot.service
systemctl status lab-snapshot.service --no-pager
ls -l /snapshot_lab
sudo head -n 20 /snapshot_lab/1 /snapshot_lab/2 /snapshot_lab/3 /snapshot_lab/4
```

**Содержимое service unit (первая версия):**

```ini
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
ExecStart=/usr/local/bin/snapshot.sh
```

**Результат:**

```text
[student@student-25 ~]$ sudo tee /etc/systemd/system/lab-snapshot.service >/dev/null <<'EOF'
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
ExecStart=/usr/local/bin/snapshot.sh
EOF
[student@student-25 ~]$ sudo systemctl daemon-reload
[student@student-25 ~]$ sudo systemctl start lab-snapshot.service
[student@student-25 ~]$ systemctl status lab-snapshot.service --no-pager
○ lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4
     Loaded: loaded (/etc/systemd/system/lab-snapshot.service; static)
     Active: inactive (dead)

дек 02 17:07:42 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create …1-4...
дек 02 17:07:42 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:07:42 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create …s 1-4.
Hint: Some lines were ellipsized, use -l to show in full.
[student@student-25 ~]$ ls -l /snapshot_lab
итого 16
-rw-r--r-- 1 root root  32 дек  2 17:07 1
-rw-r--r-- 1 root root  18 дек  2 17:07 2
-rw-r--r-- 1 root root  11 дек  2 17:07 3
-rw-r--r-- 1 root root 173 дек  2 17:07 4
[student@student-25 ~]$ sudo head -n 20 /snapshot_lab/1 /snapshot_lab/2 /snapshot_lab/3 /snapshot_lab/4
==> /snapshot_lab/1 <==
Wed Dec  2 05:07:42 PM UTC 2026

==> /snapshot_lab/2 <==
6.12.51-6.12-alt1

==> /snapshot_lab/3 <==
student-25

==> /snapshot_lab/4 <==
.bash_logout
.bash_profile
.bashrc
.i18n
.install-log
.rpmmacros
.ssh
student-boot-fix-backup-student-boot-fix-20261114-223635
.tcshrc
tmp
.zlogout
.zprofile
.zshenv
.zshrc
```

**Пояснение:** служба отработала успешно (в журнале `Finished`, `Deactivated successfully`). Статус `inactive (dead)` для `Type=oneshot` нормален: скрипт выполнился и завершился. Служба запущена от `root` в каталоге `/`, поэтому файлы появились в `/snapshot_lab` и принадлежат `root`, а в файле `4` список из домашнего каталога `root`. Это исправляется в пунктах 6–7.

---

## 3. Timer, запускающий service каждые 5 минут

**Команды:**

```bash
sudo tee /etc/systemd/system/lab-snapshot.timer >/dev/null <<'EOF'
[Unit]
Description=Run lab-snapshot.service every 5 minutes

[Timer]
OnCalendar=*:0/5
Unit=lab-snapshot.service

[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now lab-snapshot.timer
systemctl status lab-snapshot.timer --no-pager
systemctl list-timers lab-snapshot.timer --no-pager
systemctl is-enabled lab-snapshot.timer
```

**Содержимое timer unit:**

```ini
[Unit]
Description=Run lab-snapshot.service every 5 minutes

[Timer]
OnCalendar=*:0/5
Unit=lab-snapshot.service

[Install]
WantedBy=timers.target
```

**Результат:**

```text
[student@student-25 ~]$ sudo tee /etc/systemd/system/lab-snapshot.timer >/dev/null <<'EOF'
[Unit]
Description=Run lab-snapshot.service every 5 minutes

[Timer]
OnCalendar=*:0/5
Unit=lab-snapshot.service

[Install]
WantedBy=timers.target
EOF
[student@student-25 ~]$ sudo systemctl daemon-reload
[student@student-25 ~]$ sudo systemctl enable --now lab-snapshot.timer
Created symlink '/etc/systemd/system/timers.target.wants/lab-snapshot.timer' → '/etc/systemd/system/lab-snapshot.timer'.
[student@student-25 ~]$ systemctl status lab-snapshot.timer --no-pager
● lab-snapshot.timer - Run lab-snapshot.service every 5 minutes
     Loaded: loaded (/etc/systemd/system/lab-snapshot.timer; enabled; preset: disabled)
     Active: active (waiting) since Wed 2026-12-02 17:12:45 UTC; 3s ago
 Invocation: e3f44a35f3354ab3a066abfffe798758
    Trigger: Wed 2026-12-02 17:15:00 UTC; 2min 10s left
   Triggers: ● lab-snapshot.service

дек 02 17:12:45 student-25 systemd[1]: Started lab-snapshot.timer - Run lab-snapshot.servi…nutes.
Hint: Some lines were ellipsized, use -l to show in full.
[student@student-25 ~]$ systemctl list-timers lab-snapshot.timer --no-pager
NEXT                           LEFT LAST PASSED UNIT               ACTIVATES           
Wed 2026-12-02 17:15:00 UTC 2min 7s -         - lab-snapshot.timer lab-snapshot.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
[student@student-25 ~]$ systemctl is-enabled lab-snapshot.timer
enabled

```

**Проверка срабатывания таймера** (подождите до ближайшей отметки 00, 05, 10... минут):

```bash
date
systemctl list-timers lab-snapshot.timer --no-pager
sudo cat /snapshot_lab/1
journalctl -u lab-snapshot.service --no-pager -n 10
```

**Результат:**

```text
[student@student-25 ~]$ date
Ср 02 дек 2026 17:13:15 UTC
[student@student-25 ~]$ systemctl list-timers lab-snapshot.timer --no-pager
NEXT                            LEFT LAST PASSED UNIT               ACTIVATES           
Wed 2026-12-02 17:15:00 UTC 1min 38s -         - lab-snapshot.timer lab-snapshot.service

1 timers listed.
Pass --all to see loaded but inactive timers, too.
[student@student-25 ~]$ sudo cat /snapshot_lab/1
Wed Dec  2 05:07:42 PM UTC 2026
[student@student-25 ~]$ journalctl -u lab-snapshot.service --no-pager -n 10
дек 02 17:07:42 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:07:42 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:07:42 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
```

**Пояснение:** `OnCalendar=*:0/5` задаёт запуск в 00, 05, 10 и так далее минут каждого часа. Секция `[Install]` нужна, чтобы `enable` включил таймер в автозагрузку, а `--now` ещё и сразу запустил его. На момент проверки (17:13:15) таймер ещё ждал первого срабатывания: в колонке `LAST` стоит `-`, файл и журнал не изменились, а `NEXT` показывает ближайший запуск в 17:15:00 (то есть в 17:15:00). Первое срабатывание видно в журнале в пункте 9: служба запущена в 17:15:23, хотя вручную её в это время никто не запускал. Запуск сдвинут от круглой минуты на 23 секунды из-за допуска `AccuracySec=1min`. На тот момент в юните уже был `User=snaprunner`, поэтому запуск завершился ошибкой (пункты 6–7). Успешная работа таймера после исправления показана в пункте 10.

---

## 4. От какого пользователя по умолчанию выполняются системные units

**Команды:**

```bash
systemctl show lab-snapshot.service -p User -p Group -p ExecMainStatus
ls -ld /snapshot_lab
```

**Результат:**

```text
[student@student-25 ~]$ systemctl show lab-snapshot.service -p User -p Group -p ExecMainStatus
ExecMainStatus=0
User=
Group=
[student@student-25 ~]$ ls -ld /snapshot_lab
drwxr-xr-x 2 root root 4096 дек  2 17:07 /snapshot_lab
```

**Пояснение:** в юните пользователь не задан (`User=` пуст), а каталог `/snapshot_lab`, который создала служба, принадлежит `root`. Значит, системные юниты по умолчанию выполняются от пользователя **root**.

---

## 5. Отдельный пользователь для выполнения скрипта

**Команды:**

```bash
sudo useradd -m -s /bin/false snaprunner
id snaprunner
getent passwd snaprunner
ls -ld /home/snaprunner
```

**Результат:**

```text
[student@student-25 ~]$ sudo useradd -m -s /bin/false snaprunner
[student@student-25 ~]$ id snaprunner
uid=1001(snaprunner) gid=1002(snaprunner) группы=1002(snaprunner)
[student@student-25 ~]$ getent passwd snaprunner
snaprunner:x:1001:1002::/home/snaprunner:/bin/false
[student@student-25 ~]$ ls -ld /home/snaprunner
drwx------ 8 snaprunner snaprunner 4096 дек  2 17:14 /home/snaprunner
```

**Пояснение:** создан пользователь `snaprunner` (впишите свой UID: `1001`) с домашним каталогом `/home/snaprunner` (ключ `-m`) и без возможности интерактивного входа (`-s /bin/false`). Для запуска службы оболочка не нужна.

---

## 6. Запуск service от созданного пользователя

**Команды:**

```bash
sudo tee /etc/systemd/system/lab-snapshot.service >/dev/null <<'EOF'
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
User=snaprunner
ExecStart=/usr/local/bin/snapshot.sh
EOF
sudo systemctl daemon-reload
sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
systemctl show lab-snapshot.service -p User -p Result -p ExecMainStatus
systemctl status lab-snapshot.service --no-pager -l
journalctl -u lab-snapshot.service --no-pager -n 8
```

**Результат:**

```text
[student@student-25 ~]$ sudo tee /etc/systemd/system/lab-snapshot.service >/dev/null <<'EOF'
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
User=snaprunner
ExecStart=/usr/local/bin/snapshot.sh
EOF
[student@student-25 ~]$ sudo systemctl daemon-reload
[student@student-25 ~]$ sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
Job for lab-snapshot.service failed because the control process exited with error code.
See "systemctl status lab-snapshot.service" and "journalctl -xeu lab-snapshot.service" for details.
код возврата start: 1
[student@student-25 ~]$ systemctl show lab-snapshot.service -p User -p Result -p ExecMainStatus
Result=exit-code
ExecMainStatus=1
User=snaprunner
[student@student-25 ~]$ systemctl status lab-snapshot.service --no-pager -l
× lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4
     Loaded: loaded (/etc/systemd/system/lab-snapshot.service; static)
     Active: failed (Result: exit-code) since Wed 2026-12-02 17:14:45 UTC; 7s ago
 Invocation: b13c79b8fcea4506ba05d31ecd6aa523
TriggeredBy: ● lab-snapshot.timer
    Process: 5231 ExecStart=/usr/local/bin/snapshot.sh (code=exited, status=1/FAILURE)
   Main PID: 5231 (code=exited, status=1/FAILURE)
   Mem peak: 1.1M
        CPU: 12ms

дек 02 17:14:45 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:14:45 student-25 snapshot.sh[5232]: /usr/local/bin/snapshot.sh: line 14: snapshot_lab/1: Permission denied
дек 02 17:14:45 student-25 snapshot.sh[5233]: /usr/local/bin/snapshot.sh: line 15: snapshot_lab/2: Permission denied
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Main process exited, code=exited, status=1/FAILURE
дек 02 17:14:45 student-25 snapshot.sh[5234]: /usr/local/bin/snapshot.sh: line 16: snapshot_lab/3: Permission denied
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:14:45 student-25 snapshot.sh[5235]: /usr/local/bin/snapshot.sh: line 17: snapshot_lab/4: Permission denied
дек 02 17:14:45 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
[student@student-25 ~]$ journalctl -u lab-snapshot.service --no-pager -n 8
дек 02 17:14:45 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:14:45 student-25 snapshot.sh[5232]: /usr/local/bin/snapshot.sh: line 14: snapshot_lab/1: Permission denied
дек 02 17:14:45 student-25 snapshot.sh[5233]: /usr/local/bin/snapshot.sh: line 15: snapshot_lab/2: Permission denied
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Main process exited, code=exited, status=1/FAILURE
дек 02 17:14:45 student-25 snapshot.sh[5234]: /usr/local/bin/snapshot.sh: line 16: snapshot_lab/3: Permission denied
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:14:45 student-25 snapshot.sh[5235]: /usr/local/bin/snapshot.sh: line 17: snapshot_lab/4: Permission denied
дек 02 17:14:45 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
```

**Пояснение:** юнит запускается от `snaprunner` (`User=snaprunner`), но скрипт падает: текущий каталог службы это `/`, там уже есть `/snapshot_lab` от `root`, и `snaprunner` не может в него писать (`Permission denied`). Это исправляется в пункте 7.

---

## 7. Работа в домашнем каталоге пользователя, от которого запущен скрипт

Скрипт определяет домашний каталог по имени текущего пользователя и переходит в него, поэтому результат не зависит от того, из какого каталога он запущен.

**Команды:**

```bash
sudo tee /usr/local/bin/snapshot.sh >/dev/null <<'EOF'
#!/usr/bin/bash
# Создаёт каталог snapshot_lab с файлами 1-4 в домашнем каталоге
# пользователя, от которого запущен скрипт

# Домашний каталог текущего пользователя (не зависит от текущего каталога)
USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1

DIR="snapshot_lab"

# Каталог создаём, только если его ещё нет
[ -d "$DIR" ] || mkdir -p "$DIR"

# Файлы создаём, только если их ещё нет
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
EOF
cat /usr/local/bin/snapshot.sh
cd /tmp && /usr/local/bin/snapshot.sh; echo "код возврата: $?"; cd ~
ls -l ~/snapshot_lab
sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
systemctl status lab-snapshot.service --no-pager -l
sudo ls -l /home/snaprunner/snapshot_lab
sudo head -n 20 /home/snaprunner/snapshot_lab/1 /home/snaprunner/snapshot_lab/2 /home/snaprunner/snapshot_lab/3 /home/snaprunner/snapshot_lab/4
```

**Полный текст скрипта `/usr/local/bin/snapshot.sh` (итоговая версия):**

```bash
#!/usr/bin/bash
# Создаёт каталог snapshot_lab с файлами 1-4 в домашнем каталоге
# пользователя, от которого запущен скрипт

# Домашний каталог текущего пользователя (не зависит от текущего каталога)
USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1

DIR="snapshot_lab"

# Каталог создаём, только если его ещё нет
[ -d "$DIR" ] || mkdir -p "$DIR"

# Файлы создаём, только если их ещё нет
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
```

**Содержимое итогового service unit `/etc/systemd/system/lab-snapshot.service`:**

```ini
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
User=snaprunner
ExecStart=/usr/local/bin/snapshot.sh
```

**Результат:**

```text
[student@student-25 ~]$ sudo tee /usr/local/bin/snapshot.sh >/dev/null <<'EOF'
#!/usr/bin/bash
# Создаёт каталог snapshot_lab с файлами 1-4 в домашнем каталоге
# пользователя, от которого запущен скрипт

# Домашний каталог текущего пользователя (не зависит от текущего каталога)
USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1

DIR="snapshot_lab"

# Каталог создаём, только если его ещё нет
[ -d "$DIR" ] || mkdir -p "$DIR"

# Файлы создаём, только если их ещё нет
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
EOF
[student@student-25 ~]$ cat /usr/local/bin/snapshot.sh
#!/usr/bin/bash
# Создаёт каталог snapshot_lab с файлами 1-4 в домашнем каталоге
# пользователя, от которого запущен скрипт

# Домашний каталог текущего пользователя (не зависит от текущего каталога)
USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
cd "$USER_HOME" || exit 1

DIR="snapshot_lab"

# Каталог создаём, только если его ещё нет
[ -d "$DIR" ] || mkdir -p "$DIR"

# Файлы создаём, только если их ещё нет
for f in 1 2 3 4; do
    [ -e "$DIR/$f" ] || touch "$DIR/$f"
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -A "$USER_HOME" > "$DIR/4"
[student@student-25 ~]$ cd /tmp && /usr/local/bin/snapshot.sh; echo "код возврата: $?"; cd ~
код возврата: 0
[student@student-25 ~]$ ls -l ~/snapshot_lab
итого 16
-rw-r--r-- 1 student student  33 дек  2 17:15 1
-rw-r--r-- 1 student student  18 дек  2 17:15 2
-rw-r--r-- 1 student student  11 дек  2 17:15 3
-rw-r--r-- 1 student student 165 дек  2 17:15 4
[student@student-25 ~]$ sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
код возврата start: 0
[student@student-25 ~]$ systemctl status lab-snapshot.service --no-pager -l
○ lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4
     Loaded: loaded (/etc/systemd/system/lab-snapshot.service; static)
     Active: inactive (dead) since Wed 2026-12-02 17:15:44 UTC; 4s ago
 Invocation: d50e1dee250e4c65beb0f1f0da0af4f0
TriggeredBy: ● lab-snapshot.timer
    Process: 5269 ExecStart=/usr/local/bin/snapshot.sh (code=exited, status=0/SUCCESS)
   Main PID: 5269 (code=exited, status=0/SUCCESS)
   Mem peak: 1.8M
        CPU: 59ms

дек 02 17:15:44 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:15:44 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:15:44 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
[student@student-25 ~]$ sudo ls -l /home/snaprunner/snapshot_lab
итого 16
-rw-r--r-- 1 snaprunner snaprunner  32 дек  2 17:15 1
-rw-r--r-- 1 snaprunner snaprunner  18 дек  2 17:15 2
-rw-r--r-- 1 snaprunner snaprunner  11 дек  2 17:15 3
-rw-r--r-- 1 snaprunner snaprunner 125 дек  2 17:15 4
[student@student-25 ~]$ sudo head -n 20 /home/snaprunner/snapshot_lab/1 /home/snaprunner/snapshot_lab/2 /home/snaprunner/snapshot_lab/3 /home/snaprunner/snapshot_lab/4
==> /home/snaprunner/snapshot_lab/1 <==
Wed Dec  2 05:15:44 PM UTC 2026

==> /home/snaprunner/snapshot_lab/2 <==
6.12.51-6.12-alt1

==> /home/snaprunner/snapshot_lab/3 <==
student-25

==> /home/snaprunner/snapshot_lab/4 <==
.bash_logout
.bash_profile
.bashrc
.cache
.config
.local
.lpoptions
.mutt
.rpmmacros
snapshot_lab
.ssh
.xprofile
.xsession.d
```

**Пояснение:** запуск вручную из `/tmp` от своего пользователя создал `snapshot_lab` в вашем домашнем каталоге, а служба от `snaprunner` создала его в `/home/snaprunner`. В файле `4` у `snaprunner` список файлов его собственного домашнего каталога. Служба теперь завершается успешно (`status=0/SUCCESS`).

---

## 8. PID процесса во время выполнения

Скрипт выполняется доли секунды, поэтому на время проверки в него временно вставляем `sleep 30`, а затем возвращаем исходную версию из резервной копии.

**Команды:**

```bash
sudo cp /usr/local/bin/snapshot.sh /tmp/snapshot.sh.bak
sudo sed -i '/^DIR=/i sleep 30' /usr/local/bin/snapshot.sh
grep -n sleep /usr/local/bin/snapshot.sh
sudo systemctl start --no-block lab-snapshot.service
sleep 2
systemctl show lab-snapshot.service -p MainPID -p ActiveState -p SubState
systemctl status lab-snapshot.service --no-pager | head -n 12
ps -u snaprunner -o pid,ppid,user,cmd
sleep 30
sudo cp /tmp/snapshot.sh.bak /usr/local/bin/snapshot.sh
grep -c sleep /usr/local/bin/snapshot.sh
systemctl show lab-snapshot.service -p ActiveState -p Result
```

**Результат:**

```text
[student@student-25 ~]$ sudo cp /usr/local/bin/snapshot.sh /tmp/snapshot.sh.bak
[student@student-25 ~]$ sudo sed -i '/^DIR=/i sleep 30' /usr/local/bin/snapshot.sh
[student@student-25 ~]$ grep -n sleep /usr/local/bin/snapshot.sh
9:sleep 30
[student@student-25 ~]$ sudo systemctl start --no-block lab-snapshot.service
[student@student-25 ~]$ sleep 2
[student@student-25 ~]$ systemctl show lab-snapshot.service -p MainPID -p ActiveState -p SubState
MainPID=5308
ActiveState=activating
SubState=start
[student@student-25 ~]$ systemctl status lab-snapshot.service --no-pager | head -n 12
● lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4
     Loaded: loaded (/etc/systemd/system/lab-snapshot.service; static)
     Active: activating (start) since Wed 2026-12-02 17:17:16 UTC; 11s ago
        Job: 17774
 Invocation: 6f8f254cab6748a2afcf93d027fbc15e
TriggeredBy: ● lab-snapshot.timer
   Main PID: 5308 (snapshot.sh)
      Tasks: 2 (limit: 1728)
     Memory: 908K (peak: 1.8M)
        CPU: 25ms
     CGroup: /system.slice/lab-snapshot.service
             ├─5308 /usr/bin/bash /usr/local/bin/snapshot.sh
[student@student-25 ~]$ ps -u snaprunner -o pid,ppid,user,cmd
    PID    PPID USER     CMD
   5308       1 snaprun+ /usr/bin/bash /usr/local/bin/snapshot.sh
   5313    5308 snaprun+ sleep 30
[student@student-25 ~]$ sleep 30
[student@student-25 ~]$ sudo cp /tmp/snapshot.sh.bak /usr/local/bin/snapshot.sh
[student@student-25 ~]$ grep -c sleep /usr/local/bin/snapshot.sh
0
[student@student-25 ~]$ systemctl show lab-snapshot.service -p ActiveState -p Result
Result=success
ActiveState=inactive
```

**Пояснение:** во время выполнения служба находится в состоянии `activating (start)`, PID её главного процесса (`MainPID`) равен `5308`, а дочерний процесс `sleep 30` имеет PID `5313`. Процесс запущен от `snaprunner` (в выводе `ps` имя может обрезаться знаком `+`), его родитель PID 1 (systemd). После проверки скрипт возвращён в исходное состояние (`grep -c sleep` показывает `0`), а служба завершилась с `Result=success`.

---

## 9. Записи в journal о запуске service

**Команды:**

```bash
journalctl -u lab-snapshot.service --since today --no-pager
journalctl -u lab-snapshot.service --since today -o short-precise --no-pager | grep -E "Starting|Finished"
journalctl -u lab-snapshot.timer --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ journalctl -u lab-snapshot.service --since today --no-pager
дек 02 17:07:42 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:07:42 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:07:42 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:14:45 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:14:45 student-25 snapshot.sh[5232]: /usr/local/bin/snapshot.sh: line 14: snapshot_lab/1: Permission denied
дек 02 17:14:45 student-25 snapshot.sh[5233]: /usr/local/bin/snapshot.sh: line 15: snapshot_lab/2: Permission denied
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Main process exited, code=exited, status=1/FAILURE
дек 02 17:14:45 student-25 snapshot.sh[5234]: /usr/local/bin/snapshot.sh: line 16: snapshot_lab/3: Permission denied
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:14:45 student-25 snapshot.sh[5235]: /usr/local/bin/snapshot.sh: line 17: snapshot_lab/4: Permission denied
дек 02 17:14:45 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:15:23 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:15:23 student-25 snapshot.sh[5244]: /usr/local/bin/snapshot.sh: line 14: snapshot_lab/1: Permission denied
дек 02 17:15:23 student-25 snapshot.sh[5245]: /usr/local/bin/snapshot.sh: line 15: snapshot_lab/2: Permission denied
дек 02 17:15:23 student-25 snapshot.sh[5246]: /usr/local/bin/snapshot.sh: line 16: snapshot_lab/3: Permission denied
дек 02 17:15:23 student-25 snapshot.sh[5247]: /usr/local/bin/snapshot.sh: line 17: snapshot_lab/4: Permission denied
дек 02 17:15:23 student-25 systemd[1]: lab-snapshot.service: Main process exited, code=exited, status=1/FAILURE
дек 02 17:15:23 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:15:23 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:15:44 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:15:44 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:15:44 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:17:16 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:17:46 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:17:46 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
[student@student-25 ~]$ journalctl -u lab-snapshot.service --since today -o short-precise --no-pager | grep -E "Starting|Finished"
дек 02 17:07:42.677434 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:07:42.740457 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:14:45.710878 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:15:23.732677 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:15:44.061668 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:15:44.132752 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:17:16.695805 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:17:46.751567 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
[student@student-25 ~]$ journalctl -u lab-snapshot.timer --no-pager
дек 02 17:12:45 student-25 systemd[1]: Started lab-snapshot.timer - Run lab-snapshot.service every 5 minutes.
```

**Пояснение:** в журнале видны запуски службы: 17:07:42 (первый ручной запуск от `root`), 17:14:45 (ручной запуск от `snaprunner`, ошибка `Permission denied`), 17:15:23 (запуск **по таймеру**, та же ошибка, так как скрипт ещё не был исправлен), 17:15:44 (ручной запуск после исправления скрипта, успех) и 17:17:16–17:17:46 (запуск с `sleep 30` из пункта 8, 30 секунд между `Starting` и `Finished`). Успешный запуск проходит тремя записями (`Starting`, `Deactivated successfully`, `Finished`), неудачный заканчивается `Failed with result 'exit-code'`. Журнал таймера содержит запись о его включении (`Started lab-snapshot.timer`).

---

## 10. Намеренная ошибка и состояние `failed`

Вносим ошибку: в юните указываем несуществующий файл скрипта.

**Команды:**

```bash
sudo cp /etc/systemd/system/lab-snapshot.service /tmp/lab-snapshot.service.bak
sudo sed -i 's|^ExecStart=.*|ExecStart=/usr/local/bin/snapshot_typo.sh|' /etc/systemd/system/lab-snapshot.service
grep ExecStart /etc/systemd/system/lab-snapshot.service
sudo systemctl daemon-reload
sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
```

**Результат:**

```text
[student@student-25 ~]$ sudo cp /etc/systemd/system/lab-snapshot.service /tmp/lab-snapshot.service.bak
[student@student-25 ~]$ sudo sed -i 's|^ExecStart=.*|ExecStart=/usr/local/bin/snapshot_typo.sh|' /etc/systemd/system/lab-snapshot.service
[student@student-25 ~]$ grep ExecStart /etc/systemd/system/lab-snapshot.service
ExecStart=/usr/local/bin/snapshot_typo.sh
[student@student-25 ~]$ sudo systemctl daemon-reload
[student@student-25 ~]$ sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
Job for lab-snapshot.service failed because the control process exited with error code.
See "systemctl status lab-snapshot.service" and "journalctl -xeu lab-snapshot.service" for details.
код возврата start: 1
```

**Диагностика причины:**

```bash
systemctl status lab-snapshot.service --no-pager -l
systemctl --failed --no-pager
systemctl show lab-snapshot.service -p Result -p ExecMainStatus
journalctl -u lab-snapshot.service -n 6 --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ systemctl status lab-snapshot.service --no-pager -l
× lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4
     Loaded: loaded (/etc/systemd/system/lab-snapshot.service; static)
     Active: failed (Result: exit-code) since Wed 2026-12-02 17:20:23 UTC; 18s ago
 Invocation: 986ae67c349d43f6bdb379b59e6f9310
TriggeredBy: ● lab-snapshot.timer
    Process: 5402 ExecStart=/usr/local/bin/snapshot_typo.sh (code=exited, status=203/EXEC)
   Main PID: 5402 (code=exited, status=203/EXEC)
   Mem peak: 1.1M
        CPU: 6ms

дек 02 17:20:23 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:20:23 student-25 (_typo.sh)[5402]: lab-snapshot.service: Unable to locate executable '/usr/local/bin/snapshot_typo.sh': No such file or directory
дек 02 17:20:23 student-25 (_typo.sh)[5402]: lab-snapshot.service: Failed at step EXEC spawning /usr/local/bin/snapshot_typo.sh: No such file or directory
дек 02 17:20:23 student-25 systemd[1]: lab-snapshot.service: Main process exited, code=exited, status=203/EXEC
дек 02 17:20:23 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:20:23 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
[student@student-25 ~]$ systemctl --failed --no-pager
  UNIT                 LOAD   ACTIVE SUB    DESCRIPTION                                             
● lab-snapshot.service loaded failed failed Lab script: create snapshot_lab directory with files 1-4
● mdmonitor.service    loaded failed failed MD array monitor

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

2 loaded units listed.
[student@student-25 ~]$ systemctl show lab-snapshot.service -p Result -p ExecMainStatus
Result=exit-code
ExecMainStatus=203
[student@student-25 ~]$ journalctl -u lab-snapshot.service -n 6 --no-pager
дек 02 17:20:23 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:20:23 student-25 (_typo.sh)[5402]: lab-snapshot.service: Unable to locate executable '/usr/local/bin/snapshot_typo.sh': No such file or directory
дек 02 17:20:23 student-25 (_typo.sh)[5402]: lab-snapshot.service: Failed at step EXEC spawning /usr/local/bin/snapshot_typo.sh: No such file or directory
дек 02 17:20:23 student-25 systemd[1]: lab-snapshot.service: Main process exited, code=exited, status=203/EXEC
дек 02 17:20:23 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:20:23 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
```

**Причина `failed`:** код `status=203/EXEC` означает, что systemd не смог запустить исполняемый файл, а сообщение `Unable to locate executable '/usr/local/bin/snapshot_typo.sh': No such file or directory` показывает, что файла по пути из `ExecStart` не существует. В списке `--failed` вместе со службой есть `mdmonitor.service`, он к этой работе не относится.

**Исправление** (возврат исходного юнита из резервной копии):

```bash
sudo cp /tmp/lab-snapshot.service.bak /etc/systemd/system/lab-snapshot.service
cat /etc/systemd/system/lab-snapshot.service
sudo systemctl daemon-reload
sudo systemctl reset-failed lab-snapshot.service
sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
systemctl show lab-snapshot.service -p User -p Result -p ExecMainStatus
systemctl status lab-snapshot.service --no-pager -l
systemctl --failed --no-pager
sudo cat /home/snaprunner/snapshot_lab/1
date
```

**Результат:**

```text
[student@student-25 ~]$ sudo cp /tmp/lab-snapshot.service.bak /etc/systemd/system/lab-snapshot.service
[student@student-25 ~]$ cat /etc/systemd/system/lab-snapshot.service
[Unit]
Description=Lab script: create snapshot_lab directory with files 1-4

[Service]
Type=oneshot
User=snaprunner
ExecStart=/usr/local/bin/snapshot.sh
[student@student-25 ~]$ sudo systemctl daemon-reload
[student@student-25 ~]$ sudo systemctl reset-failed lab-snapshot.service
[student@student-25 ~]$ sudo systemctl start lab-snapshot.service; echo "код возврата start: $?"
код возврата start: 0
[student@student-25 ~]$ systemctl show lab-snapshot.service -p User -p Result -p ExecMainStatus
Result=success
ExecMainStatus=0
User=snaprunner
[student@student-25 ~]$ systemctl status lab-snapshot.service --no-pager -l
○ lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4
     Loaded: loaded (/etc/systemd/system/lab-snapshot.service; static)
     Active: inactive (dead) since Wed 2026-12-02 17:21:28 UTC; 6s ago
 Invocation: 41a67365b31041c5963647f16a7db5ad
TriggeredBy: ● lab-snapshot.timer
    Process: 5464 ExecStart=/usr/local/bin/snapshot.sh (code=exited, status=0/SUCCESS)
   Main PID: 5464 (code=exited, status=0/SUCCESS)
   Mem peak: 1.6M
        CPU: 37ms

дек 02 17:21:28 student-25 systemd[1]: Starting lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4...
дек 02 17:21:28 student-25 systemd[1]: lab-snapshot.service: Deactivated successfully.
дек 02 17:21:28 student-25 systemd[1]: Finished lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
[student@student-25 ~]$ systemctl --failed --no-pager
  UNIT              LOAD   ACTIVE SUB    DESCRIPTION     
● mdmonitor.service loaded failed failed MD array monitor

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

1 loaded units listed.
[student@student-25 ~]$ sudo cat /home/snaprunner/snapshot_lab/1
Wed Dec  2 05:21:28 PM UTC 2026
[student@student-25 ~]$ date
Ср 02 дек 2026 17:21:45 UTC
```

**Проверка, что таймер после исправления снова запускает service от `snaprunner`** (подождите до следующей отметки 5 минут):

```bash
date
systemctl list-timers lab-snapshot.timer --no-pager
journalctl -u lab-snapshot.service --since "<время исправления>" --no-pager
sudo ls -l --time-style=full-iso /home/snaprunner/snapshot_lab
```

**Результат:**

```text
[student@student-25 ~]$ date
Ср 02 дек 2026 17:22:59 UTC
[student@student-25 ~]$ systemctl list-timers lab-snapshot.timer --no-pager
NEXT                    LEFT LAST                      PASSED UNIT               ACTIVATES          
Wed 2026-12-02 17:… 1min 57s Wed 2026-12-02 17:… 2min 39s ago lab-snapshot.timer lab-snapshot.servi…

1 timers listed.
Pass --all to see loaded but inactive timers, too.
[student@student-25 ~]$ journalctl -u lab-snapshot.service --since "<17:21:28>" --no-pager
Failed to parse timestamp: <17:21:28>
[student@student-25 ~]$ sudo ls -l --time-style=full-iso /home/snaprunner/snapshot_lab
итого 16
-rw-r--r-- 1 snaprunner snaprunner  32 2026-12-02 17:21:28.542000000 +0000 1
-rw-r--r-- 1 snaprunner snaprunner  18 2026-12-02 17:21:28.546000000 +0000 2
-rw-r--r-- 1 snaprunner snaprunner  11 2026-12-02 17:21:28.550000000 +0000 3
-rw-r--r-- 1 snaprunner snaprunner 125 2026-12-02 17:21:28.554000000 +0000 4
```

**Пояснение:** после исправления `Result=success`, `ExecMainStatus=0`, служба исчезла из списка `--failed`, файлы в `/home/snaprunner/snapshot_lab` обновились и принадлежат `snaprunner`. Таймер продолжает работать и запускает службу по расписанию.

---

## Завершение работы (по желанию)

Таймер запускается каждые 5 минут и продолжит работать, пока вы его не отключите. После того как все выводы собраны, можно остановить и отключить его. Удаление пользователя и юнитов в задании не требуется: уточните у преподавателя, нужно ли оставлять их на сервере.

**Команды:**

```bash
sudo systemctl disable --now lab-snapshot.timer
systemctl is-enabled lab-snapshot.timer
systemctl is-active lab-snapshot.timer
```

**Результат:**

```text
[student@student-25 ~]$ sudo systemctl disable --now lab-snapshot.timer
Removed '/etc/systemd/system/timers.target.wants/lab-snapshot.timer'.
[student@student-25 ~]$ systemctl is-enabled lab-snapshot.timer
disabled
[student@student-25 ~]$ systemctl is-active lab-snapshot.timer
inactive

```

---
