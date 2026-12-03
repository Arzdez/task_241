# Рассохацкий Вадим 241 группа
# Журналы

1) Посмотрите журнал службы SSH.
2) Выведите журнал системы в реальном времени.
3) Выведите в реальном времени журнал только службы SSH.
4) Отфильтруйте журнал службы SSH за текущую загрузку системы.
5) Покажите сообщения не ниже уровня `warning`.
6) Можно ли получить доступ к журналам systemd без команды `journalctl`? Где journald хранит данные и почему это не обычный текстовый лог?
7) Найдите в журнале событие собственного подключения по SSH.
8) Сколько будет 2 - 2?

## Критерий приёмки

В отчёте должны быть:
- команда и вывод журнала службы SSH;
- команда просмотра журнала в реальном времени;
- команда фильтрации журнала только по SSH;
- пример вывода журнала за текущую загрузку;
- пример фильтрации по уровню `warning` или выше;
- найденная запись о собственном SSH-подключении;
- краткое пояснение, чем журнал journald отличается от обычного текстового лог-файла.

# Отчёт по практической работе: журналы

---

## 1. Журнал службы SSH

**Команды:**

```bash
systemctl list-units --type=service --all | grep -i ssh
journalctl -u sshd.service --no-pager -n 20
```

**Результат:**

```text
[student@student-25 ~]$ systemctl list-units --type=service --all | grep -i ssh
  sshd.service                                                                              loaded    active   running OpenSSH server daemon
[student@student-25 ~]$ journalctl -u sshd.service --no-pager -n 20
ноя 30 17:45:06 student-25 sshd[666]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
ноя 30 17:45:06 student-25 sshd[666]: Accepted password for student from 192.168.6.83 port 60092 ssh2
ноя 30 17:45:06 student-25 sshd[666]: pam_tcb(sshd:session): Session opened for student by (uid=0)
ноя 30 18:03:10 student-25 systemd[1]: Stopping sshd.service - OpenSSH server daemon...
ноя 30 18:03:10 student-25 sshd[651]: Received signal 15; terminating.
ноя 30 18:03:10 student-25 systemd[1]: sshd.service: Deactivated successfully.
ноя 30 18:03:10 student-25 systemd[1]: Stopped sshd.service - OpenSSH server daemon.
-- Boot 8c8e47a25a884dda85a3b6348845b55d --
ноя 30 18:03:27 student-25 systemd[1]: Starting sshd.service - OpenSSH server daemon...
ноя 30 18:03:28 student-25 systemd[1]: Started sshd.service - OpenSSH server daemon.
ноя 30 18:03:28 student-25 sshd[622]: Server listening on 0.0.0.0 port 22.
ноя 30 18:03:28 student-25 sshd[622]: Server listening on :: port 22.
ноя 30 18:03:53 student-25 sshd[692]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
ноя 30 18:03:53 student-25 sshd[692]: Accepted password for student from 192.168.6.83 port 42678 ssh2
ноя 30 18:03:53 student-25 sshd[692]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 02 12:59:43 student-25 sshd[3536]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 02 12:59:43 student-25 sshd[3536]: Accepted password for student from 192.168.6.83 port 46746 ssh2
дек 02 12:59:43 student-25 sshd[3536]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 02 17:04:24 student-25 sshd[4912]: Accepted password for student from 192.168.6.83 port 45978 ssh2
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:session): Session opened for student by (uid=0)

```

**Пояснение:** служба SSH называется `sshd.service`. Ключ `-u` показывает записи только этого юнита, `-n 20` последние 20 записей. В выводе видны успешные входы по паролю (`Accepted password for student ... port ...`, `Session opened for student`), остановка службы 30 ноября в 18:03:10 перед перезагрузкой (`Received signal 15; terminating`), разделитель `-- Boot ... --` между загрузками и запуск службы после загрузки (`Server listening on 0.0.0.0 port 22`). Вход идёт через промежуточный сервер (`ssh -J`), поэтому в записях указан адрес `192.168.6.83`, с которого сервер видит подключение.

---

## 2. Журнал системы в реальном времени

Чтобы увидеть работу режима реального времени, одновременно отправляем в журнал тестовое сообщение командой `logger`.

**Команды:**

