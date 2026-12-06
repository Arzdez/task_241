# Пишем юниты

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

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

## Критерии приёмки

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

## Выполнение задания

### 1. Создание скрипта и четырёх файлов

Скрипт создаёт в домашнем каталоге пользователя директорию `systemd-task2-output`. В файлы `1`, `2`, `3` и `4` он записывает дату, версию ядра, имя компьютера и список записей домашнего каталога соответственно.

Исходный файл `~/systemd-task2/collect-info.sh` использовал переменную `$HOME`. Команда `mkdir -p` создаёт каталог при необходимости, а `test -f` проверяет наличие каждого файла после записи.

```bash
#!/bin/bash
set -euo pipefail

output_dir="$HOME/systemd-task2-output"
mkdir -p -- "$output_dir"

date > "$output_dir/1"
uname -r > "$output_dir/2"
hostname > "$output_dir/3"
ls -A -- "$HOME" > "$output_dir/4"

for number in 1 2 3 4; do
    test -f "$output_dir/$number"
done
```

При первом ручном запуске скрипт брал путь из `$HOME`. Проверка от пользователя `student` дала следующий результат.

```text
[student@student-12 ~]$ ls -l -- "$HOME/systemd-task2-output"
total 16
-rw-r--r-- 1 student student  32 Dec  6 13:03 1
-rw-r--r-- 1 student student  18 Dec  6 13:03 2
-rw-r--r-- 1 student student  11 Dec  6 13:03 3
-rw-r--r-- 1 student student 200 Dec  6 13:03 4
[student@student-12 ~]$ cat -- "$HOME/systemd-task2-output/"{1,2,3}
Sun Dec  6 01:03:36 PM UTC 2026
6.12.51-6.12-alt1
student-12
[student@student-12 ~]$ wc -l < "$HOME/systemd-task2-output/4"
18
```

### 2. Создание и проверка systemd-службы

Файл `/etc/systemd/system/task2-collect-info.service`:

```ini
[Unit]
Description=Collect system information for task 2

[Service]
Type=oneshot
ExecStart=/usr/local/libexec/task2-collect-info.sh
```

`Type=oneshot` подходит для задачи, которая выполняется один раз при каждом запуске.

После установки скрипта и создания юнита были выполнены команды:

```bash
sudo install -D -o root -g root -m 0755 \
  "$HOME/systemd-task2/collect-info.sh" /usr/local/libexec/task2-collect-info.sh
sudo systemctl daemon-reload
sudo systemctl start task2-collect-info.service
```

При первом запуске исходный скрипт попытался прочитать отсутствующую переменную `HOME`. В статусе службы и журнале видно, на какой строке он остановился.

```text
[student@student-12 ~]$ sudo systemctl status task2-collect-info.service --no-pager --full
     Active: failed (Result: exit-code) since Sun 2026-12-06 13:04:29 UTC; 22s ago
    Process: 1999 ExecStart=/usr/local/libexec/task2-collect-info.sh (code=exited, status=1/FAILURE)
Dec 06 13:04:29 student-12 task2-collect-info.sh[1999]: /usr/local/libexec/task2-collect-info.sh: line 4: HOME: unbound variable
```

После перехода на определение каталога по UID исправленный скрипт проверен командой `bash -n` и повторно установлен через `install`. Повторный запуск завершился успешно. В пункте 7 приведён итоговый текст скрипта.

```text
[student@student-12 ~]$ sudo systemctl start task2-collect-info.service
[student@student-12 ~]$ systemctl show task2-collect-info.service -p User -p Result -p ExecMainStatus
Result=success
ExecMainStatus=0
User=
```

### 3. Настройка таймера на каждые пять минут

Файл `/etc/systemd/system/task2-collect-info.timer`:

```ini
[Unit]
Description=Collect system information every five minutes

[Timer]
OnCalendar=*-*-* *:00/5:00
AccuracySec=1s
Unit=task2-collect-info.service

[Install]
WantedBy=timers.target
```

`OnCalendar` задаёт срабатывание на минутах `00`, `05`, `10` и далее до `55` каждого часа. Команда `enable --now` добавляет таймер в автозагрузку и запускает его сразу.

