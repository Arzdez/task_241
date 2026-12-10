# Журналы

1) Посмотрите журнал службы SSH.
2) Выведите журнал системы в реальном времени.
3) Выведите в реальном времени журнал только службы SSH.
4) Отфильтруйте журнал службы SSH за текущую загрузку системы.
5) Покажите сообщения не ниже уровня `warning`.
6) Можно ли получить доступ к журналам systemd без команды `journalctl`? Где journald хранит данные и почему это не обычный текстовый лог?
7) Найдите в журнале событие собственного подключения по SSH.
8) Сколько будет 2 - 2?

## Критерий приёмки

В отчёте должны быть:
- команда и вывод журнала службы SSH;
- команда просмотра журнала в реальном времени;
- команда фильтрации журнала только по SSH;
- пример вывода журнала за текущую загрузку;
- пример фильтрации по уровню `warning` или выше;
- найденная запись о собственном SSH-подключении;
- краткое пояснение, чем журнал journald отличается от обычного текстового лог-файла.

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Для просмотра в реальном времени использовал ключ -f. Команда timeout ограничила каждый просмотр тремя секундами.

```console
$ sudo journalctl -u sshd -n 8 --no-pager
дек 10 14:45:38 student-21 sshd[38710]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
дек 10 14:45:56 student-21 sshd[38710]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 14:45:56 student-21 sshd[38710]: Accepted password for student from 192.168.6.83 port 49430 ssh2
дек 10 14:45:56 student-21 sshd[38710]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 10 15:01:26 student-21 sshd[39670]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
дек 10 15:01:28 student-21 sshd[39670]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 15:01:28 student-21 sshd[39670]: Accepted password for student from 192.168.6.83 port 33970 ssh2
дек 10 15:01:28 student-21 sshd[39670]: pam_tcb(sshd:session): Session opened for student by (uid=0)
$ sudo journalctl -b -u sshd -n 8 --no-pager
дек 10 14:45:38 student-21 sshd[38710]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
дек 10 14:45:56 student-21 sshd[38710]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 14:45:56 student-21 sshd[38710]: Accepted password for student from 192.168.6.83 port 49430 ssh2
дек 10 14:45:56 student-21 sshd[38710]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 10 15:01:26 student-21 sshd[39670]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
дек 10 15:01:28 student-21 sshd[39670]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 15:01:28 student-21 sshd[39670]: Accepted password for student from 192.168.6.83 port 33970 ssh2
дек 10 15:01:28 student-21 sshd[39670]: pam_tcb(sshd:session): Session opened for student by (uid=0)
```

### Предупреждения и поиск входа по SSH

```console
$ sudo journalctl -p warning -b -n 8 --no-pager
ноя 15 23:01:12 student-21 (qemu-ga)[648]: qemu-guest-agent.service: Referenced but unset environment variable evaluates to an empty string: QEMU_GA_ARGS
дек 05 14:58:38 student-21 kernel: clocksource: timekeeping watchdog on CPU0: Marking clocksource 'tsc' as unstable because the skew is too large:
дек 05 14:58:39 student-21 kernel: clocksource:                       'kvm-clock' wd_nsec: 504016362 wd_now: 6094f253011a7 wd_last: 6094f072563bd mask: ffffffffffffffff
дек 05 14:58:39 student-21 kernel: clocksource:                       'tsc' cs_nsec: 504578846 cs_now: 12831c173e2979 cs_last: 12831bbb024401 mask: ffffffffffffffff
дек 05 14:58:39 student-21 kernel: clocksource:                       Clocksource 'tsc' skewed 562484 ns (0 ms) over watchdog 'kvm-clock' interval of 504016362 ns (504 ms)
дек 05 14:58:39 student-21 kernel: clocksource:                       'kvm-clock' (not 'tsc') is current clocksource.
дек 10 14:45:38 student-21 sshd[38710]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
дек 10 15:01:26 student-21 sshd[39670]: error: PAM: Application needs to call libpam again for student from 192.168.6.83
$ sudo journalctl -b -u sshd --no-pager | grep 'Accepted .* for student ' | tail -3
дек 10 14:45:56 student-21 sshd[38710]: Accepted password for student from 192.168.6.83 port 49430 ssh2
дек 10 15:01:28 student-21 sshd[39670]: Accepted password for student from 192.168.6.83 port 33970 ssh2
$ sudo timeout 3 journalctl -n 3 -f
дек 10 15:01:31 student-21 sudo[39802]: pam_tcb(sudo:session): Session closed for root
дек 10 15:01:31 student-21 sudo[39808]:  student : HOST=student-21 ; TTY=pts/1 ; PWD=/home/student/sgu21.jf7zAWtz ; USER=root ; COMMAND=/bin/timeout 3 journalctl -n 3 -f
дек 10 15:01:31 student-21 sudo[39808]: pam_tcb(sudo:session): Session opened for root by student(uid=1000)
$ sudo timeout 3 journalctl -n 3 -fu sshd
```

### Пояснения

`journald` хранит записи в двоичном формате с полями вроде времени, имени службы и уровня сообщения. Временный журнал находится в `/run/log/journal`, постоянный — в `/var/log/journal`, если такой режим настроен. Читать записи можно через `journalctl` или через API `sd-journal`. Ключ `-b` выбирает текущую загрузку, а `-p warning` оставляет предупреждения и сообщения более высокого приоритета. Дополнительный пример `2 - 2 = 0`.

### Вывод

В журнале `sshd` нашёл свой вход под именем `student`. В строке `Accepted password` указан адрес шлюза `192.168.6.83` и время 15:01:28 по часам ВМ.