```bash
(sleep 3; logger "lab-journal-probe") & timeout 8 journalctl -f -n 5 --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ (sleep 3; logger "lab-journal-probe") & timeout 8 journalctl -f -n 5 --no-pager
[1] 5544
дек 02 17:23:26 student-25 systemd[1]: Reloading...
дек 02 17:23:26 student-25 systemd[1]: Reloading finished in 440 ms.
дек 02 17:23:26 student-25 systemd[1]: lab-snapshot.timer: Deactivated successfully.
дек 02 17:23:26 student-25 systemd[1]: Stopped lab-snapshot.timer - Run lab-snapshot.service every 5 minutes.
дек 02 17:23:26 student-25 sudo[5497]: pam_tcb(sudo:session): Session closed for root
[1]+  Завершён        ( sleep 3; logger "lab-journal-probe" )
дек 02 17:25:04 student-25 student[5544]: lab-journal-probe
```

**Пояснение:** ключ `-f` (follow) не завершается после вывода последних записей, а ждёт новых. Через 3 секунды `logger` отправил сообщение `lab-journal-probe`, и оно появилось в потоке. `-n 5` задаёт число последних записей, `timeout 8` завершает просмотр через 8 секунд.

---

## 3. Журнал только службы SSH в реальном времени

Команда работает 40 секунд. За это время откройте в другом окне новое ssh-подключение к серверу, и оно должно появиться в потоке.

**Команды:**

```bash
timeout 40 journalctl -f -u sshd.service -n 3 --no-pager
```

**Результат:**

```text
[student@student-25 ~]$ timeout 40 journalctl -f -u sshd.service -n 3 --no-pager
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 02 17:04:24 student-25 sshd[4912]: Accepted password for student from 192.168.6.83 port 45978 ssh2
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:session): Session opened for student by (uid=0)

```

**Пояснение:** сочетание `-f -u sshd.service` показывает в реальном времени только записи SSH. В приведённом фрагменте видны три последние записи на момент запуска (17:04:24). Новое подключение во второй вкладке за время работы команды в вывод не попало — вероятно, оно не было открыто в течение 40 секунд или `timeout` завершил просмотр раньше. Для демонстрации события в реальном времени нужно успеть открыть новую SSH-сессию, пока команда активна.

---

## 4. Журнал службы SSH за текущую загрузку

**Команды:**

```bash
journalctl --list-boots --no-pager | tail -n 3
journalctl -b -u sshd.service --no-pager -n 15
```

**Результат:**

```text
[student@student-25 ~]$ journalctl --list-boots --no-pager | tail -n 3
 -2 216872107d904d549224b7ec07a62eb8 Thu 2026-10-29 20:40:42 UTC Sun 2026-11-01 21:01:12 UTC
 -1 59e6fc4d2ed94021a2f92bb3c3317f46 Mon 2026-11-30 17:43:59 UTC Mon 2026-11-30 18:03:11 UTC
  0 8c8e47a25a884dda85a3b6348845b55d Mon 2026-11-30 18:03:26 UTC Wed 2026-12-02 17:25:04 UTC
[student@student-25 ~]$ journalctl -b -u sshd.service --no-pager -n 15
ноя 30 18:03:27 student-25 systemd[1]: Starting sshd.service - OpenSSH server daemon...
ноя 30 18:03:28 student-25 systemd[1]: Started sshd.service - OpenSSH server daemon.
ноя 30 18:03:28 student-25 sshd[622]: Server listening on 0.0.0.0 port 22.
ноя 30 18:03:28 student-25 sshd[622]: Server listening on :: port 22.
ноя 30 18:03:53 student-25 sshd[692]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
ноя 30 18:03:53 student-25 sshd[692]: Accepted password for student from 192.168.6.83 port 42678 ssh2
ноя 30 18:03:53 student-25 sshd[692]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 02 12:59:43 student-25 sshd[3536]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 02 12:59:43 student-25 sshd[3536]: Accepted password for student from 192.168.6.83 port 46746 ssh2
дек 02 12:59:43 student-25 sshd[3536]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 02 17:04:24 student-25 sshd[4912]: Accepted password for student from 192.168.6.83 port 45978 ssh2
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:session): Session opened for student by (uid=0)

```

**Пояснение:** ключ `-b` ограничивает вывод текущей загрузкой (в списке она имеет номер `0` и началась 30 ноября в 18:03:26). Из-за этого в выводе нет записей предыдущей загрузки (`-1`), хотя в обычном `journalctl -u sshd.service` они видны. Список загрузок показывает, что журнал сохраняется между перезагрузками.

