# Брандт Егор, группа 241

## Журналы

### Задание

1. Откройте журнал службы SSH.
2. Покажите новые записи общего журнала по мере их появления.
3. Повторите просмотр в реальном времени с фильтром по службе SSH.
4. Покажите записи SSH только за текущую загрузку.
5. Оставьте в выводе записи уровня `warning` и более серьёзные.
6. Разберитесь, как читать журнал systemd без `journalctl`, где `journald` хранит записи и чем этот формат отличается от текстового лога.
7. Найдите запись о своём входе через SSH.
8. Сколько будет 2 − 2?

### Критерии приёмки

- Команда просмотра журнала SSH и полученный вывод.
- Команда, которая выводит записи по мере появления.
- Команда с фильтром по службе SSH.
- Пример вывода за текущую загрузку.
- Пример отбора предупреждений и сообщений более высокой важности.
- Строка из журнала, соответствующая собственному входу по SSH.
- Короткое объяснение отличий журнала `journald` от текстового лог-файла.

## Отчёт

В выводе внутренние IP-адреса и идентификатор каталога журнала заменены метками.

### 1. Журнал SSH

**Команды**

~~~bash
systemctl list-units --type=service --all | grep -i ssh
journalctl -u sshd.service --no-pager -n 20
~~~

**Результат**

~~~text
[student@student-08 ~]$ systemctl list-units --type=service --all | grep -i ssh
journalctl -u sshd.service --no-pager -n 20
  sshd.service                                                                              loaded    active   running OpenSSH server daemon
ноя 16 13:37:50 student-08 sshd[1642]: Connection closed by authenticating user student 127.0.0.1 port 59274 [preauth]
дек 10 12:47:33 student-08 sshd[38600]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 10 12:47:44 student-08 sshd[38600]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 12:47:44 student-08 sshd[38600]: Accepted password for student from [IP клиента] port 60192 ssh2
дек 10 12:47:44 student-08 sshd[38600]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 10 15:46:08 student-08 systemd[1]: Stopping sshd.service - OpenSSH server daemon...
дек 10 15:46:08 student-08 systemd[1]: sshd.service: Deactivated successfully.
дек 10 15:46:08 student-08 systemd[1]: Stopped sshd.service - OpenSSH server daemon.
-- Boot d52822e172d443808e07fc9234758e02 --
дек 10 15:46:35 student-08 systemd[1]: Starting sshd.service - OpenSSH server daemon...
дек 10 15:46:36 student-08 systemd[1]: Started sshd.service - OpenSSH server daemon.
дек 10 15:46:36 student-08 sshd[674]: Server listening on 0.0.0.0 port 22.
дек 10 15:46:36 student-08 sshd[674]: Server listening on :: port 22.
дек 10 15:50:51 student-08 sshd[688]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 10 15:51:02 student-08 sshd[688]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 15:51:02 student-08 sshd[688]: Accepted password for student from [IP клиента] port 56490 ssh2
дек 10 15:51:02 student-08 sshd[688]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 12 10:39:21 student-08 sshd[3588]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 12 10:39:31 student-08 sshd[3588]: Accepted password for student from [IP клиента] port 37246 ssh2
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:session): Session opened for student by (uid=0)
~~~

Служба sshd.service находится в состоянии active running. В журнале видны записи о запуске службы и успешных входах. После сообщения PAM от процесса sshd[3588] этот же процесс записал Accepted password и Session opened.

### 2. Общий журнал в реальном времени

**Команды**

~~~bash
(sleep 3; logger "lab-journal08") & timeout 8 journalctl -f -n 5 --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ (sleep 3; logger "lab-journal08") & timeout 8 journalctl -f -n 5 --no-pager
[1] 4345
дек 12 10:47:22 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:47:22 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
дек 12 10:47:42 student-08 sudo[4332]:  student : HOST=student-08 ; TTY=pts/0 ; PWD=/home/student ; USER=root ; COMMAND=/bin/ls -l --time-style=full-iso /home/snaprunner08/snapshot08
дек 12 10:47:42 student-08 sudo[4332]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
дек 12 10:47:42 student-08 sudo[4332]: pam_tcb(sudo:session): Session closed for root
[1]+  Завершён        ( sleep 3; logger "lab-journal08" )
дек 12 10:49:58 student-08 student[4345]: lab-journal08
дек 12 10:50:00 student-08 systemd[1]: Starting lab-snapshot08.service - Save system information...
дек 12 10:50:00 student-08 systemd[1]: lab-snapshot08.service: Deactivated successfully.
дек 12 10:50:00 student-08 systemd[1]: Finished lab-snapshot08.service - Save system information.
~~~

