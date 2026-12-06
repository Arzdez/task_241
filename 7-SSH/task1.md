# Настраиваем

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

1. Какой порт по умолчанию использует SSH?
2. Можно ли изменить его? Если да — как?
3. Какая служба отвечает за обработку входящих SSH-подключений?
4. Какой файл конфигурации отвечает за настройку SSH-сервера?
5. Подключитесь по SSH к предоставленному серверу.
6. Временно разрешите подключение к серверу пользователем `root`, продемонстрируйте работу, а после проверки верните безопасное значение. Объясните, почему постоянный root-login нежелателен.
7. Измените допустимое количество ошибок аутентификации до разрыва соединения и покажите действующую настройку.
8. Создайте пользователя `ssh-user` и подключитесь им к серверу.
9. Ограничьте `ssh-user` возможность подключения к серверу.
10. Покажите и объясните, как именно вы ограничили вход.
11. Что хранится в файле `known_hosts`?
12. Найдите ключ хоста вашего сервера в `known_hosts`.
13. Проверьте конфигурацию `sshd` на ошибки до перезапуска службы.

## Критерии приёмки

В отчёте должны быть:

- используемый порт SSH;
- путь к конфигурационному файлу SSH-сервера;
- команда подключения к серверу;
- фрагмент изменённой конфигурации root-login и подтверждение возврата безопасного значения;
- настройка ограничения количества ошибок аутентификации;
- команды создания `ssh-user`;
- настройка, ограничивающая вход `ssh-user`;
- результат проверки конфигурации `sshd` перед перезапуском;
- запись из `known_hosts`, относящаяся к используемому серверу;
- краткое пояснение назначения `known_hosts`.

