# Шарим

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

1. Установите пакет Samba.
2. Что такое общий сетевой ресурс и зачем он может быть нужен?
3. Создайте общую папку без пароля с доступом только на чтение.
4. Создайте общую папку с аутентификацией и правами на чтение и запись.
5. Создайте общую папку с доступом для отдельной группы с полными правами.
6. Создайте общий ресурс, для которого:
   - группа `teachers` имеет чтение и запись;
   - группа `students` имеет только чтение;
   - пользователи, не входящие в эти группы, не имеют доступа.
7. Проверьте доступ к ресурсу минимум от имени трёх разных пользователей.
8. Проверьте конфигурацию Samba штатной командой до перезапуска службы.
9. Покажите, какие TCP/UDP-порты слушает Samba после запуска.

## Критерии приёмки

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

## Выполнение задания

### 1. Установка Samba

Установил сервер Samba и клиент `smbclient`. Запрос к RPM показал установленные версии, а `systemctl` обнаружил службы `smb.service` и `nmb.service`.

```console
[student@student-12 ~]$ sudo apt-get install samba samba-client
```

```console
[student@student-12 ~]$ rpm -q samba samba-client
samba-4.23.13-alt1.x86_64
samba-client-4.23.13-alt1.x86_64
[student@student-12 ~]$ systemctl list-unit-files 'smb*' 'nmb*' 'samba*' --no-pager
UNIT FILE          STATE    PRESET
nmb.service        disabled disabled
samba-bgqd.service disabled disabled
smb.service        disabled disabled

3 unit files listed.
```

Для `testparm` понадобился пакет `samba-common-tools`. После тайм-аута зеркала APT скачал RPM той же версии с зеркала Yandex и передал его на сервер через `scp`. Импортировал ключ подписи Sisyphus из установленного набора ключей ALT Linux, проверил подпись RPM и установил пакет.

```console
[student@student-12 ~]$ key_dir=$(mktemp -d)
[student@student-12 ~]$ gpg --batch --homedir "$key_dir" --no-default-keyring --keyring /usr/lib/alt-gpgkeys/pubring.gpg --armor --export FF979DEDDA2773BB > "$key_dir/sisyphus.asc"
gpg: keyring `/tmp/.private/student/tmp.EUhJsVyoig/secring.gpg' created
[student@student-12 ~]$ test -s "$key_dir/sisyphus.asc" && sudo rpm --import "$key_dir/sisyphus.asc"
[student@student-12 ~]$ rpm -K ~/samba-common-tools-4.23.13-alt1.x86_64.rpm
/home/student/samba-common-tools-4.23.13-alt1.x86_64.rpm: rsa sha1 md5 gpg OK
[student@student-12 ~]$ sudo rpm -Uvh ~/samba-common-tools-4.23.13-alt1.x86_64.rpm
Preparing...                            ######################################################################### [100%]
Updating / installing...
1: samba-common-tools-4.23.13-alt1      ######################################################################### [100%]
Running /usr/lib/rpm/posttrans-filetriggers
```

### 2. Назначение общего сетевого ресурса

Общий сетевой ресурс — это папка, принтер или другой ресурс, к которому клиенты обращаются по сети. Samba публикует общие папки по протоколу SMB. Например, преподаватели могут обновлять учебные материалы в одном каталоге, а студенты — открывать и скачивать их.

### 3. Гостевая папка только для чтения

Создал каталог `/srv/samba/lab-guest` и тестовый файл. Перед изменением конфигурации сохранил исходный `smb.conf` как `/etc/samba/smb.conf.before-samba-lab`. В секции `[global]` добавил `map to guest = Bad User`, чтобы Samba сопоставляла неизвестное имя пользователя с гостевой учётной записью.

```console
[student@student-12 ~]$ sudo install -d -m 0755 /srv/samba/lab-guest
[student@student-12 ~]$ printf '%s\n' 'Гостевой файл. Доступ только на чтение.' | sudo tee /srv/samba/lab-guest/readme.txt >/dev/null
[student@student-12 ~]$ sudo chmod 0644 /srv/samba/lab-guest/readme.txt
[student@student-12 ~]$ sudo cp -a -- /etc/samba/smb.conf /etc/samba/smb.conf.before-samba-lab
```

Добавленные параметры `/etc/samba/smb.conf`:

```ini
[global]
        map to guest = Bad User

