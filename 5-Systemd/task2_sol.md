# Пишем юниты

## 1) Создайте скрипт, который создаёт каталог и четыре файла с именами `1`, `2`, `3`, `4`.
   В файлы запишите соответственно:
   - текущую дату;
   - версию ядра;
   - имя компьютера;
   - список файлов в домашнем каталоге пользователя, от которого выполняется скрипт.
   Не забудьте проверять существование каталогов и файлов.

---

Скрипт создаёт каталог `my_folder` в домашнем каталоге пользователя, от имени которого он запущен, и записывает в него четыре файла:

* `1` - текущая дата;

* `2` - версия ядра;

* `3` - имя компьютера;

* `4` - список файлов в домашнем каталоге пользователя, от которого выполняется скрипт.

Существование каталога и файлов проверяется: каталог создаётся только если его нет, файлы создаются, если их ещё нет (затем перезаписываются актуальными данными через `>`).

Полный текст скрипта `/usr/local/bin/myscript.sh`:

```bash
#!/bin/bash
# Домашний каталог пользователя, от которого запущен скрипт.
# Если HOME не задан (системный сервис от root без User=).
USER_HOME="${HOME:-/root}"
TARGET_DIR="${USER_HOME}/my_folder"

# Проверка каталога
[ -d "$TARGET_DIR" ] || mkdir -p "$TARGET_DIR"

# Проверка файлов
for n in 1 2 3 4; do
    [ -f "$TARGET_DIR/$n" ] || touch "$TARGET_DIR/$n"
done

date > "$TARGET_DIR/1"
uname -r > "$TARGET_DIR/2"
hostname > "$TARGET_DIR/3"
ls -la "$USER_HOME" > "$TARGET_DIR/4"
exit 0
```

`date` - выводит текущую дату и время на сервере.

`uname -r` - с флагом `-r` (от release) выводит версию ядра.

`hostname` - выводит сетевое имя хоста.

Команды для создания файла и выдачи прав на исполнение:

```bash
sudo bash -c 'cat > /usr/local/bin/myscript.sh' << 'EOF'
#!/bin/bash
USER_HOME="${HOME:-/root}"
TARGET_DIR="${USER_HOME}/my_folder"

# Проверка каталога
[ -d "$TARGET_DIR" ] || mkdir -p "$TARGET_DIR"

# Проверка файлов
for n in 1 2 3 4; do
    [ -f "$TARGET_DIR/$n" ] || touch "$TARGET_DIR/$n"
done

date > "$TARGET_DIR/1"
uname -r > "$TARGET_DIR/2"
hostname > "$TARGET_DIR/3"
ls -la "$USER_HOME" > "$TARGET_DIR/4"
exit 0
EOF
sudo chmod +x /usr/local/bin/myscript.sh
```

![alt text](image-13.png)

Команда `bash -c 'cat > файл' << 'EOF'` записывает весь текст между `EOF` в файл при помощи `sudo` через оболочку `bash` (иначе `>` не сработает), а `chmod +x` добавляет право на исполнение, чтобы систему можно было запустить файл как программу.

Подтверждение создания скрипта:

```bash
cat /usr/local/bin/myscript.sh
```

![alt text](image-14.png)

## 2) Создайте systemd service, который запускает этот скрипт. Проверьте его работу.

Сервис, который запускает скрипт:

```ini
[Unit]
Description=My Script Service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/myscript.sh

[Install]
WantedBy=multi-user.target
```

`Description` - описание сервиса, отображается в `systemctl status`.

`Type` - тип процесса (у нас `oneshot` - значит он выполнится 1 раз и завершит свою работу, после его можно будет запустить при помощи `systemctl start myscript.service` или таймера).

`ExecStart` - команда, которая выполняется при старте (в нашем случае запускается `myscript.sh`).

`WantedBy` - подвязывает наш сервис к цели при включении (в данном случае привязка идёт к `multi-user.target` (от всех пользователей), то есть запуск в режиме командной строки).

Создание файла, запуск и проверка:

```bash
sudo bash -c 'cat > /etc/systemd/system/myscript.service' << 'EOF'
[Unit]
Description=My Script Service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/myscript.sh

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl start myscript.service
sudo systemctl status myscript.service
```

![alt text](image-15.png)

`systemctl daemon-reload` - обновление файлов конфигураций юнитов (нужен для того, чтобы система перечитала все файлы конфигурации юнитов, так как она не делает этого автоматически).

`systemctl start myscript.service` - запуск сервиса (у нас `myscript.service`).

`systemctl status myscript.service` - проверка состояния службы (проверяем `myscript.service`).

Подтверждение создания сервиса:

```bash
cat /etc/systemd/system/myscript.service
```

![alt text](image-16.png)

Проверка создания файлов:

```bash
ls -la /root/my_folder/
cat /root/my_folder/1
cat /root/my_folder/2
cat /root/my_folder/3
cat /root/my_folder/4
```

![alt text](image-17.png)

![alt text](image-18.png)