[Исходное задание](https://github.com/yarkaya7/task_241/blob/master2/7-SSH/task1.md)

## Выполнение задания

### 1. Порт SSH по умолчанию

OpenSSH по умолчанию использует TCP-порт `22`. Последнее поле переменной `SSH_CONNECTION` показало, что текущий сеанс на учебном сервере тоже использует порт `22`.

```text
[student@student-12 ~]$ read -r client_ip client_port server_ip server_port <<< "$SSH_CONNECTION"
[student@student-12 ~]$ printf 'Порт сервера: %s\n' "$server_port"
Порт сервера: 22
```

### 2. Изменение порта SSH

Порт задаётся директивой `Port` в глобальной части файла `/etc/openssh/sshd_config`. Например, строка ниже задаёт порт `2222`. После проверки конфигурации и её перечитывания клиент подключался бы с параметром `-p 2222`.

```text
Port 2222
```

Для этого пункта проверил действующее значение. Порт сервера остался `22`.

```text
[student@student-12 ~]$ sudo /usr/sbin/sshd -T | awk '$1 == "port"'
port 22
```

### 3. Служба SSH

Входящие подключения обрабатывает демон OpenSSH `sshd`. На учебном сервере он запущен как служба `sshd.service`.

```text
[student@student-12 ~]$ systemctl list-units --type=service --all 'ssh.service' 'sshd.service' --no-pager
  UNIT         LOAD   ACTIVE SUB     DESCRIPTION
  sshd.service loaded active running OpenSSH server daemon
```

### 4. Файл конфигурации SSH-сервера

Команда `sshd -ddd -t` проверила настройки и показала путь к загруженному файлу. На учебном сервере это `/etc/openssh/sshd_config`.

```text
[student@student-12 ~]$ sudo /usr/sbin/sshd -ddd -t 2>&1 | sed -n '1,25p'
debug2: load_server_config: filename /etc/openssh/sshd_config
debug2: load_server_config: done config len = 4214
debug2: parse_server_config_depth: config /etc/openssh/sshd_config len 4214
```

### 5. Подключение к серверу

Для подключения использовал `ProxyJump`. Порт `8053` указан для промежуточного узла, а сам сервер принимает SSH на порту `22`.

```powershell
ssh -J student12@ternar.io:8053 student@192.168.6.112
```

```text
[student@student-12 ~]$ whoami
student
[student@student-12 ~]$ hostname -s
student-12
```

### 6. Временный вход под root

Сохранил исходную конфигурацию. Для проверки создал одноразовый ключ и разрешил вход `root` с этим ключом через `127.0.0.1`. Ключ допускал выполнение одной команды `id -un`. Подготовил отдельный клиентский файл с открытым ключом хоста и включил строгую проверку сервера.

Команды проверки и подключения из выполненного блока:

```bash
sudo /usr/sbin/sshd -t -f "$backup/candidate"
sudo cp -a "$backup/candidate" "$cfg"
sudo systemctl reload sshd.service

ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes \
  -o StrictHostKeyChecking=yes -o UserKnownHostsFile="$work/known_hosts" \
  -o HostKeyAlgorithms=ssh-ed25519 \
  -i "$work/root-test" root@127.0.0.1 'id -un'
```

```text
--- Временная настройка для локального входа root ---
Match User root Address 127.0.0.1 LocalAddress 127.0.0.1
    PermitRootLogin forced-commands-only
    AuthenticationMethods publickey
    AuthorizedKeysFile /etc/openssh/ssh-task1.mq0tFW/root-test.pub
Конфигурация прошла проверку перед применением

--- Проверка входа root ---
root
```

После теста обработчик завершения восстановил исходный файл, проверил его и перечитал настройки службы. Вывод `sshd -T` для того же локального подключения подтвердил возврат исходного значения.

```text
--- Восстановление исходной конфигурации ---
permitrootlogin without-password
```

Значение `without-password` отключает парольную и интерактивную аутентификацию для `root`. Постоянный прямой вход под `root` нежелателен, потому что такой сеанс сразу получает полные права. Вход под отдельной учётной записью с повышением привилегий через `sudo` позволяет связать административные действия с конкретным пользователем.

### 7. Лимит попыток аутентификации

Исходный вывод `sshd -T` показал `maxauthtries 6`. Добавил `MaxAuthTries 3` в глобальную часть файла, до блока `Match User student`. Директива задаёт максимум попыток аутентификации на одно соединение.

Кандидат конфигурации подготовил из копии. После проверки применил его и проверил действующее значение.

```bash
{
  printf 'MaxAuthTries 3\n'
  sudo cat "$work/original"
} | sudo tee "$work/candidate" >/dev/null

sudo /usr/sbin/sshd -t -f "$work/candidate"
sudo mv -- "$work/candidate" "$cfg"
sudo systemctl reload sshd.service
systemctl is-active sshd.service
sudo /usr/sbin/sshd -T -f "$cfg" | grep -Fx 'maxauthtries 3'
```

```text
--- Проверка конфигурации перед применением ---
Конфигурация прошла проверку

--- Применение и проверка лимита ---
active
maxauthtries 3
```

### 8. Создание пользователя ssh-user и проверка входа

Создал пользователя с домашним каталогом и оболочкой Bash.

```text
[student@student-12 ~]$ sudo useradd -m -s /bin/bash ssh-user
[student@student-12 ~]$ id ssh-user
uid=1001(ssh-user) gid=1002(ssh-user) groups=1002(ssh-user)
```

Для локального входа создал временный ключ и установил его открытую часть в `authorized_keys` пользователя. Ключ разрешал выполнение `id -un` только при подключении с `127.0.0.1`. Повторный запуск использовал уже созданную учётную запись.

```bash
ssh-keygen -q -t ed25519 -N '' -f "$work/login-key"
printf 'from="127.0.0.1",restrict,command="id -un" %s\n' \
  "$(cat "$work/login-key.pub")" > "$work/authorized_keys"
sudo install -d -m 700 -o "$account" -g "$account_group" "$account_home/.ssh"
sudo install -m 600 -o "$account" -g "$account_group" \
  "$work/authorized_keys" "$key_path"

ssh -F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes \
  -o ConnectTimeout=5 -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$work/known_hosts" -o HostKeyAlgorithms=ssh-ed25519 \
  -i "$work/login-key" "$account@127.0.0.1" 'id -un'
```

```text
--- Вход до ограничения ---
ssh-user
```

### 9. Запрет входа для ssh-user

После успешного входа добавил в глобальную часть конфигурации правило:

```text
DenyUsers ssh-user
```

Перед применением проверил подготовленный файл, затем перечитал конфигурацию службы.

```bash
sudo /usr/sbin/sshd -t -f "$backup/candidate"
sudo mv -- "$backup/candidate" "$cfg"
sudo systemctl reload sshd.service
systemctl is-active sshd.service
```

```text
--- 9. Запрет входа и проверка конфигурации ---
Конфигурация прошла проверку перед применением
active
```

### 10. Проверка запрета и причины отказа

`DenyUsers` запрещает вход по SSH указанному пользователю. Повторил подключение той же командой и с тем же ключом, что в пункте 8. Проверил применённую директиву и нашёл причину отказа в журнале. Временный ключ удалился после завершения блока.

```bash
sudo /usr/sbin/sshd -T -f "$cfg" | grep -Fx 'denyusers ssh-user'
test_login
sudo journalctl -u sshd.service --since "$started" --no-pager |
  grep -F 'ssh-user' |
  grep -F 'not allowed because listed in DenyUsers'
```

```text
--- 10. Повторный вход и причина отказа ---
denyusers ssh-user
ssh: ssh-user@127.0.0.1: Permission denied (publickey,password).
Dec 06 13:40:39 student-12 sshd[3058]: User ssh-user from 127.0.0.1 not allowed because listed in DenyUsers
```

### 11. Назначение known_hosts

В `known_hosts` SSH-клиент хранит открытые ключи хостов, связанные с именами или адресами серверов. При подключении он сверяет ключ, который предъявил сервер, с сохранённой записью. Для проверки использовал отдельный файл через `UserKnownHostsFile` и включил строгую сверку ключа с `StrictHostKeyChecking=yes`.

```bash
ssh -v -F /dev/null -o BatchMode=yes -o PreferredAuthentications=none \
  -o StrictHostKeyChecking=yes -o UserKnownHostsFile="$work/known_hosts" \
  -o HostKeyAlgorithms=ssh-ed25519 student@127.0.0.1 2>&1 |
  grep -E 'Server host key:|is known and matches|Permission denied'
```

```text
debug1: Server host key: ssh-ed25519 SHA256:WaqG8GwDZ3xxfjzuZ9l+CUrshFvnLJsDXt/Qe/8PApg
debug1: Host '127.0.0.1' is known and matches the ED25519 host key.
ssh: student@127.0.0.1: Permission denied (publickey,password,keyboard-interactive).
```

Ключ сервера совпал. Отказ во входе ожидаем, поскольку в этой команде клиент проверял подлинность хоста и запускался без пользовательской аутентификации.

### 12. Поиск ключа учебного сервера в known_hosts

Создал отдельный клиентский файл `known_hosts` для проверки через `127.0.0.1` на том же сервере. Записал в него открытую часть ключа ED25519, затем нашёл запись и вывел её отпечаток.

```bash
host_key=$(sudo /usr/sbin/sshd -T -f "$cfg" |
  awk '$1 == "hostkey" && $2 ~ /ed25519/ { key=$2 } END { print key }')
host_pub=$(sudo ssh-keygen -y -f "$host_key")
printf '127.0.0.1 %s\n' "$host_pub" > "$work/known_hosts"
```

```text
[student@student-12 ~]$ ssh-keygen -F 127.0.0.1 -f "$work/known_hosts"
# Host 127.0.0.1 found: line 1
127.0.0.1 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOV0KRiEuz6EKJ23DYIw/ieIntZwP7O4vk1EOvyXwN7x root@student-12
[student@student-12 ~]$ ssh-keygen -F 127.0.0.1 -l -f "$work/known_hosts"
# Host 127.0.0.1 found: line 1
127.0.0.1 ED25519 SHA256:WaqG8GwDZ3xxfjzuZ9l+CUrshFvnLJsDXt/Qe/8PApg root@student-12
```

Отпечаток совпал с отпечатком ключа, загруженного `sshd` и предъявленного при проверочном подключении.

### 13. Проверка конфигурации sshd до применения

Проверил исходную конфигурацию командой `sshd -t`. Сообщение появилось после её успешного завершения.

```text
[student@student-12 ~]$ sudo /usr/sbin/sshd -t -f "$cfg" &&
>   printf 'Конфигурация прошла проверку\n'
Конфигурация прошла проверку
```

Перед применением изменений в пунктах 6, 7 и 9 проверил каждый подготовленный файл той же командой с параметром `-f`. Для применения использовал `systemctl reload sshd.service`. После применения запрета служба показала состояние `active`.

```text
--- 9. Запрет входа и проверка конфигурации ---
Конфигурация прошла проверку перед применением
active
```
