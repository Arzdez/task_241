# Пишем юниты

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

## Критерий приёмки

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

# Пишем юниты

## 1. Создание скрипта

Для создания скрипта использовалась команда:

```bash
nano system_info.sh
```

Скрипт создаёт каталог `system_info` и четыре файла:

- `1` — текущая дата;
- `2` — версия ядра Linux;
- `3` — имя компьютера;
- `4` — список файлов домашнего каталога пользователя.

Перед созданием каталога и файлов проверяется их существование.
При повторном запуске содержимое файлов обновляется.

Предоставим скрипту права на выполнение:

```bash
chmod +x system_info.sh
```

Запустим скрипт:

```bash
./system_info.sh
```

Проверим результат:

```bash
ls -l system_info
cat system_info/{1,2,3,4}
```

<img width="604" height="675" alt="image" src="https://github.com/user-attachments/assets/48292d95-3703-409e-afb9-2c453a016232" />

В результате выполнения скрипта был создан каталог
`system_info` с четырьмя файлами.

Все файлы содержат необходимые данные.
В терминале появилось сообщение «Данные успешно записаны»,
что подтверждает успешное выполнение скрипта.

## 2. Создание systemd service

Скопируем созданный скрипт в системный каталог:

```bash
sudo install -m 755 system_info.sh /usr/local/bin/system_info.sh
```

Создадим файл service unit:

```bash
sudo nano /etc/systemd/system/system-info.service
```

Содержимое service unit:

```ini
[Unit]
Description=System information collection

[Service]
Type=oneshot
WorkingDirectory=/root
Environment=HOME=/root
ExecStart=/usr/local/bin/system_info.sh
```

Назначение параметров:

- `Description` — описание сервиса.
- `Type=oneshot` — однократное выполнение скрипта.
- `WorkingDirectory` — рабочий каталог.
- `Environment` — установка переменной окружения.
- `ExecStart` — путь к запускаемому скрипту.

Обновим конфигурацию systemd:

```bash
sudo systemctl daemon-reload
```

Запустим сервис:

```bash
sudo systemctl start system-info.service
```

Проверим его состояние:

```bash
systemctl status system-info.service --no-pager
```

Сервис успешно выполнил скрипт.

Проверим наличие созданных файлов:

```bash
sudo ls -l /root/system_info
```
<img width="728" height="477" alt="image" src="https://github.com/user-attachments/assets/88ab6f28-bdcc-4f69-a75a-67ac182de62d" />

В результате были созданы четыре файла: `1`, `2`, `3`, `4`.

Состояние `inactive (dead)` является нормальным для сервиса
типа `oneshot` после успешного завершения работы.

Таким образом, созданный systemd service успешно запускает
скрипт и выполняет запись данных в файлы.

## 3. Создание systemd timer

Создадим таймер для автоматического запуска сервиса
каждые 5 минут:

```bash
sudo nano /etc/systemd/system/system-info.timer
```

Содержимое timer unit:

```ini
[Unit]
Description=Run system-info every 5 minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=5min
Unit=system-info.service

[Install]
WantedBy=timers.target
```

Назначение параметров:

- `OnBootSec=5min` — запуск через 5 минут после загрузки системы.
- `OnUnitActiveSec=5min` — повторный запуск каждые 5 минут.
- `Unit` — запускаемый сервис.
- `WantedBy` — подключение таймера к автозагрузке.

Обновим конфигурацию systemd:

```bash
sudo systemctl daemon-reload
```

Включим автозагрузку и запустим таймер:

```bash
sudo systemctl enable --now system-info.timer
```

Проверим состояние таймера:

```bash
systemctl status system-info.timer --no-pager
```

Проверим расписание запуска:

```bash
systemctl list-timers --all --no-pager system-info.timer
```
<img width="721" height="411" alt="image" src="https://github.com/user-attachments/assets/20fdf518-cb3c-4f3e-885c-34dd9d2190e5" />


В результате проверки установлено, что таймер
`system-info.timer` находится в состоянии `active (waiting)`.

Автозагрузка включена (`enabled`).

Таймер настроен на запуск сервиса `system-info.service`
каждые 5 минут.

## 4. Пользователь по умолчанию для системных units

По умолчанию системные сервисы systemd выполняются
от имени пользователя `root`, если в секции `[Service]`
не указан другой пользователь.

Для запуска сервиса от имени другого пользователя
используется параметр `User=`.

Запуск сервисов от отдельного пользователя повышает
безопасность системы, ограничивая права доступа.

## 5. Создание отдельного пользователя

Для выполнения скрипта создадим отдельного пользователя
`scriptuser`:

```bash
sudo useradd -m -s /usr/sbin/nologin scriptuser
```

Назначение параметров:

- `-m` — создание домашнего каталога пользователя.
- `-s /usr/sbin/nologin` — запрет интерактивного входа в систему.

Проверим наличие созданного пользователя:

```bash
id scriptuser
```

Проверим его домашний каталог:

```bash
ls -ld /home/scriptuser
```

<img width="1454" height="250" alt="image" src="https://github.com/user-attachments/assets/ca37f0ce-1a61-4308-8475-6901badc19d5" />

В результате был создан пользователь `scriptuser`
с идентификатором UID 1001 и домашним каталогом
`/home/scriptuser`.

Проверка подтвердила успешное создание пользователя
и его домашнего каталога.

## 6. Запуск скрипта от отдельного пользователя

Изменим конфигурацию service unit:

```bash
sudo nano /etc/systemd/system/system-info.service
```

Содержимое обновлённого юнита:

```ini
[Unit]
Description=System information collection

[Service]
Type=oneshot
User=scriptuser
WorkingDirectory=/home/scriptuser
Environment=HOME=/home/scriptuser
ExecStart=/usr/local/bin/system_info.sh
```

