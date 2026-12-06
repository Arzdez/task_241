# Ключи

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

1. Что такое SSH-ключи и зачем они нужны?
2. Как создать пару ключей?
3. Создайте пару публичный/приватный ключ `ed25519`. Где хранятся эти файлы?
4. Скопируйте публичный ключ на ваш сервер. В каком файле на сервере он будет храниться?
5. Подключитесь к серверу. Запрашивается ли пароль учётной записи?
6. Проверьте права на каталог `~/.ssh` и файл `authorized_keys`.
7. Запретите парольную SSH-аутентификацию для обычных пользователей, оставив вход по ключам.
8. Не закрывая текущую рабочую сессию, откройте вторую консоль и убедитесь, что вход по ключу работает.
9. Проверьте, что парольная аутентификация действительно запрещена.

## Критерии приёмки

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

## Выполнение задания

### 1. Назначение SSH-ключей

SSH-ключи позволяют подтвердить личность пользователя при подключении. Клиент подписывает данные приватным ключом, а сервер проверяет подпись по открытому ключу, добавленному в список доверенных для этой учётной записи. Приватный ключ хранится на клиенте. Другой человек, получивший этот ключ и возможность им воспользоваться, может подключаться от имени его владельца, поэтому приватный ключ нельзя передавать другим пользователям.

### 2. Создание пары ключей

В локальном PowerShell запустил `ssh-keygen`. Параметр `-t` выбирает алгоритм, `-f` задаёт путь для записи, а `-C` добавляет комментарий. При генерации задал кодовую фразу для защиты приватного ключа.

```powershell
ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\id_ed25519_task3" -C "student-12-task3"
```

```text
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
Your identification has been saved in C:\Users\user\.ssh\id_ed25519_task3.
Your public key has been saved in C:\Users\user\.ssh\id_ed25519_task3.pub.
The key fingerprint is:
SHA256:Gt5sDd6+GZCvadbpXjpJzAeB2ieJu4rwvjO/rLwDsiw student-12-task3
```

### 3. Пути к ключам Ed25519

Файл без расширения содержит приватный ключ. Файл с расширением `.pub` содержит открытый ключ. Команда `Get-Item` подтвердила, что оба файла находятся в каталоге `.ssh` профиля Windows.

```text
PS C:\Windows\system32> Get-Item "$env:USERPROFILE\.ssh\id_ed25519_task3","$env:USERPROFILE\.ssh\id_ed25519_task3.pub" | Select-Object -ExpandProperty FullName
C:\Users\user\.ssh\id_ed25519_task3
C:\Users\user\.ssh\id_ed25519_task3.pub
```

### 4. Перенос открытого ключа на сервер

Сначала попробовал скопировать файл `.pub` через `scp`. Соединение закрылось на промежуточном узле.

```text
PS C:\Windows\system32> scp "$env:USERPROFILE\.ssh\id_ed25519_task3.pub" student-12:ssh-task3-ed25519.pub
student12@ternar.io's password:
Connection closed by 77.94.203.213 port 8053
kex_exchange_identification: Connection closed by remote host
lost connection
```

Затем прочитал открытый ключ в PowerShell и вставил его в уже открытый сеанс на сервере.

```powershell
Get-Content -LiteralPath "$env:USERPROFILE\.ssh\id_ed25519_task3.pub"
```

Прочитал строку через `read`, сверил её отпечаток с отпечатком из пункта 2 и добавил ключ в `/home/student/.ssh/authorized_keys`, сохранив существующие записи.

```bash
(
  set -e
  printf 'Вставь строку открытого ключа: '
  IFS= read -r public_key

  key_file=$(mktemp)
  trap 'rm -f -- "$key_file"' EXIT
  printf '%s\n' "$public_key" > "$key_file"
  ssh-keygen -lf "$key_file" |
    grep -F 'SHA256:Gt5sDd6+GZCvadbpXjpJzAeB2ieJu4rwvjO/rLwDsiw'

  mkdir -p ~/.ssh
  chmod 700 ~/.ssh
  touch ~/.ssh/authorized_keys
  chmod 600 ~/.ssh/authorized_keys

  if ! grep -Fxq -- "$public_key" ~/.ssh/authorized_keys; then
    printf '\n%s\n' "$public_key" >> ~/.ssh/authorized_keys
  fi

  stat -c '%a %U %n' ~/.ssh ~/.ssh/authorized_keys
  ssh-keygen -lf ~/.ssh/authorized_keys | grep -F 'student-12-task3'
)
```

