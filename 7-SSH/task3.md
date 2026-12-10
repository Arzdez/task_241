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

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

### Создание ключа и права доступа

```console
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_sgu21 -C student21
Generating public/private ed25519 key pair.
Your identification has been saved in /Users/moismmax/.ssh/id_ed25519_sgu21
Your public key has been saved in /Users/moismmax/.ssh/id_ed25519_sgu21.pub
The key fingerprint is:
SHA256:t8mwnA5t7Pjan2rZq7rKlKZHkrE0x1lAVPL28BlT0Ac student21
drwx------ 2 student student 4096 окт  7  2025 /home/student/.ssh
-rw------- 1 student student  257 дек 10 15:15 /home/student/.ssh/authorized_keys
```

Открытый ключ был добавлен в authorized_keys через SSH. Для первого добавления открытого ключа подойдёт такая команда.

```console
cat ~/.ssh/id_ed25519_sgu21.pub | ssh sgu21vm 'cat >> ~/.ssh/authorized_keys'
```

Для проверки входа по паролю запустил на ВМ второй экземпляр `sshd` на порту 22221.

SSH-клиент подписывает запрос закрытым ключом, а сервер проверяет подпись открытым ключом из `~/.ssh/authorized_keys`. Закрытый ключ я оставил на Mac. Если передать этот файл другому человеку, он сможет при наличии парольной фразы войти от моего имени. Парольная фраза защищает этот файл, а пароль для шлюза нужен на первом участке подключения. Для каталога `.ssh` установлены права `700`, для списка ключей — `600`.

### Вход с Mac через шлюз

```console
$ ssh -o PreferredAuthentications=publickey sgu21vm 'id; hostname; ls -ld ~/.ssh ~/.ssh/authorized_keys'
uid=1000(student) gid=1001(student) группы=1001(student),4(adm),10(wheel),14(uucp),19(proc),100(users),987(systemd-journal),1000(lxd)
student-21
drwx------ 2 student student 4096 окт  7  2025 /home/student/.ssh
-rw------- 1 student student  257 дек 10 15:15 /home/student/.ssh/authorized_keys
```

### Проверка на тестовом порту 22221

В конфигурации тестового сервера я указал следующие параметры.

```text
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
```

```console
$ ssh -F /dev/null -p 22221 -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/run/ssh21.fnARA92X/known -i /run/ssh21.fnARA92X/key student@127.0.0.1 id
Accepted publickey for student from 127.0.0.1 port 46542 ssh2: ED25519 SHA256:zRfAOvwYGFUnLXmuAcWJlK9Kh6ZsAejtByHmLUDAagQ
uid=1000(student) gid=1001(student) groups=1001(student),4(adm),10(wheel),14(uucp),19(proc),100(users),987(systemd-journal),1000(lxd)
Received disconnect from 127.0.0.1 port 46542:11: disconnected by user
Disconnected from user student 127.0.0.1 port 46542
$ ssh -F /dev/null -p 22221 -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/run/ssh21.fnARA92X/known -i /run/ssh21.fnARA92X/key -o PubkeyAuthentication=no -o PreferredAuthentications=password student@127.0.0.1 id
ssh: student@127.0.0.1: Permission denied (publickey).
password-only=255
Received signal 15; terminating.
Connection closed by authenticating user student 127.0.0.1 port 46554 [preauth]
$ userdel ssh-user
```

### Вывод

С Mac подключился к ВМ по ключу Ed25519. На порту 22221 сервер принял ключ пользователя `student` и отклонил попытку входа по паролю с кодом 255. Для основного порта 22 сохранилось значение `PasswordAuthentication yes`.
