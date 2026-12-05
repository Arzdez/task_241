
# Решение задач


## 1. Создать скрипт, который создаёт каталог и четыре файла

Для выполнения задания был создан Bash-скрипт `unit_lab.sh`.

**Полный текст скрипта:**

```bash
#!/bin/bash

set -euo pipefail

DIR="unit_lab"

if [[ ! -d "$DIR" ]]; then
    mkdir "$DIR"
fi

for i in 1 2 3 4; do
    if [[ ! -e "$DIR/$i" ]]; then
        touch "$DIR/$i"
    fi
done

date > "$DIR/1"
uname -r > "$DIR/2"
hostname > "$DIR/3"
ls -la "$HOME" > "$DIR/4"

echo "Скрипт успешно выполнен. Пользователь: $(whoami)"
```

Перед созданием каталога и файлов выполняется проверка их существования. При повторном запуске содержимое файлов обновляется.

**Основные используемые команды:**

| Команда | Назначение |
|---|---|
| `mkdir` | Создание каталога |
| `touch` | Создание файла |
| `date` | Получение текущей даты и времени |
| `uname -r` | Получение версии ядра |
| `hostname` | Получение имени компьютера |
| `ls -la "$HOME"` | Получение списка файлов домашнего каталога |
| `whoami` | Определение текущего пользователя |

Для предоставления права выполнения и запуска скрипта использовались команды:

```shell
chmod +x ~/unit_lab.sh
cd ~
./unit_lab.sh
```

Для проверки созданных файлов использовались команды:

```shell
ls -l ~/unit_lab

for i in 1 2 3 4; do
    echo "Файл $i:"
    cat ~/unit_lab/$i
done
```

![Screenshot example](images2/image.png)

**Содержимое созданных файлов:**

| Файл | Содержимое |
|---|---|
| `1` | Sat Dec 5 15:07:10 +04 2026 |
| `2` | 7.0.0-44-generic |
| `3` | maria |
| `4` | Список файлов домашнего каталога пользователя maria |

**Результат:** создан и успешно выполнен скрипт, формирующий каталог и четыре файла с требуемой системной информацией.

## 2. Создать systemd service, который запускает скрипт. Проверить его работу

Для размещения скрипта в системном каталоге использовалась команда:

```shell
sudo install -o root -g root -m 755 ~/unit_lab.sh /usr/local/bin/unit_lab.sh
```

Далее был создан файл `/etc/systemd/system/unit-lab.service`.

**Содержимое service unit:**

```ini
[Unit]
Description=System information collection

[Service]
Type=oneshot
WorkingDirectory=/root
Environment=HOME=/root
ExecStart=/usr/local/bin/unit_lab.sh
```

**Назначение параметров:**

| Параметр | Назначение |
|---|---|
| Description | Описание сервиса |
| Type=oneshot | Однократное выполнение скрипта |
| WorkingDirectory | Рабочий каталог |
| Environment | Установка переменной окружения HOME |
| ExecStart | Путь к исполняемому скрипту |

Для обновления конфигурации systemd и запуска сервиса использовались команды:

```shell
sudo systemctl daemon-reload
sudo systemctl start unit-lab.service
```

Для проверки работы сервиса использовались команды:

```shell
systemctl status unit-lab.service --no-pager
sudo ls -l /root/unit_lab
```

![Screenshot example](images2/image1.png)

В полученном выводе отображаются следующие сведения:

- `Loaded: loaded` — конфигурация сервиса загружена;
- `static` — сервис не имеет собственной секции настройки автозапуска;
- `inactive (dead)` — выполнение сервиса завершено;
- `Deactivated successfully` — сервис успешно завершил работу;
- `Пользователь: root` — скрипт выполнен от имени суперпользователя.

В каталоге `/root/unit_lab` были созданы четыре файла, владельцем которых является root.

**Результат:** создан systemd service `unit-lab.service`, успешно запускающий разработанный скрипт.

## 3. Создать timer, который запускает service каждые 5 минут

Для периодического запуска сервиса был создан файл `/etc/systemd/system/unit-lab.timer`.

**Содержимое timer unit:**

```ini
[Unit]
Description=Run unit-lab every 5 minutes

[Timer]
OnCalendar=*:0/5
Unit=unit-lab.service
AccuracySec=1s

[Install]
WantedBy=timers.target
```

**Назначение параметров:**

| Параметр | Назначение |
|---|---|
| OnCalendar | Запуск каждые 5 минут |
| Unit | Имя запускаемого сервиса |
| AccuracySec | Точность срабатывания таймера |
| WantedBy | Подключение таймера к timers.target при включении автозагрузки |

Для обновления конфигурации systemd, включения автозагрузки и запуска таймера использовались команды:

```shell
sudo systemctl daemon-reload
sudo systemctl enable --now unit-lab.timer
```

Для проверки состояния и расписания таймера использовались команды:

```shell
systemctl status unit-lab.timer --no-pager
systemctl list-timers unit-lab.timer --no-pager
```

![Screenshot example](images2/image2.png)

**Основные параметры полученного вывода:**

