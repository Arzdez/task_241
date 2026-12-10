# Юниты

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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Юнит — объект, которым управляет systemd. Например, файл `.service` описывает запуск службы, а `.timer` — расписание. Для проверки выбрал созданную мной службу `lab21.service`. Команда `systemctl status` показывает путь к файлу юнита, состояние автозапуска, PID и последние события.

### Остановка, запуск и автозагрузка

```console
$ systemctl status lab21.service --no-pager
○ lab21.service - Lab 21 system report
     Loaded: loaded (/etc/systemd/system/lab21.service; disabled; preset: disabled)
     Active: inactive (dead)

дек 10 15:09:44 student-21 systemd[1]: lab21.service: Deactivated succes…lly.
дек 10 15:09:44 student-21 systemd[1]: Finished lab21.service - Lab 21 s…ort.
дек 10 15:09:45 student-21 systemd[1]: Starting lab21.service - Lab 21 s…t...
дек 10 15:09:45 student-21 systemd[1]: lab21.service: Main process exite…LURE
дек 10 15:09:45 student-21 systemd[1]: lab21.service: Failed with result…de'.
дек 10 15:09:45 student-21 systemd[1]: Failed to start lab21.service - L…ort.
дек 10 15:09:46 student-21 systemd[1]: Starting lab21.service - Lab 21 s…t...
дек 10 15:09:46 student-21 lab21.sh[40430]: User=lab21 PID=40430 Director…s21
дек 10 15:09:50 student-21 systemd[1]: lab21.service: Deactivated succes…lly.
дек 10 15:09:50 student-21 systemd[1]: Finished lab21.service - Lab 21 s…ort.
Hint: Some lines were ellipsized, use -l to show in full.
$ sudo systemctl enable lab21.service
Created symlink '/etc/systemd/system/multi-user.target.wants/lab21.service' → '/etc/systemd/system/lab21.service'.
$ sudo systemctl start --no-block lab21.service
$ sleep 1
$ systemctl status lab21.service --no-pager
● lab21.service - Lab 21 system report
     Loaded: loaded (/etc/systemd/system/lab21.service; enabled; preset: disabled)
     Active: activating (start) since Thu 2026-12-10 15:09:50 UTC; 1s ago
        Job: 156299
 Invocation: 2327b0b447704c6ca9a63eb2794b6731
   Main PID: 40490 (lab21.sh)
      Tasks: 2 (limit: 1728)
     Memory: 920K (peak: 1.8M)
        CPU: 47ms
     CGroup: /system.slice/lab21.service
             ├─40490 /bin/bash /usr/local/bin/lab21.sh
             └─40502 sleep 4

дек 10 15:09:50 student-21 systemd[1]: Starting lab21.service - Lab 21 s…t...
дек 10 15:09:50 student-21 lab21.sh[40490]: User=lab21 PID=40490 Director…s21
Hint: Some lines were ellipsized, use -l to show in full.
$ sudo systemctl stop lab21.service
$ systemctl is-active lab21.service
failed
$ sudo systemctl start lab21.service
$ systemctl show lab21.service -p Result -p ExecMainStatus
Result=success
ExecMainStatus=0
$ sudo systemctl disable lab21.service
Removed '/etc/systemd/system/multi-user.target.wants/lab21.service'.
$ systemctl is-enabled lab21.service
disabled
$ sudo systemctl enable lab21.service
Created symlink '/etc/systemd/system/multi-user.target.wants/lab21.service' → '/etc/systemd/system/lab21.service'.
$ systemctl is-enabled lab21.service
enabled
$ sudo systemctl disable lab21.service
Removed '/etc/systemd/system/multi-user.target.wants/lab21.service'.
```

### Таймеры

```console
$ sudo systemctl enable --now lab21.timer
Created symlink '/etc/systemd/system/timers.target.wants/lab21.timer' → '/etc/systemd/system/lab21.timer'.
$ systemctl show lab21.timer -p Triggers
Triggers=lab21.service
$ systemctl list-timers --all --no-pager --full
NEXT                        LEFT LAST                         PASSED UNIT                         ACTIVATES
Thu 2026-12-10 15:10:13 UTC  14s -                                 - lab21.timer                  lab21.service
Thu 2026-12-10 23:28:27 UTC   8h Wed 2026-12-09 23:28:27 UTC 15h ago systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service

2 timers listed.
$ sleep 21
$ systemctl status lab21.timer --no-pager -l
● lab21.timer - Lab 21 timer
     Loaded: loaded (/etc/systemd/system/lab21.timer; enabled; preset: disabled)
     Active: active (waiting) since Thu 2026-12-10 15:09:58 UTC; 21s ago
 Invocation: c9f1894ca2dd457185c84d292acd5c28
    Trigger: Thu 2026-12-10 15:15:13 UTC; 4min 54s left
   Triggers: ● lab21.service

дек 10 15:09:58 student-21 systemd[1]: Started lab21.timer - Lab 21 timer.
```

### Вывод

Во время запуска oneshot-служба находилась в activating. Остановка прервала процесс сигналом TERM. После повторного запуска получены Result=success и ExecMainStatus=0. По `active` и `failed` видно, работает ли юнит сейчас или завершился с ошибкой. `enabled` и `disabled` показывают, настроен ли для юнита автозапуск. Таймер — отдельный юнит, который запускает связанную службу по расписанию. В конце работы прямой автозапуск службы отключён. Активный lab21.timer вызывает lab21.service по расписанию. Системный таймер systemd-tmpfiles-clean.timer запускает systemd-tmpfiles-clean.service.
