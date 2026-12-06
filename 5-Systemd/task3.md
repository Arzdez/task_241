# Журналы

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

1) Посмотрите журнал службы SSH.
2) Выведите журнал системы в реальном времени.
3) Выведите в реальном времени журнал только службы SSH.
4) Отфильтруйте журнал службы SSH за текущую загрузку системы.
5) Покажите сообщения не ниже уровня `warning`.
6) Можно ли получить доступ к журналам systemd без команды `journalctl`? Где journald хранит данные и почему это не обычный текстовый лог?
7) Найдите в журнале событие собственного подключения по SSH.
8) Сколько будет 2 - 2?

## Критерии приёмки

В отчёте должны быть:
- команда и вывод журнала службы SSH;
- команда просмотра журнала в реальном времени;
- команда фильтрации журнала только по SSH;
- пример вывода журнала за текущую загрузку;
- пример фильтрации по уровню `warning` или выше;
- найденная запись о собственном SSH-подключении;
- краткое пояснение, чем журнал journald отличается от обычного текстового лог-файла.

## Выполнение задания

### 1. Просмотр журнала службы SSH

Параметр `-u` ограничивает вывод записями указанных служб. Параметр `-n 15` выводит последние 15 записей. Строки `Accepted password` и `Session opened` показывают успешную аутентификацию и открытие сеанса.

```text
[student@student-12 ~]$ sudo journalctl -u ssh.service -u sshd.service -n 15 --no-pager
Dec 06 12:06:15 student-12 sshd[1385]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 12:06:15 student-12 sshd[1385]: Accepted password for student from 192.168.6.83 port 39678 ssh2
Dec 06 12:06:15 student-12 sshd[1385]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 12:46:28 student-12 sshd[1572]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 12:46:33 student-12 sshd[1572]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 12:46:33 student-12 sshd[1572]: Accepted password for student from 192.168.6.83 port 41270 ssh2
Dec 06 12:46:33 student-12 sshd[1572]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 12:56:22 student-12 sshd[1823]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 12:56:28 student-12 sshd[1823]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 12:56:28 student-12 sshd[1823]: Accepted password for student from 192.168.6.83 port 47902 ssh2
Dec 06 12:56:28 student-12 sshd[1823]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 13:21:35 student-12 sshd[2486]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 13:21:39 student-12 sshd[2486]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 13:21:39 student-12 sshd[2486]: Accepted password for student from 192.168.6.83 port 49836 ssh2
Dec 06 13:21:39 student-12 sshd[2486]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

### 2. Системный журнал в реальном времени

Параметр `-f` выводит новые записи по мере их появления. Для проверки `logger` отправил сообщение из фоновой команды через три секунды. Запись `systemd-task3` в `13:25:38` появилась после запуска просмотра в `13:25:35`. Просмотр завершён нажатием `Ctrl+C`.

```text
[student@student-12 ~]$ sudo -v && {
>   (
>     sleep 3
>     logger -t systemd-task3 'Проверка журнала в реальном времени'
>   ) &
>   sudo journalctl -n 5 -f --no-pager
> }
[1] 2562
Dec 06 13:25:00 student-12 systemd[1]: task2-collect-info.service: Deactivated successfully.
Dec 06 13:25:00 student-12 systemd[1]: Finished task2-collect-info.service - Collect system information for task 2.
Dec 06 13:25:04 student-12 systemd-task3[2558]: Проверка журнала в реальном времени
Dec 06 13:25:35 student-12 sudo[2564]:  student : HOST=student-12 ; TTY=pts/0 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -n 5 -f --no-pager
Dec 06 13:25:35 student-12 sudo[2564]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
[1]+  Done                    ( sleep 3; logger -t systemd-task3 'Проверка журнала в реальном времени' )
Dec 06 13:25:38 student-12 systemd-task3[2562]: Проверка журнала в реальном времени
^C
```

### 3. Журнал SSH в реальном времени

Команда показала четыре последние записи SSH и восемь секунд ожидала новых событий. За это время новых записей SSH не появилось.

```text
[student@student-12 ~]$ sudo timeout 8s journalctl -u ssh.service -u sshd.service -n 4 -f --no-pager
Dec 06 13:21:35 student-12 sshd[2486]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 13:21:39 student-12 sshd[2486]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 13:21:39 student-12 sshd[2486]: Accepted password for student from 192.168.6.83 port 49836 ssh2
Dec 06 13:21:39 student-12 sshd[2486]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

### 4. Журнал SSH за текущую загрузку

Параметр `-b` ограничивает выборку текущей загрузкой системы. Команда вывела восемь последних записей SSH за этот период.

