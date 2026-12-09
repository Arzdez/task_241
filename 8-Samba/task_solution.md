# Шарим

## 1. Установка пакета Samba

Установлены пакеты `samba`, `samba-client` и `samba-common-tools`:

```bash
sudo apt-get install -y samba samba-client
sudo apt-get install -y samba-common-tools
```

## 2. Что такое общий сетевой ресурс и зачем он может быть нужен?

**Общий сетевой ресурс** - это каталог на сервере, предоставленный в совместный доступ по сети. Он нужен для: централизованного хранения и обмена файлами между разными ОС, разграничения прав доступа по пользователям и группам, упрощения резервного копирования и совместной работы в локальной сети.

## 3–6. Подготовка пользователей, групп, каталогов и настройка `/etc/samba/smb.conf`

### Создание групп и пользователей

Созданы группы `smbgroup`, `teachers`, `students`, а также пользователи `teacher1`, `student1`, `outsider` с добавлением в базу паролей Samba:

```bash
sudo groupadd smbgroup && sudo groupadd teachers && sudo groupadd students
sudo useradd -M -s /sbin/nologin -G smbgroup,teachers teacher1
sudo useradd -M -s /sbin/nologin -G students student1
sudo useradd -M -s /sbin/nologin outsider
printf "123456\n123456\n" | sudo smbpasswd -a -s teacher1
printf "123456\n123456\n" | sudo smbpasswd -a -s student1
printf "123456\n123456\n" | sudo smbpasswd -a -s outsider
```

### Каталоги, опубликованные по SMB, и права ФС

```bash
sudo mkdir -p /srv/samba/{public,private,group_share,school}
echo "Public read-only file" | sudo tee /srv/samba/public/readme.txt > /dev/null
echo "School info file" | sudo tee /srv/samba/school/info.txt > /dev/null
sudo chmod 755 /srv/samba/public && sudo chmod 777 /srv/samba/private
sudo chown root:smbgroup /srv/samba/group_share && sudo chmod 2770 /srv/samba/group_share
sudo chown root:teachers /srv/samba/school && sudo chmod 2775 /srv/samba/school
ls -ld /srv/samba/*
```

Полученный результат:

```text
drwxrws--- 2 root smbgroup 4096 Dec  7 18:17 /srv/samba/group_share
drwxrwxrwx 2 root root     4096 Dec  7 18:17 /srv/samba/private
drwxr-xr-x 2 root root     4096 Dec  7 18:17 /srv/samba/public
drwxrwsr-x 2 root teachers 4096 Dec  7 18:17 /srv/samba/school
```

### Конфигурация `/etc/samba/smb.conf`

Перед изменением создана резервная копия `/etc/samba/smb.conf.bak`. В `/etc/samba/smb.conf` настроены глобальные параметры и четыре ресурса:

```ini
[global]
        workgroup = SAMBA
        security = user
        map to guest = bad user
        passdb backend = tdbsam

[public]
        comment = Public Read-Only Share
        path = /srv/samba/public
        browseable = yes
        read only = yes
        guest ok = yes
        guest only = yes

[private]
        comment = Private Authenticated Share
        path = /srv/samba/private
        browseable = yes
        read only = no
        guest ok = no

[group_share]
        comment = Group Full Access Share
        path = /srv/samba/group_share
        browseable = yes
        valid users = @smbgroup
        read only = no
        create mask = 0660
        directory mask = 0770

[school]
        comment = School Share (teachers RW, students RO)
        path = /srv/samba/school
        browseable = yes
        valid users = @teachers, @students
        read only = yes
        write list = @teachers
        create mask = 0664
        directory mask = 0775
```

## 7. Проверка доступа от имени разных пользователей

### Гостевой ресурс `[public]` (без пароля, только чтение)

```bash
smbclient //localhost/public -N -c 'ls; put /etc/hosts test.txt'
```

