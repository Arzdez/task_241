# Каржавина Жанна 241 группа
# Ключи

1) Что такое SSH-ключи и зачем они нужны?
2) Как создать пару ключей?
3) Создайте пару публичный/приватный ключ `ed25519`. Где хранятся эти файлы?
4) Скопируйте публичный ключ на ваш сервер. В каком файле на сервере он будет храниться?
5) Подключитесь к серверу. Запрашивается ли пароль учётной записи?
6) Проверьте права на каталог `~/.ssh` и файл `authorized_keys`.
7) Запретите парольную SSH-аутентификацию для обычных пользователей, оставив вход по ключам.
8) Не закрывая текущую рабочую сессию, откройте вторую консоль и убедитесь, что вход по ключу работает.
9) Проверьте, что парольная аутентификация действительно запрещена.

## Критерий приёмки

В отчёте должны быть:
- команда генерации ключа `ed25519`;
- пути к публичному и приватному ключам;
- команда копирования публичного ключа на сервер;
- путь к `authorized_keys`;
- права на `~/.ssh` и `authorized_keys`;
- фрагмент конфигурации, отключающий парольную аутентификацию;
- подтверждение успешного входа по ключу;
- подтверждение отказа при попытке парольной аутентификации;
- краткое пояснение, почему приватный ключ нельзя передавать другим пользователям.

# Отчёт по практической работе: Аутентификация по SSH-ключам

## 1. Теоретические вопросы (пункты 1–4, 5 и критерий приёмки)

* **Что такое SSH-ключи и зачем они нужны (пункт 1):**
  **SSH-ключи** — это криптографическая пара из двух математически связанных ключей (асимметричное шифрование): **приватного (закрытого)** и **публичного (открытого)**. Они используются для безопасной и автоматической аутентификации на удалённом сервере без ввода пароля, защищая сервер от атак подбора паролей (brute-force) и перехвата учётных данных.
* **Как создать пару ключей и где они хранятся (пункты 2–3):**
  Пара ключей современного алгоритма `ed25519` создаётся утилитой **`ssh-keygen`**:
  `ssh-keygen -t ed25519`
  По умолчанию файлы сохраняются в скрытой папке `.ssh` в домашнем каталоге пользователя (`~/.ssh/`):
  * **Приватный ключ:** `~/.ssh/id_ed25519` (`C:\Users\User\.ssh\id_ed25519`) — хранится строго на компьютере клиента.
  * **Публичный ключ:** `~/.ssh/id_ed25519.pub` (`C:\Users\User\.ssh\id_ed25519.pub`) — копируется на удалённые серверы.
* **Почему приватный ключ нельзя передавать другим пользователям (критерий приёмки):**
  Приватный ключ является цифровым удостоверением личности владельца и работает как «ключ от замка» (где замком выступает публичный ключ на сервере). Любой, кто получит копию приватного ключа, сможет беспрепятственно войти от имени владельца на все серверы, где размещён соответствующий публичный ключ, и выполнять там команды с его правами.
* **В каком файле на сервере хранится публичный ключ (пункт 4):**
  На удалённом сервере публичные ключи хранятся в файле **`~/.ssh/authorized_keys`** (в домашней директории того пользователя, под которым выполняется вход, например `/home/student/.ssh/authorized_keys`).
* **Запрашивается ли пароль учётной записи после настройки ключа (пункт 5):**
  **Нет**, при входе на сервер пароль учётной записи больше не запрашивается — аутентификация проходит автоматически с помощью пары ключей.

---

## 2. Практика 1: Генерация пары ключей `ed25519`, копирование на сервер и проверка прав (пункты 3–6)

**Команды (в Windows PowerShell):**
```powershell
# 1. Генерация пары ключей ed25519 без кодовой фразы (-N "")
ssh-keygen -t ed25519 -N "" -f "$HOME\.ssh\id_ed25519"
Get-ChildItem "$HOME\.ssh\id_ed25519*"

# 2. Копирование публичного ключа на сервер в файл ~/.ssh/authorized_keys
Get-Content "$HOME\.ssh\id_ed25519.pub" | ssh lab-vm "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"

# 3. Подключение по ключу (без пароля) и проверка прав на ~/.ssh и ~/.ssh/authorized_keys
ssh lab-vm "whoami && ls -ld ~/.ssh && ls -l ~/.ssh/authorized_keys"
```