Параметр `User=scriptuser` определяет пользователя,
от имени которого выполняется скрипт.

Также изменены рабочий каталог и переменная окружения HOME.

Обновим конфигурацию и запустим сервис:

```bash
sudo systemctl daemon-reload
sudo systemctl start system-info.service
```

Проверим результат:

```bash
systemctl status system-info.service --no-pager
sudo ls -l /home/scriptuser/system_info
```


<img width="725" height="462" alt="image" src="https://github.com/user-attachments/assets/95dde19d-5932-46ed-a515-091b4eebaad8" />
В результате выполнения сервиса были созданы четыре файла
в каталоге `/home/scriptuser/system_info`.

Владельцем всех файлов является пользователь `scriptuser`.

Код `status=0/SUCCESS` подтверждает успешное выполнение
скрипта от имени созданного пользователя.

## 7. Выполнение скрипта в домашнем каталоге пользователя

Откроем скрипт для редактирования:

```bash
sudo nano /usr/local/bin/system_info.sh
```

Изменим переменную рабочего каталога:

```bash
DIR="$HOME/system_info"
```

Переменная `$HOME` содержит путь к домашнему каталогу
пользователя, от имени которого выполняется скрипт
(при корректно заданном окружении).

Проверим работу скрипта из другого каталога:

```bash
cd /tmp
sudo -u scriptuser -H /usr/local/bin/system_info.sh
```

Проверим наличие файлов:

```bash
sudo ls -l /home/scriptuser/system_info
```

Теперь скрипт записывает данные в домашний каталог
пользователя независимо от текущего рабочего каталога.
<img width="669" height="231" alt="image" src="https://github.com/user-attachments/assets/deb58d34-432b-49fc-9e5b-1b2eba0351de" />

В результате проверки скрипт успешно выполнен из каталога
`/tmp`.

Все четыре файла находятся в домашнем каталоге
пользователя `scriptuser`.

Это подтверждает, что работа скрипта не зависит
от текущего рабочего каталога.

## 8. Определение PID процесса

PID — уникальный идентификатор процесса в операционной системе.

Поскольку скрипт выполняется быстро, временно добавим
в конец скрипта задержку:

```bash
sleep 30
```

Запустим сервис в неблокирующем режиме:

```bash
sudo systemctl start --no-block system-info.service
```

Определим PID основного процесса:

```bash
systemctl show system-info.service -p MainPID
```

Проверим состояние сервиса:

```bash
systemctl status system-info.service --no-pager
```
<img width="720" height="446" alt="image" src="https://github.com/user-attachments/assets/180037e0-6f7a-4f70-b508-ae198d2adc18" />

Результат:

- `MainPID=19898` — PID основного процесса.
- `19905` — PID дочернего процесса `sleep`.
- `activating (start)` — сервис находится в процессе выполнения.

Таким образом, PID процесса был успешно определён
во время выполнения скрипта.

После проверки необходимо удалить временную задержку `sleep 30`.

## 9. Просмотр записей в journal

Для просмотра журнала сервиса используется команда:

```bash
sudo journalctl -u system-info.service -n 20 --no-pager
```
<img width="726" height="683" alt="image" src="https://github.com/user-attachments/assets/ef77d1bf-f199-41d2-a1c9-e44c260d48d4" />

Назначение параметров:

- `-u` — выбор конкретного юнита.
- `-n 20` — вывод последних 20 записей.
- `--no-pager` — вывод без режима постраничного просмотра.

В журнале можно увидеть время запуска сервиса,
сообщения скрипта и результаты его выполнения.

Команда `journalctl` позволяет контролировать работу
сервиса и диагностировать возникающие ошибки.

## 10. Создание ошибки, диагностика и исправление

Временно остановим таймер:

```bash
sudo systemctl stop system-info.timer
```

Откроем скрипт:

```bash
sudo nano /usr/local/bin/system_info.sh
```

Для намеренного создания ошибки добавим строки:

```bash
echo "Тестовая ошибка" >&2
exit 1
```

Запустим сервис:

```bash
sudo systemctl start system-info.service
```

Проверим его состояние:

```bash
systemctl status system-info.service --no-pager -l
```
<img width="727" height="490" alt="image" src="https://github.com/user-attachments/assets/2303ff84-66c7-40de-ba03-90d3dbf1c342" />

Для определения причины ошибки просмотрим журнал:

```bash
sudo journalctl -u system-info.service -n 15 --no-pager
```
<img width="730" height="541" alt="image" src="https://github.com/user-attachments/assets/1c1e1e7e-b4b2-4585-ac6d-f290b20bb612" />

В результате получены сообщения:

- `Тестовая ошибка` — сообщение об ошибке.
- `status=1/FAILURE` — завершение с ошибкой.
- `Failed with result 'exit-code'` — причина состояния failed.

Для исправления ошибки удалим добавленные строки из скрипта.

Сбросим состояние ошибки и повторно запустим сервис:

```bash
sudo systemctl reset-failed system-info.service
sudo systemctl start system-info.service
systemctl status system-info.service --no-pager -l
```
<img width="728" height="395" alt="image" src="https://github.com/user-attachments/assets/88e2ff13-fb8b-43a9-8770-e10a6cbede12" />

Результат: `status=0/SUCCESS`.

Восстановим работу таймера:

```bash
sudo systemctl start system-info.timer
systemctl status system-info.timer --no-pager
```
<img width="732" height="234" alt="image" src="https://github.com/user-attachments/assets/74db7fbe-b585-486f-a311-d53f6b2782d9" />

Таймер находится в состоянии `active (waiting)`,
автозагрузка включена (`enabled`).

Таким образом, ошибка была успешно обнаружена и исправлена.
Работа сервиса и таймера восстановлена.