```text
  .                                   D        0  Mon Dec  7 18:17:53 2026
  ..                                  D        0  Mon Dec  7 18:17:53 2026
  readme.txt                          N       22  Mon Dec  7 18:17:53 2026

                15454048 blocks of size 1024. 13077528 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \test.txt
```

### Ресурс `[school]` - пользователь с полными правами (`teacher1`, группа `teachers`)

```bash
smbclient //localhost/school -U teacher1%123456 -c 'put /etc/hosts teacher_test.txt; ls'
```

```text
putting file /etc/hosts as \teacher_test.txt (79.9 kB/s) (average 79.9 kB/s)
  .                                   D        0  Mon Dec  7 18:25:33 2026
  ..                                  D        0  Mon Dec  7 18:25:33 2026
  info.txt                            N       17  Mon Dec  7 18:17:53 2026
  teacher_test.txt                    A      736  Mon Dec  7 18:25:33 2026

                15454048 blocks of size 1024. 13077508 blocks available
```

### Ресурс `[school]` - пользователь только с чтением (`student1`, группа `students`)

```bash
smbclient //localhost/school -U student1%123456 -c 'ls; put /etc/hosts student_test.txt'
```

```text
  .                                   D        0  Mon Dec  7 18:25:33 2026
  ..                                  D        0  Mon Dec  7 18:25:33 2026
  info.txt                            N       17  Mon Dec  7 18:17:53 2026
  teacher_test.txt                    A      736  Mon Dec  7 18:25:33 2026

                15454048 blocks of size 1024. 13077508 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \student_test.txt
```

### Ресурс `[school]` - пользователь без разрешений (`outsider`)

```bash
smbclient //localhost/school -U outsider%123456 -c 'ls'
```

```text
tree connect failed: NT_STATUS_ACCESS_DENIED
```

## 8. Проверка конфигурации Samba штатной командой до запуска/перезапуска

Использованные команды:

```bash
testparm -s && sudo systemctl enable --now smb.service nmb.service
```

Полученный результат:

```text
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

# Global parameters
[global]
        map to guest = Bad User
        security = USER
        workgroup = SAMBA
        idmap config * : backend = tdb


[public]
        comment = Public Read-Only Share
        guest ok = Yes
        guest only = Yes
        path = /srv/samba/public


[private]
        comment = Private Authenticated Share
        path = /srv/samba/private
        read only = No


[group_share]
        comment = Group Full Access Share
        create mask = 0660
        directory mask = 0770
        path = /srv/samba/group_share
        read only = No
        valid users = @smbgroup


[school]
        comment = School Share (teachers RW, students RO)
        create mask = 0664
        directory mask = 0775
        path = /srv/samba/school
        valid users = @teachers @students
        write list = @teachers
```

Конфигурация проверена без ошибок, службы `smb.service` и `nmb.service` включены и запущены.

## 9. Слушающие TCP/UDP-порты Samba

Использованная команда:

```bash
sudo ss -tulnp | grep -E 'smbd|nmbd'
```

Полученный результат:

```text
udp   UNCONN 0      0      192.168.6.255:137       0.0.0.0:*    users:(("nmbd",pid=9306,fd=15))
udp   UNCONN 0      0      192.168.6.110:137       0.0.0.0:*    users:(("nmbd",pid=9306,fd=14))
udp   UNCONN 0      0            0.0.0.0:137       0.0.0.0:*    users:(("nmbd",pid=9306,fd=12))
udp   UNCONN 0      0      192.168.6.255:138       0.0.0.0:*    users:(("nmbd",pid=9306,fd=17))
udp   UNCONN 0      0      192.168.6.110:138       0.0.0.0:*    users:(("nmbd",pid=9306,fd=16))
udp   UNCONN 0      0            0.0.0.0:138       0.0.0.0:*    users:(("nmbd",pid=9306,fd=13))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=9308,fd=29))
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=9308,fd=30))
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=9308,fd=27))
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=9308,fd=28))
```

Samba слушает TCP-порты `445` и `139` и UDP-порты `137` и `138`.