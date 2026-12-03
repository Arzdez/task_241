# Systemd 1. Службы и таймеры

**Unit** — объект, которым управляет systemd, например служба, таймер, сокет или точка монтирования. Для опыта используется собственный `lab241-state-demo.service`. Он безопасен для VM: не изменяет настройки сети и не управляет доступом по SSH.

`systemctl status` показывает описание unit, откуда загружена конфигурация, состояние процесса, настройку автозапуска, PID (если есть), код выхода и последние записи журнала. В [скрипте проверки](taks1_sol_assets/run.sh) записаны полные команды и проверяемые переходы:

| Действие | Состояние |
|---|---|
| `systemctl enable --now lab241-state-demo.service` | `active` и `enabled` |
| `systemctl stop lab241-state-demo.service` | `inactive`; автозапуск сам по себе не меняется |
| `systemctl start lab241-state-demo.service` | снова `active` |
| `systemctl disable lab241-state-demo.service` | `disabled`, текущая служба остаётся `active` |
| `systemctl enable lab241-state-demo.service` | снова `enabled` |
| Запуск с контролируемым файлом-маркером ошибки | `failed` |
| Удаление маркера, `reset-failed`, повторный запуск | снова `active` |

`active` и `failed` относятся к текущему состоянию unit или последней попытке его запуска; `enabled` и `disabled` показывают наличие настройки автозапуска. `enable` не запускает unit без `--now`, а `disable` не останавливает уже работающий unit без `--now`.

Таймер — unit, который запускает связанный unit по календарю или через заданный интервал. Команды `systemctl list-timers --all` и `systemctl show ИМЯ.timer -p Id -p Triggers -p TimersCalendar` показывают список и то, какой unit запускает выбранный таймер.

Источники: [systemctl](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html), [systemd.timer](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html).

## Проверенный вывод в виртуальной машине

- [Полный терминальный вывод](taks1_sol_assets/console-output.txt).

![Подтверждение из консоли виртуальной машины](taks1_sol_console.png)
