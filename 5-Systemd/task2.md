# пишем юниты

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/5-Systemd/task2.md)

## 1. как создать скрипт, записывающий четыре файла?

Цикл создаёт четыре файла с именами от `1` до `4` и записывает в каждый его номер. Команды `id -un` и `pwd` показывают пользователя и рабочий каталог. Переменная `$$` содержит PID скрипта, а `sleep 3` даёт время увидеть этот процесс.

```bash
#!/bin/bash
set -e

cd ~
mkdir -p aos-four
for number in 1 2 3 4; do
    echo "$number" > "aos-four/$number"
done
id -un
pwd
echo "PID: $$"
sleep 3
```

```bash
chmod 755 /usr/local/bin/aos-four-files
```

## 2. как создать и проверить systemd service?

С `Type=oneshot` systemd ждёт завершения команды из `ExecStart`. После успешного выполнения этой задачи процессу больше нечего делать. `daemon-reload` перечитывает описание unit, после чего `start` запускает скрипт.

```ini
[Unit]
Description=AOS four files

[Service]
Type=oneshot
WorkingDirectory=/tmp
ExecStart=/usr/local/bin/aos-four-files
```

```bash
systemctl daemon-reload
systemctl start aos-four.service
```

## 3. как запускать service таймером каждые пять минут?

`OnCalendar` задаёт срабатывание на минутах 00, 05, 10 и далее в каждом часу. `AccuracySec=1s` задаёт окно точности таймера, а `Unit=` указывает запускаемую службу. В таблице `list-timers` колонка `NEXT` показывает ближайший запуск, а `LAST` — последний фактический.

```ini
# /etc/systemd/system/aos-four.timer
[Unit]
Description=Run AOS four files every five minutes

[Timer]
OnCalendar=*-*-* *:00/5:00
AccuracySec=1s
Unit=aos-four.service

[Install]
WantedBy=timers.target
```

```bash
systemctl daemon-reload
systemctl enable --now aos-four.timer
systemctl list-timers aos-four.timer --no-pager
```

```text
NEXT                            LEFT LAST                         PASSED UNIT           ACTIVATES
Sun 2026-12-06 15:00:00 UTC 4min 24s Sun 2026-12-06 14:55:00 UTC 34s ago aos-four.timer aos-four.service

1 timers listed.
```

## 4. от какого пользователя работают системные service по умолчанию?

Без `User=` системная служба выполнена от root.

```bash
journalctl -u aos-four.service -n 6 --no-pager -o cat
```

```text
Starting aos-four.service - AOS four files...
root
/root
PID: 3501
aos-four.service: Deactivated successfully.
Finished aos-four.service - AOS four files.
```

## 5. как создать отдельного пользователя для службы?

Создал отдельного пользователя с домашним каталогом.

```bash
useradd -m -s /usr/sbin/nologin aos-svc
```

## 6. как указать пользователя в unit?

Параметр `User=aos-svc` в секции `[Service]` задаёт учётную запись для процесса. После `daemon-reload` команда `systemctl cat` показала эту настройку в файле службы.

```bash
systemctl daemon-reload
systemctl cat aos-four.service
```

```ini
# /etc/systemd/system/aos-four.service
[Unit]
Description=AOS four files

[Service]
Type=oneshot
User=aos-svc
WorkingDirectory=/tmp
ExecStart=/usr/local/bin/aos-four-files
```

## 7. как вести работу в домашнем каталоге независимо от рабочей директории?

`cd ~` перешёл в домашний каталог пользователя службы независимо от `WorkingDirectory`.

```bash
ls /home/aos-svc/aos-four
```

```text
1
2
3
4
```

## 8. как определить PID процесса во время выполнения?

`--no-block` не ждёт завершения службы. `MainPID` показал PID работающего скрипта.

```bash
systemctl start --no-block aos-four.service
systemctl show aos-four.service -p MainPID
```

```text
MainPID=3569
```

## 9. где видны запуски сервиса в журнале?

В журнале видны имя пользователя, домашний каталог и PID.

```bash
journalctl -u aos-four.service -n 6 --no-pager -o cat
```

```text
Starting aos-four.service - AOS four files...
aos-svc
/home/aos-svc
PID: 3569
aos-four.service: Deactivated successfully.
Finished aos-four.service - AOS four files.
```

## 10. как получить состояние failed, найти причину и исправить её?

Несуществующий путь в `ExecStart` дал `203/EXEC`. Пустой `ExecStart=` в дополнительном файле сбрасывает предыдущую команду. После удаления файла служба снова запустилась.

```ini
[Service]
ExecStart=
ExecStart=/usr/local/bin/aos-does-not-exist
```

```bash
systemctl daemon-reload
systemctl start aos-four.service
```

```text
Job for aos-four.service failed because the control process exited with error code.
See "systemctl status aos-four.service" and "journalctl -xeu aos-four.service" for details.
```

```bash
systemctl status aos-four.service --no-pager -n 0
```

```text
x aos-four.service - AOS four files
     Loaded: loaded (/etc/systemd/system/aos-four.service; static)
    Drop-In: /etc/systemd/system/aos-four.service.d
             `-error.conf
     Active: failed (Result: exit-code) since Mon 2026-12-07 07:57:10 UTC; 40ms ago
 Invocation: d82eaf36f59948658e2f1059db4d44c8
TriggeredBy: * aos-four.timer
    Process: 3696 ExecStart=/usr/local/bin/aos-does-not-exist (code=exited, status=203/EXEC)
   Main PID: 3696 (code=exited, status=203/EXEC)
   Mem peak: 1.8M
        CPU: 14ms
```

```bash
journalctl -u aos-four.service -n 4 --no-pager
```

```text
Dec 07 07:57:10 aos-debian13 (ot-exist)[3696]: aos-four.service: Failed at step EXEC spawning /usr/local/bin/aos-does-not-exist: No such file or directory
Dec 07 07:57:10 aos-debian13 systemd[1]: aos-four.service: Main process exited, code=exited, status=203/EXEC
Dec 07 07:57:10 aos-debian13 systemd[1]: aos-four.service: Failed with result 'exit-code'.
Dec 07 07:57:10 aos-debian13 systemd[1]: Failed to start aos-four.service - AOS four files.
```

```bash
rm /etc/systemd/system/aos-four.service.d/error.conf
systemctl daemon-reload
systemctl start aos-four.service
systemctl show aos-four.service -p Result
```

```text
Result=success
```