**Результат:**
```text
PS C:\Users\User> cmd /c 'ssh-keygen -t ed25519 -N "" -f %USERPROFILE%\.ssh\id_ed25519_lab'
Generating public/private ed25519 key pair.
Your identification has been saved in C:\Users\User\.ssh\id_ed25519_lab
Your public key has been saved in C:\Users\User\.ssh\id_ed25519_lab.pub
The key fingerprint is:
SHA256:TdQW9Iwz24qTI/SuTy1Z1aWTpA5MwBV0MbX3+Ek7RR4 user@DESKTOP-4JBV0NQ
The key's randomart image is:
+--[ED25519 256]--+

|       ..+*+*+o .|
|        .+ .oB =.|
|          +.= OE+|
|         o o * *o|
|        S . + o.+|
|       . . * ...+|
|        . X o  +.|
|         + +    .|
|        .oo      |
+----[SHA256]-----+
PS C:\Users\User> Get-Content "$HOME\.ssh\id_ed25519_lab.pub" | ssh -o PubkeyAuthentication=no lab-vm "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
student15@ternar.io's password:
student@192.168.6.115's password:
PS C:\Users\User> ssh -i "$HOME\.ssh\id_ed25519_lab" lab-vm "whoami && ls -ld ~/.ssh && ls -l ~/.ssh/authorized_keys"
student15@ternar.io's password:
student
drwx------ 2 student student 4096 Dec  7 14:38 /home/student/.ssh
-rw------- 1 student student 475 Dec  7 16:51 /home/student/.ssh/authorized_keys

```

**Пояснение:**
* Команда `ssh-keygen -t ed25519` создала приватный ключ `id_ed25519_lab` и публичный ключ `id_ed25519_lab.pub` в каталоге `~/.ssh/`.
* Публичный ключ передан на сервер и записан в `~/.ssh/authorized_keys`.
* Проверка прав на сервере подтвердила обязательные для работы SSH строгие права доступа: **`drwx------` (`700`)** на каталог `~/.ssh` и **`-rw-------` (`600`)** на файл `~/.ssh/authorized_keys` (если права слишком открытые, демон `sshd` игнорирует файл ключей в целях безопасности).
* Повторное подключение прошло автоматически **без запроса пароля** целевой учётной записи.

---

## 3. Практика 2: Отключение парольной аутентификации и проверка входа (пункты 7–9)

**Команды:**
```bash
# На сервере: отключаем парольную аутентификацию для пользователей, проверяем конфиг и перезапускаем sshd
sudo sed -i '1i PasswordAuthentication no\nPubkeyAuthentication yes' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep -E "^(passwordauthentication|pubkeyauthentication) "

# Во второй консоли (в PowerShell):
# 1) Проверяем, что вход по ключу продолжает работать без сбоев
ssh lab-vm "whoami && hostname"

# 2) Проверяем, что попытка войти только по паролю (-o PubkeyAuthentication=no) отклоняется сервером
ssh -o PubkeyAuthentication=no lab-vm "whoami" || echo "Парольная аутентификация успешно запрещена!"

# На сервере: возвращаем исходные настройки для продолжения учебных работ
sudo sed -i '/^PasswordAuthentication no/d;/^PubkeyAuthentication yes/d' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
```

**Результат:**
```text
# В первой консоли (на сервере student-15):
[student@student-15 ~]$ sudo sed -i '1i PasswordAuthentication no\nPubkeyAuthentication yes' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd && sudo sshd -T | grep -E "^(passwordauthentication|pubkeyauthentication) "
pubkeyauthentication yes
passwordauthentication no

# Во второй консоли (проверка входа по ключу и отказа по паролю):
PS C:\Users\User> ssh -i "$HOME\.ssh\id_ed25519_lab" lab-vm "whoami && hostname"
student15@ternar.io's password:
student
student-15
PS C:\Users\User> ssh -o PubkeyAuthentication=no lab-vm "whoami"
student15@ternar.io's password:
student@192.168.6.115: Permission denied (publickey).

# В первой консоли (возврат исходных настроек после проверки):
[student@student-15 ~]$ sudo sed -i '/^PasswordAuthentication no/d;/^PubkeyAuthentication yes/d' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd
[student@student-15 ~]$

```

**Подробный разбор результата:**
* В начало конфигурации `/etc/openssh/sshd_config` добавлены директивы **`PasswordAuthentication no`** (запрет входа по паролю) и **`PubkeyAuthentication yes`** (разрешение входа по ключам), после чего выполнена проверка синтаксиса `sudo sshd -t` и перезапуск службы `sshd`.
* Во второй сессии подключение `ssh lab-vm` с использованием ключа `ed25519` прошло успешно.
* Принудительная попытка войти без ключа (`ssh -o PubkeyAuthentication=no lab-vm`) завершилась отказом сервера (**`Permission denied (publickey)`**), что подтверждает полное отключение парольной аутентификации.