---

## 5. Сообщения не ниже уровня `warning`

**Команды:**

```bash
journalctl -b -p warning --no-pager -n 15
```

**Результат:**

```text
[student@student-25 ~]$ journalctl -b -p warning --no-pager -n 15
дек 02 13:21:26 student-25 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
дек 02 13:21:26 student-25 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
дек 02 13:22:32 student-25 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
дек 02 13:23:41 student-25 kernel: md/raid1:md0: Disk failure on loop1, disabling device.
                                      md/raid1:md0: Operation continuing on 1 devices.
дек 02 13:51:44 student-25 systemd[1]: demo-fail.service: Failed with result 'exit-code'.
дек 02 17:14:45 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:14:45 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:15:23 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:15:23 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:19:28 student-25 (_typo.sh)[5399]: lab-snapshot.service: Failed at step EXEC spawning /usr/local/bin/snapshot_typo.sh: No such file or directory
дек 02 17:19:28 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:19:28 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
дек 02 17:20:23 student-25 (_typo.sh)[5402]: lab-snapshot.service: Failed at step EXEC spawning /usr/local/bin/snapshot_typo.sh: No such file or directory
дек 02 17:20:23 student-25 systemd[1]: lab-snapshot.service: Failed with result 'exit-code'.
дек 02 17:20:23 student-25 systemd[1]: Failed to start lab-snapshot.service - Lab script: create snapshot_lab directory with files 1-4.
```

**Пояснение:** ключ `-p warning` выводит записи уровня `warning` и выше (`warning`, `err`, `crit`, `alert`, `emerg`), информационные сообщения отфильтрованы. В выводе видны следы предыдущих работ: сбои `mdmonitor.service`, сообщение ядра об отключении диска `loop1` при имитации отказа в RAID1, `demo-fail.service` с кодом ошибки, ошибки `lab-snapshot.service` (`Permission denied` и `Unable to locate executable` из-за намеренной опечатки в пути). Ошибок sshd среди них нет.

---

## 6. Доступ к журналам без `journalctl`, место хранения данных

**Команды:**

```bash
sudo ls -laR /var/log/journal | head -n 15
ls -la /run/log/journal
journalctl --disk-usage
ls /etc/systemd/journald.conf
sudo head -c 8 /var/log/journal/*/system.journal | od -c
sudo grep -a -m 1 -o 'MESSAGE=Accepted password for' /var/log/journal/*/system.journal
sudo grep -a -l 'MESSAGE=lab-journal-probe' /var/log/journal/*/*.journal
```

**Результат:**

```text
[student@student-25 ~]$ sudo ls -laR /var/log/journal | head -n 15
/var/log/journal:
итого 20
drwxr-sr-x+ 3 root systemd-journal 4096 сен 14 22:44 .
drwxr-xr-x  4 root root            4096 сен 14 22:44 ..
drwxr-sr-x+ 2 root systemd-journal 4096 дек  2 17:14 2a9a2bb0ee2146ce9ec68e151729d002

/var/log/journal/2a9a2bb0ee2146ce9ec68e151729d002:
итого 71096
drwxr-sr-x+ 2 root systemd-journal     4096 дек  2 17:14 .
drwxr-sr-x+ 3 root systemd-journal     4096 сен 14 22:44 ..
-rw-r-----+ 1 root systemd-journal 16777216 сен 25 04:02 system@4f0ceaefe291487eabd84f953bf7324f-0000000000000001-00065b792e49a02d.journal
-rw-r-----+ 1 root systemd-journal 16777216 окт  7 06:01 system@4f0ceaefe291487eabd84f953bf7324f-000000000000359c-00065c46c74f5f76.journal
-rw-r-----+ 1 root systemd-journal 16777216 окт 19 08:01 system@4f0ceaefe291487eabd84f953bf7324f-0000000000006e2f-00065d39d7a3d00b.journal
-rw-r-----+ 1 root systemd-journal 16777216 окт 29 15:01 system@4f0ceaefe291487eabd84f953bf7324f-000000000000a66b-00065e2cea4aa5fa.journal
-rw-r-----+ 1 root systemd-journal  8388608 ноя 30 17:44 system@4f0ceaefe291487eabd84f953bf7324f-000000000000db7d-00065efbf34f2576.journal
[student@student-25 ~]$ ls -la /run/log/journal
итого 0
drwxr-sr-x+ 2 root systemd-journal 40 ноя 30 18:03 .
drwxr-xr-x  3 root root            60 ноя 30 18:03 ..
[student@student-25 ~]$ journalctl --disk-usage
Archived and active journals take up 69.4M in the file system.
[student@student-25 ~]$ ls /etc/systemd/journald.conf
ls: невозможно получить доступ к '/etc/systemd/journald.conf': Нет такого файла или каталога
[student@student-25 ~]$ sudo head -c 8 /var/log/journal/*/system.journal | od -c
0000000   L   P   K   S   H   H   R   H
0000010
[student@student-25 ~]$ sudo grep -a -m 1 -o 'MESSAGE=Accepted password for' /var/log/journal/*/system.journal
MESSAGE=Accepted password for
[student@student-25 ~]$ sudo grep -a -l 'MESSAGE=lab-journal-probe' /var/log/journal/*/*.journal
/var/log/journal/2a9a2bb0ee2146ce9ec68e151729d002/user-1000.journal
```

