# Шарим

### 1. Установка Samba

Для установки Samba и клиентских утилит были выполнены команды:

```bash
sudo apt-get update
sudo apt-get install samba samba-client
```

Проверка установленных пакетов:

```bash
rpm -q samba samba-client
```

Результат:

```text
samba-4.23.13-alt1.x86_64
samba-client-4.23.13-alt1.x86_64
```

Таким образом, Samba и Samba Client успешно установлены.

### 2. Что такое общий сетевой ресурс и для чего он нужен

Общий сетевой ресурс - это папка, файл, принтер или другое устройство, доступ к которому предоставляется пользователям через локальную сеть или интернет.

Общие сетевые ресурсы позволяют нескольким пользователям работать с одними и теми же файлами, обмениваться информацией и совместно использовать устройства.

Для организации общего доступа в Samba используется протокол SMB. Администратор может настраивать права пользователей и групп, определяя, кто сможет просматривать, изменять или создавать файлы.

### 3. Создание общей папки без пароля с правами только на чтение

Для общего доступа без авторизации была создана папка `/srv/samba/public`.

Создание каталога и настройка прав:

```bash
sudo mkdir -p /srv/samba/public
sudo chown root:root /srv/samba/public
sudo chmod 755 /srv/samba/public
```

В конфигурационный файл `/etc/samba/smb.conf` добавлен раздел:

```ini
[public]
        comment = Public read-only share
        path = /srv/samba/public
        browseable = yes
        guest ok = yes
        read only = yes
```

Для преобразования неизвестных пользователей в гостевых в секцию `[global]` добавлена настройка:

```ini
map to guest = Bad User
```

Проверка подключения без пароля:

```bash
smbclient //localhost/public -N -c 'ls'
```

Подключение прошло успешно, содержимое каталога отобразилось.

Проверка возможности записи:

```bash
smbclient //localhost/public -N -c 'mkdir guest_test'
```

Результат:

```text
NT_STATUS_ACCESS_DENIED making remote directory \guest_test
```

Таким образом, гостевой пользователь может просматривать содержимое ресурса, но не может изменять его.

### 4. Создание общей папки с авторизацией и правами на чтение и запись

Для авторизованного доступа создан пользователь `private1` и каталог `/srv/samba/private`.

Создание каталога и настройка прав:

```bash
sudo mkdir -p /srv/samba/private
sudo chown private1:private1 /srv/samba/private
sudo chmod 770 /srv/samba/private
```

Добавление пользователя в базу пользователей Samba:

```bash
sudo smbpasswd -a private1
```

В файл `/etc/samba/smb.conf` добавлен раздел:

```ini
[private]
        comment = Private authenticated share
        path = /srv/samba/private
        browseable = yes
        guest ok = no
        valid users = private1
        read only = no
```

Проверка подключения:

```bash
smbclient //localhost/private -U private1
```

После авторизации выполнены команды:

```text
ls
mkdir private_test
ls
exit
```

Папка `private_test` успешно создана и отображается при повторном просмотре содержимого.

Следовательно, пользователь `private1` имеет возможность читать и записывать данные.

### 5. Создание общей папки с доступом для отдельной группы и полными правами

Для организации доступа отдельной группы создана группа `managers` и пользователь `manager1`.

Создание группы и пользователя:

```bash
sudo groupadd managers
sudo useradd -M -s /sbin/nologin manager1
sudo usermod -aG managers manager1
```

Создание каталога и настройка прав:

```bash
sudo mkdir -p /srv/samba/managers
sudo chown root:managers /srv/samba/managers
sudo chmod 2770 /srv/samba/managers
```

Добавление пользователя в базу Samba:

```bash
sudo smbpasswd -a manager1
```

В конфигурационный файл добавлен раздел:

```ini
[managers]
        comment = Managers full access
        path = /srv/samba/managers
        browseable = yes
        guest ok = no
        valid users = @managers
        read only = no
        force group = managers
        create mask = 0660
        directory mask = 2770
```

Проверка подключения:

```bash
smbclient //localhost/managers -U manager1
```