| Параметр | Значение |
|---|---|
| Loaded | loaded |
| Автозагрузка | enabled |
| Active | active (waiting) |
| Trigger | Sat 2026-12-05 15:15:00 +04 |
| Triggers | unit-lab.service |
| LEFT | 1min 49s |

Состояние `active (waiting)` означает, что таймер активен и ожидает следующего запуска.

**Результат:** создан и запущен таймер `unit-lab.timer`, настроенный на выполнение сервиса `unit-lab.service` каждые 5 минут.


## 4. От какого пользователя по умолчанию выполняются системные units?

Системные сервисы systemd по умолчанию выполняются от имени пользователя root, если в секции `[Service]` не указан другой пользователь.

Для изменения пользователя используется параметр `User`, а для указания группы — параметр `Group`.

В пункте 2 созданный сервис выполнялся от имени root, что подтверждается сообщением скрипта:

```text
Скрипт успешно выполнен. Пользователь: root
```

Запуск сервисов от отдельных пользователей позволяет ограничивать их права и повышать безопасность системы.

Пользовательские сервисы, управляемые через `systemctl --user`, выполняются от имени соответствующего пользователя.

## 5. Создать отдельного пользователя для выполнения скрипта

Для создания отдельного пользователя использовалась команда:

```shell
sudo useradd -m -s /bin/bash unituser
```

Параметр `-m` создаёт домашний каталог пользователя, а `-s` задаёт командную оболочку.

Для проверки созданного пользователя использовались команды:

```shell
id unituser
getent passwd unituser
```

![Screenshot example](images2/image3.png)

**Основные параметры созданного пользователя:**

| Параметр | Значение |
|---|---|
| Имя пользователя | unituser |
| UID | 1001 |
| GID | 1001 |
| Домашний каталог | /home/unituser |
| Командная оболочка | /bin/bash |

Пользователю не предоставлялись права sudo, поскольку для выполнения скрипта они не требуются.

**Результат:** создан отдельный пользователь `unituser`, от имени которого будет выполняться скрипт.

## 6. Дополнить unit так, чтобы скрипт выполнялся от созданного пользователя

Для выполнения скрипта от имени пользователя `unituser` была изменена конфигурация файла `/etc/systemd/system/unit-lab.service`.

**Содержимое обновлённого service unit:**

```ini
[Unit]
Description=System information collection

[Service]
Type=oneshot
User=unituser
Group=unituser
WorkingDirectory=/home/unituser
Environment=HOME=/home/unituser
ExecStart=/usr/local/bin/unit_lab.sh
```

Были добавлены параметры:

- `User=unituser` — пользователь, от имени которого выполняется скрипт;
- `Group=unituser` — группа пользователя.

Также были изменены рабочий каталог и переменная окружения `HOME`.

Для применения изменений и запуска сервиса использовались команды:

```shell
sudo systemctl daemon-reload
sudo systemctl start unit-lab.service
```

Для проверки работы сервиса использовались команды:

```shell
systemctl status unit-lab.service --no-pager
sudo ls -l /home/unituser/unit_lab
```

![Screenshot example](images2/image4.png)

В полученном выводе отображается сообщение:

```text
Скрипт успешно выполнен. Пользователь: unituser
```

Код завершения `0/SUCCESS` подтверждает успешное выполнение скрипта.

Все четыре файла в каталоге `/home/unituser/unit_lab` принадлежат пользователю и группе `unituser`.

**Результат:** конфигурация сервиса изменена, скрипт успешно выполняется от имени отдельного пользователя `unituser`.

## 7. Дополнить скрипт так, чтобы он независимо от текущего каталога выполнял работу в домашнем каталоге пользователя

В исходном скрипте использовался относительный путь:

```bash
DIR="unit_lab"
```

Для обеспечения независимости от текущего каталога он был заменён на абсолютный путь с использованием переменной окружения `HOME`:

```bash
DIR="$HOME/unit_lab"
```

Для изменения скрипта и обновления его системной копии использовались команды:

```shell
sed -i 's|^DIR="unit_lab"$|DIR="$HOME/unit_lab"|' ~/unit_lab.sh
sudo install -o root -g root -m 755 ~/unit_lab.sh /usr/local/bin/unit_lab.sh
```

Для проверки работы скрипта из другого каталога использовались команды:

```shell
cd /tmp
sudo -H -u unituser /usr/local/bin/unit_lab.sh
pwd
sudo ls -l /home/unituser/unit_lab
```

![Screenshot example](images2/image5.png)

Параметр `-H` устанавливает переменную `HOME` в соответствии с домашним каталогом выбранного пользователя, а `-u` определяет пользователя, от имени которого выполняется команда.

Несмотря на нахождение в каталоге `/tmp`, скрипт обновил все четыре файла в каталоге `/home/unituser/unit_lab`.

**Результат:** скрипт выполняет работу в домашнем каталоге пользователя независимо от текущего рабочего каталога.

## 8. Определить PID процесса во время выполнения

Поскольку скрипт выполняется практически мгновенно, для определения PID в него была временно добавлена задержка в 30 секунд:

```shell
sudo sed -i '/^set -euo pipefail$/a sleep 30' /usr/local/bin/unit_lab.sh
```

