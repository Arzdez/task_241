# Юниты

## 1) Что такое systemd unit?

Systemd unit - это часть конфигурации в systemd. Это файл (`.service`, `.timer`, `.socket`, `.mount`, `.target` и т.д.), который описывает, что systemd будет запускать, монтировать или отслеживать и как ему это делать. Unit состоит из секций `[Unit]`, специфичной секции (`[Service]`, `[Timer]` и т.п.) и `[Install]`. Systemd управляет юнитами, а именно: запуском, остановкой, перезапуском и автозагрузкой.

Выведем список всех unit-файлов типа .timer:

```bash
systemctl list-unit-files --type=timer
```

![alt text](image.png)

`systemctl` - основная утилита для управления системой инициализации systemd и сервисами.

`list-unit-files` - показывает все установленные файлы юнитов на диске, независимо от того, запущены они сейчас или нет. Это отличает её от list-units, которая показывает только загруженные в память и активные юниты.

`--type=timer` - флаг типа `.timer`.

Для работы выбраем unit `fstrim.timer` (таймер периодической очистки неиспользуемых блоков файловых систем).

В виртуальной машине таймер изначально выключен (disabled). Когда включен, он активирует `fstrim.service`, который выполняет команду `/usr/sbin/fstrim --fstab --verbose --quiet` с некоторой периодичностью (по умолчанию раз в неделю).

Команда `fstrim` из-за ключа `--fstab` сервис обрабатывает только файловые системы из `/etc/fstab`.

## 2) Проверьте статус любого systemd unit. Какую информацию выводит эта команда?

```bash
systemctl status fstrim.timer
```

![alt text](image-1.png)

`status` - выводит состояние сервиса (в данном случае `fstrim.timer`).

На скриншоте видно, что таймер выключен.

Команда выводит:
* Unit - имя и описание (`fstrim.timer - Discard unused filesystem blocks once a week`);
* Loaded - путь к unit-файлу, статус автозагрузки (`enabled` / `disabled` / `static`) и preset;
* Active - текущее состояние. У работающего таймера  `active (waiting)`: он активен и ждёт момента срабатывания (не `running`, потому что сам работу не выполняет);
* Trigger - когда таймер сработает в следующий раз;
* Triggers - какой unit он запускает (`fstrim.service`);
* последние строки журнала (journal) по этому unit.

`Loaded: disabled` (без автозагрузки), `Active: inactive (dead)` (выключен).

## 3) Остановите выбранный сервис.

Сначала запустим, поставим автозагрузку и проверим состояние процесса:

```bash
sudo systemctl start fstrim.timer
sudo systemctl enable fstrim.timer
systemctl status fstrim.timer
```

![alt text](image-2.png)

Запустить и установить автозагрузку ещё можно при помощи одной команды `sudo systemctl enable --now fstrim.timer` (`--now` - аналог `start`).

`start` - запускает сервис (у нас `fstrim.timer`).

`enable` - включает автозагрузку сервиса (в нашем случае `fstrim.timer`).

Теперь сервис запущен, можно выключать.

Выключаем:

```bash
sudo systemctl stop fstrim.timer
systemctl status fstrim.timer
```

![alt text](image-3.png)

`stop` - завершает процесс.

По скриншоту видно, что процесс завершился. Но `stop` не выключает автозагрузку.

## 4) Запустите его снова.

```bash
sudo systemctl start fstrim.timer
systemctl is-active fstrim.timer
systemctl status fstrim.timer
```

![alt text](image-4.png)

`is-active` - проверка запущен ли юнит.

На скриншоте видно, что таймер опять запущен.

## 5) Уберите сервис из автозагрузки.

```bash
sudo systemctl disable fstrim.timer
systemctl is-enabled fstrim.timer
systemctl status fstrim.timer
```

![alt text](image-5.png)

`disable` - выключение автозагрузки (для `fstrim.timer`).

`is-enabled` - проверка, включена ли автозагрузка (в нашем случае проверяем `fstrim.timer`).

На скриншоте видно, что автозагрузка была выключена.

`disable` удаляет символическую ссылку из `timers.target.wants/`, но не останавливает таймер. Он остаётся `active (waiting)` до перезагрузки.

## 6) Верните его в автозагрузку.

```bash
sudo systemctl enable fstrim.timer
systemctl is-enabled fstrim.timer
systemctl status fstrim.timer
```

![alt text](image-6.png)

