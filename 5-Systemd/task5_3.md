# Практическая работа №5 (Часть 3): Просмотр и фильтрация системных журналов (`journald`)

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Просмотр журнала службы SSH и мониторинг в реальном времени
Для работы с журналом службы OpenSSH используется утилита `journalctl` с ключом `-u sshd` (`-u sshd.service`):
* **Просмотр записей журнала службы SSH:** `sudo journalctl -u sshd`
* **Просмотр всего системного журнала в реальном времени:** `sudo journalctl -f` (аналог `tail -f`, отслеживает появление новых записей в режиме онлайн)
* **Просмотр в реальном времени только журнала службы SSH:** `sudo journalctl -u sshd -f`

```text
[student@student-22 ~]$ sudo journalctl -u sshd -n 10 --no-pager
Dec 06 10:35:19 student-22 systemd[1]: sshd.service: Deactivated successfully.
Dec 06 10:35:19 student-22 systemd[1]: Stopped sshd.service - OpenSSH server daemon.
-- Boot 40984d2f636b4efd8adb336a021aada9 --
Dec 06 10:35:45 student-22 systemd[1]: Starting sshd.service - OpenSSH server daemon...
Dec 06 10:35:45 student-22 systemd[1]: Started sshd.service - OpenSSH server daemon.
Dec 06 10:35:46 student-22 sshd[668]: Server listening on 0.0.0.0 port 22.
Dec 06 10:35:46 student-22 sshd[668]: Server listening on :: port 22.
Dec 06 10:35:53 student-22 sshd[674]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 10:36:03 student-22 sshd[674]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 10:36:03 student-22 sshd[674]: Accepted password for student from 192.168.6.83 port 49772 ssh2
Dec 06 10:36:03 student-22 sshd[674]: pam_tcb(sshd:session): Session opened for student by (uid=0)

[student@student-22 ~]$ sudo journalctl -f --no-pager
Dec 06 11:00:01 student-22 sudo[1676]:  student : HOST=student-22 ; TTY=pts/0 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -u sshd -n 10 --no-pager
Dec 06 11:00:01 student-22 sudo[1676]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
Dec 06 11:00:02 student-22 sudo[1676]: pam_tcb(sudo:session): Session closed for root
Dec 06 11:00:02 student-22 sudo[1681]:  student : HOST=student-22 ; TTY=pts/0 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -f --no-pager
Dec 06 11:00:02 student-22 sudo[1681]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)

[student@student-22 ~]$ sudo journalctl -u sshd -f --no-pager
Dec 06 10:35:45 student-22 systemd[1]: Starting sshd.service - OpenSSH server daemon...
Dec 06 10:35:45 student-22 systemd[1]: Started sshd.service - OpenSSH server daemon.
Dec 06 10:35:46 student-22 sshd[668]: Server listening on 0.0.0.0 port 22.
Dec 06 10:35:46 student-22 sshd[668]: Server listening on :: port 22.
Dec 06 10:35:53 student-22 sshd[674]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 10:36:03 student-22 sshd[674]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 10:36:03 student-22 sshd[674]: Accepted password for student from 192.168.6.83 port 49772 ssh2
Dec 06 10:36:03 student-22 sshd[674]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

---

## 2. Фильтрация журнала за текущую загрузку и по уровню важности (`warning` и выше)
* **Фильтрация журнала SSH за текущую загрузку системы:** выполняется с помощью флага **`-b`** (`--boot`): `sudo journalctl -u sshd -b`.
* **Фильтрация сообщений не ниже уровня `warning` (приоритеты `0`–`4`: `emerg`, `alert`, `crit`, `err`, `warning`):** выполняется с помощью флага **`-p warning`**: `sudo journalctl -p warning -b`.

```text
[student@student-22 ~]$ sudo journalctl -u sshd -b -n 8 --no-pager
Dec 06 10:35:45 student-22 systemd[1]: Starting sshd.service - OpenSSH server daemon...
Dec 06 10:35:45 student-22 systemd[1]: Started sshd.service - OpenSSH server daemon.
Dec 06 10:35:46 student-22 sshd[668]: Server listening on 0.0.0.0 port 22.
Dec 06 10:35:46 student-22 sshd[668]: Server listening on :: port 22.
Dec 06 10:35:53 student-22 sshd[674]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 06 10:36:03 student-22 sshd[674]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 06 10:36:03 student-22 sshd[674]: Accepted password for student from 192.168.6.83 port 49772 ssh2
Dec 06 10:36:03 student-22 sshd[674]: pam_tcb(sshd:session): Session opened for student by (uid=0)

