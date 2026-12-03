# Первое самостоятельное задание: пакеты и службы

Среда: отдельная учебная VM **Debian 13**. В задании используются названия пакетов, характерные для ALT Linux: в Debian пакет `bind` соответствует `bind9`, а утилиты из `bind-utils` распределены между `bind9-utils` (например, `named-checkconf`) и `bind9-dnsutils` (например, `dig`). Пакет Samba в Debian называется `samba`. В качестве Python-модуля выбран PyYAML из пакета `python3-yaml`.

## Установка, версии, файлы и зависимости

В Debian установка выполняется от администратора:

```bash
apt-get install samba bind9 bind9-utils bind9-dnsutils python3-yaml
```

Для **каждого** из пяти пакетов скрипт [run.sh](first_task_sol_assets/run.sh) выполняет:

```bash
dpkg-query -W -f='${binary:Package} ${Version}\n' ИМЯ_ПАКЕТА
dpkg-query --listfiles ИМЯ_ПАКЕТА
dpkg-query -W -f='Depends: ${Depends}\nPre-Depends: ${Pre-Depends}\n' ИМЯ_ПАКЕТА
```

Импорт модуля проверяется через `python3 -c 'import yaml; print(yaml.__version__)'`. Полный список файлов и зависимости сохраняются в терминальном выводе, а не сокращаются до нескольких строк.

## Запуск и автозапуск

Для Samba проверяется `smbd.service`, для BIND — `named.service`. В отдельной лабораторной VM намеренно получаем исходное состояние `inactive / disabled` командами `systemctl stop` и `systemctl disable`. После этого выполняем `systemctl enable --now ИМЯ_СЛУЖБЫ` и проверяем `is-active` и `is-enabled`. Установить пакет означает записать его файлы и зарегистрировать пакет; запустить службу — создать работающий процесс; включить автозапуск — изменить конфигурацию следующей загрузки. Команда `enable --now` объединяет последние два действия. DNS-утилиты и библиотека Python сами по себе не являются службами.

Фрагменты настроек взяты из `/etc/samba/smb.conf` и `/etc/bind/named.conf.options`. Для Samba дополнительно проверены `systemctl status smbd.service` и `journalctl -b -u smbd.service -n 10`. Команда `systemctl show smbd.service -p MainPID --value` выдаёт PID основного процесса; `ps -p PID -o user=,group=,pid=,args=` показывает, от какого пользователя запущен именно этот процесс.

Источник: [задание преподавателя](https://github.com/Arzdez/task_241/blob/master2/first_task.md), [systemctl](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html).

## Проверенный вывод в виртуальной машине

- [Полный терминальный вывод](first_task_sol_assets/console-output.txt).

![Подтверждение из консоли виртуальной машины](first_task_sol_console.png)
