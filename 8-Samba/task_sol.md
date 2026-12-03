# Samba: четыре типа общего ресурса

[Условие](https://github.com/Arzdez/task_241/blob/master2/8-Samba/task.md) · [справка smb.conf](https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html)

В Debian для сервера нужен пакет `samba`, для клиента — `smbclient`:

```bash
sudo apt-get install samba smbclient
dpkg-query -W samba smbclient
```

Общий сетевой ресурс — каталог сервера, который клиент читает или изменяет по SMB без ручной передачи каждого файла. Доступ одновременно зависит от параметров общего ресурса и от прав на исходные файлы. Одна из настроек не отменяет запрет другой.

## Учётные записи и каталоги

```bash
groupadd lab8write
groupadd teachers
groupadd students
useradd -M -s /usr/sbin/nologin -G lab8write,teachers labteacher
useradd -M -s /usr/sbin/nologin -G students labstudent
useradd -M -s /usr/sbin/nologin laboutsider
smbpasswd -a -c /etc/samba/lab8-smb.conf labteacher
smbpasswd -a -c /etc/samba/lab8-smb.conf labstudent
smbpasswd -a -c /etc/samba/lab8-smb.conf laboutsider
```

Рабочая конфигурация — `/etc/samba/lab8-smb.conf`, чтобы не менять системный `smb.conf`. Для первого прогона задаётся привязка только к loopback: `interfaces = 127.0.0.1/8`, `bind interfaces only = yes`, `map to guest = Bad User`. Неизвестный тестовый пользователь подключается как гость только к ресурсу с явно разрешённым гостевым доступом.

```ini
[public]
    path = /srv/lab8-samba/public
    guest ok = yes
    read only = yes

[private]
    path = /srv/lab8-samba/private
    valid users = labteacher
    read only = no

[group]
    path = /srv/lab8-samba/group
    valid users = @lab8write
    read only = no

[school]
    path = /srv/lab8-samba/school
    valid users = @teachers @students
    read only = yes
    write list = @teachers
```

Режим каталога `group` — `2770`, владелец и группа — `root:lab8write`. Режим `school` — `2775`, владелец и группа — `root:teachers`. Установленный setgid на каталог наследует его группу при создании файлов. SMB не допускает в `school` пользователя вне обеих групп; `students` разрешается чтение, но не запись.

## Проверка

До запуска отдельного сервера: `testparm -s /etc/samba/lab8-smb.conf`. Затем клиентов запускают через `smbclient`. Сценарий передаёт данные для подключения через временные файлы с закрытыми правами и удаляет их по окончании, а не указывает пароль в аргументах.

| Клиент | Ресурс | Что проверяется |
|---|---|---|
| Гость | public | Список файлов доступен, запись не проходит |
| labteacher | private, group, school | Запись проходит; наличие записанных файлов проверяется |
| labstudent | school | Список доступен, запись запрещена |
| laboutsider | school | Подключение к ресурсу запрещено |

Порты и транспорт проверяются по `ss -tulnp`: сам SMB-сервер обычно слушает TCP 445; в конфигурации практики также задан TCP 139. UDP 137/138 относится к службе NetBIOS `nmbd`; в этом опыте она не нужна, поскольку клиент обращается к адресу напрямую. Показывать следует только реально слушающие порты, видимые в приложенном выводе.

## Скриншоты прогона

- [Доступ преподавателя, студента и постороннего](task_sol_SAMBA_ROLES.png)
- [Службы, TCP-порты и итог](task_sol_SAMBA_PORTS.png)
- [Вывод Samba](task_sol_assets/samba.txt)


Сценарии: [guest_samba.sh](task_sol_assets/guest_samba.sh).
