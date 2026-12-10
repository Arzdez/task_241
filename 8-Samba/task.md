# Шарим

1) Установите пакет Samba.
2) Что такое общий сетевой ресурс и зачем он может быть нужен?
3) Создайте общую папку без пароля с доступом только на чтение.
4) Создайте общую папку с аутентификацией и правами на чтение и запись.
5) Создайте общую папку с доступом для отдельной группы с полными правами.
6) Создайте общий ресурс, для которого:
   - группа `teachers` имеет чтение и запись;
   - группа `students` имеет только чтение;
   - пользователи, не входящие в эти группы, не имеют доступа.
7) Проверьте доступ к ресурсу минимум от имени трёх разных пользователей.
8) Проверьте конфигурацию Samba штатной командой до перезапуска службы.
9) Покажите, какие TCP/UDP-порты слушает Samba после запуска.

## Критерий приёмки

В отчёте должны быть:
- команда установки Samba;
- фрагменты `smb.conf` для всех созданных ресурсов;
- пути к каталогам, опубликованным по SMB;
- команды создания пользователей и групп, использованных в задании;
- результаты проверки доступа от пользователя с полными правами;
- результаты проверки доступа от пользователя только с чтением;
- результат отказа в доступе для пользователя без разрешений;
- вывод встроенной проверки конфигурации Samba;
- список слушающих портов Samba.

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Установил Samba и клиентские утилиты. Для проверки создал четыре ресурса в файле `/etc/samba/lab21.conf` и запустил отдельный экземпляр `smbd` на `127.0.0.1:1445`. После проверки остановил его.

```console
$ sudo apt-get install samba
$ sudo apt-get -y install samba-common-tools samba-client
```

Samba даёт доступ к общей папке по протоколу SMB. В `class21` подключаться могут две группы. Директива `write list` разрешает группе `teachers` запись, а `students` остаётся доступно чтение. При этом у пользователя должны быть и соответствующие права Linux на сам каталог.

### Результаты проверки

| Ресурс | Пользователь | Чтение | Запись |
|---|---|---|---|
| public21 | Гость | Да | Нет |
| private21 | teach21 | Список файлов | Да |
| team21 | teach21 | Список файлов | Да |
| class21 | teach21 | Да | Да |
| class21 | stud21 | Да | Нет |
| class21 | other21 | Нет | Нет |

### Пользователи и каталоги

```console
/usr/bin/smbclient
/usr/sbin/smbd
/usr/bin/smbpasswd
/usr/bin/testparm
/usr/bin/python3
$ groupadd teachers
$ groupadd students
$ groupadd team21
$ useradd -M -s /usr/sbin/nologin -G teachers,team21 teach21
$ useradd -M -s /usr/sbin/nologin -G students stud21
$ useradd -M -s /usr/sbin/nologin other21
$ id teach21
uid=1003(teach21) gid=1008(teach21) группы=1008(teach21),1005(teachers),1007(team21)
$ id stud21
uid=1004(stud21) gid=1009(stud21) группы=1009(stud21),1006(students)
$ id other21
uid=1005(other21) gid=1010(other21) группы=1010(other21)
$ mkdir -p /srv/samba21/public /srv/samba21/private /srv/samba21/team /srv/samba21/class
$ chmod 755 /srv/samba21 /srv/samba21/public
$ echo sample | tee /srv/samba21/public/readme.txt /srv/samba21/class/readme.txt
sample
$ chmod 644 /srv/samba21/public/readme.txt /srv/samba21/class/readme.txt
$ chown teach21 /srv/samba21/private
$ chmod 700 /srv/samba21/private
$ chgrp team21 /srv/samba21/team
$ chmod 2770 /srv/samba21/team
$ chgrp teachers /srv/samba21/class
$ chmod 2775 /srv/samba21/class
$ ls -ld /srv/samba21/class /srv/samba21/private /srv/samba21/public /srv/samba21/team
drwxrwsr-x 2 root    teachers 4096 дек 10 15:24 /srv/samba21/class
drwx------ 2 teach21 root     4096 дек 10 15:24 /srv/samba21/private
drwxr-xr-x 2 root    root     4096 дек 10 15:24 /srv/samba21/public
drwxrws--- 2 root    team21   4096 дек 10 15:24 /srv/samba21/team
$ mktemp -d /run/smb21.XXXXXXXX
$ mkdir -p /run/smb21.2u42KRUz/lock /run/smb21.2u42KRUz/pid /run/smb21.2u42KRUz/state /run/smb21.2u42KRUz/cache /run/smb21.2u42KRUz/private
```

### Конфигурация общих папок