После авторизации выполнены команды:

```text
ls
mkdir manager_test
ls
exit
```

Каталог `manager_test` успешно создан и отображается при повторном просмотре.

Таким образом, участники группы `managers` имеют полный доступ к общему ресурсу.

### 6. Создание общего ресурса с разными правами для групп teachers и students

Для выполнения задания использованы группы `teachers` и `students`, а также пользователи `teacher1` и `student1`.

Создан каталог:

```bash
sudo mkdir -p /srv/samba/classes
sudo chown root:teachers /srv/samba/classes
sudo chmod 2770 /srv/samba/classes
```

Для предоставления группе `students` прав только на чтение использованы ACL:

```bash
sudo setfacl -m g:students:rx /srv/samba/classes
sudo setfacl -d -m g:students:rx /srv/samba/classes
```

Проверка ACL:

```bash
getfacl /srv/samba/classes
```

Результат:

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

В конфигурационный файл добавлен раздел:

```ini
[classes]
        comment = Teachers and students share
        path = /srv/samba/classes
        browseable = yes
        guest ok = no
        valid users = @teachers @students
        read only = yes
        write list = @teachers
        read list = @students
        create mask = 0660
        directory mask = 2770
```

В результате настройки:
- группа `teachers` имеет права на чтение и запись;
- группа `students` имеет права только на чтение;
- пользователи, не входящие в указанные группы, не имеют доступа.

### 7. Проверка доступа от имени трёх разных пользователей

**Проверка пользователя teacher1**

Подключение:

```bash
smbclient //localhost/classes -U teacher1
```

Выполнены команды:

```text
ls
mkdir teacher_test
ls
exit
```

Результат: пользователь успешно подключился к ресурсу и создал каталог `teacher_test`.

**Проверка пользователя student1**

Подключение:

```bash
smbclient //localhost/classes -U student1
```

Выполнены команды:

```text
ls
mkdir student_test
exit
```

Результат:

```text
teacher_test                        D        0
NT_STATUS_ACCESS_DENIED making remote directory \student_test
```

Пользователь смог просмотреть содержимое общего каталога, но попытка создания нового каталога завершилась отказом в доступе.

**Проверка пользователя outsider1**

Подключение:

```bash
smbclient //localhost/classes -U outsider1
```

Результат:

```text
tree connect failed: NT_STATUS_ACCESS_DENIED
```

Пользователь `outsider1`, не входящий в разрешённые группы, не получил доступ к ресурсу.

Дополнительно проверены ресурсы `private` и `managers`: пользователи `private1` и `manager1` успешно подключились и создали тестовые каталоги.

Таким образом, разграничение прав доступа для пользователей и групп работает корректно.

### 8. Проверка конфигурации Samba встроенной командой

Перед перезапуском служб была выполнена проверка конфигурационного файла:

```bash
sudo testparm -s
```

Результат проверки:

```text
Loaded services file OK.
```

Команда успешно обработала конфигурацию Samba и подтвердила её корректность.

После проверки были перезапущены службы:

```bash
sudo systemctl restart smb.service
sudo systemctl restart nmb.service
```

Проверка состояния служб:

```bash
systemctl status smb.service
systemctl status nmb.service
```

Обе службы находятся в состоянии `active (running)`.

### 9. Проверка TCP- и UDP-портов, прослушиваемых Samba

Для просмотра прослушиваемых портов была выполнена команда:

```bash
sudo ss -tulpn | grep -E 'smbd|nmbd'
```

В результате обнаружены следующие порты:

| Протокол | Порт | Назначение |
|---|---:|---|
| TCP | 445 | Основной порт SMB |
| TCP | 139 | NetBIOS Session Service |
| UDP | 137 | NetBIOS Name Service |
| UDP | 138 | NetBIOS Datagram Service |

В выводе команды процессы распределены следующим образом:
- `smbd` прослушивает TCP-порты 445 и 139;
- `nmbd` прослушивает UDP-порты 137 и 138.

Проверка подтвердила, что службы Samba прослушивают необходимые сетевые порты.