На скриншоте видно, что все файлы создались.

Сервис запускает `systemd` от root, потому что в unit-файле нет параметра `User`.

## 3) Создайте timer, который запускает этот service каждые 5 минут.

Таймер, который запускает сервис:

```ini
[Unit]
Description=Run myscript.service every 5 minutes

[Timer]
OnActiveSec=1min
OnUnitActiveSec=5min
Unit=myscript.service

[Install]
WantedBy=timers.target
```

`Description` - описание сервиса, отображается в `systemctl status`

`OnActiveSec` - параметр первого запуска (сервис запускается через минуту, после активации таймера в первый раз, а потом раз в параметр `OnUnitActiveSec`).

`OnUnitActiveSec` - параметр запуска сервиса с периодом (в нашем случае 5 минут).

`Unit` - указывает какую службу нужно запустить.

`WantedBy` - подвязывает наш сервис к цели при включении (в данном случае привязка идёт к `timers.target`, то есть к списку таймеров, которые включаются после загрузки системы).

Команды для создания файла, запуска и включения таймера:
```bash
sudo bash -c 'cat > /etc/systemd/system/myscript.timer' << 'EOF'
[Unit]
Description=Run myscript.service every 5 minutes

[Timer]
OnActiveSec=1min
OnUnitActiveSec=5min
Unit=myscript.service

[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now myscript.timer
```

![alt text](image-19.png)

`systemctl enable --now myscript.timer` - аналог enable и start.

Проверка таймера:

```bash
systemctl list-timers --all | grep myscript
systemctl status myscript.timer
```

![alt text](image-20.png)

Подтверждение работы таймера:

```bash
journalctl -u myscript.service --since "-10min" --no-pager
ls -l --time-style=full-iso /root/my_folder/
```

![alt text](image-21.png)

`journalctl -u myscript.service --since "-10min" --no-pager` - выводит записи системного журнала, относящиеся только к `myscript.service` за последние 10 минут без постраничного просмотра `--no-pager`.

`--time-style=full-iso` - флаг вывода времени в формате ISO 8601 с точностью до наносекунд.

## 4) От какого пользователя по умолчанию выполняются системные units?

По умолчанию системные unit'ы выполняются от имени пользователя `root` (`UID 0`).

Вывод параметра `User` сервиса `myscript.service`:

```bash
systemctl show -p User myscript.service
ls -la /root/my_folder/
```

![alt text](image-22.png)

`show -p User` - показывает только параметр `User` (`User=` означает `root`).

Скрипт создал каталог `my_folder` с файлами в `/root`, а владелец этих файлов - `root`.

## 5) Создайте отдельного пользователя для выполнения вашего скрипта.

Создаём пользователя `scriptuser` с домашним каталогом и оболочкой bash:

```bash
sudo useradd -m -s /bin/bash scriptuser
sudo ls -la /home/scriptuser/
id scriptuser
```

![alt text](image-23.png)

`-m` - флаг создания домашнего каталога.

`-s название оболочки` - флаг выбора оболочки (в нашем случае `bash`).

## 6) Дополните unit так, чтобы скрипт выполнялся от созданного пользователя.

В секцию `[Service]` добавлены параметры `User` и `Group`.

Обновлённый сервис:

```ini
[Unit]
Description=My Script Service

[Service]
Type=oneshot
User=scriptuser
Group=scriptuser
ExecStart=/usr/local/bin/myscript.sh

[Install]
WantedBy=multi-user.target
```

`User` - указывает, от имени какого пользователя запускать сервис.

`Group` - указывает, от имени какой группы запускать сервис.

Команды для перезаписи сервиса:

```bash
sudo bash -c 'cat > /etc/systemd/system/myscript.service' << 'EOF'
[Unit]
Description=My Script Service

[Service]
Type=oneshot
User=scriptuser
Group=scriptuser
ExecStart=/usr/local/bin/myscript.sh

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl start myscript.service
sudo systemctl status myscript.service
sudo ls -la /home/scriptuser/my_folder/
```

![alt text](image-24.png)

![alt text](image-25.png)

Теперь файлы создались в `/home/scriptuser/my_folder/`, а их владелец - `scriptuser`.

## 7) Дополните скрипт так, чтобы он независимо от текущего каталога выполнял работу в домашнем каталоге пользователя, от которого запущен.

Скрипт использует только абсолютные пути и переменную `HOME` (а при её отсутствии - домашний каталог `/root`), поэтому результат не зависит от того, из какого каталога он запущен и от какого пользователя. Для сервиса с `User=scriptuser` systemd сам выставляет `HOME=/home/scriptuser`.

Проверка при помощи запуска от имени `scriptuser` из каталога `/root`:

```bash
cd /root
sudo su - scriptuser -c "/usr/local/bin/myscript.sh"
sudo ls -la /home/scriptuser/my_folder/
```

![alt text](image-26.png)

`su - имя пользователя` - позволяет поменять пользователя не завершая текущую сессию (в нашем случае на `scriptuser`).

