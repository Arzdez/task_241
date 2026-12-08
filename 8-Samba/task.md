# Шарим



## 1. Установка Samba

Команды установки:

```bash
sudo apt-get update
sudo apt-get install -y samba
sudo apt-get install -y samba-common-tools
sudo apt-get install -y samba-client
```

Установленная версия Samba: `4.23.13-alt1`.

Для работы использовались:
- `smbd` - SMB-сервер;
- `nmbd` - служба NetBIOS;
- `smbclient` - клиент для проверки общих ресурсов;
- `smbpasswd` - управление паролями пользователей Samba;
- `testparm` - проверка конфигурации.

## 2. Что такое сетевая общая папка

Сетевая общая папка - каталог на компьютере, доступный другим пользователям через сеть по протоколу SMB.

Она позволяет совместно хранить, просматривать, изменять и передавать файлы. Администратор может назначать права доступа отдельным пользователям и группам.

## 3. Создание пользователей и групп

Созданы группы:

```bash
sudo groupadd teachers
sudo groupadd students
sudo groupadd shareadmins
```

Созданы пользователи:

```bash
sudo useradd -M -s /sbin/nologin shareuser
sudo useradd -M -s /sbin/nologin -G teachers teacher1
sudo useradd -M -s /sbin/nologin -G students student1
sudo useradd -M -s /sbin/nologin -G shareadmins fulluser
sudo useradd -M -s /sbin/nologin outsider
```

Проверка состава групп:

```text
shareuser: groups=shareuser
teacher1: groups=teacher1, teachers
student1: groups=student1, students
fulluser: groups=fulluser, shareadmins
outsider: groups=outsider
```

Пользователи добавлены в базу Samba:

```bash
sudo smbpasswd -a shareuser
sudo smbpasswd -a teacher1
sudo smbpasswd -a student1
sudo smbpasswd -a fulluser
sudo smbpasswd -a outsider
```

Пароли задавались интерактивно и в отчёте не приводятся.

## 4. Создание общих каталогов

```bash
sudo mkdir -p /srv/samba/{public,private,fullaccess,teachers_students}
```

Каталоги:
- `/srv/samba/public`
- `/srv/samba/private`
- `/srv/samba/fullaccess`
- `/srv/samba/teachers_students`

Настройка прав:

```bash
sudo chmod 755 /srv/samba/public

sudo chown root:shareuser /srv/samba/private
sudo chmod 0770 /srv/samba/private

sudo chown root:shareadmins /srv/samba/fullaccess
sudo chmod 2770 /srv/samba/fullaccess

sudo chown root:teachers /srv/samba/teachers_students
sudo chmod 2770 /srv/samba/teachers_students
sudo setfacl -m g:students:rx /srv/samba/teachers_students
sudo setfacl -d -m g:students:rx /srv/samba/teachers_students
```

Для каталога `teachers_students` использовались ACL. Группа `teachers` получила права чтения и записи, группа `students` — только чтение.

Проверка ACL:

```text
# owner: root
# group: teachers
# flags: -s-
user::rwx
group::rwx
group:students:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:students:r-x
default:mask::rwx
default:other::---
```

## 5. Конфигурация Samba

Файл конфигурации: `/etc/samba/smb.conf`.

Перед изменениями создана резервная копия:

```bash
sudo cp -a /etc/samba/smb.conf /etc/samba/smb.conf.backup
```

В секцию `[global]` добавлено:

```ini
map to guest = Bad User
```

Добавлены четыре сетевых ресурса:

### Публичный ресурс

```ini
[public]
    comment = Public read-only share
    path = /srv/samba/public
    guest ok = yes
    guest only = yes
    read only = yes
    browseable = yes
```

Доступ без пароля, только чтение.

### Ресурс с аутентификацией

```ini
[private]
    comment = Authenticated read-write share
    path = /srv/samba/private
    valid users = shareuser
    read only = no
    create mask = 0660
    directory mask = 0770
    browseable = yes
```

Доступ только пользователю `shareuser`, разрешены чтение и запись.

### Ресурс для отдельной группы

```ini
[fullaccess]
    comment = Full access for shareadmins group
    path = /srv/samba/fullaccess
    valid users = @shareadmins
    read only = no
    create mask = 0660
    directory mask = 2770
    browseable = yes
```

