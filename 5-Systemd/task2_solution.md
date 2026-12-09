## 1 и 7. Скрипт сбора системной информации (`/usr/local/bin/lab_info.sh`)

Скрипт проверяет существование целевого каталога и файлов `1`, `2`, `3`, `4`, записывает в них текущую дату, версию ядра, имя хоста и список файлов домашнего каталога, а также работает в `$HOME/lab_unit_data` независимо от текущего рабочего каталога запуска. Для наблюдения PID процесса во время выполнения добавлена пауза `sleep 10`.

Полный текст скрипта:

```bash
#!/bin/bash
set -euo pipefail

TARGET_DIR="$HOME/lab_unit_data"

if [[ ! -d "$TARGET_DIR" ]]; then
    mkdir -p "$TARGET_DIR"
    echo "Создан каталог: $TARGET_DIR"
else
    echo "Каталог уже существует: $TARGET_DIR"
fi

for f in 1 2 3 4; do
    if [[ -e "$TARGET_DIR/$f" ]]; then
        echo "Файл $TARGET_DIR/$f уже существует, обновляем."
    fi
done

date > "$TARGET_DIR/1"
uname -r > "$TARGET_DIR/2"
hostname > "$TARGET_DIR/3"
ls -la "$HOME" > "$TARGET_DIR/4"

sleep 10
```

## 2 и 6. Создание systemd service от отдельного пользователя

Итоговое содержимое `/etc/systemd/system/lab-info.service`:

```ini
[Unit]
Description=Lab Info Script Service
After=network.target

[Service]
Type=simple
User=labrunner
Group=labrunner
ExecStart=/usr/local/bin/lab_info.sh

[Install]
WantedBy=multi-user.target
```

Команды применения конфигурации и запуска сервиса:

```bash
sudo systemctl daemon-reload
sudo systemctl start lab-info.service
systemctl status lab-info.service --no-pager
```

## 3. Создание systemd timer

Содержимое `/etc/systemd/system/lab-info.timer`:

```ini
[Unit]
Description=Run Lab Info Script every 5 minutes

[Timer]
OnCalendar=*:0/5
Persistent=true
Unit=lab-info.service

[Install]
WantedBy=timers.target
```

Команды применения, включения и проверки расписания:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now lab-info.timer
systemctl list-timers lab-info.timer --no-pager
```

Полученный результат:

```text
Created symlink '/etc/systemd/system/timers.target.wants/lab-info.timer' → '/etc/systemd/system/lab-info.timer'.
```

```text
NEXT                        LEFT LAST PASSED UNIT           ACTIVATES
Sun 2026-12-06 18:45:00 UTC  36s -         - lab-info.timer lab-info.service

1 timers listed.
```

## 4. От какого пользователя по умолчанию выполняются системные units?

По умолчанию системные юниты `systemd` выполняются от суперпользователя **`root`**, если в секции `[Service]` не заданы директивы `User=` и `Group=`.

## 5. Создание отдельного пользователя для выполнения скрипта

Использованные команды:

```bash
sudo useradd -m -s /bin/bash labrunner
id labrunner
```

Полученный результат:

```text
uid=1002(labrunner) gid=1005(labrunner) groups=1005(labrunner)
```

Создан пользователь `labrunner` с домашним каталогом `/home/labrunner`.

## 8. Проверка работы сервиса и определение PID во время выполнения

Использованная команда:

```bash
sudo systemctl start lab-info.service
systemctl status lab-info.service --no-pager
```

Полученный результат:

```text
● lab-info.service - Lab Info Script Service
     Loaded: loaded (/etc/systemd/system/lab-info.service; disabled; preset: disabled)
     Active: active (running) since Sun 2026-12-06 18:46:59 UTC; 5s ago
 Invocation: 43e2519117be4d2b9ef2f50540480924
TriggeredBy: ● lab-info.timer
   Main PID: 3160 (lab_info.sh)
      Tasks: 2 (limit: 1728)
     Memory: 956K (peak: 1.1M)
        CPU: 32ms
     CGroup: /system.slice/lab-info.service
             ├─3160 /bin/bash /usr/local/bin/lab_info.sh
             └─3166 sleep 10

