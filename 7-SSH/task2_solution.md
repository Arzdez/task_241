## 1. Где хранятся пользовательские и системные настройки SSH-клиента?

- **Пользовательские настройки:** в файле `~/.ssh/config`.
- **Системные настройки (глобальные для всех пользователей):** в `/etc/openssh/ssh_config`.

Проверка системного конфига:

```bash
ls -l /etc/ssh/ssh_config /etc/openssh/ssh_config 2>&1
```

```text
ls: cannot access '/etc/ssh/ssh_config': No such file or directory
-rw-r--r-- 1 root root 1758 Oct  6  2025 /etc/openssh/ssh_config
```

## 2, 3, 4 и 7. Настройка `~/.ssh/config`, создание псевдонима и итоговая конфигурация

В пользовательский файл `~/.ssh/config` добавлен блок `Host my-server` с параметрами `HostName`, `User`, `Port`, а права доступа установлены в `600`:

```bash
cat >> ~/.ssh/config <<'EOF'

Host my-server
    HostName localhost
    User student
    Port 22
EOF
chmod 600 ~/.ssh/config
cat ~/.ssh/config
```

Итоговое содержимое `~/.ssh/config` без паролей и приватных ключей:

```sshconfig
# OpenSSH client configuration file format is described in ssh_config(5) manual page.
Host my-server
    HostName localhost
    User student
    Port 22
```

Использованные параметры:
- `Host` - удобный псевдоним подключения (`my-server`);
- `HostName` - адрес сервера (`localhost`);
- `User` - имя пользователя (`student`);
- `Port` - TCP-порт SSH (`22`).

## 5. Проверка подключения по короткому псевдониму

Использованная команда:

```bash
ssh my-server "whoami && hostname"
```

Полученный результат:

```text
student@localhost's password:
student
student-10
```

Подключение по короткому псевдониму `my-server` прошло успешно без указания имени пользователя, адреса и порта в командной строке.

## 6. Настройка `ProxyJump` при использовании jump host

Подключение выполняется напрямую, jump host не используется (поэтому `ProxyJump` не настраивался).