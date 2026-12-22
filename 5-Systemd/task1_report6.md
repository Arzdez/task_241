# Брандт Егор, группа 241

## Юниты

### Задание

1. Объясните, что в systemd называется юнитом.
2. Выберите юнит, посмотрите его статус и опишите, какие сведения показывает команда.
3. Остановите выбранную службу.
4. Снова запустите службу.
5. Отключите её автоматический запуск.
6. Включите автоматический запуск обратно.
7. Объясните различия между состояниями `active`, `enabled`, `disabled` и `failed`.
8. Объясните, для чего нужны таймеры systemd.
9. Найдите в системе хотя бы один таймер и выясните, какой юнит срабатывает по этому таймеру.

### Критерии приёмки

- Название юнита, взятого для проверки.
- Его статус перед внесением изменений.
- Команды, которыми службу остановили и запустили.
- Вывод проверки автозапуска после отключения и после обратного включения.
- Примеры всех четырёх состояний: `active`, `enabled`, `disabled` и `failed`.
- Перечень таймеров, доступных в системе.
- Название одного таймера и название юнита, который он активирует.
- Краткое объяснение, как состояние службы сейчас связано с её запуском при загрузке.


## Отчёт

### 1–2. Версия systemd и статус службы

**Команды**

~~~bash
systemctl --version | head -n 1
systemctl list-units --type=service --state=running --no-pager
systemctl status crond.service --no-pager
systemctl is-active crond.service
systemctl is-enabled crond.service
~~~

**Результат**

~~~text
[student@student-08 ~]$ systemctl --version | head -n 1
systemctl list-units --type=service --state=running --no-pager
systemctl status crond.service --no-pager
systemctl is-active crond.service
systemctl is-enabled crond.service
systemd 257 (257.9-alt1)
  UNIT                     LOAD   ACTIVE SUB     DESCRIPTION
  crond.service            loaded active running Vixie Cron Daemon
  dbus.service             loaded active running D-Bus System Message Bus
  getty@tty1.service       loaded active running Getty on tty1
  qemu-guest-agent.service loaded active running QEMU Guest Agent
  sshd.service             loaded active running OpenSSH server daemon
  systemd-journald.service loaded active running Journal Service
  systemd-logind.service   loaded active running User Login Management
  systemd-networkd.service loaded active running Network Configuration
  systemd-resolved.service loaded active running Network Name Resolution
  systemd-udevd.service    loaded active running Rule-based Manager for Device Events and Files
  systemd-userdbd.service  loaded active running User Database Manager
  user@1000.service        loaded active running User Manager for UID 1000

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

12 loaded units listed.
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Thu 2026-12-10 15:46:35 UTC; 1 day 18h ago
 Invocation: 47b8c57c17994a879e59d792cccd23a2
   Main PID: 664 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 420K (peak: 1.1M)
        CPU: 607ms
     CGroup: /system.slice/crond.service
             └─664 /usr/sbin/crond -n

дек 12 06:01:01 student-08 crond[3286]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 06:01:01 student-08 crond[3286]: pam_tcb(crond:session): Session closed for root
дек 12 07:01:01 student-08 crond[3348]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 07:01:01 student-08 crond[3348]: pam_tcb(crond:session): Session closed for root
дек 12 08:01:01 student-08 crond[3411]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 08:01:02 student-08 crond[3411]: pam_tcb(crond:session): Session closed for root
дек 12 09:01:01 student-08 crond[3474]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 09:01:02 student-08 crond[3474]: pam_tcb(crond:session): Session closed for root
дек 12 10:01:01 student-08 crond[3537]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 10:01:02 student-08 crond[3537]: pam_tcb(crond:session): Session closed for root
active
enabled
~~~

На ВМ установлен systemd 257. Юнитом называется объект, которым управляет systemd. В этой работе я выбрал crond.service, службу запуска заданий по расписанию. Она была запущена и включена в автозагрузку.

### 3. Остановка службы

**Команды**

~~~bash
sudo systemctl stop crond.service
systemctl is-active crond.service
systemctl status crond.service --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo systemctl stop crond.service
systemctl is-active crond.service
systemctl status crond.service --no-pager
inactive
○ crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: inactive (dead) since Sat 2026-12-12 10:40:33 UTC; 31ms ago
   Duration: 1d 18h 53min 57.429s
 Invocation: 47b8c57c17994a879e59d792cccd23a2
    Process: 664 ExecStart=/usr/sbin/crond -n (code=exited, status=0/SUCCESS)
   Main PID: 664 (code=exited, status=0/SUCCESS)
   Mem peak: 1.1M
        CPU: 607ms

дек 12 07:01:01 student-08 crond[3348]: pam_tcb(crond:session): Session closed for root
дек 12 08:01:01 student-08 crond[3411]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 08:01:02 student-08 crond[3411]: pam_tcb(crond:session): Session closed for root
дек 12 09:01:01 student-08 crond[3474]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 09:01:02 student-08 crond[3474]: pam_tcb(crond:session): Session closed for root
дек 12 10:01:01 student-08 crond[3537]: pam_tcb(crond:session): Session opened for root by (uid=0)
дек 12 10:01:02 student-08 crond[3537]: pam_tcb(crond:session): Session closed for root
дек 12 10:40:33 student-08 systemd[1]: Stopping crond.service - Vixie Cron Daemon...
дек 12 10:40:33 student-08 systemd[1]: crond.service: Deactivated successfully.
дек 12 10:40:33 student-08 systemd[1]: Stopped crond.service - Vixie Cron Daemon.
~~~

После stop служба стала inactive. Настройку автозапуска этим действием я не менял.

### 4. Запуск службы

**Команды**

