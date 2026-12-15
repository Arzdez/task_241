# шарим

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/8-Samba/task.md)

## 1. как установить Samba?

Установил Samba и клиент. Повторный запуск подтвердил наличие пакетов. `dpkg-query -W` показывает их версии.

```bash
apt-get install samba smbclient
```

```text
[фрагмент вывода]
samba is already the newest version (2:4.22.11+dfsg-0+deb13u1).
smbclient is already the newest version (2:4.22.11+dfsg-0+deb13u1).
```

```bash
dpkg-query -W samba smbclient
```

```text
samba	2:4.22.11+dfsg-0+deb13u1
smbclient	2:4.22.11+dfsg-0+deb13u1
```

## 2. что такое общий сетевой ресурс?

Ресурс SMB связывает сетевое имя с каталогом на сервере. Например, в `//127.0.0.1/public` первая часть задаёт адрес сервера, а `public` — имя ресурса в конфигурации Samba.

```ini
[global]
    workgroup = WORKGROUP
    server role = standalone server
    map to guest = Bad User
    interfaces = lo 192.168.76.10/24
    bind interfaces only = yes
    smb ports = 445
```

## 3. как открыть гостевую папку только на чтение?

`guest ok` разрешил подключаться с гостевыми правами, а `read only` ограничил операции чтением. При проверке через `smbclient` команда `get` скачала файл, а попытка загрузить файл на сервер через `put` завершилась отказом.

```ini
[public]
    path = /srv/aos-samba/public
    guest ok = yes
    read only = yes
```

```bash
smbclient -N -U aosguest //127.0.0.1/public -c 'get info.txt /tmp/aos-smb-public.txt'
```

```text
getting file \info.txt of size 16 as /tmp/aos-smb-public.txt (15.6 KiloBytes/sec) (average 15.6 KiloBytes/sec)
```

```bash
cat /tmp/aos-smb-public.txt
```

```text
public resource
```

```bash
smbclient -N -U aosguest //127.0.0.1/public -c 'put /tmp/aos-smb-upload.txt denied.txt'
```

```text
NT_STATUS_ACCESS_DENIED opening remote file \denied.txt
exit=1
```

## 4. как открыть папку с аутентификацией и правом записи?

Для `private` разрешил запись пользователю `smbteacher`. `smbpasswd -a` добавляет его в базу Samba. Ключ `smbclient -A` читает реквизиты из отдельного файла.

```bash
useradd -M -s /usr/sbin/nologin -G teachers,aos-team smbteacher
smbpasswd -s -a smbteacher # пароль из stdin
```

```text
Added user smbteacher.
```

```ini
[private]
    path = /srv/aos-samba/private
    valid users = smbteacher
    read only = no
```

```bash
smbclient -A /root/.aos-smb/smbteacher //127.0.0.1/private -c 'put /tmp/aos-smb-upload.txt private.txt'
```

```text
putting file /tmp/aos-smb-upload.txt as \private.txt (13.7 kb/s) (average 13.7 kb/s)
```

```bash
smbclient -A /root/.aos-smb/smbteacher //127.0.0.1/private -c 'get private.txt /tmp/aos-private-read.txt'
```

```text
getting file \private.txt of size 14 as /tmp/aos-private-read.txt (140000.0 KiloBytes/sec) (average inf KiloBytes/sec)
```

```bash
cat /tmp/aos-private-read.txt
```

```text
sample upload
```

## 5. как дать группе право чтения и записи?

Ресурс `team` доступен на чтение и запись группе `aos-team`.

```bash
groupadd aos-team
useradd -M -s /usr/sbin/nologin -G students,aos-team smbstudent
smbpasswd -s -a smbstudent # пароль из stdin
```

```text
Added user smbstudent.
```

```ini
[team]
    path = /srv/aos-samba/team
    valid users = @aos-team
    read only = no
```

```bash
smbclient -A /root/.aos-smb/smbstudent //127.0.0.1/team -c 'put /tmp/aos-smb-upload.txt team.txt'
```

```text
putting file /tmp/aos-smb-upload.txt as \team.txt (140000.0 kb/s) (average inf kb/s)
```