## 8) Определите PID процесса во время выполнения, если он успевает существовать достаточно долго.

Скрипт выполняется мгновенно, поэтому добавляем в него паузу `sleep 30` перед `exit 0`:

```bash
sudo sed -i '/^exit 0/i sleep 30' /usr/local/bin/myscript.sh
cat /usr/local/bin/myscript.sh
```

![alt text](image-27.png)

`sed` - потоковый редактор текста.

`-i` - флаг перезаписи исходного файла.

`^exit 0` - поиск строки которая начинается на `exit 0` (`^` - начало строки).

`i` - команда вставки (`insert`).

`sleep 30` - команда ничего не делать 30 секунд.

Так как сервис имеет тип `oneshot`, обычный `systemctl start` блокирует терминал до завершения скрипта. Поэтому сервис запущен с `--no-block`, и PID определён, пока процесс ещё выполняется:

```bash
sudo systemctl start --no-block myscript.service
sudo systemctl show -p MainPID myscript.service
sudo systemctl status myscript.service
pgrep -af myscript.sh
```

![alt text](image-28.png)

`--no-block` - флаг возврата управления над консолью.

`pgrep` - команда для поиска процессов по имени или другим атрибутам.

`-a` - флаг вывода всех аргументов, с которыми процесс был запущен, а не только `PID`.

`-f` - флаг поиска по аргументам, а не только по имени исполняемого файла.

На скриншоте видно, что `MainPID=25351`.

Удаление паузы:

```bash
sudo sed -i '/^sleep 30$/d' /usr/local/bin/myscript.sh
cat /usr/local/bin/myscript.sh
```

![alt text](image-29.png)

`^sleep 30$` - находит строку целиком (`^` - начало строки, `$` - конец строки).

`d` - команда удаления (`delete`).

## 9) Найдите в journal записи о запуске service.

```bash
journalctl -u myscript.service -n 20 --no-pager
```

![alt text](image-30.png)

`-n количество` - флаг вывода последних строк логов (у нас 20).

## 10) Намеренно внесите ошибку в скрипт или unit, добейтесь состояния `failed`, определите причину через `systemctl` и `journalctl`, затем исправьте.

Вносим ошибку в скрипт:

```bash
sudo bash -c 'cat > /usr/local/bin/myscript.sh' << 'EOF'
#!/bin/bash
USER_HOME="${HOME:-/root"
TARGET_DIR="${USER_HOME}/my_folder"

# Проверка каталога
[ -d "$TARGET_DIR" ] || mkdir -p "$TARGET_DIR"

# Проверка файлов
for n in 1 2 3 4; do
    [ -f "$TARGET_DIR/$n" ] || touch "$TARGET_DIR/$n"
done

date > "$TARGET_DIR/1"
uname -r > "$TARGET_DIR/2"
hostname > "$TARGET_DIR/3"
ls -la "$USER_HOME" > "$TARGET_DIR/4"
exit 0
EOF
sudo chmod +x /usr/local/bin/myscript.sh
```

![alt text](image-31.png)

В строке `USER_HOME="${HOME:-/root"` удалена закрывающая фигурная скобка. Это вызовет ошибку, так как `bash` не сможет понять команду.

Запуск скрипта:
```bash
sudo systemctl start myscript.service
sudo systemctl status myscript.service
```

![alt text](image-32.png)

Определение причины через `journal`:

```bash
journalctl -u myscript.service -n 15 --no-pager
```

![alt text](image-33.png)

На скриншоте видно код ошибки - 2, то есть `INVALIDARGUMENT`.

Чиним скрипт:

```bash
sudo bash -c 'cat > /usr/local/bin/myscript.sh' << 'EOF'
#!/bin/bash
USER_HOME="${HOME:-/root}"
TARGET_DIR="${USER_HOME}/my_folder"

# Проверка каталога
[ -d "$TARGET_DIR" ] || mkdir -p "$TARGET_DIR"

# Проверка файлов
for n in 1 2 3 4; do
    [ -f "$TARGET_DIR/$n" ] || touch "$TARGET_DIR/$n"
done

date > "$TARGET_DIR/1"
uname -r > "$TARGET_DIR/2"
hostname > "$TARGET_DIR/3"
ls -la "$USER_HOME" > "$TARGET_DIR/4"
exit 0
EOF
sudo chmod +x /usr/local/bin/myscript.sh
sudo systemctl reset-failed myscript.service
sudo systemctl start myscript.service
sudo systemctl status myscript.service
```

![alt text](image-34.png)

![alt text](image-35.png)

`sudo systemctl reset-failed myscript.service` - сбрасывает для указанного сервиса (у нас `myscript.service`) флаг ошибки, очищает счётчик неудачных запусков и возвращает сервис в нейтральное состояние.

Дополнительно проверяем результат:

```bash
sudo ls -l --time-style=full-iso /home/scriptuser/my_folder/
```

![alt text](image-36.png)

`--time-style=full-iso` - флаг вывода времени с точностью до наносекунд.