~~~bash
sudo systemctl start crond.service
systemctl is-active crond.service
systemctl status crond.service --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo systemctl start crond.service
systemctl is-active crond.service
systemctl status crond.service --no-pager
active
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-12-12 10:40:55 UTC; 34ms ago
 Invocation: 38e0d66c8edb404eb67678df99b5dd5c
   Main PID: 3653 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 292K (peak: 1M)
        CPU: 7ms
     CGroup: /system.slice/crond.service
             └─3653 /usr/sbin/crond -n

дек 12 10:40:55 student-08 systemd[1]: Started crond.service - Vixie Cron Daemon.
~~~

После start служба снова запущена. В выводе есть active и запись Started crond.service.

### 5. Отключение автозапуска

**Команды**

~~~bash
sudo systemctl disable crond.service
systemctl is-enabled crond.service
systemctl is-active crond.service
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo systemctl disable crond.service
systemctl is-enabled crond.service
systemctl is-active crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
disabled
active
~~~

После disable получились disabled и active. Символическая ссылка автозапуска удалена, а сама служба продолжила работать.

### 6. Включение автозапуска

**Команды**

~~~bash
sudo systemctl enable crond.service
systemctl is-enabled crond.service
systemctl is-active crond.service
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo systemctl enable crond.service
systemctl is-enabled crond.service
systemctl is-active crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
enabled
active
~~~

После enable ссылка автозапуска появилась снова. В конце опыта служба вернулась в исходные состояния enabled и active.

### 7. Состояние failed

**Команды**

~~~bash
sudo systemd-run --unit=demo-fail08 /bin/false
systemctl is-active demo-fail08.service
systemctl status demo-fail08.service --no-pager
systemctl --failed --no-pager
~~~

**Результат**

~~~text
[student@student-08 ~]$ sudo systemd-run --unit=demo-fail08 /bin/false
systemctl is-active demo-fail08.service
systemctl status demo-fail08.service --no-pager
systemctl --failed --no-pager
Running as unit: demo-fail08.service; invocation ID: bf34886cff7049dd966787229c3e4a66
failed
× demo-fail08.service - [systemd-run] /bin/false
     Loaded: loaded (/run/systemd/transient/demo-fail08.service; transient)
  Transient: yes
     Active: failed (Result: exit-code) since Sat 2026-12-12 10:41:40 UTC; 21ms ago
   Duration: 28ms
 Invocation: bf34886cff7049dd966787229c3e4a66
    Process: 3822 ExecStart=/bin/false (code=exited, status=1/FAILURE)
   Main PID: 3822 (code=exited, status=1/FAILURE)
   Mem peak: 1M
        CPU: 5ms

дек 12 10:41:40 student-08 systemd[1]: Started demo-fail08.service - [systemd-run] /bin/false.
дек 12 10:41:40 student-08 systemd[1]: demo-fail08.service: Main process exited, code=exited, status=1/FAILURE
дек 12 10:41:40 student-08 systemd[1]: demo-fail08.service: Failed with result 'exit-code'.
  UNIT                LOAD   ACTIVE SUB    DESCRIPTION
● demo-fail08.service loaded failed failed [systemd-run] /bin/false

Legend: LOAD   → Reflects whether the unit definition was properly loaded.
        ACTIVE → The high-level unit activation state, i.e. generalization of SUB.
        SUB    → The low-level unit activation state, values depend on unit type.

1 loaded units listed.
~~~

Временная служба запустила /bin/false. Команда завершилась с кодом 1, поэтому systemd отметил службу как failed. Active и failed описывают работу службы. Enabled и disabled описывают настройку её автозапуска.

### 8–9. Список таймеров и связанная служба

**Команды**

~~~bash
systemctl list-timers --all --no-pager --full
systemctl list-unit-files --type=timer --no-pager
systemctl cat systemd-tmpfiles-clean.timer --no-pager
systemctl show systemd-tmpfiles-clean.timer -p Unit
~~~

**Результат**

~~~text
[student@student-08 ~]$ systemctl list-timers --all --no-pager --full
systemctl list-unit-files --type=timer --no-pager
systemctl cat systemd-tmpfiles-clean.timer --no-pager
systemctl show systemd-tmpfiles-clean.timer -p Unit
NEXT                            LEFT LAST                         PASSED UNIT                         ACTIVATES
Sat 2026-12-12 16:01:27 UTC 5h 19min Fri 2026-12-11 16:01:27 UTC 18h ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

1 timers listed.
UNIT FILE                    STATE    PRESET
fstrim.timer                 disabled disabled
systemd-tmpfiles-clean.timer static   -

2 unit files listed.
# /usr/lib/systemd/system/systemd-tmpfiles-clean.timer
#  SPDX-License-Identifier: LGPL-2.1-or-later
#
#  This file is part of systemd.
#
#  systemd is free software; you can redistribute it and/or modify it
#  under the terms of the GNU Lesser General Public License as published by
#  the Free Software Foundation; either version 2.1 of the License, or
#  (at your option) any later version.

[Unit]
Description=Daily Cleanup of Temporary Directories
Documentation=man:tmpfiles.d(5) man:systemd-tmpfiles(8)
ConditionPathExists=!/etc/initrd-release

[Timer]
OnBootSec=15min
OnUnitActiveSec=1d
Unit=systemd-tmpfiles-clean.service
~~~

Таймер запускает другой юнит по времени или через заданный интервал. В списке загруженных таймеров виден systemd-tmpfiles-clean.timer. Поле Unit указывает на systemd-tmpfiles-clean.service. Настройки таймера задают запуск через 15 минут после загрузки и повтор через сутки после активации службы. В списке установленных файлов также есть отключённый fstrim.timer.
