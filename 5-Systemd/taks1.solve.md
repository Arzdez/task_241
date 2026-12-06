# Юниты

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

1) Что такое systemd unit?
2) Проверьте статус любого systemd unit. Какую информацию выводит эта команда?
3) Остановите выбранный сервис.
4) Запустите его снова.
5) Уберите сервис из автозагрузки.
6) Верните его в автозагрузку.
7) Чем отличаются состояния `active`, `enabled`, `disabled`, `failed`?
8) Что такое systemd timers?
9) Найдите хотя бы один существующий timer в системе и определите, какой unit он запускает.

## Критерий приёмки

В отчёте должны быть:
- имя выбранного unit;
- вывод его состояния до изменений;
- команды остановки и запуска;
- вывод, подтверждающий отключение и повторное включение автозапуска;
- примеры состояний `active`, `enabled`, `disabled`, `failed`;
- список доступных timers;
- имя одного timer и unit, который он запускает;
- краткое пояснение разницы между текущим состоянием сервиса и настройкой автозапуска.

## Выполнение задания

### 1. Что такое systemd unit

Юнит systemd — объект, которым управляет systemd. Тип юнита указывается в его имени. Например, `.service` описывает службу, `.timer` — расписание активации, `.mount` — точку монтирования, а `.target` объединяет юниты и может задавать этап загрузки системы.

### 2. Исходный статус выбранного юнита

Выбран `crond.service`, служба запуска запланированных заданий Cron. До изменений она работала и была включена в автозагрузку.

```text
[student@student-12 ~]$ systemctl status crond.service --no-pager --full
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-06 11:03:20 UTC; 1h 46min ago
 Invocation: 27b42b7662ef4163ba8c40c22994627a
   Main PID: 662 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 444K (peak: 1.3M)
        CPU: 34ms
     CGroup: /system.slice/crond.service
             └─662 /usr/sbin/crond -n

Dec 06 11:03:20 student-12 systemd[1]: Started crond.service - Vixie Cron Daemon.
Dec 06 12:01:02 student-12 crond[1378]: pam_tcb(crond:session): Session opened for root by (uid=0)
Dec 06 12:01:02 student-12 crond[1378]: pam_tcb(crond:session): Session closed for root
```

Строка `Loaded` показывает, откуда загружено описание юнита, его текущую настройку автозапуска и значение по умолчанию (`preset`). Строка `Active` показывает состояние и время запуска. Ниже видны идентификатор запуска, PID основного процесса, сведения о ресурсах и последние сообщения журнала.

### 3. Остановка службы

Служба остановлена командой `sudo systemctl stop crond.service`. Сразу после остановки `systemctl is-active` вывела `inactive`. В той же строке команда `start` вернула службу в работу.

```text
[student@student-12 ~]$ sudo systemctl stop crond.service && { systemctl is-active crond.service; sudo systemctl start crond.service && systemctl is-active crond.service; }
inactive
active
```

### 4. Повторный запуск службы

Команда `sudo systemctl start crond.service` запустила службу снова. Вторая строка результата из пункта 3, `active`, подтверждает, что после запуска служба активна.

### 5. Отключение автозагрузки

Команда `sudo systemctl disable crond.service` удалила ссылку из `multi-user.target.wants`. Проверка `systemctl is-enabled` вывела `disabled`. Затем настройка автозагрузки была восстановлена той же строкой команд.

```text
[student@student-12 ~]$ sudo systemctl disable crond.service && { systemctl is-enabled crond.service; sudo systemctl enable crond.service && systemctl is-enabled crond.service; }
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
disabled
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
enabled
```

### 6. Повторное включение автозагрузки

Команда `sudo systemctl enable crond.service` создала ссылку в `multi-user.target.wants`. Последняя строка результата из пункта 5, `enabled`, подтверждает восстановление автозапуска.

### 7. Состояния active, enabled, disabled и failed

| Состояние | Что показывает | Пример в работе |
|---|---|---|
| `active` | Юнит сейчас активен. | `crond.service` после команды `start`. |
| `enabled` | Для юнита настроено автоматическое подключение через соответствующую зависимость. | Для `crond.service` создана ссылка в `multi-user.target.wants`. |
| `disabled` | Ссылки, создаваемые командой `enable`, отсутствуют. Юнит можно запустить вручную или через другую зависимость. | `crond.service` после команды `disable`. |
| `failed` | Юнит завершился с ошибкой. | Тестовая служба `task1-failed-demo.service` после запуска `/bin/false`. |

Команда `systemctl is-active` проверяет текущее состояние, а `systemctl is-enabled` — настройку подключения юнита. Поэтому `start` и `stop` управляют текущим запуском, а `enable` и `disable` меняют настройку автозапуска.

Временный пользовательский юнит запустил `/bin/false`, который завершился с кодом `1`. После проверки состояние сброшено командой `reset-failed`.

```text
[student@student-12 ~]$ systemd-run --user --unit=task1-failed-demo --wait /bin/false
Running as unit: task1-failed-demo.service; invocation ID: d1f3f25627aa4a81b0e4f1c809e8e7e7
Finished with result: exit-code
Main processes terminated with: code=exited, status=1/FAILURE
Service runtime: 43ms
CPU time consumed: 5ms
Memory peak: 1M (swap: 0B)
[student@student-12 ~]$ systemctl --user show task1-failed-demo.service -p ActiveState -p Result
Result=exit-code
ActiveState=failed
[student@student-12 ~]$ systemctl --user reset-failed task1-failed-demo.service
[student@student-12 ~]$ systemctl --user list-units --state=failed --no-pager
  UNIT LOAD ACTIVE SUB DESCRIPTION

0 loaded units listed.
```

Проверка после `reset-failed` показала, что в пользовательском экземпляре systemd нет юнитов в состоянии `failed`.

### 8. Что такое systemd timers

Таймер systemd — юнит типа `.timer`, который активирует другой юнит по календарному расписанию или через заданный интервал. Команда `list-timers` показывает время следующего и предыдущего срабатывания и имя активируемого юнита. Ключ `--all` включает в список неактивные загруженные таймеры.

```text
[student@student-12 ~]$ systemctl list-timers --all --no-pager --full
NEXT                        LEFT LAST                              PASSED UNIT                         ACTIVATES
Mon 2026-12-07 11:18:21 UTC  22h Sun 2026-12-06 11:18:21 UTC 1h 28min ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

1 timers listed.
```

### 9. Таймер и запускаемый им юнит

Таймер `systemd-tmpfiles-clean.timer` запускает `systemd-tmpfiles-clean.service`, службу очистки временных файлов. Это видно в столбце `ACTIVATES` и подтверждается свойством `Triggers`.

```text
[student@student-12 ~]$ systemctl show systemd-tmpfiles-clean.timer -p Triggers
Triggers=systemd-tmpfiles-clean.service
```
