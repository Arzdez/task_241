## 1. Просмотр журнала службы SSH

Использованная команда:

```bash
sudo journalctl -u sshd.service -n 15 --no-pager
```

Полученный результат:

```text
Dec 06 17:22:41 student-10 sshd[1988]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 17:50:18 student-10 sshd[2579]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 17:50:25 student-10 sshd[2579]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 17:50:25 student-10 sshd[2579]: Accepted password for student from 192.168.6.83 port 49550 ssh2
Dec 06 17:50:25 student-10 sshd[2579]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 18:32:55 student-10 sshd[2697]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 18:33:02 student-10 sshd[2697]: pam_tcb(sshd:auth): Authentication failed for student from (uid=0)
Dec 06 18:33:03 student-10 sshd[2697]: Failed password for student from 192.168.6.83 port 57500 ssh2
Dec 06 18:33:10 student-10 sshd[2697]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 18:33:10 student-10 sshd[2697]: Accepted password for student from 192.168.6.83 port 57500 ssh2
Dec 06 18:33:10 student-10 sshd[2697]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 19:00:14 student-10 sshd[3326]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 19:00:20 student-10 sshd[3326]: Accepted password for student from 192.168.6.83 port 58554 ssh2
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

## 2. Вывод журнала системы в реальном времени

Использованная команда:

```bash
sudo journalctl -f
```

Полученный результат:

```text
Dec 06 19:01:11 student-10 systemd[3372]: Finished systemd-exit.service - Exit the Session.
Dec 06 19:01:11 student-10 systemd[3372]: Reached target exit.target - Exit the Session.
Dec 06 19:01:11 student-10 systemd[1]: user@0.service: Deactivated successfully.
Dec 06 19:01:11 student-10 systemd[1]: Stopped user@0.service - User Manager for UID 0.
Dec 06 19:01:11 student-10 systemd-logind[651]: Removed session 52.
Dec 06 19:01:11 student-10 systemd[1]: Stopping user-runtime-dir@0.service - User Runtime Directory /run/user/0...
Dec 06 19:01:11 student-10 systemd[1]: run-user-0.mount: Deactivated successfully.
Dec 06 19:01:11 student-10 systemd[1]: user-runtime-dir@0.service: Deactivated successfully.
Dec 06 19:01:11 student-10 systemd[1]: Stopped user-runtime-dir@0.service - User Runtime Directory /run/user/0.
Dec 06 19:01:11 student-10 systemd[1]: Removed slice user-0.slice - User Slice of UID 0.
Dec 06 19:01:11 student-10 sudo[3391]:  student : HOST=student-10 ; TTY=pts/1 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -f
Dec 06 19:01:11 student-10 sudo[3391]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
^C
```

## 3. Вывод в реальном времени журнала только службы SSH

Использованная команда:

```bash
sudo journalctl -u sshd.service -f
```

Полученный результат:

```text
Dec 06 18:32:55 student-10 sshd[2697]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 18:33:02 student-10 sshd[2697]: pam_tcb(sshd:auth): Authentication failed for student from (uid=0)
Dec 06 18:33:03 student-10 sshd[2697]: Failed password for student from 192.168.6.83 port 57500 ssh2
Dec 06 18:33:10 student-10 sshd[2697]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 18:33:10 student-10 sshd[2697]: Accepted password for student from 192.168.6.83 port 57500 ssh2
Dec 06 18:33:10 student-10 sshd[2697]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 19:00:14 student-10 sshd[3326]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 19:00:20 student-10 sshd[3326]: Accepted password for student from 192.168.6.83 port 58554 ssh2
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:session): Session opened for student by (uid=0)
^C
```

## 4. Фильтрация журнала службы SSH за текущую загрузку системы

Использованная команда:

```bash
sudo journalctl -u sshd.service -b -n 15 --no-pager
```

Полученный результат:

```text
Dec 06 17:22:41 student-10 sshd[1988]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 17:50:18 student-10 sshd[2579]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 17:50:25 student-10 sshd[2579]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 17:50:25 student-10 sshd[2579]: Accepted password for student from 192.168.6.83 port 49550 ssh2
Dec 06 17:50:25 student-10 sshd[2579]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 18:32:55 student-10 sshd[2697]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 18:33:02 student-10 sshd[2697]: pam_tcb(sshd:auth): Authentication failed for student from (uid=0)
Dec 06 18:33:03 student-10 sshd[2697]: Failed password for student from 192.168.6.83 port 57500 ssh2
Dec 06 18:33:10 student-10 sshd[2697]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 18:33:10 student-10 sshd[2697]: Accepted password for student from 192.168.6.83 port 57500 ssh2
Dec 06 18:33:10 student-10 sshd[2697]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 06 19:00:14 student-10 sshd[3326]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 19:00:20 student-10 sshd[3326]: Accepted password for student from 192.168.6.83 port 58554 ssh2
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

