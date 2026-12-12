# Рассохацкий Вадим 241 группа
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

---

## 1. Что такое SSH-ключи и зачем они нужны

SSH-ключи — это пара файлов, математически связанных между собой:

- **приватный ключ** остаётся только у владельца и никому не передаётся;
- **публичный ключ** не секретен, его можно копировать на любые серверы, куда нужен вход.

При подключении сервер проверяет, что клиент действительно владеет приватным ключом, парным к публичному из `authorized_keys`. Сам приватный ключ по сети не отправляется.

Ключи нужны, потому что:
- позволяют входить на сервер без пароля от учётной записи;
- надёжнее паролей: ключ невозможно подобрать перебором так, как подбирают слабый пароль;
- дают возможность вообще отключить парольный вход на сервере и тем самым закрыть атаки подбором паролей;
- удобны для автоматизации (скрипты, резервное копирование).

## 2. Как создать пару ключей

Пара создаётся утилитой `ssh-keygen`. Общий вид команды:

```bash
ssh-keygen -t ed25519 -f <путь_к_ключу> -C "<комментарий>"
```

Пример выполнения: ключ создан с именем по умолчанию `id_ed25519`, passphrase оставлена пустой.

```text
[student@student-25 ~]$ ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -C "student@student-25"
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in /home/student/.ssh/id_ed25519
Your public key has been saved in /home/student/.ssh/id_ed25519.pub
The key fingerprint is:
SHA256:roDLsyNzutQLFZE/xDxYXN2R/gsZuq/AVYqR/l2sGoU student@student-25
The key's randomart image is:
+--[ED25519 256]--+
|   .B.... ..o    |
|   o.*  .. o     |
|   .o .o  ..     |
|    .o. o +o.    |
|   .  .oSE..+o   |
|  o.  ..o.ooo.   |
| o...  o.o.o. .  |
|+.=... ...o  .   |
|o*+=  .  oo.     |
+----[SHA256]-----+
```

- `-t ed25519` — тип ключа (современный алгоритм на эллиптических кривых);
- `-f` — путь и имя приватного ключа, публичный файл получит окончание `.pub`;
- `-C` — комментарий, по которому ключ легко опознать.

Утилита также предлагает задать passphrase — парольную фразу, которая шифрует приватный ключ на диске. Здесь она оставлена пустой (просто Enter). Эта пара `id_ed25519` показана как пример, а для лабораторной в пункте 3 создаётся отдельная пара с другим именем.

## 3. Создание пары `ed25519` и расположение файлов

Сначала смотрим, что уже лежит в `~/.ssh`, чтобы случайно не перезаписать существующие ключи:

```bash
ls -la ~/.ssh
```

```text
[student@student-25 ~]$ ls -la ~/.ssh
итого 32
drwx------  2 student student 4096 дек  3 13:46 .
drwx------ 11 student student 4096 дек  2 17:21 ..
-rw-------  1 student student  166 сен 14 22:45 authorized_keys
-rw-------  1 student student  243 дек  3 13:26 config
-rw-------  1 student student  411 дек  3 13:46 id_ed25519
-rw-r--r--  1 student student  100 дек  3 13:46 id_ed25519.pub
-rw-------  1 student student 1766 дек  3 13:38 known_hosts
-rw-------  1 student student  923 дек  2 17:36 known_hosts.old
```

