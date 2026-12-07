# Практическая работа №8: Настройка файлового сервера Samba (SMB/CIFS)

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Назначение общих сетевых ресурсов и установка Samba
**Общий сетевой ресурс (шара)** — это каталог на сервере, опубликованный по сетевому протоколу (например, SMB/CIFS в Samba), к которому клиенты в локальной сети могут подключаться как к обычной папке для чтения, записи и совместной работы. Он необходим для централизованного хранения документов, обмена файлами между рабочими станциями под управлением Linux и Windows, а также гибкого разграничения прав доступа по пользователям и группам.

### Команда установки пакетов Samba:
```text
[student@student-22 ~]$ sudo apt-get update && sudo apt-get install -y samba samba-client samba-common-tools
...
samba-4.23.13-alt1.x86_64
samba-client-4.23.13-alt1.x86_64
samba-common-tools-4.23.13-alt1.x86_64
```

---

## 2. Создание групп, пользователей и публикация каталогов по SMB
Для реализации различных сценариев доступа созданы системные группы **`teachers`**, **`students`**, **`smbgroup`** и три тестовых пользователя (с добавлением их в базу паролей Samba утилитой `smbpasswd -a`):
* **`teacher1`** — входит в группы `teachers` и `smbgroup` (полный доступ на чтение и запись).
* **`student1`** — входит в группу `students` (доступ только на чтение).
* **`outsider`** — не входит ни в одну из целевых групп (доступ запрещён).

### Опубликованные по SMB каталоги:
1. **`/srv/samba/public_ro`** (`[public_ro]`) — общий ресурс без пароля (`guest ok = yes`) с доступом только на чтение (`read only = yes`).
2. **`/srv/samba/private_rw`** (`[private_rw]`) — защищённый ресурс с аутентификацией (`valid users = teacher1, student1`) и правами на чтение и запись (`read only = no`).
3. **`/srv/samba/group_full`** (`[group_full]`) — общий ресурс с полными правами для отдельной группы (`valid users = @smbgroup`, `force group = smbgroup`, `read only = no`).
4. **`/srv/samba/edu_share`** (`[edu_share]`) — ресурс с комбинированным разграничением: `write list = @teachers` (чтение и запись), `read list = @students` (только чтение), всем остальным пользователям доступ закрыт (`valid users = @teachers, @students`).

```text
[student@student-22 ~]$ sudo groupadd teachers && sudo groupadd students && sudo groupadd smbgroup && sudo useradd -M -s /sbin/nologin -G teachers,smbgroup teacher1 && sudo useradd -M -s /sbin/nologin -G students student1 && sudo useradd -M -s /sbin/nologin outsider && printf 'Pass1234\nPass1234\n' | sudo smbpasswd -a -s teacher1 && printf 'Pass1234\nPass1234\n' | sudo smbpasswd -a -s student1 && printf 'Pass1234\nPass1234\n' | sudo smbpasswd -a -s outsider && id teacher1 && id student1 && id outsider
Added user teacher1.
Added user student1.
Added user outsider.
uid=1004(teacher1) gid=1009(teacher1) groups=1009(teacher1),1006(teachers),1008(smbgroup)
uid=1005(student1) gid=1010(student1) groups=1010(student1),1007(students)
uid=1006(outsider) gid=1011(outsider) groups=1011(outsider)

[student@student-22 ~]$ sudo mkdir -p /srv/samba/{public_ro,private_rw,group_full,edu_share} && sudo chown -R root:smbgroup /srv/samba/group_full && sudo chmod 2775 /srv/samba/group_full && sudo chown -R root:teachers /srv/samba/edu_share && sudo chmod 2775 /srv/samba/edu_share && sudo chmod 777 /srv/samba/private_rw
```

---

## 3. Конфигурация `/etc/samba/smb.conf` и штатная проверка (`testparm`)
Проверка синтаксиса и действующих параметров конфигурации Samba до перезапуска службы выполнена штатной утилитой **`testparm -s`** (`Loaded services file OK`):

