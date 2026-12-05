
# Решение задач

## 1. Установить пакет Samba

Для установки Samba и клиентской утилиты использовалась команда:

```shell
sudo apt-get install samba samba-client
```

**Результат:** Samba и Samba Client версии 4.23.13 успешно установлены.

## 2. Что такое общий сетевой ресурс и зачем он может быть нужен?

Общий сетевой ресурс — это файл, каталог или другой ресурс, к которому пользователи могут получать доступ по сети.

Samba позволяет организовать совместный доступ к файлам и каталогам между компьютерами с различными операционными системами с использованием протокола SMB.

Для каждого ресурса можно настроить права доступа: чтение, запись и ограничения для отдельных пользователей и групп.

## 3. Создать общую папку без пароля с доступом только на чтение

Для создания общей папки и тестового файла использовались команды:

```shell
sudo mkdir -p /srv/samba/public
sudo chmod 755 /srv/samba/public
sudo touch /srv/samba/public/test.txt
```

Для настройки общего ресурса был открыт конфигурационный файл Samba:

```shell
sudo nano /etc/samba/smb.conf
```

В разделе [global] был установлен параметр:

```ini
map to guest = Bad User
```

В конец файла был добавлен блок:

```ini
[public]
    path = /srv/samba/public
    browseable = yes
    guest ok = yes
    read only = yes
```

![Screenshot example](images/image.png)

Параметр guest ok разрешает подключение без пароля, а read only запрещает запись в общий каталог.

Для запуска служб Samba использовалась команда:

```shell
sudo systemctl restart smb nmb
```

Для проверки гостевого доступа было выполнено подключение:

```shell
smbclient //localhost/public -N -U guest
```

В консоли Samba были последовательно выполнены команды:

```shell
ls
mkdir test
```

![Screenshot example](images/image1.png)

Команда ls успешно вывела содержимое каталога. При попытке создания папки возникла ошибка:

```text
NT_STATUS_ACCESS_DENIED making remote directory \test
```

Для выхода из консоли Samba использовалась команда:

```shell
exit
```

Для проверки конфигурации потребовалось дополнительно установить пакет samba-common-tools:

```shell
sudo apt-get install samba-common-tools
```

После установки была выполнена проверка конфигурации:

```shell
sudo testparm -s
```

**Результат проверки:**

```text
Loaded services file OK.
Server role: ROLE_STANDALONE
```

![Screenshot example](images/image2.png)

После успешной проверки службы были перезапущены:

```shell
sudo systemctl restart smb nmb
```

**Результат:** создан общий сетевой ресурс public, доступный без пароля только для чтения. Возможность просмотра содержимого и запрет записи подтверждены.

## 4. Создать общую папку с аутентификацией и правами на чтение и запись

Для создания каталога и настройки прав доступа использовались команды:

```shell
sudo mkdir -p /srv/samba/private
sudo chown student:student /srv/samba/private
sudo chmod 700 /srv/samba/private
```

Для добавления пользователя в базу Samba использовалась команда:

```shell
sudo smbpasswd -a student
```

Для редактирования конфигурационного файла:

```shell
sudo nano /etc/samba/smb.conf
```

В конец файла был добавлен блок:

```ini
[private]
    path = /srv/samba/private
    browseable = yes
    guest ok = no
    read only = no
    valid users = student
```

![Screenshot example](images/image3.png)

Для проверки конфигурации и применения настроек использовались команды:

```shell
sudo testparm -s
sudo systemctl restart smb nmb
```

Для подключения к общему ресурсу:

```shell
smbclient //localhost/private -U student
```

После ввода пароля были выполнены команды:

```shell
mkdir test
ls
```

![Screenshot example](images/image4.png)

**Результат:** создан общий сетевой ресурс с парольной аутентификацией. Возможность чтения и записи подтверждена успешным созданием каталога test и просмотром его в списке файлов.

## 5. Создать общую папку с доступом для отдельной группы с полными правами

Для создания группы и добавления в неё пользователя использовались команды:

```shell
sudo groupadd smbgroup
sudo usermod -aG smbgroup student
```

Для создания общего каталога и настройки прав доступа:

```shell
sudo mkdir -p /srv/samba/group
sudo chown root:smbgroup /srv/samba/group
sudo chmod 2770 /srv/samba/group
```

Для редактирования конфигурационного файла:

```shell
sudo nano /etc/samba/smb.conf
```

В конец файла был добавлен блок:

```ini
[group]
    path = /srv/samba/group
    browseable = yes
    guest ok = no
    read only = no
    valid users = @smbgroup
    force group = smbgroup
    create mask = 0660
    directory mask = 0770
```

Для проверки конфигурации и применения настроек:

```shell
sudo testparm -s
sudo systemctl restart smb nmb
```

Для подключения к общему ресурсу:

```shell
smbclient //localhost/group -U student
```

В консоли Samba были последовательно выполнены команды:

```shell
mkdir test
ls
rmdir test
```

![Screenshot example](images/image5.png)

**Результат:** создан общий сетевой ресурс с полными правами доступа для группы smbgroup. Возможность создания, просмотра и удаления каталогов подтверждена.

## 6. Создать общий ресурс с различными правами для групп teachers и students

Для создания групп использовались команды:

```shell
sudo groupadd teachers
sudo groupadd students
```

Для создания пользователей и добавления их в соответствующие группы:

```shell
sudo useradd -m -G teachers teacher1
sudo useradd -m -G students student1
```

Для добавления пользователей в базу Samba:

```shell
sudo smbpasswd -a teacher1
sudo smbpasswd -a student1
```

Для создания общего каталога и настройки прав доступа:

```shell
sudo mkdir -p /srv/samba/education
sudo chown root:teachers /srv/samba/education
sudo chmod 2770 /srv/samba/education
sudo touch /srv/samba/education/test.txt
```

Для редактирования конфигурационного файла:

```shell
sudo nano /etc/samba/smb.conf
```

В конец файла был добавлен блок:

```ini
[education]
    path = /srv/samba/education
    browseable = yes
    guest ok = no
    valid users = @teachers @students
    read only = yes
    write list = @teachers
    force group = teachers
    create mask = 0660
    directory mask = 0770
```

![Screenshot example](images/image6.png)

Параметр valid users разрешает подключение только участникам групп teachers и students. Параметр read only запрещает запись по умолчанию, а write list разрешает запись участникам группы teachers.

Для проверки конфигурации и применения настроек:

```shell
sudo testparm -s
sudo systemctl restart smb nmb
```

**Результат:** создан общий сетевой ресурс с различными правами доступа для групп teachers и students.

## 7. Проверить доступ к ресурсу от имени трёх разных пользователей

### Проверка доступа пользователя teacher1

Для подключения использовалась команда:

```shell
smbclient //localhost/education -U teacher1
```

В консоли Samba были последовательно выполнены команды:

```shell
mkdir teacher_test
ls
rmdir teacher_test
exit
```

![Screenshot example](images/image7.png)

Пользователь teacher1 успешно создал каталог, просмотрел содержимое общего ресурса и удалил созданный каталог.

### Проверка доступа пользователя student1

Для подключения использовалась команда:

```shell
smbclient //localhost/education -U student1
```

В консоли Samba были выполнены команды:

```shell
ls
get test.txt /tmp/samba-test.txt
mkdir student_test
```

![Screenshot example](images/image8.png)

Просмотр содержимого каталога и скачивание файла выполнены успешно. При попытке создания каталога возникла ошибка:

```text
NT_STATUS_ACCESS_DENIED making remote directory \student_test
```

### Проверка доступа пользователя student

Для подключения использовалась команда:

```shell
smbclient //localhost/education -U student
```

![Screenshot example](images/image9.png)

**Результат выполнения команды:**

```text
tree connect failed: NT_STATUS_ACCESS_DENIED
```

Пользователю student было отказано в доступе, поскольку он не входит в группы teachers и students.

### Результаты проверки

| Пользователь | Чтение | Запись | Подключение |
|---|---|---|---|
| teacher1 | Да | Да | Разрешено |
| student1 | Да | Нет | Разрешено |
| student | Нет | Нет | Запрещено |

**Результат:** права доступа всех трёх пользователей соответствуют заданным требованиям.

## 8. Проверить конфигурацию Samba штатной командой до перезапуска службы

Для проверки конфигурационного файла Samba использовалась команда:

```shell
sudo testparm -s
```

![Screenshot example](images/image10.png)

**Результат выполнения команды:**

```text
Loaded services file OK.
Server role: ROLE_STANDALONE
```

В конфигурации присутствуют все созданные сетевые ресурсы: public, private, group и education.

После успешной проверки был выполнен перезапуск служб Samba:

```shell
sudo systemctl restart smb nmb
```

**Результат:** конфигурация Samba успешно проверена, ошибок не обнаружено, службы перезапущены.

## 9. Показать, какие TCP/UDP-порты слушает Samba после запуска

Для просмотра используемых Samba сетевых портов была выполнена команда:

```shell
sudo ss -tulnp | grep -E 'smbd|nmbd'
```

![Screenshot example](images/image11.png)

В результате были обнаружены следующие порты:

| Порт | Протокол | Процесс | Назначение |
|---|---|---|---|
| 137 | UDP | nmbd | Служба имён NetBIOS |
| 138 | UDP | nmbd | Передача датаграмм NetBIOS |
| 139 | TCP | smbd | SMB через NetBIOS |
| 445 | TCP | smbd | Прямое подключение по SMB |

TCP-порты 139 и 445 прослушиваются как по IPv4, так и по IPv6.

**Результат:** службы Samba успешно запущены и используют необходимые сетевые порты.
