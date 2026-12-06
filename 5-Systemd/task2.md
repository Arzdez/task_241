#  Пишем юниты


## 1. Создание Bash-скрипта

Создан скрипт `/usr/local/bin/create_unit_files.sh`.

Он создаёт каталог `systemd_units_lab` в домашнем каталоге пользователя, от имени которого запущен, и четыре файла:

1. Текущая дата и время.
2. Версия ядра Linux.
3. Имя компьютера.
4. Список файлов домашнего каталога.

Скрипт проверяет существование каталога и файлов. При повторном запуске обновляет содержимое файлов.

### Полный текст скрипта

```bash
#!/bin/bash
set -euo pipefail

USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
TARGET_DIR="$USER_HOME/systemd_units_lab"

if [[ ! -d "$TARGET_DIR" ]]; then
    mkdir -p "$TARGET_DIR"
    echo "Создан каталог: $TARGET_DIR"
fi

write_file() {
    local filename="$1"
    local content="$2"
    local action="Создан"

    if [[ -e "$TARGET_DIR/$filename" ]]; then
        action="Обновлён"
    fi

    printf '%s\n' "$content" > "$TARGET_DIR/$filename"
    echo "$action файл: $TARGET_DIR/$filename"
}

write_file "1" "$(date)"
write_file "2" "$(uname -r)"
write_file "3" "$(hostname)"
write_file "4" "$(ls -la "$USER_HOME")"

echo "Работа скрипта завершена."
```

Скрипт сделан исполняемым:

```bash
sudo chmod +x /usr/local/bin/create_unit_files.sh
```

### Проверка скрипта

При первом запуске были созданы четыре файла в `/home/student/systemd_units_lab`.

Полученные данные:
- Дата: `Sun Dec 6 03:18:03 PM UTC 2026`
- Версия ядра: `6.12.51-6.12-alt1`
- Имя компьютера: `student-19`

## 2. Создание systemd service

Создан файл `/etc/systemd/system/create-unit-files.service`.

### Содержимое service unit

```ini
[Unit]
Description=Create systemd lab files

[Service]
Type=oneshot
User=unitrunner
ExecStart=/usr/local/bin/create_unit_files.sh
```

`Type=oneshot` означает, что сервис запускает скрипт и завершается после его выполнения.

`User=unitrunner` задаёт пользователя, от имени которого выполняется скрипт.

## 3. Создание systemd timer

Создан файл `/etc/systemd/system/create-unit-files.timer`.

### Содержимое timer unit

```ini
[Unit]
Description=Run file creation service every 5 minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=5min
Unit=create-unit-files.service

[Install]
WantedBy=timers.target
```

Параметры:
- `OnBootSec=5min` - первый запуск через пять минут после загрузки.
- `OnUnitActiveSec=5min` - повторный запуск через пять минут после активации сервиса.
- `Unit=` - сервис, который запускает таймер.

## 4. Загрузка конфигурации и запуск таймера

Для перечитывания конфигурации systemd выполнена команда:

```bash
sudo systemctl daemon-reload
```

Для включения таймера в автозапуск и немедленного запуска:

```bash
sudo systemctl enable --now create-unit-files.timer
```

Получено подтверждение создания символической ссылки:

```text
Created symlink '/etc/systemd/system/timers.target.wants/create-unit-files.timer'
→ '/etc/systemd/system/create-unit-files.timer'.
```

## 5. Проверка работы service и timer

Ручной запуск сервиса:

```bash
sudo systemctl start create-unit-files.service
```

Проверка таймера:

```bash
systemctl list-timers --all --no-pager --full | grep create-unit-files
```

Полученный результат:

```text
Sun 2026-12-06 15:26:09 UTC 4min 50s
Sun 2026-12-06 15:21:09 UTC 9s ago
create-unit-files.timer create-unit-files.service
```

Проверка состояния таймера:

```bash
systemctl status create-unit-files.timer --no-pager -l
```

Результат:

```text
Loaded: loaded (...; enabled; preset: disabled)
Active: active (waiting)
Trigger: Sun 2026-12-06 15:28:02 UTC; 4min 23s left
Triggers: create-unit-files.service
```

Таким образом, таймер активен и включён в автозапуск.

## 6. Пользователь по умолчанию для системных units

Системные юниты без параметра `User=` по умолчанию запускаются от имени `root`.

Это было проверено при первом запуске сервиса: файлы появились в `/root/systemd_units_lab`.

Создан отдельный пользователь:

```bash
sudo useradd -m -s /bin/bash unitrunner
```

Проверка:

```text
uid=1002(unitrunner) gid=1005(unitrunner) groups=1005(unitrunner)
unitrunner:x:1002:1005::/home/unitrunner:/bin/bash
```

После добавления `User=unitrunner` в service скрипт стал создавать файлы в `/home/unitrunner/systemd_units_lab`.

Проверка владельцев:

```text
-rw-r--r-- 1 unitrunner unitrunner ... 1
-rw-r--r-- 1 unitrunner unitrunner ... 2
-rw-r--r-- 1 unitrunner unitrunner ... 3
-rw-r--r-- 1 unitrunner unitrunner ... 4
```

Все четыре файла принадлежат `unitrunner`.

## 7. Независимость от текущего каталога и PID

Домашний каталог определяется по учётной записи запущенного пользователя:

```bash
USER_HOME=$(getent passwd "$(id -un)" | cut -d: -f6)
```

Поэтому скрипт не зависит от текущего рабочего каталога.

В журнале зафиксирован PID процесса:

```text
create_unit_files.sh[1527]
```

PID процесса — `1527`. Поскольку сервис имеет тип `oneshot`, процесс быстро завершается.

## 8. Проверка журнала systemd

Использовалась команда:

```bash
sudo journalctl -u create-unit-files.service -n 15 --no-pager
```

Пример успешного запуска:

```text
Dec 06 15:20:33 student-19 systemd[1]: Starting create-unit-files.service...
Dec 06 15:20:33 student-19 create_unit_files.sh[1527]: Создан файл: /home/unitrunner/systemd_units_lab/1
Dec 06 15:20:33 student-19 create_unit_files.sh[1527]: Создан файл: /home/unitrunner/systemd_units_lab/2
Dec 06 15:20:33 student-19 create_unit_files.sh[1527]: Создан файл: /home/unitrunner/systemd_units_lab/3
Dec 06 15:20:33 student-19 create_unit_files.sh[1527]: Создан файл: /home/unitrunner/systemd_units_lab/4
Dec 06 15:20:33 student-19 create_unit_files.sh[1527]: Работа скрипта завершена.
Dec 06 15:20:33 student-19 systemd[1]: Finished create-unit-files.service.
```

При повторном запуске журнал подтвердил обновление файлов:

```text
Обновлён файл: /home/unitrunner/systemd_units_lab/1
Обновлён файл: /home/unitrunner/systemd_units_lab/2
Обновлён файл: /home/unitrunner/systemd_units_lab/3
Обновлён файл: /home/unitrunner/systemd_units_lab/4
Работа скрипта завершена.
```

## 9. Намеренное создание и исправление ошибки

Для проверки диагностики была намеренно изменена команда `ExecStart`:

```ini
ExecStart=/usr/local/bin/nonexistent_script.sh
```

После изменения выполнена команда:

```bash
sudo systemctl daemon-reload
```

Затем сервис запущен:

```bash
sudo systemctl start create-unit-files.service
```

Systemd сообщил об ошибке запуска.

Проверка:

```bash
systemctl status create-unit-files.service --no-pager -l
```

Получено:

```text
Active: failed (Result: exit-code)
ExecStart=/usr/local/bin/nonexistent_script.sh
(code=exited, status=203/EXEC)

Unable to locate executable
'/usr/local/bin/nonexistent_script.sh': No such file or directory

Failed at step EXEC spawning
/usr/local/bin/nonexistent_script.sh: No such file or directory
```

Причина: указанный исполняемый файл отсутствует.

Дополнительная диагностика:

```bash
sudo journalctl -xeu create-unit-files.service --no-pager
```

В журнале зафиксировано:

```text
The error number returned by this process is 2.
Main process exited, code=exited, status=203/EXEC
Failed with result 'exit-code'.
The unit create-unit-files.service has entered the 'failed' state.
```

Ошибка исправлена восстановлением правильного пути:

```bash
sudo sed -i 's|^ExecStart=.*|ExecStart=/usr/local/bin/create_unit_files.sh|' /etc/systemd/system/create-unit-files.service
```

Затем перечитана конфигурация:

```bash
sudo systemctl daemon-reload
```

Повторный запуск:

```bash
sudo systemctl start create-unit-files.service
```

Проверка состояния:

```text
Active: inactive (dead)
ExecStart=/usr/local/bin/create_unit_files.sh
(code=exited, status=0/SUCCESS)

Deactivated successfully.
Finished create-unit-files.service.
```

Сервис снова работает успешно. Состояние `inactive (dead)` нормально для `Type=oneshot`: процесс завершился с кодом `0/SUCCESS`.