Dec 06 18:46:59 student-10 systemd[1]: Started lab-info.service - Lab Info Script Service.
Dec 06 18:46:59 student-10 lab_info.sh[3160]: Создан каталог: /home/labrunner/lab_unit_data
```

Во время выполнения определён `Main PID: 3160` (`lab_info.sh`) и дочерний процесс `3166` (`sleep 10`).

Проверка созданных файлов в домашнем каталоге `labrunner`:

```bash
sudo ls -la /home/labrunner/lab_unit_data
```

```text
total 24
drwxr-xr-x 2 labrunner labrunner 4096 Dec  6 18:46 .
drwx------ 9 labrunner labrunner 4096 Dec  6 18:46 ..
-rw-r--r-- 1 labrunner labrunner   32 Dec  6 18:46 1
-rw-r--r-- 1 labrunner labrunner   18 Dec  6 18:46 2
-rw-r--r-- 1 labrunner labrunner   11 Dec  6 18:46 3
-rw-r--r-- 1 labrunner labrunner  905 Dec  6 18:46 4
```

## 9. Поиск записей о запуске в `journalctl`

Использованная команда:

```bash
sudo journalctl -u lab-info.service -n 15 --no-pager
```

Полученный результат:

```text
Dec 06 18:43:09 student-10 systemd[1]: Starting lab-info.service - Lab Info Script Service...
Dec 06 18:43:09 student-10 lab_info.sh[2985]: Создан каталог: ./lab_unit_data
Dec 06 18:43:09 student-10 systemd[1]: lab-info.service: Deactivated successfully.
Dec 06 18:43:09 student-10 systemd[1]: Finished lab-info.service - Lab Info Script Service.
Dec 06 18:45:00 student-10 systemd[1]: Starting lab-info.service - Lab Info Script Service...
Dec 06 18:45:00 student-10 lab_info.sh[3085]: Каталог уже существует: ./lab_unit_data
Dec 06 18:45:00 student-10 lab_info.sh[3085]: Файл ./lab_unit_data/1 уже существует, обновляем.
Dec 06 18:45:00 student-10 lab_info.sh[3085]: Файл ./lab_unit_data/2 уже существует, обновляем.
Dec 06 18:45:00 student-10 lab_info.sh[3085]: Файл ./lab_unit_data/3 уже существует, обновляем.
Dec 06 18:45:00 student-10 lab_info.sh[3085]: Файл ./lab_unit_data/4 уже существует, обновляем.
Dec 06 18:45:00 student-10 systemd[1]: lab-info.service: Deactivated successfully.
Dec 06 18:45:00 student-10 systemd[1]: Finished lab-info.service - Lab Info Script Service.
Dec 06 18:46:59 student-10 systemd[1]: Started lab-info.service - Lab Info Script Service.
Dec 06 18:46:59 student-10 lab_info.sh[3160]: Создан каталог: /home/labrunner/lab_unit_data
Dec 06 18:47:09 student-10 systemd[1]: lab-info.service: Deactivated successfully.
```

## 10. Намеренная ошибка, диагностика `failed` и исправление

### Внесение ошибки и диагностика

Использованные команды:

```bash
sudo sed -i 's|lab_info.sh|lab_info_broken.sh|' /etc/systemd/system/lab-info.service
sudo systemctl daemon-reload
sudo systemctl start lab-info.service ; systemctl status lab-info.service --no-pager
sudo journalctl -u lab-info.service -n 10 --no-pager
```

Полученный результат:

```text
× lab-info.service - Lab Info Script Service
     Loaded: loaded (/etc/systemd/system/lab-info.service; disabled; preset: disabled)
     Active: failed (Result: exit-code) since Sun 2026-12-06 18:48:29 UTC; 25ms ago
   Duration: 41ms
 Invocation: eba89edff018484ab3dbbe81b2e86f34
TriggeredBy: ● lab-info.timer
    Process: 3228 ExecStart=/usr/local/bin/lab_info_broken.sh (code=exited, status=203/EXEC)
   Main PID: 3228 (code=exited, status=203/EXEC)
   Mem peak: 1.1M
        CPU: 8ms
```

Фрагмент `journalctl`:

```text
Dec 06 18:48:29 student-10 systemd[1]: Started lab-info.service - Lab Info Script Service.
Dec 06 18:48:29 student-10 (roken.sh)[3228]: lab-info.service: Unable to locate executable '/usr/local/bin/lab_info_broken.sh': No such file or directory
Dec 06 18:48:29 student-10 (roken.sh)[3228]: lab-info.service: Failed at step EXEC spawning /usr/local/bin/lab_info_broken.sh: No such file or directory
Dec 06 18:48:29 student-10 systemd[1]: lab-info.service: Main process exited, code=exited, status=203/EXEC
Dec 06 18:48:29 student-10 systemd[1]: lab-info.service: Failed with result 'exit-code'.
```

Причина `failed` определена: ошибка `203/EXEC` из-за отсутствующего файла `/usr/local/bin/lab_info_broken.sh`.

### Исправление ошибки и подтверждение работы

Использованные команды:

```bash
sudo sed -i 's|lab_info_broken.sh|lab_info.sh|' /etc/systemd/system/lab-info.service
sudo systemctl daemon-reload
sudo systemctl start lab-info.service && systemctl status lab-info.service --no-pager
```

Полученный результат:

```text
● lab-info.service - Lab Info Script Service
     Loaded: loaded (/etc/systemd/system/lab-info.service; disabled; preset: disabled)
     Active: active (running) since Sun 2026-12-06 18:49:20 UTC; 67ms ago
 Invocation: 14df643dc654423db09b5b90d574abe8
TriggeredBy: ● lab-info.timer
   Main PID: 3284 (lab_info.sh)
      Tasks: 2 (limit: 1728)
     Memory: 548K (peak: 1.1M)
        CPU: 14ms
     CGroup: /system.slice/lab-info.service
             ├─3284 /bin/bash /usr/local/bin/lab_info.sh
             └─3289 /bin/bash /usr/local/bin/lab_info.sh

Dec 06 18:49:20 student-10 systemd[1]: Started lab-info.service - Lab Info Script Service.
Dec 06 18:49:20 student-10 lab_info.sh[3284]: Каталог уже существует: /home/labrunner/lab_unit_data
Dec 06 18:49:20 student-10 lab_info.sh[3284]: Файл /home/labrunner/lab_unit_data/1 уже существует, обновляем.
Dec 06 18:49:20 student-10 lab_info.sh[3284]: Файл /home/labrunner/lab_unit_data/2 уже существует, обновляем.
Dec 06 18:49:20 student-10 lab_info.sh[3284]: Файл /home/labrunner/lab_unit_data/3 уже существует, обновляем.
Dec 06 18:49:20 student-10 lab_info.sh[3284]: Файл /home/labrunner/lab_unit_data/4 уже существует, обновляем.
```