```text
[student@student-22 ~]$ testparm -s
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

# Global parameters
[global]
        map to guest = Bad User
        security = USER
        idmap config * : backend = tdb


[public_ro]
        guest ok = Yes
        path = /srv/samba/public_ro


[private_rw]
        path = /srv/samba/private_rw
        read only = No
        valid users = teacher1 student1


[group_full]
        force group = smbgroup
        path = /srv/samba/group_full
        read only = No
        valid users = @smbgroup


[edu_share]
        force group = teachers
        path = /srv/samba/edu_share
        read list = @students
        valid users = @teachers @students
        write list = @teachers
```

---

## 4. Запуск службы Samba и список слушающих портов
После запуска службы `smb` (`sudo systemctl enable --now smb`) утилита `ss -tulnp` показывает, что процесс **`smbd`** прослушивает стандартные TCP-порты протокола SMB/CIFS — **`139`** (NetBIOS Session Service) и **`445`** (SMB over TCP/IP) на всех сетевых интерфейсах (`0.0.0.0` и `[::]`):

```text
[student@student-22 ~]$ sudo systemctl enable --now smb && sudo ss -tulnp | grep -E "smbd|nmbd|:445|:139"
Synchronizing state of smb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smb
Created symlink '/etc/systemd/system/multi-user.target.wants/smb.service' → '/usr/lib/systemd/system/smb.service'.
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=3495,fd=30))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=3495,fd=29))
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=3495,fd=28))
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=3495,fd=27))
```

---

## 5. Проверка прав доступа к ресурсу `[edu_share]` от трёх пользователей
С помощью консольного клиента `smbclient` протестировано обращение к ресурсу `//localhost/edu_share` от трёх разных учётных записей:
1. **`teacher1` (группа `teachers` — полные права):** успешно просмотрел содержимое каталога (`ls`) и загрузил файл `teacher.txt` (`putting file /tmp/t1.txt as \teacher.txt`).
2. **`student1` (группа `students` — только чтение):** успешно увидел список файлов (`lecture.txt`, `teacher.txt`), но при попытке записать файл `student.txt` получил отказ **`NT_STATUS_ACCESS_DENIED`**.
3. **`outsider` (не входит ни в одну из групп):** при попытке подключения к ресурсу сразу получил отказ **`tree connect failed: NT_STATUS_ACCESS_DENIED`**.

```text
[student@student-22 ~]\$ echo "Note from teacher" > /tmp/t1.txt && smbclient //localhost/edu_share -U teacher1%Pass1234 -c "ls; put /tmp/t1.txt teacher.txt; ls" && smbclient //localhost/edu_share -U student1%Pass1234 -c "ls; put /tmp/t1.txt student.txt" ; smbclient //localhost/edu_share -U outsider%Pass1234 -c "ls"
  .                                   D        0  Sun Dec  6 11:34:19 2026
  ..                                  D        0  Sun Dec  6 11:34:19 2026
  lecture.txt                         N       11  Sun Dec  6 11:34:19 2026

                15454048 blocks of size 1024. 13077016 blocks available
putting file /tmp/t1.txt as \teacher.txt (2.9 kB/s) (average 2.9 kB/s)
  .                                   D        0  Sun Dec  6 11:35:25 2026
  ..                                  D        0  Sun Dec  6 11:35:25 2026
  lecture.txt                         N       11  Sun Dec  6 11:34:19 2026
  teacher.txt                         A       18  Sun Dec  6 11:35:25 2026

                15454048 blocks of size 1024. 13077012 blocks available
  .                                   D        0  Sun Dec  6 11:35:25 2026
  ..                                  D        0  Sun Dec  6 11:35:25 2026
  lecture.txt                         N       11  Sun Dec  6 11:34:19 2026
  teacher.txt                         A       18  Sun Dec  6 11:35:25 2026

                15454048 blocks of size 1024. 13076996 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \student.txt
tree connect failed: NT_STATUS_ACCESS_DENIED
```
