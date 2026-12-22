# Шарим

## 1) Установите пакет Samba.

```bash
sudo apt-get update
sudo apt-get install -y samba samba-client
```

Начало загрузки:

![alt text](image.png)

Конец загрузки:

![alt text](image-1.png)

`apt-get update` - обновляет списки пакетов.

`apt-get install` - устанавливает пакеты.

`-y` - флаг автоматического подтверждения (yes).

## 2) Что такое общий сетевой ресурс и зачем он может быть нужен?

Общий сетевой ресурс (share) - каталог (или дисковое пространство, или принтер) на одном компьютере, который опубликован в сети по протоколу `SMB/CIFS`, так что другие компьютеры могут подключаться к нему и работать с файлами как с локальными: читать, создавать, изменять (в зависимости от выданных прав).

Зачем нужен:

* удобная совместная работа с файлами нескольких пользователей;

* централизованное хранение данных (бэкапы, документы, дистрибутивы);

* обмен файлами между Linux и Windows (SMB понимают обе системы);

* разграничение доступа: кому только читать, кому писать, кому вообще нельзя.

## 3) Создайте общую папку без пароля с доступом только на чтение.

```bash
sudo mkdir -p /srv/samba/public_readonly
sudo chmod 755 /srv/samba/public_readonly
```

![alt text](image-2.png)

`/srv` - каталог для сервисов, которые система отдаёт по сети.

Добавляем блок в конфиг:

```bash
sudo bash -c 'cat >> /etc/samba/smb.conf <<EOF
[PublicReadOnly]
   comment = Public Read Only
   path = /srv/samba/public_readonly
   guest ok = yes
   read only = yes
   browseable = yes
EOF'
sudo cat /etc/samba/smb.conf
```

Начало файла:

![alt text](image-3.png)

Конец файла:

![alt text](image-4.png)

`[PublicReadOnly]`  - это название сетевого ресурса, которое пользователи увидят в сети.

`path` - задаёт физический путь к папке на диске сервера, то есть указывает, где реально лежат файлы (в нашем случае `/srv/samba/public_readonly`).

`guest ok = yes` - открывает гостевой доступ, то есть подключаться можно без пароля.

`read only = yes` - включает режим только для чтения.

`browseable = yes` - делает ресурс видимым в списке сетевых папок, так что вводить его адрес вручную не нужно.

Устанавливаем пакет для утилиты `testparm`:

```bash
sudo apt-get install samba-common-tools
```

![alt text](image-5.png)

Проверяем корректность конфига:

```bash
sudo testparm
```

![alt text](image-6.png)

`testparm` - команда для проверки корректности конфигурационного файла.

## 4) Создайте общую папку с аутентификацией и правами на чтение и запись.

Создаем пользователя `teacher1` и добавляем пароль:

```bash
sudo useradd -m teacher1
sudo passwd teacher1
mute=Scant4jordan
```

![alt text](image-7.png)

`-m` - флаг создания каталога.

Добавляем этого же пользователя в базу Samba и задаем пароль для сети:

```bash
sudo smbpasswd -a teacher1
mute=Scant4jordan
```

![alt text](image-8.png)

`smbpasswd` - утилита управления паролями в Samba.

`-a имя пользователя` - флаг добавления пользователя в базу Samba.

Создаем папку и настраиваем права:

```bash
sudo mkdir -p /srv/samba/private_read_write
sudo chown teacher1:teacher1 /srv/samba/private_read_write
sudo chmod 700 /srv/samba/private_read_write
```

![alt text](image-9.png)

`chown пользователь:группа` - устанавливает пользователя и группу (в нашем случае пользователь и группа `teacher1`).

Добавляем блок в конфиг:

```bash
sudo bash -c 'cat >> /etc/samba/smb.conf <<EOF
[PrivateReadWrite]
   comment = Private Read Write
   path = /srv/samba/private_read_write
   valid users = teacher1
   read only = no
   browseable = yes
EOF'
sudo cat /etc/samba/smb.conf
```

Начало файла:

![alt text](image-10.png)

Конец файла:

![alt text](image-11.png)

`valid users` - параметр, который устанавливает разрешения использования для пользователей и групп (пользователи по имени, а группы `@имя группы`).

`read only = no` - разрешает записывать.

Проверяем корректность конфига:

```bash
sudo testparm
```

![alt text](image-12.png)

## 5) Создайте общую папку с доступом для отдельной группы с полными правами.

Создаем группу `teachers` и добавляем в неё `teacher1`:

```bash
sudo groupadd teachers
sudo usermod -aG teachers teacher1
```

![alt text](image-13.png)

Создаем папку и настраиваем права:

```bash
sudo mkdir -p /srv/samba/group_full_rights
sudo chown root:teachers /srv/samba/group_full_rights
sudo chmod 770 /srv/samba/group_full_rights
```

![alt text](image-14.png)

Добавляем блок в конфиг:

```bash
sudo bash -c 'cat >> /etc/samba/smb.conf <<EOF
[GroupFullRights]
   comment = Group Full Rights
   path = /srv/samba/group_full_rights
   valid users = @teachers
   read only = no
   browseable = yes
EOF'
sudo cat /etc/samba/smb.conf
```

Начало файла:

![alt text](image-15.png)

Конец файла:

![alt text](image-16.png)

Проверяем корректность конфига:

```bash
sudo testparm
```

![alt text](image-17.png)

## 6) Создайте общий ресурс, для которого:
   - группа `teachers` имеет чтение и запись;
   - группа `students` имеет только чтение;
   - пользователи, не входящие в эти группы, не имеют доступа.

Создаём группу `students` и пользователя `student1`:

```bash
sudo groupadd students
sudo useradd -m -G students student1
sudo passwd student1
Slain5Revolt*fuzzy
```

![alt text](image-18.png)

Задаём пароль в Samba для `student1`:

```bash
sudo smbpasswd -a student1
Slain5Revolt*fuzzy
```

![alt text](image-19.png)

Создаём пользователя `other`:

```bash
sudo useradd -m other
sudo passwd other
Submit7Bubble-buddy
```

![alt text](image-20.png)

Задаём пароль в Samba для `other`:

```bash
sudo smbpasswd -a other
Submit7Bubble-buddy
```

![alt text](image-21.png)

Создаем папку и настраиваем права:

```bash
sudo mkdir -p /srv/samba/mixed_access
sudo chown root:teachers /srv/samba/mixed_access
sudo chmod 775 /srv/samba/mixed_access
```

![alt text](image-22.png)

Добавляем блок в конфиг:

```bash
sudo bash -c 'cat >> /etc/samba/smb.conf <<EOF
[MixedAccess]
   comment = Teachers Read Write; Students Read Only
   path = /srv/samba/mixed_access
   valid users = @teachers, @students
   read only = yes
   write list = @teachers
   browseable = yes
EOF'
sudo cat /etc/samba/smb.conf
```

Начало файла:

![alt text](image-23.png)

Конец файла:

![alt text](image-24.png)

`write list` - список тех, кто может записывать в share (для нас группа `teachers`).

Проверяем корректность конфига:

```bash
sudo testparm
```

![alt text](image-25.png)

## 7) Проверьте доступ к ресурсу минимум от имени трёх разных пользователей.

Перезапускаем Samba для вступления изменений в силу:

```bash
sudo systemctl restart smb nmb
```

![alt text](image-26.png)

Создаём файл `test.txt`:

```bash
echo "файл для Samba" > test.txt
sudo chmod 777 ~/test.txt
ls -la
```

![alt text](image-27.png)

### Проверка файла `/srv/samba/public_readonly`

Для работы гостевого режима добавим `map to guest = Bad User` в `[global]`:

```bash
sudo sed -i '/^\[global\]/a\   map to guest = Bad User' /etc/samba/smb.conf
```

```
[global]
        map to guest = Bad User
        printcap name = cups
        security = USER
        workgroup = SAMBA
        idmap config * : backend = tdb
        cups options = raw
        include = /etc/samba/usershares.conf
```

