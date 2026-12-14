## 1. Создание скрипта

Сначала был создан отдельный пользователь `unitrunner`, от имени которого в дальнейшем будет выполняться скрипт.

Проверка пользователя:

```bash
id unitrunner
getent passwd unitrunner
ls -ld /home/unitrunner
```

Пользователь был создан командой:

```bash
sudo useradd --create-home --shell /usr/sbin/nologin unitrunner
```

Результат проверки:

- Имя пользователя: `unitrunner`.
- UID: `1002`.
- GID: `1002`.
- Домашний каталог: `/home/unitrunner`.
- Оболочка: `/usr/sbin/nologin`.


<img width="613" height="113" alt="image" src="https://github.com/user-attachments/assets/69ffaade-2990-4bb9-a075-81a2fcc69f74" />


### Создание скрипта

Скрипт был создан в файле:

`/usr/local/bin/create-unit-files.sh`

Для редактирования использовалась команда:

```bash
sudo nano /usr/local/bin/create-unit-files.sh
```

Полный текст скрипта:

```bash
#!/usr/bin/env bash
set -euo pipefail

# Определяем пользователя, от имени которого запущен скрипт
RUN_USER="$(id -un)"

# Получаем домашний каталог
USER_HOME="$(getent passwd "$RUN_USER" | cut -d: -f6)"

# Проверяем, что домашний каталог существует
if [[ -z "$USER_HOME" || ! -d "$USER_HOME" ]]; then
    echo "Ошибка: домашний каталог пользователя $RUN_USER не найден." >&2
    exit 1
fi

# Создаём каталог для результатов, если ещё нет
OUTPUT_DIR="$USER_HOME/unit-files"

if [[ ! -d "$OUTPUT_DIR" ]]; then
    mkdir -p "$OUTPUT_DIR"
fi

# Проверяем доступ к каталогу
if [[ ! -d "$OUTPUT_DIR" || ! -w "$OUTPUT_DIR" ]]; then
    echo "Ошибка: нет доступа к каталогу $OUTPUT_DIR." >&2
    exit 1
fi

# Создаём файлы, если они ещё не существуют
for FILE in 1 2 3 4; do
    if [[ ! -f "$OUTPUT_DIR/$FILE" ]]; then
        touch "$OUTPUT_DIR/$FILE"
    fi
done

# Записываем текущую дату и время
date > "$OUTPUT_DIR/1"

# Записываем версию ядра Linux
uname -r > "$OUTPUT_DIR/2"

# Записываем имя компьютера
hostname > "$OUTPUT_DIR/3"

# Записываем список обычных файлов в домашнем каталоге
find "$USER_HOME" -maxdepth 1 -type f -printf '%f\n' | sort > "$OUTPUT_DIR/4"

# Проверяем, что все четыре файла существуют
for FILE in 1 2 3 4; do
    if [[ ! -f "$OUTPUT_DIR/$FILE" ]]; then
        echo "Ошибка: файл $OUTPUT_DIR/$FILE не создан." >&2
        exit 1
    fi
done

echo "Файлы успешно созданы в $OUTPUT_DIR"
```

После создания скрипту было выдано право на выполнение:

```bash
sudo chmod +x /usr/local/bin/create-unit-files.sh
```

### Описание работы скрипта

Скрипт выполняет следующие действия:

1. Определяет имя пользователя, от которого запущен.
2. Получает домашний каталог этого пользователя.
3. Проверяет существование домашнего каталога.
4. Создаёт каталог `unit-files`, если его ещё нет.
5. Проверяет доступ к каталогу.
6. Создаёт четыре файла, если они отсутствуют.
7. Записывает необходимую информацию в каждый файл.
8. Проверяет наличие всех четырёх файлов.

Содержимое файлов:

| Файл | Содержимое |
|---|---|
| `1` | Текущая дата и время |
| `2` | Версия ядра Linux |
| `3` | Имя компьютера |
| `4` | Список обычных файлов в домашнем каталоге пользователя |

### Проверка работы скрипта

Для проверки независимости от текущей директории был выполнен переход в `/tmp`:

```bash
cd /tmp
sudo -u unitrunner /usr/local/bin/create-unit-files.sh
```

Результат:

```text
Файлы успешно созданы в /home/unitrunner/unit-files
```

Проверка созданных файлов:

```bash
sudo ls -l /home/unitrunner/unit-files
sudo cat /home/unitrunner/unit-files/1
sudo cat /home/unitrunner/unit-files/2
sudo cat /home/unitrunner/unit-files/3
sudo cat /home/unitrunner/unit-files/4
```

Полученные результаты:

```text
Mon Dec 14 12:47:05 PM UTC 2026
7.0.0-44-generic
Ubuntu-new
.bash_logout
.bashrc
.profile
```

Проверка владельца каталога:

```bash
sudo ls -ld /home/unitrunner/unit-files
```

Результат:

```text
drwxr-xr-x 2 unitrunner unitrunner 4096 Dec 14 12:47 /home/unitrunner/unit-files
```

Все четыре файла созданы, их владельцем является `unitrunner`.

Скрипт успешно выполнился из `/tmp`, но сохранил результаты в домашнем каталоге пользователя. Это подтверждает, что он не зависит от текущей рабочей директории.


<img width="488" height="369" alt="image" src="https://github.com/user-attachments/assets/d3e54e50-bc7b-48b2-b4c9-6ec3f5a2dfcb" />



<img width="739" height="49" alt="image" src="https://github.com/user-attachments/assets/b38e9932-d066-4594-b6a2-d6b5f3d66982" />


## 2. Создание systemd-службы

Для запуска скрипта через systemd была создана служба:

`/etc/systemd/system/create-files.service`

Создание файла:

```bash
sudo nano /etc/systemd/system/create-files.service
```

Содержимое службы:

```ini
[Unit]
Description=Create files with system information

[Service]
Type=oneshot
User=unitrunner
ExecStart=/usr/local/bin/create-unit-files.sh
```

### Описание параметров

- `[Unit]` — содержит общую информацию о юните.
- `Description` — описание службы.
- `[Service]` — настройки запуска.
- `Type=oneshot` — служба выполняет команду один раз и завершается.
- `User=unitrunner` — скрипт запускается от имени отдельного пользователя.
- `ExecStart` — путь к скрипту, который нужно выполнить.

После создания файла конфигурация systemd была обновлена:

```bash
sudo systemctl daemon-reload
```

Затем служба была запущена:

```bash
sudo systemctl start create-files.service
```

Проверка состояния:

```bash
systemctl status create-files.service --no-pager
```

Полученный результат:

```text
Loaded: loaded
Active: inactive (dead)
```

Также в выводе присутствовали сообщения:

```text
Deactivated successfully.
Finished create-files.service - Create files with system information.
```

Состояние `inactive (dead)` в данном случае является нормальным. Служба имеет тип `oneshot`, поэтому после успешного выполнения скрипта процесс завершается.

Дополнительно было проверено создание файлов в домашнем каталоге пользователя `unitrunner`.


<img width="621" height="148" alt="image" src="https://github.com/user-attachments/assets/73712316-41d0-431c-bd21-6e346e2f48ef" />



<img width="907" height="274" alt="image" src="https://github.com/user-attachments/assets/24985f88-3b2d-491f-a0ec-3faa2fd84ff7" />


## 3. Создание таймера systemd

Для автоматического запуска службы каждые пять минут был создан таймер:

`/etc/systemd/system/create-files.timer`

Создание файла:

```bash
sudo nano /etc/systemd/system/create-files.timer
```

Содержимое таймера:

```ini
[Unit]
Description=Run create-files service every 5 minutes

[Timer]
OnBootSec=1min
OnUnitActiveSec=5min
Unit=create-files.service

[Install]
WantedBy=timers.target
```

### Описание параметров

- `OnBootSec=1min` — первый запуск через одну минуту после загрузки системы.
- `OnUnitActiveSec=5min` — повторный запуск через пять минут после активации службы.
- `Unit=create-files.service` — указывает службу, которую должен запускать таймер.
- `WantedBy=timers.target` — позволяет включить таймер в автозапуск.

После создания таймера была обновлена конфигурация systemd:

```bash
sudo systemctl daemon-reload
```

Таймер был включён и запущен:

```bash
sudo systemctl enable --now create-files.timer
```

Проверка состояния:

```bash
systemctl status create-files.timer --no-pager
```

Полученный результат:

```text
Loaded: loaded
Active: active (waiting)
```

Проверка расписания:

```bash
systemctl list-timers --all | grep create-files
```