```text
[student@student-12 ~]$ sudo systemctl daemon-reload
[student@student-12 ~]$ sudo systemctl enable --now task2-collect-info.timer
Created symlink '/etc/systemd/system/timers.target.wants/task2-collect-info.timer' → '/etc/systemd/system/task2-collect-info.timer'.
[student@student-12 ~]$ systemctl is-enabled task2-collect-info.timer
enabled
[student@student-12 ~]$ systemctl is-active task2-collect-info.timer
active
[student@student-12 ~]$ systemctl list-timers --all --no-pager task2-collect-info.timer
NEXT                            LEFT LAST PASSED UNIT                     ACTIVATES
Sun 2026-12-06 13:10:00 UTC 3min 39s -         - task2-collect-info.timer task2-collect-info.service

1 timers listed.
```

На момент проверки следующий запуск был запланирован на `13:10:00 UTC`. Столбец `ACTIVATES` показывает, какую службу вызывает таймер.

### 4. Пользователь системной службы по умолчанию

Системная служба без параметра `User=` по умолчанию выполняется от `root`. При проверке в пункте 2 свойство `User=` было пустым, а владельцем всех созданных файлов был `root`.

```text
[student@student-12 ~]$ sudo ls -l -- /root/systemd-task2-output
total 16
-rw-r--r-- 1 root root  32 Dec  6 13:05 1
-rw-r--r-- 1 root root  18 Dec  6 13:05 2
-rw-r--r-- 1 root root  11 Dec  6 13:05 3
-rw-r--r-- 1 root root 318 Dec  6 13:05 4
```

### 5. Создание отдельного пользователя

Для службы создана системная учётная запись с собственным домашним каталогом.

```bash
sudo useradd --system --create-home --home-dir /var/lib/task2collector \
  --shell /bin/false task2collector
```

```text
[student@student-12 ~]$ getent passwd task2collector
task2collector:x:993:980::/var/lib/task2collector:/bin/false
```

### 6. Запуск службы от созданного пользователя

Файл `/etc/systemd/system/task2-collect-info.service.d/user.conf`:

```ini
[Service]
User=task2collector
WorkingDirectory=/
```

Каталог для дополнительной конфигурации создан командой `sudo mkdir -p /etc/systemd/system/task2-collect-info.service.d`. После записи файла настройки перечитаны и служба запущена снова.

```text
[student@student-12 ~]$ sudo systemctl daemon-reload
[student@student-12 ~]$ sudo systemctl start task2-collect-info.service
[student@student-12 ~]$ systemctl show task2-collect-info.service -p User -p WorkingDirectory -p Result -p ExecMainStatus -p ExecMainPID
Result=success
ExecMainPID=0
ExecMainStatus=0
WorkingDirectory=/
User=task2collector
```

Значение `ExecMainPID=0` получено после завершения короткого процесса. Проверка PID во время работы приведена в пункте 8.

### 7. Работа в домашнем каталоге независимо от текущего

После первого запуска через systemd определение домашнего каталога было изменено. Итоговый скрипт использует UID выполняющего пользователя и получает домашний каталог через `getent passwd`. Перед записью он проверяет, что домашний каталог существует. Команда `mkdir -p` создаёт каталог результатов при необходимости. При повторном запуске файлы обновляются, а команда `test -f` подтверждает наличие каждого из них.

Файл `/usr/local/libexec/task2-collect-info.sh`:

```bash
#!/bin/bash
set -euo pipefail

account_home=$(getent passwd "$(id -u)" | cut -d: -f6)
test -n "$account_home"
test -d "$account_home"

output_dir="$account_home/systemd-task2-output"
mkdir -p -- "$output_dir"

date > "$output_dir/1"
uname -r > "$output_dir/2"
hostname > "$output_dir/3"
ls -A -- "$account_home" > "$output_dir/4"

for number in 1 2 3 4; do
    test -f "$output_dir/$number"
done
```

Служба стартовала из `/` и записала результаты в домашний каталог `task2collector`.

```text
[student@student-12 ~]$ sudo ls -l -- /var/lib/task2collector/systemd-task2-output
total 16
-rw-r--r-- 1 task2collector task2collector  32 Dec  6 13:05 1
-rw-r--r-- 1 task2collector task2collector  18 Dec  6 13:05 2
-rw-r--r-- 1 task2collector task2collector  11 Dec  6 13:05 3
-rw-r--r-- 1 task2collector task2collector 133 Dec  6 13:05 4
```