В общий поток попала новая запись lab-journal08 от logger. Сразу после неё журнал показал запуск и успешное завершение lab-snapshot08.service в 10:50:00.

### 3. Журнал SSH в реальном времени

**Команды**

~~~bash
timeout 40 journalctl -f -u sshd.service -n 3 --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ timeout 40 journalctl -f -u sshd.service -n 3 --no-pager
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 12 10:39:31 student-08 sshd[3588]: Accepted password for student from [IP клиента] port 37246 ssh2
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:session): Session opened for student by (uid=0)
^C
~~~

Команда вывела три последние записи SSH. Второй терминал открыть не получилось, поэтому новое подключение в журнале не появилось. Просмотр остановил через Ctrl+C.

### 4. SSH за текущую загрузку

**Команды**

~~~bash
journalctl --list-boots --no-pager | tail -n 3
journalctl -b -u sshd.service --no-pager -n 15
~~~

**Результат**

~~~text
[student@student-08 ~]$ journalctl --list-boots --no-pager | tail -n 3
journalctl -b -u sshd.service --no-pager -n 15
 -2 15076d9edf5d470b9990f7967913c3d9 Sun 2026-11-15 12:28:41 UTC Sun 2026-11-15 22:53:52 UTC
 -1 881e9627cb2b4c71884dc08d10fe2d2e Sun 2026-11-15 22:54:23 UTC Thu 2026-12-10 15:46:12 UTC
  0 d52822e172d443808e07fc9234758e02 Thu 2026-12-10 15:46:26 UTC Sat 2026-12-12 10:50:00 UTC
дек 10 15:46:35 student-08 systemd[1]: Starting sshd.service - OpenSSH server daemon...
дек 10 15:46:36 student-08 systemd[1]: Started sshd.service - OpenSSH server daemon.
дек 10 15:46:36 student-08 sshd[674]: Server listening on 0.0.0.0 port 22.
дек 10 15:46:36 student-08 sshd[674]: Server listening on :: port 22.
дек 10 15:50:51 student-08 sshd[688]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 10 15:51:02 student-08 sshd[688]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 15:51:02 student-08 sshd[688]: Accepted password for student from [IP клиента] port 56490 ssh2
дек 10 15:51:02 student-08 sshd[688]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 12 10:39:21 student-08 sshd[3588]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 12 10:39:31 student-08 sshd[3588]: Accepted password for student from [IP клиента] port 37246 ssh2
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:session): Session opened for student by (uid=0)
~~~

Список загрузок и фильтр -b показали записи SSH текущей загрузки. У записей этой загрузки есть время запуска службы 10 декабря и последующие подключения, в том числе вход 12 декабря.

### 5. Предупреждения и ошибки

**Команды**

~~~bash
journalctl -b -p warning --no-pager -n 15
~~~

**Результат**

~~~text
[student@student-08 ~]$ journalctl -b -p warning --no-pager -n 15
дек 10 15:46:28 student-08 systemd-udevd[565]: /usr/lib/udev/rules.d/70-u2f.rules:262 Unknown group 'plugdev', ignoring.
дек 10 15:46:28 student-08 systemd-udevd[565]: /usr/lib/udev/rules.d/70-u2f.rules:265 Unknown group 'plugdev', ignoring.
дек 10 15:46:28 student-08 systemd-udevd[565]: /usr/lib/udev/rules.d/70-u2f.rules:268 Unknown group 'plugdev', ignoring.
дек 10 15:46:28 student-08 (udev-worker)[579]: eth0: Could not set WakeOnLan to off, ignoring: Operation not supported
дек 10 15:46:29 student-08 systemd-networkd[575]: eth0: Found matching .network file, based on potentially unpredictable interface name: /run/systemd/network/10-netplan-eth0.network
дек 10 15:46:29 student-08 systemd-networkd[575]: eth0: Found matching .network file, based on potentially unpredictable interface name: /run/systemd/network/10-netplan-eth0.network
дек 10 15:46:35 student-08 (qemu-ga)[661]: qemu-guest-agent.service: Referenced but unset environment variable evaluates to an empty string: QEMU_GA_ARGS
дек 10 15:50:51 student-08 sshd[688]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 12 10:39:21 student-08 sshd[3588]: error: PAM: Application needs to call libpam again for student from [IP клиента]
дек 12 10:41:40 student-08 systemd[1]: demo-fail08.service: Failed with result 'exit-code'.
дек 12 10:44:55 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:44:55 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
дек 12 10:47:00 student-08 (_typo.sh)[4236]: lab-snapshot08.service: Failed at step EXEC spawning /usr/local/bin/snapshot08_typo.sh: No such file or directory
дек 12 10:47:00 student-08 systemd[1]: lab-snapshot08.service: Failed with result 'exit-code'.
дек 12 10:47:00 student-08 systemd[1]: Failed to start lab-snapshot08.service - Save system information.
~~~