```bash
smbclient -A /root/.aos-smb/smbstudent //127.0.0.1/team -c 'get team.txt /tmp/aos-team-read.txt'
```

```text
getting file \team.txt of size 14 as /tmp/aos-team-read.txt (140000.0 KiloBytes/sec) (average inf KiloBytes/sec)
```

```bash
cat /tmp/aos-team-read.txt
```

```text
sample upload
```

## 6. как дать teachers запись, students чтение и закрыть ресурс для остальных?

`valid users` ограничивает подключение участниками `teachers` и `students`. Знак `@` перед именем указывает на группу. Настройка `read only` оставляет чтение, а `write list` разрешает запись группе `teachers` при наличии соответствующих прав на каталог в Linux.

```bash
groupadd teachers
groupadd students
useradd -M -s /usr/sbin/nologin smboutsider
smbpasswd -s -a smboutsider # пароль из stdin
```

```text
Added user smboutsider.
```

```ini
[classroom]
    path = /srv/aos-samba/classroom
    valid users = @teachers @students
    read only = yes
    write list = @teachers
```

## 7. что показал вход от трёх пользователей?

Сверил группы трёх пользователей и проверил их доступ к `classroom`.

```bash
id smbteacher
```

```text
uid=1004(smbteacher) gid=1008(smbteacher) groups=1008(smbteacher),1005(teachers),1007(aos-team)
```

```bash
id smbstudent
```

```text
uid=1005(smbstudent) gid=1009(smbstudent) groups=1009(smbstudent),1006(students),1007(aos-team)
```

```bash
id smboutsider
```

```text
uid=1006(smboutsider) gid=1010(smboutsider) groups=1010(smboutsider)
```

### преподаватель

Файл записался.

```bash
smbclient -A /root/.aos-smb/smbteacher //127.0.0.1/classroom -c 'put /tmp/aos-smb-upload.txt teacher.txt'
```

```text
putting file /tmp/aos-smb-upload.txt as \teacher.txt (140000.0 kb/s) (average inf kb/s)
```

### студент

Файл прочитался. Запись запрещена.

```bash
smbclient -A /root/.aos-smb/smbstudent //127.0.0.1/classroom -c 'get teacher.txt /tmp/aos-smb-read.txt'
```

```text
getting file \teacher.txt of size 14 as /tmp/aos-smb-read.txt (140000.0 KiloBytes/sec) (average inf KiloBytes/sec)
```

```bash
cat /tmp/aos-smb-read.txt
```

```text
sample upload
```

```bash
smbclient -A /root/.aos-smb/smbstudent //127.0.0.1/classroom -c 'put /tmp/aos-smb-upload.txt denied.txt'
```

```text
NT_STATUS_ACCESS_DENIED opening remote file \denied.txt
exit=1
```

### пользователь вне групп

Подключение запрещено.

```bash
smbclient -A /root/.aos-smb/smboutsider //127.0.0.1/classroom -c ls
```

```text
tree connect failed: NT_STATUS_ACCESS_DENIED
exit=1
```

## 8. как проверить smb.conf перед перезапуском?

`testparm -s` прочитал `smb.conf`, проверил параметры и вывел разобранную конфигурацию без интерактивной паузы. Доступ к ресурсам проверил отдельно сетевыми запросами через `smbclient`.

```bash
testparm -s /etc/samba/smb.conf
```

```text
[фрагмент вывода]
Loaded services file OK.
```

```bash
systemctl restart smbd.service
```

## 9. какие порты слушает Samba?

`ss -lntup` показал TCP 445. Служба NetBIOS остановлена.

```bash
systemctl stop nmbd.service
ss -lntup | grep -E "smbd|nmbd"
```

```text
tcp   LISTEN 0      50            127.0.0.1:445       0.0.0.0:*    users:(("smbd",pid=1756,fd=29))          
tcp   LISTEN 0      50        192.168.76.10:445       0.0.0.0:*    users:(("smbd",pid=1756,fd=28))          
tcp   LISTEN 0      50                [::1]:445          [::]:*    users:(("smbd",pid=1756,fd=30))
```
