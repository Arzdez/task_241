# Брандт Егор, группа 241

## Ключи SSH

### Задание

1. Объясните, для чего нужна пара SSH-ключей.
2. Покажите, как сгенерировать ключи.
3. Создайте пару Ed25519 и укажите, где лежат оба файла.
4. Установите публичный ключ на сервер и укажите, куда он записан.
5. Проверьте, запрашивается ли пароль учётной записи при входе.
6. Покажите права каталога ~/.ssh и файла authorized_keys.
7. Выключите SSH-вход по паролю для обычных пользователей, сохранив доступ по ключу.
8. Оставьте рабочую сессию открытой и проверьте вход по ключу из второй консоли.
9. Попробуйте войти только по паролю и проверьте, что сервер отклоняет попытку.

### Критерии приёмки

- Команда генерации ключа Ed25519.
- Пути к публичному и приватному ключам.
- Команда копирования публичного ключа на сервер.
- Путь к файлу authorized_keys.
- Права на каталог ~/.ssh и файл authorized_keys.
- Фрагмент настроек, выключающих парольную аутентификацию.
- Подтверждение успешного входа по ключу.
- Подтверждение отказа при попытке входа только по паролю.
- Краткое объяснение, почему приватный ключ нельзя передавать другим пользователям.

## Отчёт по практической работе «Ключи SSH»

### 1. Назначение SSH-ключей

**Пояснение**

SSH-пара состоит из публичного и приватного ключей. Публичный ключ я добавляю в **authorized_keys** пользователя на сервере. При входе клиент доказывает владение приватным ключом, подписывая данные сеанса. Сервер проверяет подпись по публичному ключу. Приватный файл остаётся у клиента. Если он защищён парольной фразой, она нужна, чтобы открыть его на стороне клиента.

### 2. Генерация пары ключей

**Команда**

~~~bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_vm08 -C 'student@vm-08'
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_vm08 -C 'student@vm-08'
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
Your identification has been saved in /home/student/.ssh/id_ed25519_vm08
Your public key has been saved in /home/student/.ssh/id_ed25519_vm08.pub
The key fingerprint is:
SHA256:ZR0QHflFN+1GzvntEKEtMrGhziTelKl5eXoU7RkzNBw student@vm-08
The key's randomart image is:
+--[ED25519 256]--+
|          o=E+ o+|
|          o.*.. *|
|         +o*.= B.|
|      . *o= B +.=|
|     . XS. = * oo|
|      + * o o . o|
|       . +     o |
|        . .     .|
|         .       |
+----[SHA256]-----+
~~~

**Пояснение**

Параметр **-t ed25519** задаёт алгоритм, **-f** — имя файла, **-C** — комментарий для идентификации ключа. Команда создала оба файла в домашнем каталоге пользователя **student** из Linux-сессии. Отпечаток в выводе позволяет идентифицировать созданный публичный ключ. При дальнейшем подключении клиент запросил парольную фразу приватного ключа.

### 3. Расположение файлов

**Команда**

~~~bash
ls -l ~/.ssh/id_ed25519_vm08 ~/.ssh/id_ed25519_vm08.pub
~~~

**Вывод терминала**

~~~text
-rw------- 1 student student 444 дек 12 12:01 /home/student/.ssh/id_ed25519_vm08
-rw-r--r-- 1 student student  95 дек 12 12:01 /home/student/.ssh/id_ed25519_vm08.pub
~~~

**Пояснение**

Оба файла находятся в каталоге **/home/student/.ssh** на стороне клиента. Файл **id_ed25519_vm08** содержит приватный ключ и доступен владельцу с правами **600**. Файл **id_ed25519_vm08.pub** содержит публичный ключ и имеет права **644**.

### 4. Копирование публичного ключа

**Первая команда**

~~~bash
ssh-copy-id -i ~/.ssh/id_ed25519_vm08.pub vm-08
~~~

**Вывод первой попытки**

~~~text
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/student/.ssh/id_ed25519_vm08.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed

/usr/bin/ssh-copy-id: ERROR: ssh: connect to host ternar.io port 8054: Connection refused
ERROR: Connection closed by UNKNOWN port 65535
~~~

**Ручная передача публичного ключа**

~~~bash
cat ~/.ssh/id_ed25519_vm08.pub | ssh vm-08 \
  'umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys'
~~~

**Вывод ручной попытки**

~~~text
ssh: connect to host ternar.io port 8054: Connection refused
Connection closed by UNKNOWN port 65535
~~~

**Повторная команда после смены порта**

~~~bash
ssh-copy-id -i ~/.ssh/id_ed25519_vm08.pub vm-08
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ ssh-copy-id -i ~/.ssh/id_ed25519_vm08.pub vm-08
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/student/.ssh/id_ed25519_vm08.pub"
Number of key(s) added: 1
~~~

**Пояснение**