В каталоге уже есть пара `id_ed25519` (созданная в пункте 2 в качестве примера) и файл `authorized_keys` с прежними ключами, поэтому для лабораторной создаём отдельную пару с другим именем, чтобы ничего не перезаписать:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_lab25 -C "student@lab25"
```

```text
[student@student-25 ~]$ ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_lab25 -C "student@lab25"
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase): 
Enter same passphrase again: 
Your identification has been saved in /home/student/.ssh/id_ed25519_lab25
Your public key has been saved in /home/student/.ssh/id_ed25519_lab25.pub
The key fingerprint is:
SHA256:BY91xZv5vmDaNYlMA6Zr0KzhRjkFyn7auNpsbGOE64o student@lab25
The key's randomart image is:
+--[ED25519 256]--+
|       .. . .o.  |
|    . . .= .  .  |
|     o  ..oo   + |
|    .   =.o . +  |
|    .. BS+   o . |
|   . .B = . o o o|
|    +o = o   = = |
|.  .o*o .   + o o|
|E.oo=+.    . . ..|
+----[SHA256]-----+
```

Проверяем созданные файлы и содержимое публичного ключа:

```bash
ls -l ~/.ssh/id_ed25519_lab25*
cat ~/.ssh/id_ed25519_lab25.pub
```

```text
[student@student-25 ~]$ ls -l ~/.ssh/id_ed25519_lab25*
-rw------- 1 student student 399 дек  3 13:48 /home/student/.ssh/id_ed25519_lab25
-rw-r--r-- 1 student student  95 дек  3 13:48 /home/student/.ssh/id_ed25519_lab25.pub
[student@student-25 ~]$ cat ~/.ssh/id_ed25519_lab25.pub
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIlizskXkiL1DUNaQivdIgOA9p/hPtk71pkzFyhyymWW student@lab25
```

**Где хранятся файлы** (на сервере, в каталоге `~/.ssh` пользователя `student`):
- приватный ключ: `/home/student/.ssh/id_ed25519_lab25` (права `-rw-------`, 600: доступ только у владельца);
- публичный ключ: `/home/student/.ssh/id_ed25519_lab25.pub` (права `-rw-r--r--`, 644: его можно читать всем, он не секретен).

## 4. Копирование публичного ключа на сервер

В Linux для копирования публичного ключа на удалённый сервер используется утилита `ssh-copy-id`. Она автоматически добавляет публичный ключ в файл `authorized_keys`, при необходимости создаёт каталог `.ssh` и выставляет нужные права доступа. Подключение идёт по псевдониму `lab25` из `~/.ssh/config`, то есть через jump-хост.

```bash
ssh-copy-id -i ~/.ssh/id_ed25519_lab25.pub lab25
```

```text
[student@student-25 ~]$ ssh-copy-id -i ~/.ssh/id_ed25519_lab25.pub lab25
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/student/.ssh/id_ed25519_lab25.pub"
student25@ternar.io's password: 
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
student25@ternar.io's password: 
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
student25@ternar.io's password: 
student@192.168.6.125's password: 

Number of key(s) added: 1