### 8. Определение PID во время работы службы

Таймер временно остановлен командой `sudo systemctl stop task2-collect-info.timer`. Чтобы успеть снять PID, во временном файле `/run/systemd/system/task2-collect-info.service.d/99-task2-demo.conf` добавлена десятисекундная задержка перед выполнением скрипта.

```ini
[Service]
ExecStart=
ExecStart=/bin/bash -c 'sleep 10; exec /usr/local/libexec/task2-collect-info.sh'
```

Пустая строка `ExecStart=` сбрасывает исходную команду запуска перед заданием новой. После `daemon-reload` команда `systemctl start` запущена в фоновом режиме оболочки, чтобы проверить службу в состоянии `activating`.

```text
[student@student-12 ~]$ systemctl show task2-collect-info.service -p ActiveState -p SubState -p MainPID
MainPID=2290
ActiveState=activating
SubState=start
[student@student-12 ~]$ ps -p 2290 -o pid,user:16,args
    PID USER             COMMAND
   2290 task2collector   /bin/bash -c sleep 10; exec /usr/local/libexec/task2-collect-info.sh
```

`2290` — PID главного процесса службы, запущенного от `task2collector`. Во время проверки этот процесс выполнял оболочку с задержкой перед `exec`.

### 9. Поиск записей о запуске в журнале

Фрагмент журнала успешного запуска:

```text
[student@student-12 ~]$ sudo journalctl -u task2-collect-info.service -n 8 --no-pager
Dec 06 13:05:50 student-12 systemd[1]: Starting task2-collect-info.service - Collect system information for task 2...
Dec 06 13:05:50 student-12 systemd[1]: task2-collect-info.service: Deactivated successfully.
Dec 06 13:05:50 student-12 systemd[1]: Finished task2-collect-info.service - Collect system information for task 2.
```

### 10. Намеренная ошибка и восстановление службы

Для проверки состояния `failed` временный файл настройки изменён так, чтобы команда запускалась, записывала сообщение в журнал и завершалась с кодом `42`.

```ini
[Service]
ExecStart=
ExecStart=/bin/bash -c 'echo "Task 2: intentional failure" >&2; exit 42'
```

```text
[student@student-12 ~]$ sudo systemctl daemon-reload
[student@student-12 ~]$ sudo systemctl start task2-collect-info.service
Job for task2-collect-info.service failed because the control process exited with error code.
See "systemctl status task2-collect-info.service" and "journalctl -xeu task2-collect-info.service" for details.
[student@student-12 ~]$ systemctl show task2-collect-info.service -p ActiveState -p Result -p ExecMainStatus
Result=exit-code
ExecMainStatus=42
ActiveState=failed
[student@student-12 ~]$ sudo journalctl -u task2-collect-info.service -n 8 --no-pager
Dec 06 13:07:10 student-12 systemd[1]: Starting task2-collect-info.service - Collect system information for task 2...
Dec 06 13:07:10 student-12 bash[2355]: Task 2: intentional failure
Dec 06 13:07:10 student-12 systemd[1]: task2-collect-info.service: Main process exited, code=exited, status=42/n/a
Dec 06 13:07:10 student-12 systemd[1]: task2-collect-info.service: Failed with result 'exit-code'.
Dec 06 13:07:10 student-12 systemd[1]: Failed to start task2-collect-info.service - Collect system information for task 2.
```

Сообщение в журнале и значение `ExecMainStatus=42` указывают на намеренный выход команды с кодом ошибки. Для восстановления временный файл удалён, конфигурация перечитана, служба и таймер запущены снова.

```text
[student@student-12 ~]$ sudo rm -- /run/systemd/system/task2-collect-info.service.d/99-task2-demo.conf
[student@student-12 ~]$ sudo systemctl daemon-reload
[student@student-12 ~]$ sudo systemctl start task2-collect-info.service
[student@student-12 ~]$ systemctl show task2-collect-info.service -p User -p Result -p ExecMainStatus
Result=success
ExecMainStatus=0
User=task2collector
[student@student-12 ~]$ sudo systemctl start task2-collect-info.timer
[student@student-12 ~]$ systemctl is-active task2-collect-info.timer
active
```