Первая попытка **ssh-copy-id** и ручная передача через **ssh** остановились на соединении с **ternar.io:8054**. В обеих командах для передачи был выбран файл **.pub**. После исправления порта промежуточного узла на **8053** в отчёте зафиксирован успешный повтор **ssh-copy-id**. Строка **Number of key(s) added: 1** означает, что одна запись добавлена в **/home/student/.ssh/authorized_keys** пользователя **student** на целевой ВМ.

### 5. Вход с ключом

**Команда**

~~~bash
ssh -i ~/.ssh/id_ed25519_vm08 \
  -o IdentitiesOnly=yes \
  -o PreferredAuthentications=publickey \
  vm-08 'hostname; whoami; ls -ld ~/.ssh; ls -l ~/.ssh/authorized_keys'
~~~

**Вывод терминала**

~~~text
student08@ternar.io's password:
Enter passphrase for key '/home/student/.ssh/id_ed25519_vm08':
student-08
student
drwx------ 2 student student 4096 дек 12 12:10 /home/student/.ssh
-rw------- 1 student student 261 дек 12 12:10 /home/student/.ssh/authorized_keys
~~~

**Пояснение**

Клиент использовал указанный ключ. **IdentitiesOnly=yes** ограничил набор предлагаемых ключей настроенными идентификаторами, а **PreferredAuthentications=publickey** выбрал способ аутентификации для целевой ВМ. Запрос пароля для **student08@ternar.io** относится к промежуточному узлу. Запрос **Enter passphrase for key** относится к локальному файлу ключа. После этих запросов ВМ вернула **student-08** и **student**. Пароль учётной записи **student** на целевой ВМ при этой проверке не запрашивался.

### 6. Права на каталог и authorized_keys

**Пояснение**

В выводе команды из пункта 5 **drwx------** соответствует **700** для каталога **/home/student/.ssh**, а **-rw-------** — **600** для файла **/home/student/.ssh/authorized_keys**. Оба принадлежат **student**. Такие права исключают доступ других обычных пользователей к каталогу и изменение списка разрешённых ключей другими пользователями.

### 7. Отключение парольной аутентификации

**Первая проверка пробной настройки**

~~~bash
cfg=/etc/openssh/sshd_config
sudo test -f "$cfg" && echo "$cfg"
backup=$(sudo mktemp /root/sshd-08-backup.XXXXXX)
sudo cp -p "$cfg" "$backup"
tmp=$(sudo mktemp /root/sshd-08-test.XXXXXX)
sudo cp -p "$cfg" "$tmp"
sudo tee -a "$tmp" <<'EOF'

Match User *,!root
    PasswordAuthentication no
    KbdInteractiveAuthentication no
EOF
sudo /usr/sbin/sshd -t -f "$tmp" && echo 'Конфигурация верна'
read -r client cport server sport <<< "$SSH_CONNECTION"
context="user=student,host=$client,addr=$client,laddr=$server,lport=$sport"
sudo /usr/sbin/sshd -T -f "$tmp" -C "$context" |
  grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication|authenticationmethods) '
~~~

**Вывод первой проверки**

~~~text
/etc/openssh/sshd_config

Match User *,!root
    PasswordAuthentication no
    KbdInteractiveAuthentication no
Конфигурация верна
pubkeyauthentication yes
passwordauthentication yes
kbdinteractiveauthentication yes
authenticationmethods any
~~~

**Первое применение и проверка рабочих настроек**

~~~bash
sudo tail -n 4 "$tmp"
sudo /usr/sbin/sshd -t -f "$tmp" && sudo cp "$tmp" "$cfg" &&
  sudo /usr/sbin/sshd -t && sudo systemctl reload sshd
sudo /usr/sbin/sshd -T -C "$context" |
  grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication) '
~~~

**Вывод из журнала первого применения**

~~~text
Match User *,!root
    PasswordAuthentication no
    KbdInteractiveAuthentication no
pubkeyauthentication yes
passwordauthentication yes
kbdinteractiveauthentication yes
~~~

**Поиск действующих настроек аутентификации**

~~~bash
sudo grep -RniE '^[[:space:]]*(Include|Match|PasswordAuthentication|KbdInteractiveAuthentication|PubkeyAuthentication)([[:space:]]|$)' \
  /etc/openssh/sshd_config /etc/openssh/sshd_config.d
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ sudo grep -RniE '^[[:space:]]*(Include|Match|PasswordAuthentication|KbdInteractiveAuthentication|PubkeyAuthentication)([[:space:]]|$)' \
  /etc/openssh/sshd_config /etc/openssh/sshd_config.d
/etc/openssh/sshd_config:127:PasswordAuthentication yes
/etc/openssh/sshd_config:130:Match User student
/etc/openssh/sshd_config:131:    PasswordAuthentication yes
/etc/openssh/sshd_config:132:    KbdInteractiveAuthentication yes
~~~

**Команды**

