## 1. Какой порт по умолчанию использует SSH?

По умолчанию SSH использует TCP-порт **`22`**.

## 2. Можно ли изменить порт и как?

Да, порт можно изменить в конфигурационном файле SSH-сервера (`/etc/openssh/sshd_config`), задав директиву `Port <номер_порта>`, проверив конфигурацию командой `sudo sshd -t` и перезапустив службу `sshd.service`.

## 3. Какая служба отвечает за обработку входящих SSH-подключений?

За обработку входящих SSH-подключений отвечает системная служба **`sshd.service`**.

## 4. Какой файл конфигурации отвечает за настройку SSH-сервера?

Конфигурационный файл SSH-сервера расположен по пути **`/etc/openssh/sshd_config`**.

## 5. Подключение по SSH к серверу

Использованная команда:

```bash
ssh student@localhost whoami
```

Полученный результат:

```text
The authenticity of host 'localhost (::1)' can't be established.
ED25519 key fingerprint is SHA256:eEO/Hg3zwAKF9105RN8WDHHkAGxqC7FvXIG1r0IDDz8.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'localhost' (ED25519) to the list of known hosts.
student@localhost's password:
student
```

## 6. Временное разрешение входа `root` и возврат безопасного значения

Перед изменениями создана резервная копия `/etc/openssh/sshd_config.bak`.

### Временное включение `PermitRootLogin yes`

Использованные команды:

```bash
sudo sed -i 's/^#PermitRootLogin without-password/PermitRootLogin yes/' /etc/openssh/sshd_config
sudo grep -n '^PermitRootLogin' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd.service
```

Полученный результат:

```text
32:PermitRootLogin yes
```

Проверка подключения под `root`:

```bash
ssh root@localhost whoami
```

```text
root@localhost's password:
```

### Возврат безопасного значения (`PermitRootLogin no`)

Использованные команды:

```bash
sudo sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd.service
sudo sshd -T | grep -E '^(permitrootlogin|maxauthtries)'
```

Полученный результат:

```text
maxauthtries 3
permitrootlogin no
```

### Почему постоянный root-login нежелателен

Учётная запись `root` существует в каждой Linux-системе и обладает неограниченными правами, поэтому становится главной целью атак перебора паролей (brute-force). Разрешение прямого входа под `root` снижает подотчётность (невозможно отследить, кто именно из администраторов зашёл) и повышает риск полной компрометации сервера. Безопаснее использовать вход под обычным пользователем и повышать привилегии через `sudo`.

## 7. Изменение допустимого количества ошибок аутентификации

Допустимое число попыток изменено с `6` на `3`:

```bash
sudo sed -i 's/^#MaxAuthTries 6/MaxAuthTries 3/' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd.service
sudo sshd -T | grep -E '^(permitrootlogin|maxauthtries)'
```

Действующая настройка (`sudo sshd -T`):

```text
maxauthtries 3
```

При проверке после 3 неудачных попыток сервер разрывает соединение с сообщением `Too many authentication failures`.

## 8. Создание пользователя `ssh-user` и подключение к серверу

Использованные команды:

```bash
sudo useradd -m -s /bin/bash ssh-user
sudo passwd ssh-user
ssh ssh-user@localhost whoami
```

Полученный результат:

```text
passwd: all authentication tokens updated successfully.
[student@student-10 ~]$ ssh ssh-user@localhost whoami
ssh-user@localhost's password:
ssh-user
```

## 9 и 10. Ограничение возможности подключения для `ssh-user`

Для запрета входа конкретному пользователю использована директива `DenyUsers ssh-user`. Важно разместить её в глобальной секции `/etc/openssh/sshd_config`, иначе директива относится только к блоку `Match`.

Использованные команды:

```bash
sudo sed -i '/^# BEGIN managed student password authentication/i DenyUsers ssh-user' /etc/openssh/sshd_config
sudo sshd -T | grep -i denyusers && sudo sshd -t && sudo systemctl restart sshd.service
```

Полученный результат:

```text
denyusers ssh-user
```

Проверка подключения под `ssh-user`:

```bash
ssh ssh-user@localhost whoami
```

```text
ssh-user@localhost's password:
ssh: Permission denied, please try again.
ssh-user@localhost's password:
ssh: Permission denied, please try again.
ssh-user@localhost's password:
ssh: Received disconnect from ::1 port 22:2: Too many authentication failures
Disconnected from ::1 port 22
```

Вход для `ssh-user` заблокирован сервером, а после 3 попыток соединение разорвано из-за `MaxAuthTries 3`.

## 11. Что хранится в файле `known_hosts`?

В файле `~/.ssh/known_hosts` хранятся открытые ключи SSH-серверов, к которым ранее подключался клиент, в привязке к их именам хостов или IP-адресам. При каждом следующем подключении SSH-клиент сверяет ключ сервера с сохранённым в `known_hosts`, что защищает от атак «человек посередине» (MITM) и подмены сервера.

## 12. Ключ хоста сервера в `known_hosts`

Использованная команда:

```bash
cat ~/.ssh/known_hosts
```

Полученный результат:

```text
localhost ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF+sGDjpkqAR/9gxERrhDQdhkQ+SjGU/d+JX0Lvdv1xq
localhost ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCGR7Yp75EsJ+n6CpQvXJZZW9ZDN1A98eryA+Nowv2uQ5QNPl6qETtfE3qkzCUiex2Hb8GDW2+acrP/Bsjls+VIWAuHaR/Ug7RT+JysupJvQwVBGzkQrlvPfq1mt9yKrntWHZrce6nQa30uuorNJ8rF18l3svXYu8HNASr4pvk9JZYeBiVAaqsQZcfA3j8tMO9XxpgXRtMVC6fU5rEVG8w0a4wDPIUGqMuKmwVlh4zqzOZqRnXR1xwRMManucSYTVIlxUDHPFowND6PNBMo9mYMHatKEn2GKRvvZhwG85LvR11m6juIWYgcyIbaeWECsoytwggvu+Ynm3eZcAHIYEc253mAbMlND/pWBETehkwX1vx3EQlySrxRkGyUVkIBU1qwkc3AeN5efdXAqbBf6H8l6gGzz5xMf+nY7ckwOA2RJhTtAwIRFuB6jEs7HV3/oliBjHOh+XVqN+CdKeEjVcIcEJemH3+Mes4Zj2TYCDLyGFdLdGoECWwh7vmZBIc2Hfk=
localhost ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBGy/EuPjzwrx2iLHM3jEymx21iGUr4B95/TwbkEqTXBVqvf6o8DDrZjihUxGCPgQ6fmjp3j3ljguL/8M92BYHbs=
```

## 13. Проверка конфигурации `sshd` на ошибки до перезапуска службы

Перед каждым перезапуском `sshd.service` выполнялась проверка синтаксиса конфигурации командой:

```bash
sudo sshd -t && sudo systemctl restart sshd.service
```

Команда `sudo sshd -t` завершалась с кодом возврата `0` без вывода ошибок, после чего служба `sshd.service` безопасно перезапускалась.