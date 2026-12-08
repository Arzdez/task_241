# Каржавина Жанна 241 группа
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

# Отчёт по практической работе: Работа с системными журналами (journald)

## 1. Теоретические вопросы (пункты 6, 8)

* **Можно ли получить доступ к журналам systemd без команды `journalctl`? Где journald хранит данные и почему это не обычный текстовый лог? (пункт 6):**
  * **Где хранятся данные:** Служба `systemd-journald` сохраняет журналы в бинарном (двоичном) формате:
    * в оперативной памяти (временные журналы до перезагрузки) — в каталоге **`/run/log/journal/`**;
    * на жёстком диске (постоянные журналы, если включено постоянное хранение) — в каталоге **`/var/log/journal/`**.
  * **Почему это не обычный текстовый лог:** Файлы `journald` (`.journal`) имеют **структурированный бинарный формат с индексацией**. В отличие от обычного текстового файла (который можно открыть через `cat` или `less`), при открытии `.journal` напрямую в текстовом редакторе отобразятся нечитаемые бинарные символы. Бинарный формат позволяет `journald` хранить вместе с текстом сообщения богатые метаданные (PID процесса, UID пользователя, имя юнита, уровень приоритета, точное время), мгновенно фильтровать гигабайты записей по индексам и защищать журнал от подделки с помощью криптографических контрольных сумм.
  * **Можно ли прочитать без `journalctl`:** Напрямую прочитать файлы `.journal` стандартными текстовыми утилитами (`cat`, `grep`) нельзя — для этого используется `journalctl` (либо специализированные библиотеки, например `systemd-python`, читающие бинарный API). Однако в системах, где параллельно установлен классический демон журналирования (`rsyslog` или `syslog-ng`), `journald` пересылает ему события, и тогда часть логов дублируется в обычные текстовые файлы в `/var/log/` (например, `/var/log/messages` или `/var/log/auth.log`).

* **Сколько будет 2 - 2? (пункт 8):**
  **`0`** (ноль).

---

## 2. Практика 1: Просмотр журнала SSH, фильтрация за текущую загрузку и поиск своего подключения (пункты 1, 4, 7)

**Команды:**
```bash
# 1. Просмотр последних записей журнала службы SSH
sudo journalctl -u sshd -n 10 --no-pager

# 4. Фильтрация журнала службы SSH только за текущую загрузку системы (-b)
sudo journalctl -u sshd -b -n 10 --no-pager

# 7. Поиск в журнале события собственного подключения пользователя student по SSH
sudo journalctl -u sshd -b --no-pager | grep "Accepted"
```

**Результат:**
```text
[student@student-15 ~]$ sudo journalctl -u sshd -n 10 --no-pager
Dec 07 12:53:36 student-15 sshd[682]: Accepted password for student from 192.168.6.83 port 53556 ssh2
Dec 07 12:53:36 student-15 sshd[682]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 07 13:05:07 student-15 sshd[768]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 07 13:05:13 student-15 sshd[768]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 07 13:05:13 student-15 sshd[768]: Accepted password for student from 192.168.6.83 port 36918 ssh2
Dec 07 13:05:13 student-15 sshd[768]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 07 14:28:45 student-15 sshd[2015]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 07 14:28:51 student-15 sshd[2015]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 07 14:28:51 student-15 sshd[2015]: Accepted password for student from 192.168.6.83 port 46530 ssh2
Dec 07 14:28:51 student-15 sshd[2015]: pam_tcb(sshd:session): Session opened for student by (uid=0)
[student@student-15 ~]$ sudo journalctl -u sshd -b -n 10 --no-pager
Dec 07 12:53:36 student-15 sshd[682]: Accepted password for student from 192.168.6.83 port 53556 ssh2
Dec 07 12:53:36 student-15 sshd[682]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 07 13:05:07 student-15 sshd[768]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 07 13:05:13 student-15 sshd[768]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 07 13:05:13 student-15 sshd[768]: Accepted password for student from 192.168.6.83 port 36918 ssh2
Dec 07 13:05:13 student-15 sshd[768]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 07 14:28:45 student-15 sshd[2015]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 07 14:28:51 student-15 sshd[2015]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 07 14:28:51 student-15 sshd[2015]: Accepted password for student from 192.168.6.83 port 46530 ssh2
Dec 07 14:28:51 student-15 sshd[2015]: pam_tcb(sshd:session): Session opened for student by (uid=0)
[student@student-15 ~]$ sudo journalctl -u sshd -b --no-pager | grep "Accepted"
Dec 07 12:53:36 student-15 sshd[682]: Accepted password for student from 192.168.6.83 port 53556 ssh2
Dec 07 13:05:13 student-15 sshd[768]: Accepted password for student from 192.168.6.83 port 36918 ssh2
Dec 07 14:28:51 student-15 sshd[2015]: Accepted password for student from 192.168.6.83 port 46530 ssh2
```

**Пояснение:**
* Флаг **`-u sshd`** (*unit*) отфильтровывает записи, относящиеся исключительно к демону OpenSSH (`sshd.service`).
* Флаг **`-b`** (*boot*) ограничивает выборку только событиями, произошедшими с момента последней (текущей) загрузки операционной системы.
* Поиск по ключевому слову **`Accepted`** вывел точную запись об успешной аутентификации пользователя **`student`** по паролю с указанием IP-адреса и порта подключения.