Строка, которую вывела проверка отпечатка установленного ключа:

```text
256 SHA256:Gt5sDd6+GZCvadbpXjpJzAeB2ieJu4rwvjO/rLwDsiw student-12-task3 (ED25519)
```

### 5. Первый вход по ключу

Подключился из PowerShell с явно выбранным ключом и методом `publickey`.

```powershell
ssh -v -i "$env:USERPROFILE\.ssh\id_ed25519_task3" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey student-12 whoami
```

Фрагменты вывода:

```text
student12@ternar.io's password:
debug1: Authentication succeeded (password).
Authenticated to ternar.io ([77.94.203.213]:8053).
```

```text
Enter passphrase for key 'C:\Users\user\.ssh\id_ed25519_task3':
debug1: Authentication succeeded (publickey).
Authenticated to 192.168.6.112 (via proxy).
```

```text
student
```

Пароль учётной записи запросил промежуточный узел. Учебный сервер принял ключ, а локальный SSH-клиент запросил кодовую фразу для его разблокировки.

### 6. Права на каталог и файл ключей

В блоке установки выставил `700` на каталог и `600` на файл, затем проверил режим и владельца.

```text
[student@student-12 ~]$ stat -c '%a %U %n' ~/.ssh ~/.ssh/authorized_keys
700 student /home/student/.ssh
600 student /home/student/.ssh/authorized_keys
```

Режим `700` даёт только владельцу право читать, изменять и открывать каталог. Режим `600` даёт только владельцу право читать и изменять файл. В обоих случаях владелец — `student`.

### 7. Запрет парольной аутентификации

В `/etc/openssh/sshd_config` подготовил правило для пользователей, кроме `root`. Директивы `PasswordAuthentication no` и `KbdInteractiveAuthentication no` отключают парольный и интерактивный методы. `AuthenticationMethods publickey` оставляет вход по ключу.

```text
Match User *,!root
    PubkeyAuthentication yes
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    AuthenticationMethods publickey
```

Сохранил резервную копию. Первая проверка `sshd -t` прошла, но проверка через `sshd -T -C` для `student` обнаружила конфликт с `AuthenticationMethods any` в существующем блоке `Match User student`. На этой проверке применение остановилось.

```text
Резервная копия: /etc/openssh/ssh-task3.CZhuyr/original

--- Настройки для student ---
sshd: reprocess config line 141: "any" must appear alone in AuthenticationMethods
```

В исправленном варианте убрал из блока `Match User student` конфликтующую строку `AuthenticationMethods any`. Подготовил копию с сохранением атрибутов исходного файла.

```bash
sudo cp -a -- "$work/candidate" "$work/revised"
sudo awk '
  tolower($1) == "match" {
    in_student = (tolower($2) == "user" && $3 == "student")
  }
  in_student && tolower($1) == "authenticationmethods" &&
    tolower($2) == "any" { next }
  { print }
' "$work/candidate" | sudo tee "$work/revised" >/dev/null
```

В блоке применения проверка `sshd -t` и проверки эффективных параметров через `sshd -T -C` выполнялись до замены файла. Конфигурацию службы перечитывал командой `sudo systemctl reload sshd.service`. Итог запрета проверил новым входом по ключу и отдельной попыткой парольного входа.

### 8. Повторный вход по ключу

Оставил рабочий SSH-сеанс открытым и из отдельной консоли PowerShell снова подключился к учебному серверу. Команда `whoami` вернула имя пользователя.

```text
PS C:\Windows\system32> ssh -i "$env:USERPROFILE\.ssh\id_ed25519_task3" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey student-12 whoami
student12@ternar.io's password:
Enter passphrase for key 'C:\Users\user\.ssh\id_ed25519_task3':
student
```

### 9. Проверка запрета парольного входа

Отключил использование ключей для целевого подключения и предложил клиенту только методы `password` и `keyboard-interactive`. Пароль шлюза по-прежнему потребовался. Учебный сервер ответил `Permission denied (publickey)`, то есть предложил только аутентификацию по ключу.

```text
PS C:\Windows\system32> ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password,keyboard-interactive student-12 whoami
student12@ternar.io's password:
student@192.168.6.112: Permission denied (publickey).
```