**Пояснение:**

- **Можно ли без `journalctl`?** Технически да: файлы журнала лежат на диске, и `grep -a` нашёл в них строки сообщений. Но это «сырые» бинарные данные, а удобного разбора записей без `journalctl` нет. Доступ ограничен правами (`-rw-r-----`, группа `systemd-journal`), поэтому понадобился `sudo`.
- **Где хранятся данные?** В каталоге `/var/log/journal/<machine-id>/` (здесь `/var/log/journal/2a9a2bb0ee2146ce9ec68e151729d002/`): активный файл `system.journal` и архивные `system@....journal` (после ротации). Записи пользовательских сессий лежат в отдельных файлах `user-<UID>.journal`: тестовая запись из пункта 2 найдена в файле `user-1000.journal`. Общий размер журнала: `69.4M`. Каталог `/run/log/journal` служит временным хранилищем в памяти, он пуст, значит, журнал сохраняется на диск постоянно (в `/var/log/journal`). Файла `/etc/systemd/journald.conf` в системе нет, то есть используются настройки по умолчанию.
- **Почему не обычный текстовый лог?** Файл начинается с сигнатуры `LPKSHHRH`, то есть это бинарный формат journald, а не текст. Запись в нём структурирована: набор полей `ПОЛЕ=значение` (например, `MESSAGE=...`), поэтому `journalctl` умеет быстро фильтровать по службе (`-u`), загрузке (`-b`), уровню (`-p`) и времени. У обычного текстового файла `.log` таких возможностей нет. Кроме того, журнал собирает сообщения ядра, служб и пользовательских сессий в одном месте.

---

## 7. Запись о собственном SSH-подключении

**Команды:**

```bash
echo $SSH_CONNECTION
PORT=$(echo $SSH_CONNECTION | awk '{print $2}'); journalctl -u sshd.service --no-pager | grep "port $PORT "
```

**Результат:**

```text
[student@student-25 ~]$ echo $SSH_CONNECTION
192.168.6.83 45978 192.168.6.125 22
[student@student-25 ~]$ PORT=$(echo $SSH_CONNECTION | awk '{print $2}'); journalctl -u sshd.service --no-pager | grep "port $PORT "
дек 02 17:04:24 student-25 sshd[4912]: Accepted password for student from 192.168.6.83 port 45978 ssh2
```

**Пояснение:** переменная `SSH_CONNECTION` вашей сессии содержит четыре значения: адрес клиента (`192.168.6.83`), порт клиента (`45978`), адрес сервера (`192.168.6.125`) и порт сервера (`22`). По порту клиента `45978` в журнале найдена запись о вашем подключении: `Accepted password for student from 192.168.6.83 port 45978` (`дек 02 17:04:24`, процесс `sshd[4912]`). Адрес клиента принадлежит промежуточному серверу, потому что вход выполнен через `ssh -J`.

---

## 8. Сколько будет 2 − 2

**Команды:**

```bash
echo $((2 - 2))
```

**Результат:**

```text
[student@student-25 ~]$ echo $((2 - 2))
0
```

**Ответ:** 0.

---