Полученный результат:

```text
Mon 2026-12-14 12:56:39 UTC 4min 43s Mon 2026-12-14 12:51:39 UTC 16s ago create-files.timer create-files.service
```

При итоговой проверке таймер также находился в состоянии `active (waiting)`, а его автозапуск был включён.

Проверка:

```bash
systemctl is-enabled create-files.timer
```

Результат:

```text
enabled
```

Таймер успешно настроен и связан со службой `create-files.service`.


<img width="741" height="209" alt="image" src="https://github.com/user-attachments/assets/7a5b16f2-d879-49ae-8285-dfd93d20e9d1" />



<img width="889" height="167" alt="image" src="https://github.com/user-attachments/assets/68c2132a-a176-4ba2-99dc-c8bfa965aaff" />



<img width="1114" height="44" alt="image" src="https://github.com/user-attachments/assets/99511dd9-db87-438a-b6be-a4cdaf550ef2" />


## 4. От имени какого пользователя запускаются systemd-службы по умолчанию?

Системные службы systemd, если в их конфигурации не указан параметр `User=`, обычно запускаются от имени пользователя `root`.

Параметр `User=` позволяет указать другого пользователя, от имени которого будет выполняться процесс службы.

В данной работе использовалась строка:

```ini
User=unitrunner
```

Поэтому скрипт выполнялся не от имени `root`, а от имени отдельного пользователя `unitrunner`.

Это позволяет ограничить права процесса и не предоставлять ему лишние привилегии.

## 5. Проверка PID процесса

Для определения PID процесса во время выполнения скрипта была временно добавлена задержка:

```bash
sleep 20
```

Она была нужна для того, чтобы процесс не завершился раньше, чем мы успеем посмотреть его PID.

Служба была запущена в фоновом режиме:

```bash
sudo systemctl start --no-block create-files.service
```

Через секунду была выполнена команда:

```bash
sleep 1
systemctl show create-files.service -p MainPID -p ActiveState -p SubState
```

Полученный результат:

```text
ActiveState=activating
SubState=start
MainPID=8197
```

Для просмотра процесса использовалась команда:

```bash
ps -fp "$(systemctl show create-files.service -p MainPID --value)"
```

Результат:

```text
UID          PID    PPID  C STIME TTY          TIME CMD
unitrun+    8197       1  0 12:54 ?        00:00:00 bash /usr/local/bin/create-unit-files.sh
```

PID процесса: `8197`.

В выводе видно, что скрипт выполнялся от имени `unitrunner`.

После проверки временная задержка `sleep 20` была удалена из скрипта.


<img width="812" height="193" alt="image" src="https://github.com/user-attachments/assets/0d269686-8536-427d-8b62-ecee98583841" />


## 6. Просмотр журналов службы

Для просмотра сообщений службы использовалась команда:

```bash
sudo journalctl -u create-files.service -n 30 --no-pager
```

Также журнал можно просмотреть за определённый промежуток времени:

```bash
sudo journalctl -u create-files.service --since "10 minutes ago" --no-pager
```

В журнале присутствуют сообщения:

```text
Starting create-files.service - Create files with system information...
Файлы успешно созданы в /home/unitrunner/unit-files
Deactivated successfully.
Finished create-files.service - Create files with system information.
```

Журнал показывает время запуска службы, результат выполнения скрипта и завершение работы.


<img width="961" height="571" alt="image" src="https://github.com/user-attachments/assets/04b6dca7-f1a3-4006-9c6e-7fda2aa6fb54" />


## 7. Создание ошибки и диагностика состояния failed

Для проверки обработки ошибок была намеренно изменена конфигурация службы.

В файле:

`/etc/systemd/system/create-files.service`

Правильный путь:

```ini
ExecStart=/usr/local/bin/create-unit-files.sh
```

временно заменили на неправильный:

```ini
ExecStart=/usr/local/bin/create-unit-files-bad.sh
```

После изменения конфигурации были выполнены команды:

```bash
sudo systemctl daemon-reload
sudo systemctl start create-files.service
```

При запуске появилась ошибка:

```text
Job for create-files.service failed because the control process exited with error code.
```

Проверка состояния:

```bash
systemctl status create-files.service --no-pager
```

Полученный результат:

```text
Active: failed (Result: exit-code)
```

Также systemd показал:

