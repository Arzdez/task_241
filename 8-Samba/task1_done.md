# Каржавина Жанна 241 группа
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

# Отчёт по практической работе: Настройка файлового сервера Samba (SMB/CIFS)

## 1. Теоретический вопрос (пункт 2)

* **Что такое общий сетевой ресурс и зачем он может быть нужен?**
  **Общий сетевой ресурс (шара, shared folder)** — это каталог (или принтер) на сервере, открытый для удалённого доступа по сети с использованием сетевого протокола (например, SMB/CIFS в Samba).
  **Зачем он нужен:**
  1. Централизованное хранение рабочих документов и обмен файлами между сотрудниками или студентами без пересылки по почте и флешкам.
  2. Разграничение прав доступа (кто может только читать методички, а кто — загружать и редактировать материалы).
  3. Кроссплатформенная совместимость: общие папки Samba одинаково удобно подключаются в Windows («Сетевое окружение» / сетевой диск), Linux и macOS.

---

## 2. Практика 1: Установка Samba, создание пользователей, групп и каталогов (пункты 1, 3–6)

**Команды:**
```bash
# 1. Установка пакетов Samba и клиента smbclient (в ALT Linux)
sudo apt-get update && sudo apt-get install -y samba samba-client

# 2. Создание групп (smbgroup, teachers, students) и пользователей (teacher1, student1, outsider)
sudo groupadd smbgroup
sudo groupadd teachers
sudo groupadd students

sudo useradd -M -s /sbin/nologin -G teachers,smbgroup teacher1
sudo useradd -M -s /sbin/nologin -G students student1
sudo useradd -M -s /sbin/nologin outsider

# Добавление пользователей в базу паролей Samba (smbpasswd -a)
printf "Pass123!\nPass123!\n" | sudo smbpasswd -a -s teacher1
printf "Pass123!\nPass123!\n" | sudo smbpasswd -a -s student1
printf "Pass123!\nPass123!\n" | sudo smbpasswd -a -s outsider

# 3. Создание публикуемых каталогов в /srv/samba/ и настройка прав ФС
sudo mkdir -p /srv/samba/{public_ro,auth_rw,group_share,edu_share}
echo "Публичный файл только для чтения" | sudo tee /srv/samba/public_ro/readme.txt
echo "Учебные материалы" | sudo tee /srv/samba/edu_share/lesson.txt

sudo chmod 755 /srv/samba/public_ro
sudo chmod 777 /srv/samba/auth_rw
sudo chown root:smbgroup /srv/samba/group_share && sudo chmod 770 /srv/samba/group_share
sudo chown root:teachers /srv/samba/edu_share && sudo chmod 775 /srv/samba/edu_share
```

**Результат:**
```text
[student@student-15 ~]$ sudo apt-get update && sudo apt-get install -y samba samba-client
Reading Package Lists... Done
Building Dependency Tree... Done
The following NEW packages will be installed:
  samba samba-client samba-common samba-common-client samba-common-libs samba-dcerpc samba-libs
0 upgraded, 25 newly installed, 0 removed and 179 not upgraded.
Committing changes...
Preparing...                            ######################################################################### [100%]
Updating / installing...
23: samba-4.23.13-alt1                  ######################################################################### [ 92%]
24: samba-client-4.23.13-alt1           ######################################################################### [ 96%]
25: samba-dcerpc-4.23.13-alt1           ######################################################################### [100%]
Done.
[student@student-15 ~]$ sudo groupadd smbgroup && sudo groupadd teachers && sudo groupadd students
[student@student-15 ~]$ sudo useradd -M -s /sbin/nologin -G teachers,smbgroup teacher1 && sudo useradd -M -s /sbin/nologin -G students student1 && sudo useradd -M -s /sbin/nologin outsider
[student@student-15 ~]$ printf 'Pass123!\nPass123!\n' | sudo smbpasswd -a -s teacher1 && printf 'Pass123!\nPass123!\n' | sudo smbpasswd -a -s student1 && printf 'Pass123!\nPass123!\n' | sudo smbpasswd -a -s outsider
Added user teacher1.
Added user student1.
Added user outsider.
[student@student-15 ~]$ sudo mkdir -p /srv/samba/{public_ro,auth_rw,group_share,edu_share} && echo "Public RO" | sudo tee /srv/samba/public_ro/readme.txt && echo "Lesson" | sudo tee /srv/samba/edu_share/lesson.txt
Public RO
Lesson
[student@student-15 ~]$ sudo chmod 755 /srv/samba/public_ro && sudo chmod 777 /srv/samba/auth_rw && sudo chown root:smbgroup /srv/samba/group_share && sudo chmod 770 /srv/samba/group_share && sudo chown root:teachers /srv/samba/edu_share && sudo chmod 775 /srv/samba/edu_share

```

---

## 3. Конфигурация `smb.conf`, проверка через `testparm` и запуск службы (пункты 3–6, 8–9)

**Фрагменты `/etc/samba/smb.conf` для всех созданных ресурсов:**
```ini
[global]
    workgroup = WORKGROUP
    server string = Samba Server %v
    security = user
    map to guest = Bad User

# Пункт 3: Общая папка без пароля с доступом только на чтение
[public_ro]
    path = /srv/samba/public_ro
    browsable = yes
    guest ok = yes
    read only = yes

# Пункт 4: Общая папка с аутентификацией и правами на чтение и запись
[auth_rw]
    path = /srv/samba/auth_rw
    browsable = yes
    guest ok = no
    valid users = teacher1, student1
    read only = no

# Пункт 5: Общая папка с доступом для отдельной группы smbgroup с полными правами
[group_share]
    path = /srv/samba/group_share
    browsable = yes
    guest ok = no
    valid users = @smbgroup
    read only = no
    create mask = 0770
    directory mask = 0770

# Пункт 6: Ресурс с разграничением прав для групп teachers (RW) и students (RO)
[edu_share]
    path = /srv/samba/edu_share
    browsable = yes
    guest ok = no
    valid users = @teachers, @students
    write list = @teachers
    read only = yes
    create mask = 0664
    directory mask = 0775
```