Участники группы `shareadmins` имеют полный доступ к ресурсу.

### Ресурс для преподавателей и студентов

```ini
[teachers_students]
    comment = Teachers read-write, students read-only
    path = /srv/samba/teachers_students
    valid users = @teachers @students
    read only = yes
    write list = @teachers
    read list = @students
    inherit acls = yes
    create mask = 0660
    directory mask = 2770
    browseable = yes
```

Преподаватели могут читать и изменять файлы. Студенты могут только читать. Остальные пользователи не допускаются.

## 6. Проверка конфигурации

До запуска службы выполнена проверка:

```bash
sudo testparm -s
```

Результат:

```text
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Server role: ROLE_STANDALONE
```

Конфигурация успешно проверена. Предупреждение о слабой криптографии GnuTLS не являлось ошибкой синтаксиса.

## 7. Запуск служб

Включены и запущены службы:

```bash
sudo systemctl enable --now smb.service
sudo systemctl enable --now nmb.service
```

Проверка состояния `smb.service`:

```text
Loaded: loaded (/usr/lib/systemd/system/smb.service; enabled)
Active: active (running)
Status: "smbd: ready to serve connections..."
```

## 8. Проверка сетевых портов

Команда:

```bash
sudo ss -tulpn | grep -E ':(137|138|139|445)\b'
```

Результат:

| Протокол | Порт | Служба | Назначение |
|---|---:|---|---|
| UDP | 137 | nmbd | NetBIOS Name Service |
| UDP | 138 | nmbd | NetBIOS Datagram Service |
| TCP | 139 | smbd | SMB через NetBIOS |
| TCP | 445 | smbd | SMB непосредственно через TCP |

Порты 139 и 445 прослушивались на IPv4 и IPv6. Порты 137 и 138 прослушивались на IPv4.

## 9. Проверка доступа к ресурсам

### Гостевой ресурс

```bash
smbclient //localhost/public -N -c 'ls'
```

Результат: подключение без пароля успешно, содержимое каталога отображается.

Попытка записи:

```bash
smbclient //localhost/public -N -c 'put /etc/hostname guest_test.txt'
```

Результат:

```text
NT_STATUS_ACCESS_DENIED opening remote file \guest_test.txt
```

Гостевой доступ работает только для чтения.

### Ресурс private

```bash
smbclient //localhost/private -U shareuser -c 'put /etc/hostname private_test.txt'
```

Результат:

```text
putting file /etc/hostname as \private_test.txt
```

Пользователь `shareuser` успешно записал файл.

### Ресурс fullaccess

```bash
smbclient //localhost/fullaccess -U fulluser -c 'put /etc/hostname fullaccess_test.txt'
```

Результат:

```text
putting file /etc/hostname as \fullaccess_test.txt
```

Пользователь `fulluser`, состоящий в группе `shareadmins`, успешно записал файл.

### Ресурс teachers_students: преподаватель

```bash
smbclient //localhost/teachers_students -U teacher1 -c 'put /etc/hostname teacher_test.txt'
```

Результат:

```text
putting file /etc/hostname as \teacher_test.txt
```

Преподаватель успешно записал файл.

### Ресурс teachers_students: студент

Проверка чтения:

```bash
smbclient //localhost/teachers_students -U student1 -c 'ls'
```

Результат:

```text
teacher_test.txt
```

Студент успешно просмотрел содержимое каталога.

Проверка записи:

```bash
smbclient //localhost/teachers_students -U student1 -c 'put /etc/hostname student_test.txt'
```

Результат:

```text
NT_STATUS_ACCESS_DENIED opening remote file \student_test.txt
```

Студент не может записывать файлы.

### Проверка постороннего пользователя

```bash
smbclient //localhost/teachers_students -U outsider -c 'ls'
```

Результат:

```text
tree connect failed: NT_STATUS_ACCESS_DENIED
```

Постороннему пользователю доступ запрещён.

## 10. Проверка опубликованных ресурсов

Команда:

```bash
smbclient -L localhost -N
```

В списке обнаружены:

```text
Sharename          Type
print$             Disk
public             Disk
private            Disk
fullaccess         Disk
teachers_students  Disk
IPC$               IPC
```

Все четыре созданных ресурса опубликованы и доступны для подключения с учётом настроенных ограничений.

