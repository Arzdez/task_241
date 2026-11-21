# Настраиваем

### 1. Какой порт по умолчанию использует SSH?

По умолчанию SSH использует порт **22**.

В данной системе SSH-сервер прослушивает порт 22:

```text
port 22
```

### 2. Можно ли изменить порт SSH?

Да. Порт изменяется в конфигурации SSH-сервера с помощью параметра `Port`, например:

```text
Port 2222
```

После изменения конфигурацию необходимо проверить и применить.

### 3. Какая служба отвечает за входящие SSH-подключения?

За обработку входящих SSH-подключений отвечает служба **`sshd.service`**.

Проверка состояния:

```bash
systemctl status sshd.service
```

Служба находится в состоянии `active`.

### 4. Какой файл конфигурации отвечает за настройку SSH-сервера?

Основной файл конфигурации:

```text
/etc/openssh/sshd_config
```

### 5. Подключение по SSH к серверу

IP-адрес сервера:

```text
192.168.6.104
```

Команда подключения:

```bash
ssh student@192.168.6.104
```

### 6. Временное разрешение подключения root

Для проверки был временно установлен параметр:

```text
PermitRootLogin yes
```

После изменения была выполнена проверка:

```bash
sudo sshd -T | grep '^permitrootlogin '
```

Результат:

```text
permitrootlogin yes
```

После проверки исходная конфигурация была восстановлена. Итоговая настройка:

```text
permitrootlogin without-password
```

Постоянный удалённый вход под `root` нежелателен, поскольку `root` имеет полный доступ к системе. Компрометация его учётных данных сразу предоставляет злоумышленнику максимальные права. Использование обычной учётной записи с повышением привилегий также позволяет лучше контролировать действия пользователей.

### 7. Ограничение количества ошибок аутентификации

Было установлено:

```text
MaxAuthTries 3
```

Проверка:

```bash
sudo sshd -T | grep '^maxauthtries '
```

Результат:

```text
maxauthtries 3
```

Таким образом, количество попыток аутентификации до разрыва соединения ограничено тремя.

### 8. Создание пользователя `ssh-user`

Пользователь создан командой:

```bash
sudo useradd -m -s /bin/bash ssh-user
```

Пароль был установлен командой:

```bash
sudo passwd ssh-user
```

Проверено подключение:

```bash
ssh ssh-user@192.168.6.104
```

После входа:

```text
whoami
ssh-user

hostname
student-04
```

Таким образом, подключение пользователя `ssh-user` по SSH было успешно выполнено.

### 9. Ограничение возможности подключения `ssh-user`

Для запрета SSH-входа была добавлена настройка:

```text
DenyUsers ssh-user
```

Она находится в файле:

```text
/etc/openssh/sshd_config
```

на строке 133.

### 10. Проверка ограничения входа

Эффективная конфигурация:

```bash
sudo sshd -T | grep '^denyusers '
```

Результат:

```text
denyusers ssh-user
```

После применения конфигурации была выполнена попытка повторного подключения:

```bash
ssh ssh-user@192.168.6.104
```

Подключение завершилось отказом:

```text
ssh: Permission denied, please try again.
...
ssh: Received disconnect from 192.168.6.104 port 22:2: Too many authentication failures
```

Таким образом, `ssh-user` запрещён для SSH-подключений параметром `DenyUsers`.

### 11. Что хранится в `known_hosts`?

Файл `known_hosts` хранит публичные ключи SSH-серверов, с которыми клиент ранее устанавливал соединение.

Это позволяет SSH проверять, соответствует ли ключ сервера ранее известному ключу, и обнаруживать возможную подмену сервера.

### 12. Ключ хоста сервера в `known_hosts`

Для поиска записи использовалась команда:

```bash
ssh-keygen -F 192.168.6.104
```

Найдены следующие ключи:

```text
192.168.6.104 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHG0QGTmTK4fNUvp7LIPC1NLQceEncvWp7naAuYgAh5b

192.168.6.104 ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCd2fEIzUj4uNFyvuxfMSLh2YjqT4LA+PEYO55HQg1c9HYyN4JH0sRQ/4mmKdRQi/nSRn9So7ts3fPvpNom7xppfVdgGBKuHmwVw+qg2Se9awjksz4zHmVIDGOoPPXVqAuEIk5Z1weXbZARA+Y+fExMlwph8QIWEW9iMHie9m1TNRNKGvvPatReibI1DtTPe3ZD2rfUe/Ppk3TF9SxT7YSlD6gghy0a+Cs3lQXl3ODWaFOn078ibtqVimoUBbFzWHb/lVXCVpsXPIs6Uaos5qga96Dhi3gSy7CJ0dPxBa5jMAMLY80/WFWeB1RbDa5d37OaHEyiGJHDJyZ0CqzBo91oWQsXBQIuq2AUDkbCeDO5nPkPn/NG4HEn6fxiumQxKLlhFaIKbOyDEAWp0mfNNaes0X6zj10t+J4XhhWlIxhW5HvJOJI87MOmObgx4ZEvkVIJXs8CfWM4hT6xlMtTA8cz9rh2A95jAgCoiNfoOWIAuO7HkSqMCx+v+inNt8YqPq8=

192.168.6.104 ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBJ+cL8GvsEy75extjgO62mF96mO0gmzPTo4y3gJxKNNryGfdlfAyvs9HK6WeOJ8IbCpo6coch8r8MwD+XMF6oj8=
```

### 13. Проверка конфигурации `sshd`

Перед применением конфигурации выполнена проверка:

```bash
sudo sshd -t
```

Команда не вывела сообщений об ошибках, следовательно, синтаксис конфигурации корректен.

Итоговая эффективная конфигурация:

```text
port 22
maxauthtries 3
permitrootlogin without-password
denyusers ssh-user
```