Фильтр -p warning оставил предупреждения и сообщения более высокого приоритета. В вывод попали ошибки PAM и ошибки учебных служб.

### 6. Файлы журнала

**Команды**

~~~bash
sudo ls -laR /var/log/journal | head -n 15
ls -la /run/log/journal
journalctl --disk-usage
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo ls -laR /var/log/journal | head -n 15
ls -la /run/log/journal
journalctl --disk-usage
/var/log/journal:
итого 20
drwxr-sr-x+ 3 root systemd-journal 4096 сен 14 22:35 .
drwxr-xr-x  4 root root            4096 сен 14 22:35 ..
drwxr-sr-x+ 2 root systemd-journal 4096 дек 12 10:44 [ID ВМ]

/var/log/journal/[ID ВМ]:
итого 97740
drwxr-sr-x+ 2 root systemd-journal     4096 дек 12 10:44 .
drwxr-sr-x+ 3 root systemd-journal     4096 сен 14 22:35 ..
-rw-r-----+ 1 root systemd-journal 16777216 сен 25 04:01 system@90c3fb8d4f7045138939f30c767d7612-0000000000000001-00065b790e6f20c2.journal
-rw-r-----+ 1 root systemd-journal 16777216 окт  7 02:01 system@90c3fb8d4f7045138939f30c767d7612-0000000000003556-00065c46c45849ac.journal
-rw-r-----+ 1 root systemd-journal 16777216 окт 18 23:01 system@90c3fb8d4f7045138939f30c767d7612-0000000000006cf1-00065d367cac187c.journal
-rw-r-----+ 1 root systemd-journal 16777216 окт 29 03:01 system@90c3fb8d4f7045138939f30c767d7612-000000000000a46b-00065e255fa6ee9d.journal
-rw-r-----+ 1 root systemd-journal 25165824 ноя 28 14:01 system@90c3fb8d4f7045138939f30c767d7612-000000000000d8e2-00065ef1e4645830.journal
итого 0
drwxr-sr-x+ 2 root systemd-journal 40 дек 10 15:46 .
drwxr-xr-x  3 root root            60 дек 10 15:46 ..
Archived and active journals take up 95.4M in the file system.
~~~

Файлы журнала лежат в /var/log/journal. Каталог /run/log/journal существует и пуст в момент проверки. journalctl показал общий размер 95.4M.

### 6. Заголовок бинарного файла и поиск сообщения

**Команды**

~~~bash
sudo sh -c 'head -c 8 /var/log/journal/*/system.journal' | od -c
sudo sh -c 'grep -a -l "MESSAGE=lab-journal08" /var/log/journal/*/*.journal'
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo sh -c 'head -c 8 /var/log/journal/*/system.journal' | od -c
sudo sh -c 'grep -a -l "MESSAGE=lab-journal08" /var/log/journal/*/*.journal'
0000000   L   P   K   S   H   H   R   H
0000010
/var/log/journal/[ID ВМ]/user-1000.journal
~~~

od показал первые восемь байт файла, LPKSHHRH. Журнал хранится в бинарном файле со структурированными полями записей. grep нашёл отдельную строку в user-1000.journal. Для чтения полей и записей без journalctl можно использовать API журнала libsystemd.

### 7. Запись о своём входе

**Команды**

~~~bash
echo "$SSH_CONNECTION"
PORT=$(echo "$SSH_CONNECTION" | awk '{print $2}')
journalctl -b -u sshd.service --no-pager | grep -F "port $PORT "
~~~

**Результат**

~~~text
[student@student-08 ~]$ echo "$SSH_CONNECTION"
PORT=$(echo "$SSH_CONNECTION" | awk '{print $2}')
journalctl -b -u sshd.service --no-pager | grep -F "port $PORT "
[IP клиента] 37246 [IP ВМ] 22
дек 12 10:39:31 student-08 sshd[3588]: Accepted password for student from [IP клиента] port 37246 ssh2
~~~

Порт клиента 37246 из SSH_CONNECTION совпал с портом в Accepted password от 12 декабря в 10:39:31. Это запись о моём подключении.

### 8. Сколько будет 2 − 2

хахахахха, такое посчитал на калькуляторе и получил 0
