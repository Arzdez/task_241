# Управление пользователями и правами доступа

## 1. Создание пользователей
Создаем пользователей `user1` (с оболочкой bash) и `user2` (с оболочкой sh). Ключ `-m` создает домашнюю директорию, `-s` указывает оболочку. Затем задаем им пароли.
```shell
sudo useradd -m -s /bin/bash user1
sudo useradd -m -s /bin/sh user2
sudo passwd user1
sudo passwd user2
```

<img width="743" height="252" alt="image" src="https://github.com/user-attachments/assets/9330dbd8-e018-49e8-839a-a7d2eb2af674" />


### Подтверждение оболочек
Проверяем, что оболочки назначены верно.
```shell
grep user1 /etc/passwd
grep user2 /etc/passwd
```

<img width="372" height="77" alt="image" src="https://github.com/user-attachments/assets/7865c181-a21c-471e-8c01-cec9854b52a5" />


## 2. Группы и добавление в них
Создаем группу `labusers`. Добавляем `user1` в группу администраторов (обычно это `sudo` в Ubuntu). И добавляем обоих пользователей в `labusers`.
```shell
sudo groupadd labusers
sudo usermod -aG sudo user1
sudo usermod -aG labusers user1
sudo usermod -aG labusers user2
```

<img width="309" height="81" alt="image" src="https://github.com/user-attachments/assets/f6ef34eb-68da-46e1-9534-c8a19d213fd0" />


## 3. Права доступа и владелец файла
**Права доступа** — это правила, определяющие, кто (владелец, группа, остальные) и что (читать, писать, исполнять) может делать с файлом. Выведем права на файлы в домашней директории user1.
```shell
sudo ls -la /home/user1
```

<img width="455" height="129" alt="image" src="https://github.com/user-attachments/assets/3754c9a6-cafd-4367-8e2a-499379d832dd" />


### Создание файла и настройка прав
Создадим файл, где владелец может писать, а все остальные — только читать (права 644). Затем временно выставим 777.
```shell
sudo touch /home/user1/shared_file.txt
sudo chmod 644 /home/user1/shared_file.txt
sudo chmod 777 /home/user1/shared_file.txt
sudo ls -l /home/user1/shared_file.txt
```

<img width="562" height="100" alt="image" src="https://github.com/user-attachments/assets/9a97964a-4906-4c38-8cd5-3f1f7820b078" />


**Почему 777 избыточно:** Права 777 означают, что *любой* пользователь системы может не только читать, но и изменять, и даже удалять этот файл. Это огромная дыра в безопасности.
**Возврат к минимальным правам:** Владельцу нужно читать и писать (6), остальным — только читать (4).

```shell
sudo chmod 644 /home/user1/shared_file.txt
sudo ls -l /home/user1/shared_file.txt
```
<img width="589" height="58" alt="image" src="https://github.com/user-attachments/assets/465c0e1f-00ea-4081-b20d-6710ab210050" />


## 4. Администратор и sudo
Встроенная учётная запись администратора в Linux называется **root**. Чтобы выполнить одну команду с его правами, используется префикс `sudo`.
```shell
sudo whoami
```

<img width="158" height="41" alt="image" src="https://github.com/user-attachments/assets/50b3d9a7-a5db-4ed7-8bba-bd0cf0363769" />


**Есть ли у root абсолютная власть?** Нет. Даже root не может нарушить законы ядра (например, он не может заставить обычный файл работать как устройство ввода-вывода без специальных драйверов, или изменить параметры, защищенные аппаратно).

## 5. Изменение владельца и удаление пользователя
Сначала сменим владельца файла на `user2`, а затем удалим `user2`, сохранив его домашнюю директорию (ключ `-r` не используем).
```shell
sudo chown user2:labusers /home/user1/shared_file.txt
sudo ls -l /home/user1/shared_file.txt
sudo userdel user2
id user2
```

<img width="576" height="110" alt="image" src="https://github.com/user-attachments/assets/9ca5d552-cd05-48bf-9aad-f03f410e7e1d" />


## 6. Информация о пользователе user1
Показываем UID, основной GID и дополнительные группы.
```shell
id user1
```

<img width="621" height="42" alt="image" src="https://github.com/user-attachments/assets/027cd072-d88f-40e7-899a-65fd637da602" />


---

## Краткое пояснение назначения r, w, x
*   **r (read / чтение):** Для файла — возможность прочитать содержимое. Для каталога — возможность увидеть список файлов внутри.
*   **w (write / запись):** Для файла — возможность изменять или удалять содержимое. Для каталога — возможность создавать, удалять и переименовывать файлы в нем.
*   **x (execute / исполнение):** Для файла — возможность запустить его как программу или скрипт. Для каталога — возможность "войти" в него (перейти внутрь с помощью `cd`).