Now try logging into the machine, with:   "ssh 'lab25'"
and check to make sure that only the key(s) you wanted were added.
```

Проверяем на сервере, что ключ записан:

```bash
ssh lab25 "ls -ld ~/.ssh; ls -l ~/.ssh/authorized_keys; cat ~/.ssh/authorized_keys"
```

```text
[student@student-25 ~]$ ssh lab25 "ls -ld ~/.ssh; ls -l ~/.ssh/authorized_keys; cat ~/.ssh/authorized_keys"
student25@ternar.io's password: 
student@192.168.6.125's password: 
drwx------ 2 student student 4096 дек  3 13:50 /home/student/.ssh
-rw------- 1 student student 261 дек  3 13:50 /home/student/.ssh/authorized_keys
# OpenSSH authorized_keys file format is described in sshd(8) manual page.
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKX7URpoSsk8SmoppBWK3zdOWHi47jFGS5rfEZ0Hz7tl insec@arz
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIlizskXkiL1DUNaQivdIgOA9p/hPtk71pkzFyhyymWW student@lab25
```

**Где ключ хранится на сервере:** в файле `~/.ssh/authorized_keys` пользователя `student`, то есть `/home/student/.ssh/authorized_keys`. Каждый ключ записан отдельной строкой: наш ключ с комментарием `student@lab25` добавлен в конец, а прежняя запись `insec@arz` осталась без изменений (размер файла вырос с 166 до 261 байта, то есть ровно на длину нашей строки, 95 байт).

Пароль при копировании запрашивался четыре раза: три раза для jump-хоста (`ssh-copy-id` открывает несколько соединений) и один раз для сервера. Следующая команда `ssh lab25 "ls ..."` без ключа `-i` снова спросила пароль сервера, потому что по умолчанию `ssh` пробует ключ `id_ed25519`, а новый ключ лежит в `id_ed25519_lab25` (в пункте 5 он указан через `-i`).

## 5. Подключение к серверу по ключу

Ключ указан явно (`-i`), а `IdentitiesOnly=yes` не даёт клиенту перебирать другие ключи:

```bash
ssh -i ~/.ssh/id_ed25519_lab25 -o IdentitiesOnly=yes lab25 "hostname; whoami"
```

```text
[student@student-25 ~]$ ssh -i ~/.ssh/id_ed25519_lab25 -o IdentitiesOnly=yes lab25 "hostname; whoami"
student25@ternar.io's password: 
student-25
student
```

**Запрашивается ли пароль:** пароль учётной записи `student` на сервере не запрашивался, вход выполнен по ключу. Пароль запросил только jump-хост `ternar.io`: это отдельная машина со своей парольной аутентификацией, и её настройки не менялись.

## 6. Права на `~/.ssh` и `authorized_keys`

```bash
ssh -i ~/.ssh/id_ed25519_lab25 -o IdentitiesOnly=yes lab25 "ls -ld ~/.ssh; ls -l ~/.ssh/authorized_keys"
```

```text
[student@student-25 ~]$ ssh -i ~/.ssh/id_ed25519_lab25 -o IdentitiesOnly=yes lab25 "ls -ld ~/.ssh; ls -l ~/.ssh/authorized_keys"
student25@ternar.io's password: 
drwx------ 2 student student 4096 дек  3 13:50 /home/student/.ssh
-rw------- 1 student student 261 дек  3 13:50 /home/student/.ssh/authorized_keys
```

Фактические права соответствуют требуемым:

- `~/.ssh` — `drwx------` (700): доступ только у владельца;
- `authorized_keys` — `-rw-------` (600): читать и изменять файл может только владелец.

Если права слишком широкие, `sshd` (при включённом `StrictModes`) может отказаться использовать ключи. Кроме того, другие пользователи смогли бы подменить файл и добавить в него свой ключ.

## 7. Запрет парольной SSH-аутентификации

Любая ошибка в настройках `sshd` может закрыть доступ к серверу, поэтому действуем по порядку: смотрим текущие значения, делаем резервную копию, правим конфиг, проверяем его и только потом перезапускаем службу. Рабочая сессия на сервере всё это время остаётся открытой.

**Текущее состояние.** Значения проверяем с учётом блоков `Match` (ключ `-C` задаёт условия подключения, для которых `sshd` вычисляет настройки), а также смотрим все места, где задаются `Match`, `PasswordAuthentication` и `Include`, включая подключаемые файлы:

```bash
sudo /usr/sbin/sshd -T -C user=student,host=localhost,addr=127.0.0.1 | grep -Ei '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|authenticationmethods) '
ls /etc/openssh/sshd_config.d
sudo grep -RnEi '^\s*(PasswordAuthentication|KbdInteractiveAuthentication|Include|Match)' /etc/openssh/sshd_config /etc/openssh/sshd_config.d/
```

```text
[student@student-25 ~]$ sudo /usr/sbin/sshd -T -C user=student,host=localhost,addr=127.0.0.1 | grep -Ei '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|authenticationmethods) '
pubkeyauthentication yes
passwordauthentication yes
kbdinteractiveauthentication no
authenticationmethods any
[student@student-25 ~]$ ls /etc/openssh/sshd_config.d
20-systemd-userdb.conf  99-student-password.conf
[student@student-25 ~]$ sudo grep -RnEi '^\s*(PasswordAuthentication|KbdInteractiveAuthentication|Include|Match)' /etc/openssh/sshd_config /etc/openssh/sshd_config.d/
/etc/openssh/sshd_config:128:PasswordAuthentication yes
/etc/openssh/sshd_config:...:Match User student
/etc/openssh/sshd_config:...:    PasswordAuthentication yes
/etc/openssh/sshd_config:...:Include /etc/openssh/sshd_config.d/*.conf
/etc/openssh/sshd_config.d/99-student-password.conf:...:Match User student
/etc/openssh/sshd_config.d/99-student-password.conf:...:    PasswordAuthentication yes
```

Парольный вход для `student` сейчас разрешён (`passwordauthentication yes`). Он включён сразу в трёх местах: глобальной строкой `PasswordAuthentication yes` (строка 128), блоком `Match User student` в основном файле и таким же блоком в подключаемом файле `/etc/openssh/sshd_config.d/99-student-password.conf`. Поэтому правки одной глобальной строки недостаточно.

Как `sshd` выбирает значение: параметры вне блоков `Match` задают общее значение, а подходящий блок `Match` переопределяет его для соответствующих соединений. Если подходящих блоков несколько, для каждого параметра действует значение из первого из них. Поэтому запрет пароля нужно прописать в блоке `Match User student`, который стоит раньше остальных совпадающих блоков. Итог всегда проверяем командой `sshd -T -C ...`, а не по отдельным строкам файла.

**Резервная копия:**

```bash
sudo cp -p /etc/openssh/sshd_config /etc/openssh/sshd_config.bak_keys
```

```text
[student@student-25 ~]$ sudo cp -p /etc/openssh/sshd_config /etc/openssh/sshd_config.bak_keys
[student@student-25 ~]$ 

```

**Правка конфигурации.** Первая команда меняет глобальное значение на `no`, вторая меняет `yes` на `no` в строках `PasswordAuthentication` и `KbdInteractiveAuthentication` блока `Match User student` основного файла.

```bash
sudo sed -i 's/^PasswordAuthentication yes$/PasswordAuthentication no/' /etc/openssh/sshd_config
sudo sed -i '/^Match User student$/,$ { /^Match User student$/!b; :a; n; /^[[:space:]]*PasswordAuthentication[[:space:]]/s/yes/no/; /^[[:space:]]*KbdInteractiveAuthentication[[:space:]]/s/yes/no/; ba }' /etc/openssh/sshd_config
```

```text
[student@student-25 ~]$ sudo sed -i 's/^PasswordAuthentication yes$/PasswordAuthentication no/' /etc/openssh/sshd_config
[student@student-25 ~]$ sudo sed -i '/^Match User student$/,$ { /^Match User student$/!b; :a; n; /^[[:space:]]*PasswordAuthentication[[:space:]]/s/yes/no/; /^[[:space:]]*KbdInteractiveAuthentication[[:space:]]/s/yes/no/; ba }' /etc/openssh/sshd_config
```

**Фрагмент конфигурации, отключающий парольную аутентификацию:**

```text
PasswordAuthentication no

Match User student
    PasswordAuthentication no
    KbdInteractiveAuthentication no
```

Подключаемый файл `99-student-password.conf` не менялся, но итог определяется порядком обработки, поэтому проверяем результат, который реально получит `sshd` для пользователя `student`. Простая проверка `sshd -t` проверяет только синтаксис, а `sshd -T -C ...` показывает итоговые значения с учётом `Match`:

```bash
sudo /usr/sbin/sshd -t && echo "SYNTAX OK"
sudo /usr/sbin/sshd -T -C user=student,host=localhost,addr=127.0.0.1 | grep -Ei '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication) '
```

```text
[student@student-25 ~]$ sudo /usr/sbin/sshd -t && echo "SYNTAX OK"
SYNTAX OK
[student@student-25 ~]$ sudo /usr/sbin/sshd -T -C user=student,host=localhost,addr=127.0.0.1 | grep -Ei '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication) '
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
```

Синтаксис в порядке, а для `student` теперь `passwordauthentication no`, `kbdinteractiveauthentication no` и `pubkeyauthentication yes`: пароль отключён, остаётся только вход по ключу. Значит, запрет из основного файла имеет приоритет над разрешением в `99-student-password.conf`.

**Применение конфигурации** (только после успешной проверки):

```bash
sudo systemctl restart sshd
systemctl status sshd --no-pager | head -n 5
```

```text
[student@student-25 ~]$ sudo systemctl restart sshd
[student@student-25 ~]$ systemctl status sshd --no-pager | head -n 5
● sshd.service - OpenSSH server daemon
     Loaded: loaded (/usr/lib/systemd/system/sshd.service; enabled; preset: enabled)
     Active: active (running) since Thu 2026-12-03 13:54:24 UTC; 3s ago
 Invocation: 10f1a3f198874f99bef187e27a1eb025
    Process: 7863 ExecStartPre=/usr/bin/ssh-keygen -A (code=exited, status=0/SUCCESS)
```

Служба `sshd` перезапущена и работает (`active (running)`).

**Откат изменений** (на случай, если потребуется вернуть парольный вход; в работе эти команды не выполнялись, иначе проверка в пункте 9 не показала бы отказ):

```bash
sudo cp -p /etc/openssh/sshd_config.bak_keys /etc/openssh/sshd_config
sudo /usr/sbin/sshd -t && sudo systemctl restart sshd
sudo /usr/sbin/sshd -T -C user=student,host=localhost,addr=127.0.0.1 | grep -i '^passwordauthentication'
```

## 8. Проверка входа по ключу из второй консоли

Проверка выполнена в отдельной (второй) консоли, пока рабочая сессия, в которой менялся конфиг, оставалась открытой, поэтому доступ не был бы потерян даже при ошибке в настройках. Команда `ssh lab25` идёт через jump-хост и возвращается на тот же сервер, вход происходит по ключу `id_ed25519_lab25`:

```bash
ssh -i ~/.ssh/id_ed25519_lab25 -o IdentitiesOnly=yes lab25 "hostname; whoami"
```

```text
[student@student-25 ~]$ ssh -i ~/.ssh/id_ed25519_lab25 -o IdentitiesOnly=yes lab25 "hostname; whoami"
student25@ternar.io's password: 
student-25
student
```

Вход по ключу после перезапуска `sshd` прошёл: пароль запросил только jump-хост, а на сервере `student@192.168.6.125` пароль не запрашивался. Значит, настройки применены верно и доступ не потерян.

## 9. Проверка запрета парольной аутентификации

Принудительно отключаем ключи на клиенте и оставляем только пароль:

```bash
ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password lab25 "hostname"
```

```text
[student@student-25 ~]$ ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password lab25 "hostname"
student25@ternar.io's password: 
ssh: student@192.168.6.125: Permission denied (publickey).
```

Пароль запросил только jump-хост (его настройки не менялись). Сервер `192.168.6.125` отклонил попытку сообщением `Permission denied (publickey)`: в скобках указаны методы, которые он ещё принимает, и остался только вход по ключу. Значит, парольная аутентификация на сервере действительно запрещена.

## Почему приватный ключ нельзя передавать другим пользователям

Приватный ключ — это и есть доказательство личности владельца для сервера. Тот, у кого оказалась его копия, может войти на любой сервер с соответствующим публичным ключом от имени владельца, причём без пароля, если у ключа нет passphrase. Отличить такие действия от действий настоящего владельца невозможно, а скомпрометированный ключ придётся вручную удалять со всех серверов. Поэтому приватный ключ хранят только у себя, с доступом лишь для владельца (по возможности под защитой passphrase), а на серверы копируют только публичный ключ, раскрытие которого безопасно.