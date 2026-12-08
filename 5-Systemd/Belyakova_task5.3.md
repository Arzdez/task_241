# Журналы

## 1. Просмотр журнала службы SSH

Использованная команда:

```bash
sudo journalctl -u sshd.service -n 10 --no-pager
```

Полученный результат:

```text
Dec 08 12:19:34 student-05 systemd: sshd.service: Deactivated successfully.
Dec 08 12:19:34 student-05 systemd: Stopped sshd.service - OpenSSH server daemon.
-- Boot 8525f241f2584a49b35a0427329ac987 --
Dec 08 12:20:06 student-05 systemd: Starting sshd.service - OpenSSH server daemon...
Dec 08 12:20:07 student-05 systemd: Started sshd.service - OpenSSH server daemon.
Dec 08 12:20:07 student-05 sshd: Server listening on 0.0.0.0 port 22.
Dec 08 12:20:07 student-05 sshd: Server listening on :: port 22.
Dec 08 12:20:39 student-05 sshd: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 08 12:20:41 student-05 sshd: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 08 12:20:41 student-05 sshd: Accepted password for student from 192.168.6.83 port 41096 ssh2
Dec 08 12:20:41 student-05 sshd: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

## 2. Вывод журнала системы в реальном времени

Для непрерывного отслеживания новых записей журнала в реальном времени используется флаг **`-f`** (`--follow`, выход — `Ctrl + C`):

```bash
sudo journalctl -f
```

Фрагмент вывода команды в реальном времени:

```text
Dec 08 12:53:22 student-05 sudo: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
Dec 08 12:53:22 student-05 systemd: Starting sysinfo-collector.service - Collect system info into user home directory...
Dec 08 12:53:25 student-05 systemd: sysinfo-collector.service: Deactivated successfully.
Dec 08 12:53:25 student-05 systemd: Finished sysinfo-collector.service - Collect system info into user home directory.
Dec 08 12:53:25 student-05 sudo: pam_tcb(sudo:session): Session closed for root
Dec 08 12:57:37 student-05 sudo:  student : HOST=student-05 ; TTY=pts/0 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -u sshd.service -n 10 --no-pager
```

## 3. Вывод в реальном времени журнала только службы SSH

Чтобы отслеживать в реальном времени события исключительно службы OpenSSH (`sshd.service`), комбинируются ключи `-u` и `-f`:

```bash
sudo journalctl -u sshd.service -f
```

## 4. Фильтрация журнала службы SSH за текущую загрузку системы

Для выборки записей только с момента последней загрузки ОС используется ключ **`-b`** (`--boot`):

```bash
sudo journalctl -u sshd.service -b --no-pager
```

Полученный результат:

```text
Dec 08 12:20:06 student-05 systemd: Starting sshd.service - OpenSSH server daemon...
Dec 08 12:20:07 student-05 systemd: Started sshd.service - OpenSSH server daemon.
Dec 08 12:20:07 student-05 sshd: Server listening on 0.0.0.0 port 22.
Dec 08 12:20:07 student-05 sshd: Server listening on :: port 22.
Dec 08 12:20:39 student-05 sshd: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 08 12:20:41 student-05 sshd: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 08 12:20:41 student-05 sshd: Accepted password for student from 192.168.6.83 port 41096 ssh2
Dec 08 12:20:41 student-05 sshd: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

## 5. Сообщения не ниже уровня `warning`

Для фильтрации по уровню важности (приоритету syslog) используется флаг **`-p warning`** (или `-p 4`), который выводит сообщения уровней `warning` (4), `err` (3), `crit` (2), `alert` (1) и `emerg` (0).

Использованная команда:

```bash
sudo journalctl -p warning -b -n 10 --no-pager
```

Полученный результат:

```text
Dec 08 12:28:19 student-05 systemd-udevd: /usr/lib/udev/rules.d/70-u2f.rules:262 Unknown group 'plugdev', ignoring.
Dec 08 12:28:19 student-05 systemd-udevd: /usr/lib/udev/rules.d/70-u2f.rules:265 Unknown group 'plugdev', ignoring.
Dec 08 12:28:19 student-05 systemd-udevd: /usr/lib/udev/rules.d/70-u2f.rules:268 Unknown group 'plugdev', ignoring.
Dec 08 12:32:10 student-05 systemd: mdmonitor.service: Failed with result 'exit-code'.
Dec 08 12:32:10 student-05 systemd: mdmonitor.service: Failed with result 'exit-code'.
Dec 08 12:32:11 student-05 systemd: mdmonitor.service: Failed with result 'exit-code'.
Dec 08 12:32:57 student-05 kernel: md/raid1:md0: Disk failure on sdb, disabling device.
                                   md/raid1:md0: Operation continuing on 1 devices.
Dec 08 12:53:21 student-05 (cript.sh): sysinfo-collector.service: Failed at step EXEC spawning /usr/local/bin/non_existent_script.sh: No such file or directory
Dec 08 12:53:21 student-05 systemd: sysinfo-collector.service: Failed with result 'exit-code'.
Dec 08 12:53:21 student-05 systemd: Failed to start sysinfo-collector.service - Collect system info into user home directory.
```

## 6. Доступ к журналам `systemd` без `journalctl`, место хранения и отличия от текстового лога

- **Где `journald` хранит данные:**
  - При постоянном хранении (`Storage=persistent`) — в каталоге **`/var/log/journal/<machine-id>/`** в виде бинарных файлов с расширением **`.journal`**.
  - При хранении только в оперативной памяти (`Storage=volatile`) — в каталоге **`/run/log/journal/<machine-id>/`**.
- **Можно ли получить доступ без `journalctl`?**
  - Напрямую читать `.journal`-файлы через `cat` или `less` нельзя (они бинарные), но доступ возможен через:
    1. классические текстовые файлы в `/var/log/` (например, `/var/log/messages`, `/var/log/auth.log`), если в системе параллельно работает демон `rsyslog` или `syslog-ng`, принимающий события из `journald`;
    2. программный C API (`libsystemd` / `sd-journal`) или библиотеки (например, `python-systemd`), а также утилиту `systemd-journal-remote`.
- **Почему это не обычный текстовый лог (отличия):**
  1. **Структурированность:** каждая запись хранится не как плоская строка текста, а как набор индексированных пар «ключ=значение» (`_PID`, `_UID`, `_SYSTEMD_UNIT`, `PRIORITY`, `_HOSTNAME`, `_BOOT_ID`), что позволяет мгновенно фильтровать события без медленного парсинга регулярными выражениями.
  2. **Индексация и скорость поиска:** бинарный формат содержит встроенные индексы, обеспечивающие быстрый поиск даже по многогигабайтным архивам.
  3. **Защита целостности (FSS — *Forward Secure Sealing*):** `journald` поддерживает криптографическую подпись записей, позволяющую обнаружить задним числом попытки подмены или удаления логов злоумышленником.

## 7. Поиск в журнале события собственного подключения по SSH

Использованная команда:

```bash
sudo journalctl -u sshd.service -b --no-pager | grep "Accepted"
```

Полученный результат:

```text
Dec 08 12:20:41 student-05 sshd: Accepted password for student from 192.168.6.83 port 41096 ssh2
```

Краткое пояснение результата: запись подтверждает успешный вход пользователя `student` по протоколу SSHv2 с IP-адреса `192.168.6.83` (порт `41096`) в `12:20:41 UTC`.

## 8. Сколько будет 2 - 2?

$$2 - 2 = 0$$

## Критерий приёмки

- **Команда и вывод журнала службы SSH:** приведены (`sudo journalctl -u sshd.service -n 10 --no-pager`, пункт 1).
- **Команда просмотра журнала в реальном времени:** приведена (`sudo journalctl -f`, пункт 2).
- **Команда фильтрации журнала только по SSH:** приведена (`sudo journalctl -u sshd.service -f`, пункт 3).
- **Пример вывода журнала за текущую загрузку:** приведён (`sudo journalctl -u sshd.service -b --no-pager`, пункт 4).
- **Пример фильтрации по уровню `warning` или выше:** приведён (`sudo journalctl -p warning -b -n 10 --no-pager`, пункт 5).
- **Найденная запись о собственном SSH-подключении:** приведена (`Accepted password for student from 192.168.6.83 port 41096 ssh2`, пункт 7).
- **Краткое пояснение отличий журнала `journald` от обычного текстового лог-файла:** приведено в пункте 6 (бинарный структурированный формат с индексированными метаданными и защитой целостности).