---

## 3. Практика 2: Мониторинг в реальном времени (`-f`) и фильтрация по уровню `warning` (пункты 2, 3, 5)

**Команды:**
```bash
# 2. Вывод общего журнала системы в реальном времени (флаг -f / --follow)
sudo timeout 3 journalctl -f --no-pager

# 3. Вывод в реальном времени журнала только службы SSH
sudo timeout 3 journalctl -u sshd -f --no-pager

# 5. Вывод сообщений не ниже уровня warning (приоритеты 0..4: emerg, alert, crit, err, warning)
sudo journalctl -p warning -n 15 --no-pager
```

**Результат:**
```text
[student@student-15 ~]$ sudo timeout 3 journalctl -f --no-pager
Dec 07 14:29:04 student-15 sudo[2045]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
Dec 07 14:29:05 student-15 sudo[2045]: pam_tcb(sudo:session): Session closed for root
Dec 07 14:29:19 student-15 sudo[2050]:  student : HOST=student-15 ; TTY=pts/2 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -u sshd -b -n 10 --no-pager
Dec 07 14:29:19 student-15 sudo[2050]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
Dec 07 14:29:20 student-15 sudo[2050]: pam_tcb(sudo:session): Session closed for root
Dec 07 14:29:26 student-15 sudo[2054]:  student : HOST=student-15 ; TTY=pts/2 ; PWD=/home/student ; USER=root ; COMMAND=/bin/journalctl -u sshd -b --no-pager
Dec 07 14:29:26 student-15 sudo[2054]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
Dec 07 14:29:26 student-15 sudo[2054]: pam_tcb(sudo:session): Session closed for root
Dec 07 14:30:12 student-15 sudo[2060]:  student : HOST=student-15 ; TTY=pts/2 ; PWD=/home/student ; USER=root ; COMMAND=/bin/timeout 3 journalctl -f --no-pager
Dec 07 14:30:12 student-15 sudo[2060]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
[student@student-15 ~]$ sudo timeout 3 journalctl -u sshd -f --no-pager
Dec 07 12:53:36 student-15 sshd[682]: Accepted password for student from 192.168.6.83 port 53556 ssh2
Dec 07 12:53:36 student-15 sshd[682]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 07 13:05:07 student-15 sshd[768]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 07 13:05:13 student-15 sshd[768]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 07 13:05:13 student-15 sshd[768]: Accepted password for student from 192.168.6.83 port 36918 ssh2
Dec 07 13:05:13 student-15 sshd[768]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Dec 07 14:28:45 student-15 sshd[2015]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
Dec 07 14:28:51 student-15 sshd[2015]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
Dec 07 14:28:51 student-15 sshd[2015]: Accepted password for student from 192.168.6.83 port 46530 ssh2
Dec 07 14:28:51 student-15 sshd[2015]: pam_tcb(sshd:session): Session opened for student by (uid=0)
[student@student-15 ~]$ sudo journalctl -p warning -n 15 --no-pager
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:250 Unknown group 'plugdev', ignoring.
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:253 Unknown group 'plugdev', ignoring.
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:256 Unknown group 'plugdev', ignoring.
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:259 Unknown group 'plugdev', ignoring.
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:262 Unknown group 'plugdev', ignoring.
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:265 Unknown group 'plugdev', ignoring.
Dec 07 13:12:06 student-15 systemd-udevd[562]: /usr/lib/udev/rules.d/70-u2f.rules:268 Unknown group 'plugdev', ignoring.
Dec 07 13:15:10 student-15 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 07 13:15:10 student-15 systemd[1]: mdmonitor.service: Failed with result 'exit-code'.
Dec 07 13:16:34 student-15 kernel: EXT4-fs (md0): bad geometry: block count 523264 exceeds size of device (261632 blocks)
Dec 07 13:18:34 student-15 kernel: md/raid1:md0: Disk failure on sdb, disabling device.
                                   md/raid1:md0: Operation continuing on 1 devices.
Dec 07 13:40:23 student-15 (cript.sh)[1799]: sysinfo_task.service: Failed at step EXEC spawning /usr/local/bin/wrong_script.sh: No such file or directory
Dec 07 13:40:23 student-15 systemd[1]: sysinfo_task.service: Failed with result 'exit-code'.
Dec 07 13:40:23 student-15 systemd[1]: Failed to start sysinfo_task.service - Collect system info to user home directory.
Dec 07 14:28:45 student-15 sshd[2015]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
```

**Пояснение:**
* Флаг **`-f`** (*follow* — следить) переводит `journalctl` в режим потокового вывода в реальном времени: новые события отображаются сразу по мере их появления (для завершения режима вручную используется `Ctrl + C`; в примере применён `timeout 3` для автоматического выхода через 3 секунды).
* Флаг **`-p warning`** (*priority*) отбирает все сообщения с уровнем важности `warning` (предупреждение, код `4`) и выше — то есть `warning` (4), `err` (3), `crit` (2), `alert` (1) и `emerg` (0).