[lab-guest]
        path = /srv/samba/lab-guest
        guest ok = yes
        guest only = yes
        read only = yes
```

После проверки конфигурации запустил службу. Через `smbclient` скачал `readme.txt` без пароля и получил отказ при попытке загрузить файл.

```console
[student@student-12 ~]$ sudo systemctl start smb.service
[student@student-12 ~]$ systemctl is-active smb.service
active
[student@student-12 ~]$ smbclient //127.0.0.1/lab-guest -N -U lab-guest-check -c 'ls; get readme.txt /dev/null'
  .                                   D        0  Sun Dec  6 15:51:59 2026
  ..                                  D        0  Sun Dec  6 15:51:59 2026
  readme.txt                          N       72  Sun Dec  6 15:51:59 2026

                15454048 blocks of size 1024. 13085496 blocks available
getting file \readme.txt of size 72 as /dev/null (70.3 KiloBytes/sec) (average 70.3 KiloBytes/sec)
[student@student-12 ~]$ smbclient //127.0.0.1/lab-guest -N -U lab-guest-check -c 'put /etc/hostname guest-write-test.txt'
NT_STATUS_ACCESS_DENIED opening remote file \guest-write-test.txt
```

### 4. Папка с аутентификацией, чтением и записью

Создал учётную запись `smboutsider` и назначил её владельцем `/srv/samba/lab-auth`. Каталог с правами `0700` доступен владельцу, а в настройках Samba ресурс разрешён только этой учётной записи.

```console
[student@student-12 ~]$ sudo useradd -M -s /bin/false smboutsider
[student@student-12 ~]$ sudo smbpasswd -a smboutsider
New SMB password:
Retype new SMB password:
Added user smboutsider.
[student@student-12 ~]$ sudo install -d -o smboutsider -m 0700 /srv/samba/lab-auth
```

```ini
[lab-auth]
        path = /srv/samba/lab-auth
        guest ok = no
        valid users = smboutsider
        read only = no
```

После входа по паролю загрузил тестовый файл, прочитал его и выполнил удаление.

```console
[student@student-12 ~]$ smbclient //127.0.0.1/lab-auth -U smboutsider -c 'put /etc/hostname auth-test.txt; get auth-test.txt /dev/null; del auth-test.txt'
Password for [SAMBA\smboutsider]:
putting file /etc/hostname as \auth-test.txt (0.3 kB/s) (average 0.3 kB/s)
getting file \auth-test.txt of size 11 as /dev/null (10.7 KiloBytes/sec) (average 10.7 KiloBytes/sec)
```

### 5. Папка для отдельной группы с полными правами

Для `/srv/samba/lab-group` создал группу `smbfull`. Пользователь `smbteacher` входит в неё и в группы для ресурса из пункта 6. Права `2770` разрешают владельцу и группе чтение, запись и проход в каталог. Бит `setgid` обеспечивает наследование группы каталога новыми файлами и подкаталогами.

```console
[student@student-12 ~]$ sudo groupadd -f smbfull
[student@student-12 ~]$ sudo groupadd -f teachers
[student@student-12 ~]$ sudo groupadd -f smbcourse
[student@student-12 ~]$ sudo useradd -M -s /bin/false -G teachers,smbfull,smbcourse smbteacher
[student@student-12 ~]$ sudo smbpasswd -a smbteacher
[student@student-12 ~]$ sudo install -d -o root -g smbfull -m 2770 /srv/samba/lab-group
[student@student-12 ~]$ id smbteacher
uid=1002(smbteacher) gid=1007(smbteacher) groups=1007(smbteacher),1003(teachers),1005(smbfull),1006(smbcourse)
```

```ini
[lab-group]
        path = /srv/samba/lab-group
        guest ok = no
        valid users = @smbfull
        read only = no
        create mask = 0660
        force create mode = 0660
        directory mask = 0770
        force directory mode = 0770