Для запуска сервиса без ожидания завершения использовалась команда:

```shell
sudo systemctl start --no-block unit-lab.service
```

Для определения PID и просмотра состояния сервиса использовались команды:

```shell
systemctl show unit-lab.service -p MainPID
systemctl status unit-lab.service --no-pager
```

![Screenshot example](images2/image6.png)

**Основные параметры полученного вывода:**

| Параметр | Значение |
|---|---|
| Active | activating (start) |
| Main PID | 7183 |
| PID дочернего процесса sleep | 7185 |
| Tasks | 2 |

Состояние `activating (start)` означает, что сервис типа `oneshot` ещё выполняется и не завершил свою работу.

После определения PID временная задержка была удалена из скрипта:

```shell
sudo sed -i '/^sleep 30$/d' /usr/local/bin/unit_lab.sh
```

**Результат:** определён PID основного процесса скрипта во время выполнения — 7183.

## 9. Найти в journal записи о запуске service

Для просмотра записей системного журнала использовалась команда:

```shell
sudo journalctl -u unit-lab.service -n 20 --no-pager
```

Параметры команды:

- `-u` — фильтрация записей по имени юнита;
- `-n 20` — вывод последних 20 записей;
- `--no-pager` — отключение постраничного просмотра.

![Screenshot example](images2/image7.png)

**Фрагмент полученного вывода:**

```text
Dec 05 15:15:54 maria systemd[1]: Starting unit-lab.service - System information collection...
Dec 05 15:15:54 maria unit_lab.sh[7055]: Скрипт успешно выполнен. Пользователь: unituser
Dec 05 15:15:54 maria systemd[1]: unit-lab.service: Deactivated successfully.
Dec 05 15:15:54 maria systemd[1]: Finished unit-lab.service - System information collection.
```

В журнале отображаются время запуска сервиса, PID процесса, сообщения скрипта и результат завершения.

Также в журнале присутствуют записи об автоматическом запуске сервиса таймером в 15:15:00.

**Результат:** найдены записи системного журнала, подтверждающие успешный запуск и завершение сервиса `unit-lab.service`.

## 10. Намеренно внести ошибку в скрипт или unit, добиться состояния failed, определить причину и исправить

Для предотвращения автоматического запуска сервиса во время проверки был временно остановлен таймер:

```shell
sudo systemctl stop unit-lab.timer
```

Для имитации ошибки в скрипт были добавлены вывод сообщения об ошибке и завершение с ненулевым кодом возврата:

```bash
echo "Тестовая ошибка скрипта" >&2
exit 1
```

Для внесения изменений использовалась команда:

```shell
sudo sed -i '/^set -euo pipefail$/a echo "Тестовая ошибка скрипта" >\&2\nexit 1' /usr/local/bin/unit_lab.sh
```

Далее был выполнен запуск сервиса:

```shell
sudo systemctl start unit-lab.service
```

В результате сервис завершился с ошибкой.

Для определения причины ошибки использовались команды:

```shell
systemctl status unit-lab.service --no-pager
sudo journalctl -u unit-lab.service -n 8 --no-pager
```

![Screenshot example](images2/image8.png)

**Основные параметры полученного вывода:**

| Параметр | Значение |
|---|---|
| Active | failed |
| Result | exit-code |
| Main PID | 7331 |
| Exit status | 1/FAILURE |

**Фрагмент системного журнала:**

```text
Dec 05 15:24:01 maria unit_lab.sh[7331]: Тестовая ошибка скрипта
Dec 05 15:24:01 maria systemd[1]: unit-lab.service: Main process exited, code=exited, status=1/FAILURE
Dec 05 15:24:01 maria systemd[1]: unit-lab.service: Failed with result 'exit-code'.
Dec 05 15:24:01 maria systemd[1]: Failed to start unit-lab.service - System information collection.
```

Причиной перехода сервиса в состояние `failed` стало завершение скрипта с кодом возврата `1`.

Для исправления ошибки была восстановлена исправная версия скрипта, сброшено состояние ошибки и выполнен повторный запуск сервиса и таймера:

```shell
sudo install -o root -g root -m 755 ~/unit_lab.sh /usr/local/bin/unit_lab.sh
sudo systemctl reset-failed unit-lab.service
sudo systemctl start unit-lab.service
sudo systemctl start unit-lab.timer
```

Для проверки работоспособности использовались команды:

```shell
systemctl status unit-lab.service --no-pager
systemctl is-active unit-lab.timer
```

![Screenshot example](images2/image9.png)

**Основные параметры полученного вывода после исправления:**

| Параметр | Значение |
|---|---|
| Active | inactive (dead) |
| Main PID | 7411 |
| Exit status | 0/SUCCESS |
| Пользователь | unituser |
| Состояние таймера | active |

Состояние `inactive (dead)` является нормальным для сервиса типа `oneshot` после успешного завершения работы. Код `0/SUCCESS` подтверждает отсутствие ошибок.

**Результат:** намеренно вызвана ошибка выполнения сервиса, определена её причина с помощью systemctl и journalctl. После исправления работоспособность сервиса и таймера полностью восстановлена.