```text
status=203/EXEC
```

Для поиска причины ошибки был просмотрен журнал:

```bash
sudo journalctl -u create-files.service -n 30 --no-pager
```

В журнале появились сообщения:

```text
Unable to locate executable '/usr/local/bin/create-unit-files-bad.sh': No such file or directory

Failed at step EXEC spawning /usr/local/bin/create-unit-files-bad.sh: No such file or directory

Main process exited, code=exited, status=203/EXEC

Failed with result 'exit-code'.
```

### Причина ошибки

Ошибка возникла из-за неправильного пути к исполняемому файлу.

Файла `create-unit-files-bad.sh` не существует, поэтому systemd не смог запустить скрипт.

Код `203/EXEC` означает, что systemd не смог выполнить команду, указанную в `ExecStart`.


<img width="1176" height="169" alt="image" src="https://github.com/user-attachments/assets/bb9fdc0b-9639-4027-802b-fd69d89dc498" />



<img width="976" height="561" alt="image" src="https://github.com/user-attachments/assets/e076c640-5e49-41dd-b3a2-6abaf3f904d3" />


## 8. Исправление ошибки

Для исправления ошибки в файле службы был восстановлен правильный путь:

```ini
ExecStart=/usr/local/bin/create-unit-files.sh
```

После этого были выполнены команды:

```bash
sudo systemctl daemon-reload
sudo systemctl reset-failed create-files.service
sudo systemctl start create-files.service
```

Проверка состояния:

```bash
systemctl status create-files.service --no-pager
```

Полученный результат:

```text
Active: inactive (dead)
Process: 8630 ExecStart=/usr/local/bin/create-unit-files.sh (code=exited, status=0/SUCCESS)
Main PID: 8630 (code=exited, status=0/SUCCESS)
```

В журнале появились сообщения:

```text
Starting create-files.service - Create files with system information...
Файлы успешно созданы в /home/unitrunner/unit-files
Deactivated successfully.
Finished create-files.service - Create files with system information.
```

Ошибка исправлена. Служба снова выполняется успешно.

Состояние `inactive (dead)` после успешного завершения является нормальным для службы типа `oneshot`.


<img width="631" height="142" alt="image" src="https://github.com/user-attachments/assets/58556e9a-2c51-416c-8e00-a577b1782685" />



<img width="983" height="278" alt="image" src="https://github.com/user-attachments/assets/60bf4c5e-c327-4048-bdaa-75ed598b73f8" />


## 9. Итоговая проверка

В конце работы была выполнена проверка состояния таймера:

```bash
systemctl status create-files.timer --no-pager
```

Таймер находится в состоянии:

```text
Active: active (waiting)
```

Проверка расписания:

```bash
systemctl list-timers --all | grep create-files
```

Проверка автозапуска:

```bash
systemctl is-enabled create-files.timer
```

Результат:

```text
enabled
```

Также были проверены конфигурации службы и таймера:

```bash
sudo cat /etc/systemd/system/create-files.service
sudo cat /etc/systemd/system/create-files.timer
```

Синтаксис скрипта проверен командой:

```bash
bash -n /usr/local/bin/create-unit-files.sh
```

Команда не вывела ошибок.

Дополнительно проверено отсутствие временной задержки:

```bash
grep -n sleep /usr/local/bin/create-unit-files.sh
```

Команда ничего не вывела, значит временная строка `sleep 20` удалена.


<img width="1160" height="244" alt="image" src="https://github.com/user-attachments/assets/cecef750-55d6-4284-a834-26b1ab081f50" />


## Заключение

В этой работе был создан Bash-скрипт, который собирает основную информацию о системе и записывает её в четыре файла.

Для запуска скрипта была создана systemd-служба `create-files.service`. Она выполняет скрипт от имени отдельного пользователя `unitrunner`.

Затем был создан таймер `create-files.timer`, который запускает службу по расписанию каждые пять минут. Таймер успешно включён в автозапуск.

Также была проверена работа скрипта из другой директории, найден PID работающего процесса и просмотрены журналы службы.

Отдельно была создана намеренная ошибка в конфигурации службы. С помощью `systemctl` и `journalctl` удалось определить причину ошибки `203/EXEC`, после чего неправильный путь был исправлен.

В итоге скрипт, служба и таймер работают корректно, а автоматический запуск настроен.