```

Через SMB создал подкаталог, загрузил и переименовал файл, прочитал его под новым именем, удалил файл и подкаталог. После удаления в списке остались `.` и `..`.

```console
[student@student-12 ~]$ smbclient //127.0.0.1/lab-group -U smbteacher -c 'mkdir group-test; put /etc/hostname group-test/original.txt; rename group-test/original.txt group-test/renamed.txt; get group-test/renamed.txt /dev/null; del group-test/renamed.txt; rmdir group-test; ls'
Password for [SAMBA\smbteacher]:
putting file /etc/hostname as \group-test\original.txt (10.7 kB/s) (average 10.7 kB/s)
getting file \group-test\renamed.txt of size 11 as /dev/null (10.7 KiloBytes/sec) (average 10.7 KiloBytes/sec)
  .                                   D        0  Sun Dec  6 15:54:50 2026
  ..                                  D        0  Sun Dec  6 15:54:50 2026

                15454048 blocks of size 1024. 13085424 blocks available
```

### 6. Ресурс с разными правами для преподавателей и студентов

Ресурс `lab-course` публикует `/srv/samba/lab-courses/materials`. Доступ по SMB разрешён группам `teachers` и `students`. Параметр `read only = yes` задаёт чтение, а `write list = @teachers` разрешает преподавателям запись. Родительский каталог с правами `0750` разрешает проход владельцу `root` и группе `smbcourse`, в которую входят обе тестовые учётные записи с доступом к ресурсу. Опубликованный каталог принадлежит группе `teachers` и разрешает ей запись на уровне файловой системы.

```console
[student@student-12 ~]$ sudo groupadd -f students
[student@student-12 ~]$ sudo useradd -M -s /bin/false -G students,smbcourse smbstudent
[student@student-12 ~]$ sudo smbpasswd -a smbstudent
New SMB password:
Retype new SMB password:
Added user smbstudent.
[student@student-12 ~]$ sudo install -d -o root -g smbcourse -m 0750 /srv/samba/lab-courses
[student@student-12 ~]$ sudo install -d -o root -g teachers -m 2775 /srv/samba/lab-courses/materials
[student@student-12 ~]$ printf '%s\n' 'Учебные материалы Samba' | sudo tee /srv/samba/lab-courses/materials/readme.txt >/dev/null
[student@student-12 ~]$ sudo chmod 0644 /srv/samba/lab-courses/materials/readme.txt
[student@student-12 ~]$ sudo ls -ld /srv/samba/lab-guest /srv/samba/lab-auth /srv/samba/lab-group /srv/samba/lab-courses /srv/samba/lab-courses/materials
drwx------ 2 smboutsider root      4096 Dec  6 15:53 /srv/samba/lab-auth
drwxr-x--- 3 root        smbcourse 4096 Dec  6 15:53 /srv/samba/lab-courses
drwxrwsr-x 2 root        teachers  4096 Dec  6 15:53 /srv/samba/lab-courses/materials
drwxrws--- 2 root        smbfull   4096 Dec  6 15:53 /srv/samba/lab-group
drwxr-xr-x 2 root        root      4096 Dec  6 15:51 /srv/samba/lab-guest
```

```ini
[lab-course]
        path = /srv/samba/lab-courses/materials
        guest ok = no
        valid users = @teachers @students
        read only = yes
        write list = @teachers
        create mask = 0664
        force create mode = 0664
        directory mask = 0775
        force directory mode = 0775
```

### 7. Проверка ресурса от имени трёх пользователей

Подключался к одному ресурсу `lab-course` через `smbclient` по адресу `127.0.0.1`. Для каждой проверки вводил пароль соответствующей учётной записи Samba.

```console
[student@student-12 ~]$ id smbteacher
uid=1002(smbteacher) gid=1007(smbteacher) groups=1007(smbteacher),1003(teachers),1005(smbfull),1006(smbcourse)
[student@student-12 ~]$ id smbstudent
uid=1003(smbstudent) gid=1008(smbstudent) groups=1008(smbstudent),1004(students),1006(smbcourse)
[student@student-12 ~]$ id smboutsider
uid=1004(smboutsider) gid=1009(smboutsider) groups=1009(smboutsider)
```

Пользователь `smbteacher` записал и прочитал файл. Пользователь `smbstudent` прочитал тот же файл, а попытка записи вернула `NT_STATUS_ACCESS_DENIED`. Пользователь `smboutsider` ранее успешно вошёл в `lab-auth`, но при открытии `lab-course` получил отказ на этапе подключения к ресурсу.

```console
[student@student-12 ~]$ smbclient //127.0.0.1/lab-course -U smbteacher -c 'put /etc/hostname teacher-proof.txt; get teacher-proof.txt /dev/null'
Password for [SAMBA\smbteacher]:
putting file /etc/hostname as \teacher-proof.txt (5.4 kB/s) (average 5.4 kB/s)
getting file \teacher-proof.txt of size 11 as /dev/null (10.7 KiloBytes/sec) (average 10.7 KiloBytes/sec)

