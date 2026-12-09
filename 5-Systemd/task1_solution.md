## 1. Что такое systemd unit?

**Systemd unit** - это базовый объект управления ресурсами, службами и событиями в системе инициализации `systemd`, описываемый конфигурационным unit-файлом (обычно в `/usr/lib/systemd/system/` или `/etc/systemd/system/`). Типы юнитов определяются расширением: `.service` (фоновые службы), `.timer` (планировщики), `.socket` (сокеты), `.mount` (точки монтирования), `.target` (группы юнитов) и др.

## 2. Проверка статуса systemd unit и выводимая информация

Для работы выбран сервис **`crond.service`**.

Использованная команда:

```bash
systemctl status crond.service --no-pager
```

Полученный результат:

```text
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Sat 2026-12-05 22:18:05 UTC; 20h ago
 Invocation: 5d7d5b6de8f141f8947df9020abc19a9
   Main PID: 663 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 436K (peak: 1.2M)
        CPU: 292ms
     CGroup: /system.slice/crond.service
             └─663 /usr/sbin/crond -n

Dec 06 14:01:01 student-10 crond[1760]: pam_tcb(crond:session): Session closed for root
Dec 06 15:01:01 student-10 crond[1823]: pam_tcb(crond:session): Session opened for root by (uid=0)
Dec 06 15:01:02 student-10 crond[1823]: pam_tcb(crond:session): Session closed for root
Dec 06 16:01:01 student-10 crond[1886]: pam_tcb(crond:session): Session opened for root by (uid=0)
Dec 06 16:01:01 student-10 crond[1886]: pam_tcb(crond:session): Session closed for root
Dec 06 17:01:01 student-10 crond[1948]: pam_tcb(crond:session): Session opened for root by (uid=0)
Dec 06 17:01:02 student-10 crond[1948]: pam_tcb(crond:session): Session closed for root
Dec 06 18:01:01 student-10 crond[2673]: pam_tcb(crond:session): Session opened for root by (uid=0)
Dec 06 18:01:01 student-10 crond[2675]: (root) CMD (run-parts /etc/cron.hourly)
Dec 06 18:01:01 student-10 crond[2673]: pam_tcb(crond:session): Session closed for root
```

Команда `systemctl status` выводит:
- описание юнита и путь к его unit-файлу (`Loaded`);
- статус автозагрузки (`enabled`/`disabled`);
- текущее состояние и время работы (`Active: active (running)`);
- основной PID процесса, число задач, потребление памяти и CPU, группу `CGroup`;
- последние записи журнала (`journald`) для этого сервиса.

## 3 и 4. Остановка и повторный запуск сервиса

Использованные команды:

```bash
sudo systemctl stop crond.service ; systemctl is-active crond.service
sudo systemctl start crond.service ; systemctl is-active crond.service
```

Полученный результат:

```text
[student@student-10 ~]$ sudo systemctl stop crond.service ; systemctl is-active crond.service
inactive
[student@student-10 ~]$ sudo systemctl start crond.service ; systemctl is-active crond.service
active
```

Сервис `crond.service` был остановлен и запущен снова.

## 5 и 6. Отключение и возврат сервиса в автозагрузку

Использованные команды:

```bash
sudo systemctl disable crond.service ; systemctl is-enabled crond.service
sudo systemctl enable crond.service ; systemctl is-enabled crond.service
```

Полученный результат:

```text
[student@student-10 ~]$ sudo systemctl disable crond.service ; systemctl is-enabled crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
disabled
[student@student-10 ~]$ sudo systemctl enable crond.service ; systemctl is-enabled crond.service
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
enabled
```

При `disable` удаляется символическая ссылка из `/etc/systemd/system/multi-user.target.wants/`, при `enable` ссылка создаётся вновь.

## 7. Отличие состояний `active`, `enabled`, `disabled`, `failed` и разница между текущим состоянием и автозапуском

- **`active`** - текущее состояние выполнения: юнит запущен прямо сейчас.
- **`failed`** - текущее состояние выполнения: юнит завершился с ошибкой или не смог запуститься.
- **`enabled`** - настройка автозагрузки: создана символическая ссылка для автоматического запуска юнита при старте системы.
- **`disabled`** - настройка автозагрузки: юнит не будет запускаться автоматически при загрузке системы.

**Разница между текущим состоянием и автозапуском:** текущее состояние показывает, работает ли служба **прямо сейчас**, а настройка автозапуска определяет лишь то, будет ли служба запускаться **при следующей загрузке** системы. Сервис может быть `active`, но `disabled`, или `inactive`, но `enabled`.

## 8. Что такое systemd timers?

**Systemd timers** - это механизм планирования задач в `systemd`. Таймер отслеживает расписание и в нужный момент запускает соответствующий `.service` юнит.

## 9. Поиск существующего timer и запускаемого им unit

Использованные команды:

```bash
systemctl list-timers --all --no-pager
systemctl show -p Triggers systemd-tmpfiles-clean.timer
```

Полученный результат:

```text
NEXT                          LEFT LAST                       PASSED UNIT                      ACTIVATES
Sun 2026-12-06 22:33:00 … 3h 58min Sat 2026-12-05 22:33:00 … 20h ago systemd-tmpfiles-clean.t… systemd-tmpfiles-clean.s…

1 timers listed.
```

```text
Triggers=systemd-tmpfiles-clean.service
```

В системе найден таймер **`systemd-tmpfiles-clean.timer`**, который запускает юнит **`systemd-tmpfiles-clean.service`**.