Это нужно, чтобы неизвестных для Samba пользователей переводило в гостевой доступ.

Проверка входа в гостевом режиме:

```bash
smbclient //localhost/PublicReadOnly -N
ls
put /home/student/test.txt smbtest.txt
exit
```

![alt text](image-28.png)

`smbclient` - клиент SMB/CIFS.

`//localhost/PublicReadOnly` - подключение ресурса `PublicReadOnly` на локальном хосте.

`-N` - вход в гостевом режиме.

`-U имя пользователя` - аутентификация через пользователя.

`put файл на диске название файла в share` - перенос файла с локального диска в share.

`exit` - команда завершения сеанса в Samba.

Проверка от имени `student1`:

```bash
smbclient //localhost/PublicReadOnly -U student1
Slain5Revolt*fuzzy
ls
put /home/student/test.txt smbtest.txt
exit
```

![alt text](image-29.png)

Проверка от имени `teacher1`:

```bash
smbclient //localhost/PublicReadOnly -U teacher1
mute=Scant4jordan
ls
put /home/student/test.txt smbtest.txt
exit
```

![alt text](image-30.png)

### Проверка файла `/srv/samba/private_read_write`

Проверка от имени `other`:

```bash
smbclient //localhost/PrivateReadWrite -U other
Submit7Bubble-buddy
```

![alt text](image-31.png)

Проверка от имени `student1`:

```bash
smbclient //localhost/PrivateReadWrite -U student1
Slain5Revolt*fuzzy
```

![alt text](image-32.png)

Проверка от имени `teacher1`:

```bash
smbclient //localhost/PrivateReadWrite -U teacher1
mute=Scant4jordan
ls
put /home/student/test.txt smbtest.txt
get smbtest.txt -
exit
```

![alt text](image-33.png)

`get` - скачивает файл с share (с параметром `-` выводит файл).

### Проверка файла `/srv/samba/group_full_rights`

Проверка от имени `other`:

```bash
smbclient //localhost/GroupFullRights -U other
Submit7Bubble-buddy
```

![alt text](image-34.png)

Проверка от имени `student1`:

```bash
smbclient //localhost/GroupFullRights -U student1
Slain5Revolt*fuzzy
```

![alt text](image-35.png)

Проверка от имени `teacher1`:

```bash
smbclient //localhost/GroupFullRights -U teacher1
mute=Scant4jordan
ls
put /home/student/test.txt smbtest.txt
get smbtest.txt -
exit
```

![alt text](image-36.png)

### Проверка файла `/srv/samba/mixed_access`

Проверка от имени `other`:

```bash
smbclient //localhost/MixedAccess -U other
Submit7Bubble-buddy
```

![alt text](image-37.png)

Проверка от имени `teacher1`:

```bash
smbclient //localhost/MixedAccess -U teacher1
mute=Scant4jordan
ls
put /home/student/test.txt smbtest.txt
get smbtest.txt -
exit
```

![alt text](image-38.png)

Проверка от имени `student1`:

```bash
smbclient //localhost/MixedAccess -U student1
Slain5Revolt*fuzzy
ls
put /home/student/test.txt smbtest.txt
get smbtest.txt -
exit
```

![alt text](image-39.png)

## 8) Проверьте конфигурацию Samba штатной командой до перезапуска службы.

Команда проверки конфигурации:

```bash
sudo testparm
```

Начало:

![alt text](image-40.png)

Конец:

![alt text](image-41.png)

## 9) Покажите, какие TCP/UDP-порты слушает Samba после запуска.

```bash
sudo ss -tulp | grep -E 'smbd|nmbd'
sudo ss -tulpn | grep -E 'smbd|nmbd'
```

Начало:

![alt text](image-42.png)

Конец:

![alt text](image-43.png)

`ss` - утилита для просмотра сетевых сокетов.

`-t` - флаг показа TCP-сокетов.

`-u` - флаг показа UDP-сокетов.

`-l` - флаг показа только слушающих (listening) сокетов.

`-p` - показать процесс (`PID` и имя), который использует сокет.

`-n` - возвращает цифровые значения, вместо доменов.