```text
[student@student-12 ~]$ sudo journalctl -b -u ssh.service -u sshd.service -n 8 --no-pager
Dec 06 12:56:22 student-12 sshd[1823]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 12:56:28 student-12 sshd[1823]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 12:56:28 student-12 sshd[1823]: Accepted password for student from 192.168.6.83 port 47902 ssh2
Dec 06 12:56:28 student-12 sshd[1823]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 13:21:35 student-12 sshd[2486]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 13:21:39 student-12 sshd[2486]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 13:21:39 student-12 sshd[2486]: Accepted password for student from 192.168.6.83 port 49836 ssh2
Dec 06 13:21:39 student-12 sshd[2486]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

### 5. Сообщения уровня warning и выше

Параметр `-p warning` оставляет записи уровня `warning` и более серьёзных уровней. В результат попали сообщения PAM и записи systemd об ошибках запуска служб.

```text
[student@student-12 ~]$ sudo journalctl -b -p warning -n 8 --no-pager
Dec 06 12:46:28 student-12 sshd[1572]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 12:49:47 student-12 systemd[1583]: task1-failed-demo.service: Failed with result 'exit-code'.
Dec 06 12:56:22 student-12 sshd[1823]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 13:04:29 student-12 systemd[1]: task2-collect-info.service: Failed with result 'exit-code'.
Dec 06 13:04:29 student-12 systemd[1]: Failed to start task2-collect-info.service - Collect system information for task 2.
Dec 06 13:07:10 student-12 systemd[1]: task2-collect-info.service: Failed with result 'exit-code'.
Dec 06 13:07:10 student-12 systemd[1]: Failed to start task2-collect-info.service - Collect system information for task 2.
Dec 06 13:21:35 student-12 sshd[2486]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
```

### 6. Доступ к журналу без journalctl и формат хранения

Программы могут читать журнал через библиотеку `libsystemd`, например с помощью функции `sd_journal_open()`. Для чтения требуются права доступа к соответствующему журналу. [Документация sd_journal_open](https://www.freedesktop.org/software/systemd/man/latest/sd_journal_open.html)

`systemd-journald` использует `/run/log/journal/` для временного хранения и `/var/log/journal/` для постоянного хранения. Файлы `.journal` имеют двоичный формат и содержат структурированные поля, включая текст сообщения, приоритет и метаданные процесса. Формат поддерживает индексирование и сжатие. Для чтения записей нужен инструмент, который понимает этот формат. [Документация systemd-journald](https://www.freedesktop.org/software/systemd/man/latest/systemd-journald.service.html) · [Формат файлов журнала](https://systemd.io/JOURNAL_FILE_FORMAT/)

На учебной машине `file` распознала `system.journal` в каталоге постоянного хранения и указала сжатие Zstandard.

```text
[student@student-12 ~]$ sudo ls -ld /run/log/journal /var/log/journal
drwxr-sr-x+ 2 root systemd-journal   40 Dec  6 11:03 /run/log/journal
drwxr-sr-x+ 3 root systemd-journal 4096 Sep 14 22:37 /var/log/journal
[student@student-12 ~]$ sudo find /run/log/journal /var/log/journal -name system.journal -exec file {} +
/var/log/journal/3af334365e564952ae50407d79f97071/system.journal: Journal file, Sun Nov 29 00:01:01 2026, offline, keyed hash siphash24, compressed zstd, compact, header size 0x110, entries 0x2a3e
```

### 7. Запись о собственном SSH-подключении

Первые два поля `SSH_CONNECTION` содержат адрес и порт клиента. Запись `Accepted password` от `13:21:39` содержит ту же пару `192.168.6.83` и `49836` и имя пользователя `student`. По этим данным я нашёл запись о текущем подключении.

```text
[student@student-12 ~]$ printf 'SSH_CONNECTION=%s\n' "$SSH_CONNECTION"
SSH_CONNECTION=192.168.6.83 49836 192.168.6.112 22
[student@student-12 ~]$ read -r ssh_client_ip ssh_client_port _ <<< "$SSH_CONNECTION"
[student@student-12 ~]$ sudo journalctl -b -u ssh.service -u sshd.service --no-pager |
>     grep -F 'Accepted ' |
>     grep -F "from $ssh_client_ip port $ssh_client_port "
Dec 06 13:21:39 student-12 sshd[2486]: Accepted password for student from 192.168.6.83 port 49836 ssh2
```

### 8. Сколько будет 2 − 2?

Bash вычислил разность с помощью арифметической подстановки. Результат — `0`.

```text
[student@student-12 ~]$ printf '%s\n' "$((2 - 2))"
0
```
