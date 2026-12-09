# Ключи
### 1. Что такое SSH-ключи и зачем они нужны?
SSH-ключи - это пара криптографических ключей (публичный и приватный), используемых для аутентификации при подключении по SSH. Они работают по принципу асимметричного шифрования.
Зачем нужны:
1) Безопасность - ключи намного сложнее взломать, чем пароли.
2) Удобство - не нужно вводить пароль при каждом подключении (особенно полезно в скриптах и автоматизации).
3) Защита от брутфорса - можно полностью отключить вход по паролю, оставив только ключи.
4) Идентификация - каждый пользователь имеет уникальный ключ, что упрощает аудит.

### 2. Как создать пару ключей?
```shell
ssh-keygen -t ed25519 -C "комментарий"
```
Параметры:
* -t ed25519 — тип ключа
* -C "комментарий" — метка (email или имя пользователя)
* -f ~/.ssh/имя_файла — указать имя файла
  
При создании можно задать парольную фразу (passphrase) — это дополнительный пароль для защиты приватного ключа. Если оставить пустым — вход будет полностью без пароля.


### 3. Создайте пару публичный/приватный ключ ed25519. Где хранятся эти файлы?

<img width="655" height="469" alt="image" src="https://github.com/user-attachments/assets/3e228ed2-27ed-4ed0-8da3-aecef11bdf39" />

<img width="624" height="248" alt="image" src="https://github.com/user-attachments/assets/67d62156-8f35-49cf-b478-76fb50a6f0b7" />

Первый приватный

Второй публичный

### 4. Скопируйте публичный ключ на ваш сервер. В каком файле на сервере он будет храниться?

<img width="1229" height="541" alt="image" src="https://github.com/user-attachments/assets/11daeb9b-99d2-4957-bb0b-a2302735fbb3" />

<img width="911" height="101" alt="image" src="https://github.com/user-attachments/assets/7317e9f0-590d-40b2-bf25-945b48f25eef" />

### 5. Подключитесь к серверу. Запрашивается ли пароль учётной записи?

<img width="484" height="69" alt="image" src="https://github.com/user-attachments/assets/9709691a-5c11-4c44-88a8-230906139c20" />

Вход без пароля, тк не задавала passphrase при генерации ключа

### 6. Проверьте права на каталог ~/.ssh и файл authorized_keys.

<img width="647" height="213" alt="image" src="https://github.com/user-attachments/assets/71473e02-5bc5-496d-a06a-87468ba3a44a" />

~/.ssh/id_ed25519 (приватный)    -rw-------    600
~/.ssh/id_ed25519.pub (публичный)    -rw-r--r--    644

<img width="690" height="194" alt="image" src="https://github.com/user-attachments/assets/59a43580-0ccc-4655-8af7-3c9a4aa6efad" />

~/.ssh/ (каталог)    drwx------    700

<img width="687" height="213" alt="image" src="https://github.com/user-attachments/assets/8914d81b-6fb5-4575-8700-33ed3ece1c23" />

~/.ssh/authorized_keys    -rw-------    600

### 7. Запретите парольную SSH-аутентификацию для обычных пользователей, оставив вход по ключам.

<img width="634" height="170" alt="image" src="https://github.com/user-attachments/assets/e1a415e4-6104-49c8-9cf0-83232274ba93" />

### 8. Не закрывая текущую рабочую сессию, откройте вторую консоль и убедитесь, что вход по ключу работает.

<img width="1054" height="117" alt="image" src="https://github.com/user-attachments/assets/68defa15-bcea-4d26-8853-7745665caa62" />

### 9. Проверьте, что парольная аутентификация действительно запрещена.

<img width="935" height="119" alt="image" src="https://github.com/user-attachments/assets/391e619a-3e9c-4a2f-bf1a-158ea124f606" />




















