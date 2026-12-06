# Ключи

## 1. Назначение SSH-ключей

SSH-ключи используются для безопасной аутентификации при удалённом подключении. Пара состоит из двух частей:

- **Приватный ключ** хранится на клиентском компьютере и не должен передаваться другим людям.
- **Публичный ключ** копируется на сервер и используется для проверки подлинности клиента.

При подключении сервер проверяет, соответствует ли предоставленная подпись публичному ключу. Приватный ключ при этом не передаётся серверу.

## 2. Создание пары ключей

На Windows в PowerShell выполнена команда:

```powershell
ssh-keygen -t ed25519 -C "student@alt-linux"
```

Создана пара ключей алгоритма ED25519:

- Приватный ключ: `C:\Users\PC\.ssh\id_ed25519`
- Публичный ключ: `C:\Users\PC\.ssh\id_ed25519.pub`

Для защиты приватного ключа была задана парольная фраза.

## 3. Копирование публичного ключа на сервер

Публичный ключ передан на ALT Linux командой:

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh alt-lab "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys; chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys"
```

Публичный ключ размещён в файле:

`/home/student/.ssh/authorized_keys`

## 4. Проверка прав доступа

Выполнена команда:

```bash
ssh alt-lab "ls -ld ~/.ssh; ls -l ~/.ssh/authorized_keys"
```

Результат:

```text
drwx------ 2 student student 4096 /home/student/.ssh
-rw------- 1 student student 266 /home/student/.ssh/authorized_keys
```

Права доступа:
- каталог `.ssh` — `700`;
- файл `authorized_keys` — `600`.

Таким образом, доступ к приватным данным каталога ограничен владельцем.

## 5. Проверка подключения по ключу

Выполнено подключение:

```powershell
ssh -v alt-lab
```

Подключение прошло успешно. В журнале SSH-сервера обнаружена запись:

```text
Accepted publickey for student from 192.168.6.83 port 49266 ssh2: ED25519 SHA256:KJFgTOWYsYNTRxwPgDYnL09jvteXnCP6rKIhkDwQrUc
```

Это подтверждает успешную аутентификацию по публичному ключу. Пароль учётной записи `student` на ALT Linux не запрашивался; при необходимости вводилась локальная парольная фраза приватного ключа.

## 6. Отключение парольной авторизации

Изменён файл конфигурации SSH-сервера:

`/etc/openssh/sshd_config`

Установлены параметры:

```text
PasswordAuthentication no

Match User student
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    AuthenticationMethods any
```

Проверка синтаксиса:

```bash
sudo /usr/sbin/sshd -t
```

Результат:

```text
Ошибок в конфигурации нет
```

После этого настройки применены:

```bash
sudo systemctl reload sshd.service
```

## 7. Проверка эффективных параметров

Выполнена команда:

```bash
sudo /usr/sbin/sshd -T -C user=student,host=student-19,addr=192.168.6.83 | grep -E '^(pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication)'
```

Результат:

```text
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
```

Вход по ключу разрешён, парольная и интерактивная парольная авторизация отключены.

## 8. Проверка отказа при парольной авторизации

В Windows PowerShell выполнена команда:

```powershell
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password alt-lab
```

После успешной аутентификации на промежуточном сервере ALT Linux отклонил попытку парольного входа:

```text
student@192.168.6.119: Permission denied (publickey).
```

Таким образом, проверено, что парольная авторизация для пользователя `student` отключена, а вход по SSH-ключу продолжает работать.


Приватный ключ должен оставаться только на клиентском компьютере. Его передача третьим лицам может позволить им получить доступ к серверу от имени владельца ключа.