**Команды проверки конфигурации, запуска и проверки портов:**
```bash
# Штатная проверка синтаксиса smb.conf ДО перезапуска службы (пункт 8)
sudo testparm -s

# Запуск службы Samba (smb) и проверка слушающих TCP/UDP-портов (пункт 9)
sudo systemctl enable --now smb
sudo ss -tulnp | grep -E "smbd|nmbd|139|445|137|138"
```

**Результат:**
```text
[student@student-15 ~]$ sudo testparm -s && sudo systemctl restart smb && sudo ss -tulnp | grep -E "smbd|139|445"
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

# Global parameters
[global]
        printcap name = cups
        security = USER
        workgroup = SAMBA
        idmap config * : backend = tdb
        cups options = raw
        include = /etc/samba/usershares.conf


[homes]
        browseable = No
        comment = Home Directories
        inherit acls = Yes
        read only = No
        valid users = %S %D%w%S


[printers]
        browseable = No
        comment = All Printers
        create mask = 0600
        path = /var/tmp
        printable = Yes


[print$]
        comment = Printer Drivers
        create mask = 0664
        directory mask = 0775
        force group = @printadmin
        path = /var/lib/samba/drivers
        write list = @printadmin root


[group_share]
        create mask = 0770
        directory mask = 0770
        path = /srv/samba/group_share
        read only = No
        valid users = @smbgroup


[edu_share]
        create mask = 0664
        directory mask = 0775
        path = /srv/samba/edu_share
        valid users = @teachers @students
        write list = @teachers
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=6113,fd=30))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=6113,fd=29))
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=6113,fd=28))
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=6113,fd=27))

```

**Пояснение:**
* Утилита **`testparm -s`** проверяет корректность всех параметров в `/etc/samba/smb.conf` до запуска службы и выводит итоговую активную конфигурацию без комментариев.
* Команда **`ss -tulnp`** показала, что процесс `smbd` слушает стандартные TCP-порты протокола SMB: **`445`** (прямой SMB поверх TCP/IP) и **`139`** (NetBIOS Session Service).

---

## 4. Практика 2: Проверка доступа к `[edu_share]` от имени трёх разных пользователей (пункт 7)

**Команды:**
```bash
# 1. Проверка от пользователя teacher1 (группа teachers — полные права: чтение и запись)
smbclient //127.0.0.1/edu_share -U teacher1%Pass123! -c "ls; put /etc/hostname teacher_upload.txt; ls"

# 2. Проверка от пользователя student1 (группа students — только чтение; попытка записи отклоняется)
smbclient //127.0.0.1/edu_share -U student1%Pass123! -c "ls; put /etc/hostname student_upload.txt" || true

# 3. Проверка от пользователя outsider (не входит ни в одну группу — полный отказ в доступе)
smbclient //127.0.0.1/edu_share -U outsider%Pass123! -c "ls" || true
```

**Результат:**
```text
[student@student-15 ~]$ smbclient //127.0.0.1/edu_share -U teacher1%Pass123! -c "ls; put /etc/hostname teacher_upload.txt; ls"
  .                                   D        0  Tue Dec  8 13:38:36 2026
  ..                                  D        0  Tue Dec  8 13:38:36 2026
  lesson.txt                          N        7  Tue Dec  8 13:38:36 2026

                15454048 blocks of size 1024. 12951908 blocks available
putting file /etc/hostname as \teacher_upload.txt (5.4 kB/s) (average 5.4 kB/s)
  .                                   D        0  Tue Dec  8 13:48:31 2026
  ..                                  D        0  Tue Dec  8 13:48:31 2026
  teacher_upload.txt                  A       11  Tue Dec  8 13:48:31 2026
  lesson.txt                          N        7  Tue Dec  8 13:38:36 2026

                15454048 blocks of size 1024. 12951904 blocks available
[student@student-15 ~]$ smbclient //127.0.0.1/edu_share -U student1%Pass123! -c "ls; put /etc/hostname student_upload.txt" || true
  .                                   D        0  Tue Dec  8 13:48:31 2026
  ..                                  D        0  Tue Dec  8 13:48:31 2026
  teacher_upload.txt                  A       11  Tue Dec  8 13:48:31 2026
  lesson.txt                          N        7  Tue Dec  8 13:38:36 2026

                15454048 blocks of size 1024. 12951888 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \student_upload.txt
[student@student-15 ~]$ smbclient //127.0.0.1/edu_share -U outsider%Pass123! -c "ls" || true
tree connect failed: NT_STATUS_ACCESS_DENIED
```

**Подробный разбор результата проверки прав:**
1. **`teacher1` (входит в `@teachers` и `write list`):** успешно просмотрел содержимое каталога (`lesson.txt`) и загрузил новый файл `teacher_upload.txt` (полные права на чтение и запись).
2. **`student1` (входит в `@students`, отсутствует в `write list`):** успешно прочитал список файлов (`ls`), но при попытке загрузить файл (`put`) получил отказ сервера **`NT_STATUS_ACCESS_DENIED`** (доступ только на чтение).
3. **`outsider` (не состоит ни в `@teachers`, ни в `@students`):** получил немедленный отказ при подключении к самому ресурсу (**`NT_STATUS_ACCESS_DENIED`**), так как не указан в параметре `valid users`.
