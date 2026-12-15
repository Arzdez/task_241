# юниты

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/5-Systemd/taks1.md)

## 1. что такое unit в systemd?

Unit — объект systemd. Например, служба, сокет, таймер или точка монтирования.

## 2. что показывает статус службы?

`Loaded` показывает, откуда systemd загрузил описание службы и включён ли автозапуск. `Active` показывает текущее состояние, а `Main PID` — идентификатор главного процесса. Ключ `-n 2` ограничил фрагмент журнала двумя строками.

```bash
systemctl status smbd.service --no-pager -n 2
```

```text
* smbd.service - Samba SMB Daemon
     Loaded: loaded (/usr/lib/systemd/system/smbd.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-06 14:51:11 UTC; 2min 11s ago
 Invocation: 2252b4436e3f4508850a1f7825d3ea3d
       Docs: man:smbd(8)
             man:samba(7)
             man:smb.conf(5)
    Process: 652 ExecCondition=/usr/share/samba/is-configured smb (code=exited, status=0/SUCCESS)
    Process: 654 ExecStartPre=/usr/share/samba/update-apparmor-samba-profile (code=exited, status=0/SUCCESS)
   Main PID: 660 (smbd)
     Status: "smbd: ready to serve connections..."
      Tasks: 3 (limit: 2917)
     Memory: 12.4M (peak: 12.8M)
        CPU: 108ms
     CGroup: /system.slice/smbd.service
             |-660 /usr/sbin/smbd --foreground --no-process-group
             |-663 "smbd: notifyd" .
             `-664 "smbd: cleanupd "

Dec 06 14:51:11 aos-debian13 systemd[1]: Starting smbd.service - Samba SMB Daemon...
Dec 06 14:51:11 aos-debian13 systemd[1]: Started smbd.service - Samba SMB Daemon.
```

## 3. как остановить сервис?

После остановки служба стала `inactive`.

```bash
systemctl stop smbd.service
systemctl is-active smbd.service
```

```text
inactive
exit=3
```

## 4. как запустить его снова?

После запуска служба стала `active`.

```bash
systemctl start smbd.service
systemctl is-active smbd.service
```

```text
active
```

## 5. как убрать службу из автозагрузки?

`disable` удалил ссылку из `multi-user.target.wants`, через которую служба включалась при загрузке. Состояние автозапуска проверил через `is-enabled`. Текущим процессом управляют команды `start` и `stop`.

```bash
systemctl disable smbd.service
```

```text
Synchronizing state of smbd.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable smbd
Removed '/etc/systemd/system/multi-user.target.wants/smbd.service'.
Removed '/etc/systemd/system/smb.service'.
```

```bash
systemctl is-enabled smbd.service
```

```text
disabled
exit=1
```

## 6. как вернуть службу в автозагрузку?

`enable` вернул службу в автозагрузку.

```bash
systemctl enable smbd.service
```

```text
Synchronizing state of smbd.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smbd
Created symlink '/etc/systemd/system/smb.service' -> '/usr/lib/systemd/system/smbd.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/smbd.service' -> '/usr/lib/systemd/system/smbd.service'.
```

```bash
systemctl is-enabled smbd.service
```

```text
enabled
```

## 7. чем различаются active, enabled, disabled и failed?

`active` и `failed` описывают работу службы. `enabled` и `disabled` описывают автозагрузку. Служба может быть `active` и `disabled` одновременно.

## 8. что такое таймер systemd?

Таймер запускает unit в заданное время или через интервал.

## 9. какой unit запускает существующий таймер?

Таймер `apt-daily.timer` запускает `apt-daily.service`, как видно в свойстве `Triggers`. Свойство `TimersCalendar` содержит календарное расписание и время следующего срабатывания.

```bash
systemctl show apt-daily.timer -p Triggers -p TimersCalendar
```

```text
TimersCalendar={ OnCalendar=*-*-* 06,18:00:00 ; next_elapse=Sun 2026-12-06 18:00:00 UTC }
Triggers=apt-daily.service
```
