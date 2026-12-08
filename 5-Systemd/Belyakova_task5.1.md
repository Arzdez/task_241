# Юниты

## 1. Что такое systemd unit?

**Systemd unit (юнит)** — это базовый объект управления ресурсами в системе инициализации `systemd`, описанный в виде декларативного конфигурационного файла (unit-файла) с соответствующим расширением. Юниты позволяют стандартизированно запускать, останавливать, перезапускать и отслеживать состояние системных служб и ресурсов.

Основные типы юнитов:
- **`.service`** — фоновая системная служба (демон), например `crond.service`, `sshd.service`;
- **`.timer`** — планировщик периодического запуска других юнитов (аналог `cron`);
- **`.socket`** — сокет IPC или сетевой порт для активации служб по запросу;
- **`.mount` / `.automount`** — точка монтирования файловой системы;
- **`.target`** — логическая группа юнитов для синхронизации этапов загрузки (например, `multi-user.target`).

## 2. Проверка статуса systemd unit и разбор выводимой информации

Для проверки выбран безопасный фоновый сервис **`crond.service`** (демон планировщика задач Cron).

Использованная команда:

```bash
systemctl status crond.service --no-pager
```

Полученный результат:

```text
● crond.service - Vixie Cron Daemon
     Loaded: loaded (/usr/lib/systemd/system/crond.service; enabled; preset: enabled)
     Active: active (running) since Tue 2026-12-08 12:20:06 UTC; 25min ago
 Invocation: 045521b78073469db870f3ad0f42cb21
   Main PID: 664 (crond)
      Tasks: 1 (limit: 1728)
     Memory: 400K (peak: 1.1M)
        CPU: 12ms
     CGroup: /system.slice/crond.service
             └─664 /usr/sbin/crond -n

Dec 08 12:20:06 student-05 systemd[1]: Started crond.service - Vixie Cron Daemon.
```

**Какую информацию выводит эта команда:**
1. **Заголовок (`● crond.service - Vixie Cron Daemon`):** имя юнита, цветовой индикатор состояния (`●`) и его краткое описание.
2. **Строка `Loaded`:** статус загрузки конфигурации (`loaded`), полный путь к unit-файлу (`/usr/lib/systemd/system/crond.service`) и состояние автозапуска при загрузке ОС (`enabled`).
3. **Строка `Active`:** текущее состояние выполнения (`active (running)`), точное время запуска и длительность непрерывной работы (`25min ago`).
4. **Технические метрики процесса:** идентификатор главного процесса (`Main PID: 664`), количество потоков (`Tasks`), потребление оперативной памяти (`Memory: 400K`), процессорное время (`CPU: 12ms`) и контрольная группа (`CGroup`).
5. **Последние записи журнала (`journald`):** последние строки логов запуска/работы этого сервиса.

## 3–4. Остановка и повторный запуск выбранного сервиса

Использованные команды:

```bash
sudo systemctl stop crond.service && echo "После stop: $(systemctl is-active crond.service || true)" && sudo systemctl start crond.service && echo "После start: $(systemctl is-active crond.service)"
```

Полученный результат:

```text
После stop: inactive
После start: active
```

Краткое пояснение результата: команда `sudo systemctl stop crond.service` остановила работающий демон (состояние сменилось на `inactive`), а `sudo systemctl start crond.service` снова запустила его (состояние вернулось к `active`).

## 5–6. Отключение автозагрузки сервиса и повторное включение

Использованные команды:

```bash
echo "До изменений: $(systemctl is-enabled crond.service)" && sudo systemctl disable crond.service && echo "После disable: $(systemctl is-enabled crond.service || true)" && sudo systemctl enable crond.service && echo "После enable: $(systemctl is-enabled crond.service)"
```

Полученный результат:

```text
До изменений: enabled
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable crond
Removed '/etc/systemd/system/multi-user.target.wants/crond.service'.
После disable: disabled
Synchronizing state of crond.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable crond
Created symlink '/etc/systemd/system/multi-user.target.wants/crond.service' → '/usr/lib/systemd/system/crond.service'.
После enable: enabled
```

Краткое пояснение результата: команда `disable` удалила символическую ссылку из каталога `/etc/systemd/system/multi-user.target.wants/`, исключив сервис из автозагрузки (`disabled`), а команда `enable` заново создала эту ссылку и вернула сервис в автозагрузку (`enabled`).

