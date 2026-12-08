#  Юниты systemd

## 1. Что такое systemd unit?

Systemd unit - это объект конфигурации systemd, который описывает системный ресурс или действие, которым управляет система.

Основные типы:
- `.service` - службы и процессы;
- `.timer` - запуск задач по расписанию;
- `.socket` - сокеты для активации служб;
- `.mount` - точки монтирования файловых систем;
- `.target` - группы юнитов, объединённые общей целью.

## 2. Проверка состояния выбранного unit

Выбранный сервис: `crond.service` (Vixie Cron Daemon).

Команда:

```bash
systemctl status crond.service --no-pager
```

Вывод до изменений:

```text
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-06 13:57:50 UTC
   Main PID: 660 (crond)
      Tasks: 1
     Memory: 448K
        CPU: 33ms
```

Команда `systemctl status` показывает:
- загружен ли unit;
- состояние службы;
- настройку автозагрузки;
- PID главного процесса;
- количество задач и использование ресурсов;
- время запуска и последние записи журнала.

## 3. Остановка сервиса

Команда:

```bash
sudo systemctl stop crond.service
```

Проверка:

```bash
systemctl is-active crond.service
```

Результат:

```text
inactive
```

Сервис успешно остановлен.

## 4. Повторный запуск сервиса

Команда:

```bash
sudo systemctl start crond.service
```

Проверка:

```bash
systemctl is-active crond.service
```

Результат:

```text
active
```

Сервис снова работает.

## 5. Отключение автозагрузки

Команда:

```bash
sudo systemctl disable crond.service
```

Результат:

```text
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
```

Проверка:

```bash
systemctl is-enabled crond.service
```

Результат:

```text
disabled
```

Автоматический запуск сервиса при загрузке системы отключён.

## 6. Повторное включение автозагрузки

Команда:

```bash
sudo systemctl enable crond.service
```

Результат:

```text
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
```

Проверка:

```bash
systemctl is-enabled crond.service
```

Результат:

```text
enabled
```

Автозагрузка успешно восстановлена.

## 7. Различия состояний systemd

| Состояние | Значение |
|---|---|
| `active` | Сервис в данный момент работает |
| `enabled` | Сервис включён в автозагрузку |
| `disabled` | Сервис исключён из автозагрузки |
| `failed` | Сервис завершился с ошибкой |

`active` и `enabled` описывают разные характеристики. Сервис может быть активным, но отключённым от автозагрузки. Также сервис может быть включён в автозагрузку, но в данный момент не работать.

Состояние `failed` означает, что при запуске или работе службы произошла ошибка.

В списке служб системы также обнаружен `mdmonitor.service` со статусом `failed`.

## 8. Что такое systemd timers?

Systemd timers - это юниты, предназначенные для запуска других юнитов по расписанию или через определённые интервалы времени.

Они могут использоваться для:
- регулярного обслуживания системы;
- очистки временных файлов;
- выполнения резервного копирования;
- периодического запуска скриптов.

Таймер обычно связан с одноимённым или явно указанным `.service`-юнитом.

## 9. Список доступных timers

Команда:

```bash
systemctl list-timers --all --no-pager
```

Результат:

```text
NEXT          LEFT LAST             PASSED UNIT           ACTIVATES
Mon 2026-12-…  23h Sun 2026-12-… 59min ago systemd-tmpfi… systemd-tmpfi…

1 timers listed.
```

Для получения полных имён выполнена команда:

```bash
systemctl list-timers --all --no-pager --full
```

Результат:

```text
NEXT                        LEFT LAST                           PASSED UNIT                         ACTIVATES
Mon 2026-12-07 14:13:22 UTC  23h Sun 2026-12-06 14:13:22 UTC 59min ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

1 timers listed.
```

Найденный таймер:

- Имя: `systemd-tmpfiles-clean.timer`
- Запускаемый unit: `systemd-tmpfiles-clean.service`
- Назначение: ежедневная очистка временных каталогов.
- Следующий запуск: 7 декабря 2026 года, 14:13:22 UTC.

Дополнительно проверен статус таймера:

```bash
systemctl status systemd-tmpfiles-clean.timer --no-pager
```

Результат:

```text
● systemd-tmpfiles-clean.timer - Daily Cleanup of Temporary Directories
     Loaded: loaded (/usr/lib/systemd/system/systemd-tmpfiles-clean.timer; static)
     Active: active (waiting)
    Trigger: Mon 2026-12-07 14:13:22 UTC; 23h left
   Triggers: ● systemd-tmpfiles-clean.service
```

Таймер находится в состоянии `active (waiting)` и ожидает следующего запуска.

## 10. Разница между текущим состоянием и автозагрузкой

Текущее состояние (`active`, `inactive`, `failed`) показывает, что происходит со службой прямо сейчас.

Настройка автозагрузки (`enabled`, `disabled`) определяет, будет ли служба автоматически запускаться при загрузке системы.

Для изменения этих характеристик используются разные команды:

- `systemctl start` и `systemctl stop` - управление текущей работой службы.
- `systemctl enable` и `systemctl disable` - управление автозагрузкой.

