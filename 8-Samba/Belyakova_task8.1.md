# Шарим

## 1. Установка пакета Samba

Для развёртывания файлового сервера SMB/CIFS, консольного клиента проверки и утилиты проверки конфигурации (`testparm`) в ALT Linux выполнены команды:

```bash
sudo apt-get install -y samba samba-client samba-common-tools
```

## 2. Что такое общий сетевой ресурс и зачем он может быть нужен?

**Общий сетевой ресурс (share / «шара»)** — это каталог (или принтер) на сервере, опубликованный по сетевому протоколу (например, SMB/CIFS в Samba), к которому пользователи и клиентские машины могут подключаться по локальной сети как к локальной папке для просмотра, чтения или записи файлов.

**Зачем он нужен:**
1. **Централизованное хранение и совместная работа:** позволяет сотрудникам или студентам работать с общими документами и материалами в едином хранилище с разграничением прав доступа (`чтение` / `запись`).
2. **Кроссплатформенность:** протокол SMB/CIFS нативно поддерживается в Windows, Linux и macOS без установки стороннего ПО на клиентских рабочих станциях.
3. **Удобство резервного копирования и администрирования:** все важные данные находятся на одном сервере, где проще организовать бэкапы, квоты и аудит доступа.

## 3–6. Создание групп, пользователей, каталогов и конфигурация `/etc/samba/smb.conf`

### Команды создания групп, системных и Samba-пользователей:

```bash
sudo groupadd smbgroup
sudo groupadd teachers
sudo groupadd students

sudo useradd -M -s /sbin/nologin -G smbgroup smbuser
sudo useradd -M -s /sbin/nologin -G teachers teacher1
sudo useradd -M -s /sbin/nologin -G students student1
sudo useradd -M -s /sbin/nologin outsider

for u in smbuser teacher1 student1 outsider; do
    printf 'SmbPass2026!\nSmbPass2026!\n' | sudo smbpasswd -a -s "$u"
done
```

### Создание каталогов, опубликованных по SMB, и настройка прав ФС:

- `/srv/samba/public` — общий ресурс без пароля только на чтение;
- `/srv/samba/auth_rw` — общий ресурс с аутентификацией на чтение и запись;
- `/srv/samba/group_share` — доступ только для группы `smbgroup` с полными правами;
- `/srv/samba/edu_share` — ресурс для группы `teachers` (чтение и запись) и группы `students` (только чтение).

```bash
sudo mkdir -p /srv/samba/{public,auth_rw,group_share,edu_share}
echo "Public info file" | sudo tee /srv/samba/public/readme.txt > /dev/null
echo "Edu materials" | sudo tee /srv/samba/edu_share/lecture1.txt > /dev/null

sudo chmod 755 /srv/samba/public
sudo chmod 777 /srv/samba/auth_rw
sudo chown root:smbgroup /srv/samba/group_share && sudo chmod 2770 /srv/samba/group_share
sudo chown root:teachers /srv/samba/edu_share && sudo chmod 2775 /srv/samba/edu_share
```

### Фрагменты `/etc/samba/smb.conf` для глобальных параметров и всех созданных ресурсов:

```ini
[global]
   workgroup = WORKGROUP
   server string = ALT Linux Samba Server
   security = user
   map to guest = Bad User
   log file = /var/log/samba/log.%m
   max log size = 50

[public]
   comment = Public Read-Only Share
   path = /srv/samba/public
   browseable = yes
   guest ok = yes
   read only = yes

[auth_rw]
   comment = Authenticated Read-Write Share
   path = /srv/samba/auth_rw
   browseable = yes
   guest ok = no
   valid users = smbuser, teacher1, student1
   read only = no

[group_share]
   comment = Group Full Access Share
   path = /srv/samba/group_share
   browseable = yes
   guest ok = no
   valid users = @smbgroup
   read only = no
   create mask = 0660
   directory mask = 0770

[edu_share]
   comment = Teachers RW and Students RO
   path = /srv/samba/edu_share
   browseable = yes
   guest ok = no
   valid users = @teachers, @students
   read list = @students
   write list = @teachers
   create mask = 0664
   directory mask = 0775
```

## 7. Проверка доступа к ресурсам от имени разных пользователей

### 7.1) Гостевой доступ без пароля к `[public]` (чтение разрешено)

```bash
smbclient //127.0.0.1/public -N -c "ls; get readme.txt /tmp/r.txt"
```

Результат:

```text
  .                                   D        0  Tue Dec  8 13:25:51 2026
  ..                                  D        0  Tue Dec  8 13:25:51 2026
  readme.txt                          N       17  Tue Dec  8 13:25:51 2026

                15454048 blocks of size 1024. 13085888 blocks available
getting file \readme.txt of size 17 as /tmp/r.txt (8.3 KiloBytes/sec) (average 8.3 KiloBytes/sec)
```

### 7.2) Пользователь `teacher1` (группа `teachers`) — полные права (чтение и запись) на `[edu_share]`

```bash
smbclient //127.0.0.1/edu_share -U "teacher1%SmbPass2026!" -c "ls; put /tmp/t.txt teacher_note.txt; ls"
```

Результат:

```text
  .                                   D        0  Tue Dec  8 13:25:52 2026
  ..                                  D        0  Tue Dec  8 13:25:52 2026
  lecture1.txt                        N       14  Tue Dec  8 13:25:52 2026

                15454048 blocks of size 1024. 13085872 blocks available
putting file /tmp/t.txt as \teacher_note.txt (6.3 kB/s) (average 6.3 kB/s)
  .                                   D        0  Tue Dec  8 13:27:22 2026
  ..                                  D        0  Tue Dec  8 13:27:22 2026
  lecture1.txt                        N       14  Tue Dec  8 13:25:52 2026
  teacher_note.txt                    A       13  Tue Dec  8 13:27:22 2026
```