## 7. Отличия состояний `active`, `enabled`, `disabled`, `failed` и примеры из системы

Эти состояния относятся к двум независимым характеристикам юнита — **текущему статусу выполнения** и **настройке автозапуска при старте ОС**:

- **`active`** *(текущее состояние)* — юнит запущен и выполняется в данный момент (или успешно выполнил однократную задачу `active (exited)`).
  *Пример:* `crond.service` после выполнения `systemctl start crond.service` (`Active: active (running)`).
- **`failed`** *(текущее состояние)* — во время запуска или работы юнита произошла ошибка, процесс завершился с ненулевым кодом или превысил таймаут.
  *Пример из системы (`systemctl --failed --no-pager`):*
  ```text
  UNIT              LOAD   ACTIVE SUB    DESCRIPTION
  ● mdmonitor.service loaded failed failed MD array monitor
  ```
- **`enabled`** *(настройка автозапуска)* — для юнита созданы символические ссылки в целевых `.wants`/`.requires`-каталогах, поэтому он будет автоматически запускаться при загрузке системы.
  *Пример:* `crond.service` по умолчанию и после `systemctl enable crond.service`.
- **`disabled`** *(настройка автозапуска)* — символические ссылки автозапуска удалены; юнит **не стартует** автоматически при загрузке ОС, но его по-прежнему можно запустить вручную (`systemctl start`) или по зависимости от другого юнита.
  *Пример:* `crond.service` после выполнения `systemctl disable crond.service`.

## 8. Что такое systemd timers?

**Systemd timers** (`.timer`) — это специальный тип юнитов в `systemd`, предназначенный для планирования периодического или отложенного запуска задач (одноимённых или указанных в параметре `Unit=` сервисов `.service`). В отличие от классического `cron`, таймеры `systemd` поддерживают монотонные интервалы (отсчёт от момента загрузки ОС или последнего запуска), случайные задержки (`RandomizedDelaySec`), логирование каждого запуска в `journald` и управление зависимостями.

## 9. Поиск существующего timer в системе и запускаемого им unit

Использованная команда:

```bash
systemctl list-timers --all --no-pager
```

Полученный результат:

```text
NEXT                        LEFT LAST                          PASSED UNIT                         ACTIVATES
Wed 2026-12-09 12:35:25 UTC  23h Tue 2026-12-08 12:35:25 UTC 8min ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

1 timers listed.
```

Краткое пояснение результата: в системе найден таймер **`systemd-tmpfiles-clean.timer`**, который согласно столбцу `ACTIVATES` раз в сутки запускает сервисный юнит **`systemd-tmpfiles-clean.service`** (для регулярной очистки временных файлов).

## Критерий приёмки

- **Имя выбранного unit:** `crond.service` (пункт 2).
- **Вывод его состояния до изменений:** приведён вывод `systemctl status crond.service --no-pager` (пункт 2).
- **Команды остановки и запуска:** выполнены (`sudo systemctl stop crond.service` и `sudo systemctl start crond.service`, пункты 3–4).
- **Вывод, подтверждающий отключение и повторное включение автозапуска:** приведён (`disabled` -> `enabled` с выводом удаления и создания симлинка в `multi-user.target.wants/`, пункты 5–6).
- **Примеры состояний `active`, `enabled`, `disabled`, `failed`:** приведены с подтверждением на реальных юнитах системы (`crond.service` и `mdmonitor.service`, пункт 7).
- **Список доступных timers:** приведён вывод `systemctl list-timers --all --no-pager` (пункт 9).
- **Имя одного timer и unit, который он запускает:** `systemd-tmpfiles-clean.timer` запускает `systemd-tmpfiles-clean.service` (пункт 9).
- **Краткое пояснение разницы между текущим состоянием сервиса и настройкой автозапуска:**
  - **Текущее состояние (`active` / `inactive` / `failed`)** показывает, работает ли служба *прямо сейчас* в оперативной памяти, и меняется командами `start`, `stop`, `restart`.
  - **Настройка автозапуска (`enabled` / `disabled`)** определяет, будет ли служба стартовать *автоматически при следующей перезагрузке* системы, и меняется командами `enable` и `disable` независимо от того, запущен ли сервис в текущий момент.