## 7) Чем отличаются состояния `active`, `enabled`, `disabled`, `failed`?

В systemd есть 2 независимых состояния юнита:

1) Текущее состояние (Active) - работает ли юнит прямо сейчас.

2) Состояние автозагрузки (Loaded / UnitFileState) - запустится ли он сам при загрузке системы.

### active

Юнит запущен прямо сейчас. Для сервисов это обычно `active (running)`, для таймеров `active (waiting)`. Если юнит завершился успешно, он станет `inactive (dead)`, если с ошибкой - `failed`.

### inactive

Противоположность active. Юнит не запущен.

### enabled

Юнит включён в автозагрузку. Есть символическая ссылка (для таймеров в `timers.target.wants/`), и при загрузке системы systemd запустит его сам. `enabled` не гарантирует, что юнит работает сейчас.

### disabled

Юнит выключен из автозагрузки. Ссылки нет, сам при старте не запустится. Но вручную его запустить можно, поэтому `disabled` + `active` - нормальная ситуация.

### failed

Юнит завершился с ошибкой. Ненулевой код выхода, завершение по сигналу, таймаут запуска и т.п. Это про текущее состояние, а не про автозагрузку, поэтому `failed` бывает и у `enabled`, и у `disabled` юнитов.

Чтобы не ломать настоящие службы, создадим временный таймер, который запускает заведомо падающую команду:

```bash
sudo systemd-run --on-active=5s --unit=demo-fail /bin/false
systemctl list-timers demo-fail.timer
systemctl status demo-fail.service
systemctl --failed
```

![alt text](image-7.png)

![alt text](image-8.png)

`systemd-run` - утилита, которая создаёт временный юнит в systemd и запускает его, без создания файлов в /etc/systemd/system.

`--on-active=5s` - создаёт таймер, который сработает через 5 секунд.

`--unit=demo-fail` - задаёт имя юнита (в нашем случае `demo-fail`).

`/bin/false` - команда всегда выдаёт код возврата 1.

`systemctl list-timers название таймера` - показывает состояние конкретного таймера (demo-fail.timer).

`--failed` - выводит список всех юнитов в состоянии `failed` в системе. 

Уборка после примера:
```bash
sudo systemctl reset-failed demo-fail.service
systemctl --failed
```

![alt text](image-9.png)

`reset-failed` - Сбрасывает флаг failed у сервиса, стирает запись об ошибке, обнуляет счётчики лимитов запуска.

### Разница между текущим состоянием и автозапуском

`active`/`inactive`/`failed` отвечают на вопрос: "что с юнитом сейчас", а `enabled`/`disabled` - "что будет при следующей загрузке". Эти настройки независимы: `stop` не снимает автозапуск, `disable` не останавливает работающий юнит.

## 8) Что такое systemd timers?

Systemd timer - это юнит типа `.timer`. Он сам не выполняет работу, а служит расписанием: в нужный момент запускает привязанный `.service`.

Чем удобен:
* работает по календарю (`OnCalendar=weekly`) и по монотонному времени (`OnBootSec=`, `OnUnitActiveSec=`);
* понимает зависимости (задача запустится, только если нужные юниты уже поднялись);
* логи попадают в `journald` (`journalctl -u fstrim.service`);
* поддерживают рандомизацию (`RandomizedDelaySec`), чтобы задачи не стартовали все одновременно;
* умеют catch-up. При `Persistent=true`, если система была выключена в момент срабатывания, задача запустится сразу после включения.

В [Timer] параметр Unit= задаёт запускаемый сервис, а если его нет, берётся сервис с тем же именем (`fstrim.timer` - `fstrim.service`).

## 9) Найдите хотя бы один существующий timer в системе и определите, какой unit он запускает.

Список всех таймеров:
```bash
systemctl list-timers --all
```

![alt text](image-10.png)

`list-timers` - показывает только активные (загруженные в память и запланированные) таймеры. 

`--all` - флаг показа всех таймеров.

Ещё аналог этой команде есть в пункте 1.

Выбранный таймер и юнит, который он запускает:

```bash
systemctl cat fstrim.timer
systemctl show fstrim.timer -p Unit
```

![alt text](image-11.png)

`cat название` - показывает содержимое unit-файла (в данном случае `fstrim.timer`).

`show название -p Unit` - выводит юнит, который таймер запускает (в нашем случае `fstrim.service`).

Можно также:

```bash
systemctl status fstrim.timer
```

![alt text](image-12.png)