### 7.3) Пользователь `student1` (группа `students`) — только чтение на `[edu_share]` (запись запрещена)

```bash
smbclient //127.0.0.1/edu_share -U "student1%SmbPass2026!" -c "ls; put /tmp/s.txt student_note.txt"
```

Результат:

```text
  .                                   D        0  Tue Dec  8 13:27:22 2026
  ..                                  D        0  Tue Dec  8 13:27:22 2026
  lecture1.txt                        N       14  Tue Dec  8 13:25:52 2026
  teacher_note.txt                    A       13  Tue Dec  8 13:27:22 2026

                15454048 blocks of size 1024. 13085868 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \student_note.txt
```

### 7.4) Пользователь `outsider` (не входит в разрешённые группы) — полный отказ в доступе к `[edu_share]`

```bash
smbclient //127.0.0.1/edu_share -U "outsider%SmbPass2026!" -c "ls"
```

Результат:

```text
tree connect failed: NT_STATUS_ACCESS_DENIED
```

### 7.5) Пользователь `smbuser` (группа `smbgroup`) — полные права на групповой ресурс `[group_share]`

```bash
smbclient //127.0.0.1/group_share -U "smbuser%SmbPass2026!" -c "put /tmp/t.txt group_file.txt; ls"
```

Результат:

```text
putting file /tmp/t.txt as \group_file.txt (6.3 kB/s) (average 6.3 kB/s)
  .                                   D        0  Tue Dec  8 13:27:22 2026
  ..                                  D        0  Tue Dec  8 13:27:22 2026
  group_file.txt                      A       13  Tue Dec  8 13:27:22 2026
```

## 8. Проверка конфигурации Samba штатной командой до перезапуска службы

Использованная команда:

```bash
testparm -s
```

Полученный результат:

```text
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

# Global parameters
[global]
        log file = /var/log/samba/log.%m
        map to guest = Bad User
        max log size = 50
        security = USER
        server string = ALT Linux Samba Server
        idmap config * : backend = tdb


[public]
        comment = Public Read-Only Share
        guest ok = Yes
        path = /srv/samba/public


[auth_rw]
        comment = Authenticated Read-Write Share
        path = /srv/samba/auth_rw
        read only = No
        valid users = smbuser teacher1 student1


[group_share]
        comment = Group Full Access Share
        create mask = 0660
        directory mask = 0770
        path = /srv/samba/group_share
        read only = No
        valid users = @smbgroup


[edu_share]
        comment = Teachers RW and Students RO
        create mask = 0664
        directory mask = 0775
        path = /srv/samba/edu_share
        read list = @students
        valid users = @teachers @students
        write list = @teachers
```

## 9. TCP/UDP-порты, которые слушает Samba после запуска

После включения и запуска служб (`sudo systemctl enable --now smb nmb`) проверены открытые сокеты:

```bash
sudo ss -tulnp | grep -E "smbd|nmbd"
```

Полученный результат:

```text
udp   UNCONN 0      0      192.168.6.255:137       0.0.0.0:*    users:(("nmbd",pid=3729,fd=15))
udp   UNCONN 0      0      192.168.6.105:137       0.0.0.0:*    users:(("nmbd",pid=3729,fd=14))
udp   UNCONN 0      0            0.0.0.0:137       0.0.0.0:*    users:(("nmbd",pid=3729,fd=12))
udp   UNCONN 0      0      192.168.6.255:138       0.0.0.0:*    users:(("nmbd",pid=3729,fd=17))
udp   UNCONN 0      0      192.168.6.105:138       0.0.0.0:*    users:(("nmbd",pid=3729,fd=16))
udp   UNCONN 0      0            0.0.0.0:138       0.0.0.0:*    users:(("nmbd",pid=3729,fd=13))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=3731,fd=29))
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=3731,fd=30))
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=3731,fd=27))
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=3731,fd=28))
```
Краткое пояснение результата:
- Демон nmbd (служба имён NetBIOS) слушает UDP-порты 137 (NetBIOS Name Service) и 138 (NetBIOS Datagram Service).
- Демон smbd (основной файловый сервер SMB/CIFS) слушает TCP-порты 139 (SMB поверх NetBIOS) и 445 (современный SMB напрямую поверх TCP/IP).

Критерий приёмки

- Команда установки Samba: приведена (sudo apt-get install -y samba samba-client samba-common-tools, пункт 1).
- Фрагменты smb.conf для всех созданных ресурсов: приведены для [public], [auth_rw], [group_share] и [edu_share] (пункты 3–6 и 8).
- Пути к каталогам, опубликованным по SMB: /srv/samba/public, /srv/samba/auth_rw, /srv/samba/group_share, /srv/samba/edu_share (пункты 3–6).
- Команды создания пользователей и групп: приведены (smbgroup, teachers, students, smbuser, teacher1, student1, outsider, пункт 3–6).
- Результаты проверки доступа от пользователя с полными правами: приведены для teacher1 на [edu_share] и smbuser на [group_share] (пункт 7).
- Результаты проверки доступа от пользователя только с чтением: приведены для student1 на [edu_share] (просмотр списка файлов успешен, загрузка файла отклонена с NT_STATUS_ACCESS_DENIED, пункт 7.3).
- Результат отказа в доступе для пользователя без разрешений: приведён для outsider на [edu_share] (tree connect failed: NT_STATUS_ACCESS_DENIED, пункт 7.4).
- Вывод встроенной проверки конфигурации Samba: приведён (testparm -s -> Loaded services file OK., пункт 8).
- Список слушающих портов Samba: приведён (UDP 137, 138 для nmbd и TCP 139, 445 для smbd, пункт 9).
