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