```console
$ cat /etc/samba/lab21.conf
[global]
    workgroup = SAMBA
    security = user
    interfaces = 127.0.0.1
    bind interfaces only = yes
    smb ports = 1445
    map to guest = Bad User
    pid directory = /run/smb21.2u42KRUz/pid
    lock directory = /run/smb21.2u42KRUz/lock
    state directory = /run/smb21.2u42KRUz/state
    cache directory = /run/smb21.2u42KRUz/cache
    private dir = /run/smb21.2u42KRUz/private
    load printers = no
    disable spoolss = yes
[public21]
    path = /srv/samba21/public
    guest ok = yes
    read only = yes
[private21]
    path = /srv/samba21/private
    valid users = teach21
    read only = no
[team21]
    path = /srv/samba21/team
    valid users = @team21
    force group = team21
    read only = no
    force create mode = 0660
    force directory mode = 0770
[class21]
    path = /srv/samba21/class
    valid users = @teachers @students
    read only = yes
    write list = @teachers
    force create mode = 0664
$ testparm -s /etc/samba/lab21.conf
Load smb config files from /etc/samba/lab21.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

# Global parameters
[global]
	bind interfaces only = Yes
	cache directory = /run/smb21.2u42KRUz/cache
	disable spoolss = Yes
	interfaces = 127.0.0.1
	load printers = No
	lock directory = /run/smb21.2u42KRUz/lock
	map to guest = Bad User
	pid directory = /run/smb21.2u42KRUz/pid
	private dir = /run/smb21.2u42KRUz/private
	security = USER
	server smb transports = 1445
	state directory = /run/smb21.2u42KRUz/state
	workgroup = SAMBA
	idmap config * : backend = tdb

[public21]
	guest ok = Yes
	path = /srv/samba21/public

[private21]
	path = /srv/samba21/private
	read only = No
	valid users = teach21

[team21]
	force create mode = 0660
	force directory mode = 0770
	force group = team21
	path = /srv/samba21/team
	read only = No
	valid users = @team21

[class21]
	force create mode = 0664
	path = /srv/samba21/class
	valid users = @teachers @students
	write list = @teachers
smbpasswd -c /etc/samba/lab21.conf -s -a teach21
Added user teach21.
smbpasswd -c /etc/samba/lab21.conf -s -a stud21
Added user stud21.
smbpasswd -c /etc/samba/lab21.conf -s -a other21
Added user other21.
$ setsid smbd -F --no-process-group -s /etc/samba/lab21.conf </dev/null &
$ ss -lntup | grep -E 'smbd|nmbd'
tcp   LISTEN 0      50         127.0.0.1:1445      0.0.0.0:*    users:(("smbd",pid=41447,fd=28))         
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=39998,fd=29))         
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=39998,fd=30))         
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=39998,fd=27))         
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=39998,fd=28))         
```

В выводе `ss` основной процесс слушал TCP-порты 139 и 445, а тестовый — 1445 только на `127.0.0.1`. Строк для UDP у `smbd` и `nmbd` в этом выводе нет.

### Проверка доступа через smbclient

```console
$ smbclient //127.0.0.1/public21 -p 1445 -N -U guest21 -c 'ls; put /etc/hostname denied.txt'
  .                                   D        0  Thu Dec 10 15:24:30 2026
  ..                                  D        0  Thu Dec 10 15:24:30 2026
  readme.txt                          N        7  Thu Dec 10 15:24:30 2026

		15454048 blocks of size 1024. 13065172 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \denied.txt
$ smbclient //127.0.0.1/private21 -p 1445 -A /run/smb21.2u42KRUz/teach21.auth -c 'put /etc/hostname check21.txt; ls'
putting file /etc/hostname as \check21.txt (0,5 kB/s) (average 0,5 kB/s)
  .                                   D        0  Thu Dec 10 15:24:34 2026
  ..                                  D        0  Thu Dec 10 15:24:34 2026
  check21.txt                         A       11  Thu Dec 10 15:24:34 2026

		15454048 blocks of size 1024. 13065164 blocks available
$ smbclient //127.0.0.1/team21 -p 1445 -A /run/smb21.2u42KRUz/teach21.auth -c 'put /etc/hostname check21.txt; ls'
putting file /etc/hostname as \check21.txt (5,4 kB/s) (average 5,4 kB/s)
  .                                   D        0  Thu Dec 10 15:24:34 2026
  ..                                  D        0  Thu Dec 10 15:24:34 2026
  check21.txt                         A       11  Thu Dec 10 15:24:34 2026

		15454048 blocks of size 1024. 13065160 blocks available
$ smbclient //127.0.0.1/class21 -p 1445 -A /run/smb21.2u42KRUz/teach21.auth -c 'put /etc/hostname check21.txt; ls'
putting file /etc/hostname as \check21.txt (5,4 kB/s) (average 5,4 kB/s)
  .                                   D        0  Thu Dec 10 15:24:34 2026
  ..                                  D        0  Thu Dec 10 15:24:34 2026
  check21.txt                         A       11  Thu Dec 10 15:24:34 2026
  readme.txt                          N        7  Thu Dec 10 15:24:30 2026

		15454048 blocks of size 1024. 13065156 blocks available
$ smbclient //127.0.0.1/class21 -p 1445 -A /run/smb21.2u42KRUz/stud21.auth -c 'get check21.txt /dev/null; put /etc/hostname denied21.txt'
getting file \check21.txt of size 11 as /dev/null (0,7 KiloBytes/sec) (average 0,7 KiloBytes/sec)
NT_STATUS_ACCESS_DENIED opening remote file \denied21.txt
$ smbclient //127.0.0.1/class21 -p 1445 -A /run/smb21.2u42KRUz/other21.auth -c ls
tree connect failed: NT_STATUS_ACCESS_DENIED
```

### Вывод

На ресурсе `class21` пользователь `teach21` записал файл размером 11 байт. Пользователь `stud21` скачал его, но получил отказ при записи. Пользователь `other21` не смог открыть ресурс. Таким образом, ограничение прав сработало для всех трёх учётных записей.