[student@student-22 ~]$ sudo journalctl -p warning -b -n 10 --no-pager
Dec 06 10:45:40 student-22 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:259 Unknown group 'plugdev', ignoring.
Dec 06 10:45:40 student-22 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:262 Unknown group 'plugdev', ignoring.
Dec 06 10:45:40 student-22 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:265 Unknown group 'plugdev', ignoring.
Dec 06 10:45:40 student-22 systemd-udevd[568]: /usr/lib/udev/rules.d/70-u2f.rules:268 Unknown group 'plugdev', ignoring.
Dec 06 10:46:14 student-22 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 06 10:46:14 student-22 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 06 10:47:01 student-22 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 06 10:47:11 student-22 kernel: md/raid1:md0: Disk failure on sdb, disabling device.
                                   md/raid1:md0: Operation continuing on 1 devices.
Dec 06 10:57:37 student-22 systemd[1]: sysinfo_task.service: Failed with result 'exit-code'.
Dec 06 10:57:37 student-22 systemd[1]: Failed to start sysinfo_task.service - Collect system info to user home directory.
```

---

## 3. Запись о собственном подключении по SSH
В журнале службы `sshd` зафиксирована запись об успешной аутентификации пользователя `student` с IP-адреса шлюза (`192.168.6.83`, порт `49772`):

```text
[student@student-22 ~]$ sudo journalctl -u sshd -b --no-pager | grep -E "Accepted|session opened" && ls -la /var/log/journal /run/log/journal 2>/dev/null
Dec 06 10:36:03 student-22 sshd[674]: Accepted password for student from 192.168.6.83 port 49772 ssh2
/run/log/journal:
total 0
drwxr-sr-x+ 2 root systemd-journal 40 Dec  6 10:35 .
drwxr-xr-x  3 root root            60 Dec  6 10:35 ..

/var/log/journal:
total 20
drwxr-sr-x+ 3 root systemd-journal 4096 Sep 14 22:43 .
drwxr-xr-x  4 root root            4096 Sep 14 22:43 ..
drwxr-sr-x+ 2 root systemd-journal 4096 Dec  6 10:57 5841db7f2203432caf7bffb5d69e9f7a
```

---

## 4. Хранение данных `journald` и отличие от обычных текстовых логов

### Где `journald` хранит данные и можно ли получить доступ без `journalctl`?
* Служба `systemd-journald` хранит журналы в каталоге **`/var/log/journal/<machine-id>/`** (при постоянном хранении на диске, как в текущей системе: `/var/log/journal/5841db7f2203432caf7bffb5d69e9f7a/`) либо в **`/run/log/journal/`** (в оперативной памяти `tmpfs` до перезагрузки) в виде бинарных файлов с расширением `.journal`.
* **Доступ без `journalctl`:** напрямую открыть такой файл обычным текстовым редактором или `cat` для нормального чтения нельзя (внутри бинарный формат), однако получить данные без самой утилиты `journalctl` можно:
  1. Программно через системную библиотеку **`libsystemd`** (C API `sd-journal` или биндинги для Python — модуль `systemd.journal`).
  2. Настроив пересылку (форвардинг) событий из `journald` в классический текстовый демон **`rsyslog`** или **`syslog-ng`**, который будет параллельно записывать привычные текстовые файлы в `/var/log/messages` или `/var/log/auth.log`.

### Чем журнал `journald` отличается от обычного текстового лог-файла?
* **Бинарный индексированный формат:** в отличие от неструктурированного текста, `journald` хранит записи в бинарном виде с встроенными индексами, что обеспечивает мгновенный поиск и фильтрацию по времени, юнитам, PID и уровням приоритета даже в гигабайтных логах.
* **Богатые метаданные:** к каждому сообщению автоматически прикрепляются системные поля (`_PID`, `_UID`, `_GID`, `_SYSTEMD_UNIT`, `_COMM`, `_BOOT_ID`), которые невозможно подделать извне.
* **Защита целостности и автоматическая ротация:** `journald` поддерживает криптографическую подпись записей (FSS — Forward Secure Sealing) для обнаружения попыток задним числом стереть или подделать логи, а также сам контролирует максимальный объём занимаемого места на диске.

---

## 5. Контрольный вопрос
* **Сколько будет `2 - 2`?**
  Ответ: **`0`**.
