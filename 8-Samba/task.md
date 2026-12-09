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

# Шарим
## 1. Установка Samba

Обновим список пакетов и установим Samba:

```bash
sudo apt update
sudo apt install samba smbclient -y
```

Проверим версию:

```bash
smbd --version
```

Проверим состояние службы:

```bash
systemctl status smbd.service --no-pager
```

В результате установлена Samba версии 4.23.6.
Служба smbd находится в состоянии active (running),
автозапуск включён (enabled).

<img width="2004" height="1138" alt="image" src="https://github.com/user-attachments/assets/8eac7755-8a6b-462a-b95b-1a5247efc8c8" />

## 2. Что такое общий сетевой ресурс?

Общий сетевой ресурс — это ресурс, доступный
пользователям по сети.

Он используется для обмена файлами, совместной работы
с документами и централизованного хранения данных.

Samba позволяет создавать общие сетевые папки
и разграничивать права доступа пользователей:
чтение, запись или полный запрет доступа.


## 3. Создание общей папки без пароля с доступом только на чтение

Создадим каталог и тестовый файл:

```bash
sudo mkdir -p /srv/samba/public
sudo chmod 755 /srv/samba/public
echo "Hello, Samba!" | sudo tee /srv/samba/public/test.txt
```

Создадим резервную копию конфигурации и откроем файл настроек:

```bash
sudo cp -n /etc/samba/smb.conf /etc/samba/smb.conf.bak
sudo nano /etc/samba/smb.conf
```
<img width="792" height="127" alt="image" src="https://github.com/user-attachments/assets/a918b235-db82-4646-b5e2-6e3fbae72936" />

Добавим в конец файла:

```ini
[public]
    path = /srv/samba/public
    browseable = yes
    guest ok = yes
    read only = yes
```

Проверим конфигурацию и перезапустим службу:

```bash
sudo testparm -s
sudo systemctl restart smbd
```
<img width="1015" height="697" alt="image" src="https://github.com/user-attachments/assets/41c093f2-1726-4dfb-8fe2-e87d0832deb5" />
<img width="650" height="186" alt="image" src="https://github.com/user-attachments/assets/89220fb5-b3d3-42ef-a56e-0a00b48d2f7f" />


Проверим доступ без пароля:

```bash
smbclient //localhost/public -N -c 'ls'
```

Проверим чтение файла:

```bash
smbclient //localhost/public -N -c 'get test.txt /tmp/samba-test.txt'
```

Проверим запрет записи:

```bash
smbclient //localhost/public -N -c 'mkdir test'
```
<img width="913" height="212" alt="image" src="https://github.com/user-attachments/assets/b181e25f-f13a-4bf5-97bd-c8ab55c64650" />

Результат:

- Подключение без пароля выполнено успешно.
- Файл test.txt успешно скачан.
- При попытке создания каталога получена ошибка
  NT_STATUS_ACCESS_DENIED.

Таким образом, общий ресурс public доступен без
аутентификации только на чтение.


## 4. Создание общей папки с аутентификацией и правами на чтение и запись

Создадим пользователя и зададим пароль Samba:

```bash
sudo useradd -m -s /usr/sbin/nologin sambauser
sudo smbpasswd -a sambauser
```
<img width="682" height="104" alt="image" src="https://github.com/user-attachments/assets/f5e2427b-6944-4511-ac47-e05ee3c856db" />

Создадим каталог и настроим права доступа:

```bash
sudo mkdir -p /srv/samba/private
sudo chown sambauser:sambauser /srv/samba/private
sudo chmod 700 /srv/samba/private
```
<img width="609" height="62" alt="image" src="https://github.com/user-attachments/assets/30411a86-96e6-482b-bb54-aae4334f82d4" />

Откроем файл конфигурации:

```bash
sudo nano /etc/samba/smb.conf
```
<img width="571" height="25" alt="image" src="https://github.com/user-attachments/assets/ed297b4b-2248-478c-b037-dadfe85b1e12" />

Добавим в конец файла:

```ini
[private]
    path = /srv/samba/private
    browseable = yes
    guest ok = no
    read only = no
    valid users = sambauser
```

Проверим конфигурацию и перезапустим службу:

```bash
sudo testparm -s
sudo systemctl restart smbd
```
<img width="1038" height="710" alt="image" src="https://github.com/user-attachments/assets/4d563624-a4e4-4ffb-bd39-3d2b46d7f708" />

<img width="712" height="315" alt="image" src="https://github.com/user-attachments/assets/b7a515d3-50f2-4001-92d0-04179adb7503" />

Создадим тестовый файл и подключимся к ресурсу:

```bash
echo "Private Samba resource" > /tmp/private-test.txt
smbclient //localhost/private -U sambauser
```


Проверим чтение и запись внутри smbclient:

```bash
put /tmp/private-test.txt test.txt
ls
get test.txt /tmp/private-copy.txt
exit
```
<img width="971" height="277" alt="image" src="https://github.com/user-attachments/assets/244d05de-6b06-4a65-9f4c-94409ec83da3" />
Проверим подключение без пароля:

```bash
smbclient //localhost/private -N -c 'ls'
```
<img width="735" height="76" alt="image" src="https://github.com/user-attachments/assets/ac2963bf-91fa-421f-810a-48a44f015a60" />

Результат:

- Аутентификация пользователя sambauser прошла успешно.
- Загрузка и скачивание файла выполнены успешно.
- При подключении без пароля получена ошибка
  NT_STATUS_ACCESS_DENIED.

Таким образом, ресурс private доступен пользователю
sambauser с правами на чтение и запись после аутентификации.

## 5. Создание общей папки с доступом для отдельной группы с полными правами

Создадим группу и добавим в неё ранее созданного пользователя:

```bash
sudo groupadd sambagroup
sudo usermod -aG sambagroup sambauser
id sambauser
```
<img width="651" height="104" alt="image" src="https://github.com/user-attachments/assets/3c6651aa-e35b-432c-9a15-a13915798c8b" />

Создадим каталог и настроим права доступа:

```bash
sudo mkdir -p /srv/samba/group
sudo chown root:sambagroup /srv/samba/group
sudo chmod 2770 /srv/samba/group
```
<img width="548" height="56" alt="image" src="https://github.com/user-attachments/assets/5c10e09e-d855-469c-8a8c-1893c614f48e" />
Права 2770 предоставляют владельцу и участникам группы
полный доступ к каталогу. Остальные пользователи доступа
не имеют.

Бит SGID обеспечивает наследование группы каталога
новыми файлами и подкаталогами.
Откроем файл конфигурации Samba:

```bash
sudo nano /etc/samba/smb.conf
```

Добавим настройки общего ресурса:

```ini
[group]
    path = /srv/samba/group
    browseable = yes
    guest ok = no
    read only = no
    valid users = @sambagroup
    force group = sambagroup
    create mask = 0660
    force create mode = 0660
    directory mask = 0770
    force directory mode = 0770
```

Проверим конфигурацию и перезапустим службу:

```bash
sudo testparm -s
sudo systemctl restart smbd
```
<img width="609" height="259" alt="image" src="https://github.com/user-attachments/assets/18ba3610-ed0d-452e-91f3-fb8732723a93" />
<img width="570" height="41" alt="image" src="https://github.com/user-attachments/assets/b368ce99-7c99-4ec4-a884-534211b419dd" />

Создадим тестовый файл и подключимся к ресурсу:

```bash
echo "Group Samba resource" > /tmp/group-test.txt
smbclient //localhost/group -U sambauser
```
<img width="653" height="97" alt="image" src="https://github.com/user-attachments/assets/8ffcaf15-a197-40c4-83ce-4a510cd049d4" />

Проверим права доступа внутри smbclient:

```bash
put /tmp/group-test.txt test.txt
ls
get test.txt /tmp/group-copy.txt
mkdir testdir
del test.txt
rmdir testdir
exit
```

Проверим доступ без пароля:

```bash
smbclient //localhost/group -N -c 'ls'
```
<img width="647" height="259" alt="image" src="https://github.com/user-attachments/assets/66af820a-b468-4549-b2ae-e064bbb35d3f" />

Результат:

- Пользователь sambauser успешно подключился к ресурсу.
- Загрузка, скачивание и удаление файла выполнены успешно.
- Создание и удаление каталога выполнены успешно.
- При подключении без пароля получена ошибка
  NT_STATUS_ACCESS_DENIED.
<img width="646" height="62" alt="image" src="https://github.com/user-attachments/assets/dd381de1-8ef5-491c-8198-83d68461d492" />

Таким образом, участникам группы sambagroup предоставлены
права на чтение, запись и удаление файлов.

## 6. Создание общего ресурса с разными правами доступа

Создадим группы:

```bash
sudo groupadd teachers
sudo groupadd students
```
<img width="588" height="46" alt="image" src="https://github.com/user-attachments/assets/70da456c-149f-40e1-9a8a-66b987be61fc" />

Создадим пользователей и добавим их в соответствующие группы:

```bash
sudo useradd -m -s /usr/sbin/nologin -G teachers teacher1
sudo useradd -m -s /usr/sbin/nologin -G students student1
```
<img width="665" height="64" alt="image" src="https://github.com/user-attachments/assets/bd57b235-a91c-476b-a3c5-97d3c22a39e2" />

Зададим пароли Samba:

```bash
sudo smbpasswd -a teacher1
sudo smbpasswd -a student1
```
<img width="620" height="150" alt="image" src="https://github.com/user-attachments/assets/247737d5-8e3d-4995-a7e1-2ed3f1aa6c31" />

Проверим принадлежность пользователей к группам:

```bash
id teacher1
id student1
id sambauser
```
<img width="648" height="114" alt="image" src="https://github.com/user-attachments/assets/1f04efe3-0b1b-4bc1-af89-0a45913ced35" />

Создадим общий каталог и тестовый файл:

```bash
sudo mkdir -p /srv/samba/education
sudo chown root:teachers /srv/samba/education
sudo chmod 2775 /srv/samba/education
echo "Education resource" | sudo tee /srv/samba/education/test.txt
```
<img width="653" height="113" alt="image" src="https://github.com/user-attachments/assets/19bc462c-5eac-44c6-ac00-909e8fe935ed" />

Откроем файл конфигурации:

```bash
sudo nano /etc/samba/smb.conf
```

Добавим настройки ресурса:

```ini
[education]
    path = /srv/samba/education
    browseable = yes
    guest ok = no
    valid users = @teachers @students
    read only = yes
    write list = @teachers
    create mask = 0664
    force create mode = 0664
    directory mask = 0775
    force directory mode = 0775
```

Проверим конфигурацию:

```bash
sudo testparm -s
```
<img width="612" height="215" alt="image" src="https://github.com/user-attachments/assets/f7953f61-a41c-4269-8e11-fa322a3722e2" />

Результат проверки:

Loaded services file OK.
Применим изменения конфигурации Samba:

```bash
sudo systemctl restart smbd
```
Для ресурса education предусмотрены следующие права:

- teachers — чтение и запись;
- students — только чтение;
- остальные пользователи — доступ по SMB запрещён.

## 7. Проверка доступа от имени трёх пользователей

### Проверка teacher1

Подключимся к ресурсу:

```bash
smbclient //localhost/education -U teacher1
```
<img width="651" height="66" alt="image" src="https://github.com/user-attachments/assets/0ed64d9b-fdeb-4f02-a0bd-2e4e206975fa" />

Выполним команды:

```bash
ls
get test.txt /tmp/teacher-copy.txt
put /tmp/teacher-copy.txt teacher-test.txt
ls
exit
```
<img width="639" height="384" alt="image" src="https://github.com/user-attachments/assets/6948a0f2-0ac9-4a90-93fe-3aecce3f616c" />

Чтение и запись файлов выполнены успешно.

### Проверка student1

```bash
smbclient //localhost/education -U student1
```
<img width="639" height="46" alt="image" src="https://github.com/user-attachments/assets/3a6ed5c7-9f09-4f2e-8c51-5c71de2fb357" />

Выполним команды:

```bash
ls
get test.txt /tmp/student-copy.txt
put /tmp/student-copy.txt student-test.txt
exit
```
<img width="616" height="273" alt="image" src="https://github.com/user-attachments/assets/5344692a-cbf3-49f1-b9c7-d343ec8f1f8f" />

Чтение выполнено успешно. При попытке записи получена ошибка:

`NT_STATUS_ACCESS_DENIED`

### Проверка sambauser

```bash
smbclient //localhost/education -U sambauser
```
<img width="639" height="84" alt="image" src="https://github.com/user-attachments/assets/b4d14501-007e-4803-8e1d-9fbe7a66f31c" />

Получен отказ в подключении:

`tree connect failed: NT_STATUS_ACCESS_DENIED`

### Результаты проверки

| Пользователь | Чтение | Запись |
|---|---|---|
| teacher1 | Разрешено | Разрешено |
| student1 | Разрешено | Запрещено |
| sambauser | Запрещено | Запрещено |

Настроенные права доступа соответствуют требованиям задания.


## 8. Проверка конфигурации Samba

Перед перезапуском службы проверим конфигурационный файл штатной командой:

```bash
sudo testparm -s
```

Результат проверки:

```text
Loaded services file OK.
Server role: ROLE_STANDALONE
```
<img width="579" height="341" alt="image" src="https://github.com/user-attachments/assets/4ee7c031-6561-4bc2-8173-a7a8c244f68b" />

Конфигурация успешно прошла проверку. Получено некритическое предупреждение о превышении допустимой длины имени NetBIOS.

После проверки перезапустим службу Samba:

```bash
sudo systemctl restart smbd
```
<img width="635" height="51" alt="image" src="https://github.com/user-attachments/assets/21cbba46-5184-4136-8a8e-8d182c6d92c2" />

Конфигурация проверена, служба перезапущена без ошибок.

## 9. Проверка TCP/UDP-портов Samba

Для просмотра слушающих портов выполним команду:

```bash
sudo ss -tulnp | grep -E 'smbd|nmbd'
```
<img width="647" height="183" alt="image" src="https://github.com/user-attachments/assets/c50a9121-25db-4d37-a3ac-e44b80c9107b" />

В результате обнаружены следующие порты:

| Порт | Протокол | Назначение |
|---|---|---|
| 139 | TCP | NetBIOS Session Service |
| 445 | TCP | Передача данных по SMB |

Служба smbd слушает порты на всех IPv4- и IPv6-интерфейсах.

UDP-порты в выводе отсутствуют.
Для работы SMB используются TCP-порты 139 и 445.

UDP-порты 137 и 138 используются службой nmbd
для работы NetBIOS. Для современных подключений
по SMB через TCP-порт 445 они не обязательны.

Результат подтверждает, что Samba запущена и принимает сетевые подключения.
