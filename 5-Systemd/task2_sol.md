# Systemd 2. Собственные service и timer

Полные исходники: [скрипт сборки сведений](task2_sol_assets/collect.sh), [service](task2_sol_assets/lab241-collect.service), [timer](task2_sol_assets/lab241-collect.timer), [воспроизводимый сценарий проверки](task2_sol_assets/run.sh).

Скрипт определяет домашний каталог по UID процесса через `getent passwd "$(id -u)"`, поэтому не зависит от каталога запуска. В `~/lab241-systemd` файл `1` содержит дату, `2` — версию ядра, `3` — имя компьютера, `4` — список домашнего каталога. Перед записью проверяются каталог, тип файлов и отсутствие символических ссылок. Повторные записи заменяют только четыре целевых файла. Unit использует `WorkingDirectory=/`, чтобы реально проверить независимость от текущего каталога.

Системный unit без `User=` выполняется от `root`. В опыте это проверяется первым запуском. Окончательный unit выполняется под отдельным `lab241collector`, которого создаёт сценарий. Скрипт на четыре секунды оставляет процесс активным: `systemctl show lab241-collect.service -p MainPID` показывает PID, а `ps` подтверждает пользователя процесса.

После записи unit необходимы `systemctl daemon-reload`, пробный `systemctl start lab241-collect.service` и `systemctl enable --now lab241-collect.timer`. Календарь `OnCalendar=*-*-* *:00/5:00` задаёт запуск в 00, 05, 10 и далее минут каждого часа. Расписание проверяется `systemctl list-timers` и `systemd-analyze calendar --iterations=3`; это проверка рассчитанного расписания, не заявление о наблюдении трёх последовательных запусков таймера.

Для проверки отказа создаётся безопасный тестовый файл `fail` в рабочем каталоге обработчика. Сервис прекращает работу с кодом 42. Причина печатается в stderr и появляется в `journalctl -b -u lab241-collect.service`; состояние `failed` видно в статусе. Затем маркер удаляется, выполняются `systemctl reset-failed` и повторный запуск, после чего ожидается `Result=success`. Для `Type=oneshot` без `RemainAfterExit=yes` состояние `inactive` после успешного завершения нормально.

Источники: [systemd.service](https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html), [systemd.timer](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html), [systemd.exec](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html).

## Проверенный вывод в виртуальной машине

- [Полный терминальный вывод](task2_sol_assets/console-output.txt).

![Подтверждение из консоли виртуальной машины](task2_sol_console.png)