[student@student-12 ~]$ smbclient //127.0.0.1/lab-course -U smbstudent -c 'get teacher-proof.txt /dev/null; put /etc/hostname student-write-test.txt'
Password for [SAMBA\smbstudent]:
getting file \teacher-proof.txt of size 11 as /dev/null (5.4 KiloBytes/sec) (average 5.4 KiloBytes/sec)
NT_STATUS_ACCESS_DENIED opening remote file \student-write-test.txt

[student@student-12 ~]$ smbclient //127.0.0.1/lab-course -U smboutsider -c 'ls'
Password for [SAMBA\smboutsider]:
tree connect failed: NT_STATUS_ACCESS_DENIED
```

### 8. Проверка конфигурации до перезапуска

Проверил итоговый `/etc/samba/smb.conf` штатной командой `testparm -s`. Утилита сообщила `Loaded services file OK.` и вывела параметры ресурсов. После успешной проверки перезапустил `smb.service` и получил состояние `active`.

```console
[student@student-12 ~]$ sudo testparm -s /etc/samba/smb.conf
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE
```

Фрагмент вывода `testparm` с созданными ресурсами:

```ini
[lab-guest]
        guest ok = Yes
        guest only = Yes
        path = /srv/samba/lab-guest


[lab-auth]
        path = /srv/samba/lab-auth
        read only = No
        valid users = smboutsider


[lab-group]
        create mask = 0660
        directory mask = 0770
        force create mode = 0660
        force directory mode = 0770
        path = /srv/samba/lab-group
        read only = No
        valid users = @smbfull


[lab-course]
        create mask = 0664
        directory mask = 0775
        force create mode = 0664
        force directory mode = 0775
        path = /srv/samba/lab-courses/materials
        valid users = @teachers @students
        write list = @teachers
```

```console
[student@student-12 ~]$ sudo systemctl restart smb.service
[student@student-12 ~]$ systemctl is-active smb.service
active
```

### 9. Слушающие TCP- и UDP-порты

Запустил `nmb.service` и проверил сокеты обеих служб. По выводу `ss` процесс `smbd` слушает TCP-порты `139` и `445` по IPv4 и IPv6. Процесс `nmbd` слушает UDP-порты `137` и `138` по IPv4.

```console
[student@student-12 ~]$ sudo systemctl start nmb.service
[student@student-12 ~]$ systemctl is-active smb.service nmb.service
active
active
[student@student-12 ~]$ sudo ss -lntup | awk 'NR == 1 || /smbd|nmbd/'
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
udp   UNCONN 0      0      192.168.6.255:137       0.0.0.0:*    users:(("nmbd",pid=5327,fd=15))
udp   UNCONN 0      0      192.168.6.112:137       0.0.0.0:*    users:(("nmbd",pid=5327,fd=14))
udp   UNCONN 0      0            0.0.0.0:137       0.0.0.0:*    users:(("nmbd",pid=5327,fd=12))
udp   UNCONN 0      0      192.168.6.255:138       0.0.0.0:*    users:(("nmbd",pid=5327,fd=17))
udp   UNCONN 0      0      192.168.6.112:138       0.0.0.0:*    users:(("nmbd",pid=5327,fd=16))
udp   UNCONN 0      0            0.0.0.0:138       0.0.0.0:*    users:(("nmbd",pid=5327,fd=13))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=5284,fd=29))
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=5284,fd=30))
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=5284,fd=27))
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=5284,fd=28))
```