~~~bash
cfg=/etc/openssh/sshd_config
backup=$(sudo mktemp /root/sshd-08-backup.XXXXXX)
tmp=$(sudo mktemp /root/sshd-08-test.XXXXXX)
sudo cp -p "$cfg" "$backup"
sudo sed '/^Match User student[[:space:]]*$/i Match User *,!root\n    PasswordAuthentication no\n    KbdInteractiveAuthentication no\n' "$cfg" |
  sudo tee "$tmp" >/dev/null
~~~

**Конфигурация**

~~~sshconfig
Match User *,!root
    PasswordAuthentication no
    KbdInteractiveAuthentication no
~~~

**Команды**

~~~bash
read -r client cport server sport <<< "$SSH_CONNECTION"
context="user=student,host=$client,addr=$client,laddr=$server,lport=$sport"
sudo /usr/sbin/sshd -t -f "$tmp" && echo 'Конфигурация верна'
sudo /usr/sbin/sshd -T -f "$tmp" -C "$context" |
  grep -E '^(passwordauthentication|kbdinteractiveauthentication|pubkeyauthentication) '
~~~

**Вывод терминала**

~~~text
Конфигурация верна
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
~~~

**Команда**

~~~bash
sudo /usr/sbin/sshd -t -f "$tmp" &&
  sudo cp "$tmp" "$cfg" &&
  sudo /usr/sbin/sshd -t &&
  sudo systemctl reload sshd
~~~

**Пояснение**

В исходном конфиге блок **Match User student** разрешал два парольных способа входа. Первую пробную настройку я добавил в конец файла. **sshd -t** принял её синтаксис, но **sshd -T -C** показал **yes** для обоих парольных способов. В журнале первого применения указаны те же значения для рабочего конфига. Для директивы в нескольких совпавших блоках **Match** применяется первое значение среди этих блоков. [Справка sshd_config(5)](https://man.openbsd.org/sshd_config)

Затем я вставил **Match User *,!root** перед блоком для **student**. Так для обычных пользователей отключаются и парольный способ, и **keyboard-interactive**, через который сервер тоже может запрашивать пароль. Проверка для соединения **student** показала **no** для обоих методов и **yes** для ключей. Перед **reload** команда проверила сначала пробный, затем рабочий файл. Продолжение работы после перечитывания настроек проверено отдельными подключениями в пунктах 8 и 9.

### 8. Повторный вход по ключу

**Команда**

~~~bash
ssh -i ~/.ssh/id_ed25519_vm08 -o IdentitiesOnly=yes \
  -o PreferredAuthentications=publickey vm-08 'hostname; whoami'
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ ssh -i ~/.ssh/id_ed25519_vm08 -o IdentitiesOnly=yes \
  -o PreferredAuthentications=publickey vm-08 'hostname; whoami'
student08@ternar.io's password:
Enter passphrase for key '/home/student/.ssh/id_ed25519_vm08':
student-08
student
~~~

**Пояснение**

На MacBook у меня не получилось открыть второе окно терминала, поэтому после **reload** я запустил новое SSH-подключение из текущей рабочей сессии, оставив её открытой. Подключение по ключу прошло успешно. Команды **hostname** и **whoami** вернули **student-08** и **student**.

### 9. Отказ при входе без ключа и возврат конфига

**Команда**

~~~bash
ssh -o PubkeyAuthentication=no \
  -o PreferredAuthentications=password,keyboard-interactive \
  vm-08 'hostname; whoami'
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ ssh -o PubkeyAuthentication=no \
  -o PreferredAuthentications=password,keyboard-interactive \
  vm-08 'hostname; whoami'
student08@ternar.io's password:
ssh: student@192.168.6.108: Permission denied (publickey).
~~~

**Команда**

~~~bash
sudo cp -p "$backup" "$cfg" &&
  sudo /usr/sbin/sshd -t &&
  sudo systemctl reload sshd
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ sudo cp -p "$backup" "$cfg" &&
  sudo /usr/sbin/sshd -t &&
  sudo systemctl reload sshd
[student@student-08 ~]$
~~~

**Пояснение**

Для целевой ВМ я отключил использование ключа на стороне клиента и оставил только **password** и **keyboard-interactive**. Промежуточный узел принял свой пароль, а целевая ВМ вернула **Permission denied (publickey)**. При проверке сервер предлагал только аутентификацию по ключу. После опыта я восстановил исходный **sshd_config** из резервной копии, проверил синтаксис и перечитал настройки службы. Запрет проверялся до восстановления.

### Почему приватный ключ нельзя передавать другим

Пока публичный ключ записан в **authorized_keys**, тот, у кого есть соответствующий приватный ключ и кто может его разблокировать, может войти от имени владельца. Парольная фраза защищает приватный файл при утечке, но сама по себе не отзывает доступ. На сервер я передаю только публичный файл **.pub**.

### Итог

Сгенерировал пару **Ed25519**, добавил публичный ключ на ВМ и проверил права файлов. Временная настройка разрешила повторный вход по ключу и отклонила попытку с парольными методами. После опыта исходная конфигурация была восстановлена.
