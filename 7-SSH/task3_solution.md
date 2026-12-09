## 1. Что такое SSH-ключи и зачем они нужны?

**SSH-ключи** - это пара криптографических ключей для асимметричной аутентификации:
- **приватный ключ** хранится только у клиента и никому не передаётся;
- **публичный ключ** размещается на сервере в файле `authorized_keys`.

Они нужны для безопасного входа без передачи пароля по сети, защиты от атак перебора паролей (brute-force) и автоматизации подключений.

**Почему приватный ключ нельзя передавать другим пользователям:** любой, кто получит копию приватного ключа, сможет проходить аутентификацию и входить на все серверы, где добавлен соответствующий публичный ключ, от имени владельца.

## 2 и 3. Генерация пары ключей `ed25519` и пути к файлам

Для создания пары ключей используется команда `ssh-keygen`.

Использованные команды:

```bash
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
ls -la ~/.ssh
```

Полученный результат:

```text
Generating public/private ed25519 key pair.
Your identification has been saved in /home/student/.ssh/id_ed25519
Your public key has been saved in /home/student/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:PcsfDg6AxquaUFP0Tp3OSAP9Eh4tdmJVp04lO//Uvmk student@student-10
```

Пути к созданным ключам:
- Приватный ключ: `/home/student/.ssh/id_ed25519` (права `-rw-------`, `600`).
- Публичный ключ: `/home/student/.ssh/id_ed25519.pub` (права `-rw-r--r--`, `644`).

## 4. Копирование публичного ключа на сервер

Публичный ключ на сервере сохраняется в файле **`~/.ssh/authorized_keys`**.

Использованная команда:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub my-server
```

Полученный результат:

```text
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/student/.ssh/id_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
student@localhost's password:

Number of key(s) added: 1
```

## 5. Проверка подключения к серверу

Использованная команда:

```bash
ssh my-server "whoami && hostname"
```

Полученный результат:

```text
student
student-10
```

Пароль учётной записи больше не запрашивается - аутентификация прошла по SSH-ключу.

## 6. Проверка прав на `~/.ssh` и `authorized_keys`

Использованная команда:

```bash
ls -ld ~/.ssh ~/.ssh/authorized_keys
```

Полученный результат:

```text
drwx------ 2 student student 4096 Dec  7 18:06 /home/student/.ssh
-rw------- 1 student student  266 Dec  7 18:06 /home/student/.ssh/authorized_keys
```

Права настроены корректно: `700` на каталог `~/.ssh` и `600` на файл `~/.ssh/authorized_keys`.

## 7. Отключение парольной SSH-аутентификации

Перед изменением создана резервная копия `/etc/openssh/sshd_config.bak_keys`, затем в `/etc/openssh/sshd_config` параметры `PasswordAuthentication` и `KbdInteractiveAuthentication` переведены в `no`, конфигурация проверена командой `sudo sshd -t`, и служба `sshd.service` перезапущена:

```bash
sudo cp /etc/openssh/sshd_config /etc/openssh/sshd_config.bak_keys
sudo sed -i 's/PasswordAuthentication yes/PasswordAuthentication no/g; s/KbdInteractiveAuthentication yes/KbdInteractiveAuthentication no/g' /etc/openssh/sshd_config
sudo sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication)'
sudo sshd -t && sudo systemctl restart sshd.service
```

Активные параметры (`sudo sshd -T`):

```text
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
```

Фрагмент изменённой конфигурации (`/etc/openssh/sshd_config`):

```text
PasswordAuthentication no

DenyUsers ssh-user
# BEGIN managed student password authentication
Match User student
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    AuthenticationMethods any
# END managed student password authentication
```

## 8. Проверка входа по ключу после отключения паролей

Не закрывая исходную сессию, выполнена проверка входа по ключу:

```bash
ssh my-server "whoami && hostname"
```

Полученный результат:

```text
student
student-10
```

Вход по ключу работает.

## 9. Проверка запрета парольной аутентификации

Использованная команда (явное отключение аутентификации по ключу на клиенте):

```bash
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password my-server whoami
```

Полученный результат:

```text
ssh: student@localhost: Permission denied (publickey).
```

Сервер отклонил попытку парольной аутентификации, разрешив только `publickey`.