Флаг `-b` (`--boot`) ограничивает вывод записями с момента последнего старта системы.

## 5. Сообщения не ниже уровня `warning`

Использованная команда:

```bash
sudo journalctl -p warning -n 15 --no-pager
```

Полученный результат:

```text
Dec 06 17:31:30 student-10 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:253 Unknown group 'plugdev', ignoring.
Dec 06 17:31:30 student-10 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:256 Unknown group 'plugdev', ignoring.
Dec 06 17:31:30 student-10 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:259 Unknown group 'plugdev', ignoring.
Dec 06 17:31:30 student-10 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:262 Unknown group 'plugdev', ignoring.
Dec 06 17:31:30 student-10 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:265 Unknown group 'plugdev', ignoring.
Dec 06 17:31:30 student-10 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:268 Unknown group 'plugdev', ignoring.
Dec 06 17:38:52 student-10 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 06 17:38:52 student-10 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 06 17:39:52 student-10 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 06 17:40:59 student-10 kernel: md/raid1:md0: Disk failure on sdc, disabling device.
                                   md/raid1:md0: Operation continuing on 1 devices.
Dec 06 17:50:18 student-10 sshd[2579]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 18:32:55 student-10 sshd[2697]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 18:48:29 student-10 (roken.sh)[3228]: lab-info.service: Failed at step EXEC spawning /usr/local/bin/lab_info_broken.sh: No such file or directory
Dec 06 18:48:29 student-10 systemd[1]: lab-info.service: Failed with result 'exit-code'.
Dec 06 19:00:14 student-10 sshd[3326]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
```

## 6. Доступ к журналам без `journalctl`, место хранения и отличия от текстовых логов

Проверка каталогов хранения в системе:

```bash
ls -ld /var/log/journal /run/log/journal
```

```text
drwxr-sr-x+ 2 root systemd-journal   40 Dec  5 22:18 /run/log/journal
drwxr-sr-x+ 3 root systemd-journal 4096 Sep 14 22:36 /var/log/journal
```

- **Где хранит:** `journald` сохраняет данные в бинарных файлах (`*.journal`) в `/var/log/journal/` и/или `/run/log/journal/` (в оперативной памяти до перезагрузки).
- **Доступ без `journalctl`:** напрямую прочитать `*.journal` обычными текстовыми утилитами нельзя. Доступ без `journalctl` возможен только через пересылку событий в `rsyslog`/`syslog-ng` либо программно через библиотеку `libsystemd`.
- **Отличия от обычного текстового лог-файла:**
  1. **Бинарный индексированный формат** - обеспечивает быстрый поиск и фильтрацию по юнитам, времени, PID, UID и приоритетам без полного перебора текста.
  2. **Структурированные метаданные** - каждая запись содержит скрытые поля (`_SYSTEMD_UNIT`, `_PID`, `_UID`, `PRIORITY`, точное время в микросекундах), которые нельзя подделать из текста сообщения.
  3. **Сжатие и защита целостности** - поддерживается встроенное сжатие, автоматическая ротация по объёму и криптографическая проверка подлинности записей.

## 7. Событие собственного подключения по SSH в журнале

В выводе `sudo journalctl -u sshd.service -b -n 15 --no-pager` зафиксировано собственное подключение пользователя `student` с IP-адреса `192.168.6.83`:

```text
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 19:00:20 student-10 sshd[3326]: Accepted password for student from 192.168.6.83 port 58554 ssh2
Dec 06 19:00:20 student-10 sshd[3326]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

## 8. Сколько будет 2 - 2?

Трудно сказать на самом деле