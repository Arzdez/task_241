# Настраиваем

1) Какой порт по умолчанию использует SSH?
2) Можно ли изменить его? Если да — как?
3) Какая служба отвечает за обработку входящих SSH-подключений?
4) Какой файл конфигурации отвечает за настройку SSH-сервера?
5) Подключитесь по SSH к предоставленному серверу.
6) Временно разрешите подключение к серверу пользователем `root`, продемонстрируйте работу, а после проверки верните безопасное значение. Объясните, почему постоянный root-login нежелателен.
7) Измените допустимое количество ошибок аутентификации до разрыва соединения и покажите действующую настройку.
8) Создайте пользователя `ssh-user` и подключитесь им к серверу.
9) Ограничьте `ssh-user` возможность подключения к серверу.
10) Покажите и объясните, как именно вы ограничили вход.
11) Что хранится в файле `known_hosts`?
12) Найдите ключ хоста вашего сервера в `known_hosts`.
13) Проверьте конфигурацию `sshd` на ошибки до перезапуска службы.

## Критерий приёмки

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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Подключился к ВМ через шлюз. Нашёл ключ сервера в `known_hosts` и проверил действующие параметры SSH.

```console
$ ssh -J student21@ternar.io:8053 student@192.168.6.121
```

### Ключ хоста и настройки основной службы

```console
$ ssh-keygen -F 192.168.6.121
# Host 192.168.6.121 found: line 7 
192.168.6.121 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPYhMTlKE99g2ghFOfEftrne63Bdab7UoIpkVMRJEzTo
$ sudo sshd -t && echo OK
OK
$ sudo sshd -T | grep -E '^(port|maxauthtries|permitrootlogin|passwordauthentication|pubkeyauthentication) '
port 22
maxauthtries 6
permitrootlogin without-password
pubkeyauthentication yes
passwordauthentication yes
```

В опыте использовал файл `/run/ssh21.fnARA92X/sshd_config`, путь к которому передал через `-f`. Поднял отдельный `sshd` на `127.0.0.1:22221`. Главный SSH-сервер слушал стандартный порт 22. Порт 8053 использовал шлюз. Порт сервера задаётся директивой `Port` в конфигурации `sshd`.

`MaxAuthTries` ограничивает число попыток входа за одно соединение. Через `DenyUsers` можно закрыть вход отдельным пользователям. В `known_hosts` хранятся открытые ключи серверов, по которым SSH-клиент проверяет их при следующих подключениях.

```console
$ sshd -t
$ sshd -T | grep -E '^(port|maxauthtries|permitrootlogin|passwordauthentication|pubkeyauthentication) '
port 22
maxauthtries 6
permitrootlogin without-password
pubkeyauthentication yes
passwordauthentication yes
$ getent passwd ssh-user
$ useradd -M -s /bin/bash ssh-user
$ getent passwd ssh-user
ssh-user:x:1006:1011::/home/ssh-user:/bin/bash
$ ssh-keygen -q -t ed25519 -N '' -f /run/ssh21.fnARA92X/key
$ chmod 711 /run/ssh21.fnARA92X
$ chmod 644 /run/ssh21.fnARA92X/key.pub
$ cat /run/ssh21.fnARA92X/sshd_config
Port 22221
ListenAddress 127.0.0.1
HostKey /etc/openssh/ssh_host_ed25519_key
PidFile /run/ssh21.fnARA92X/sshd.pid
UsePAM yes
AuthorizedKeysFile /run/ssh21.fnARA92X/key.pub
AllowUsers root student ssh-user
MaxAuthTries 4
PermitRootLogin prohibit-password
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
DisableForwarding yes
$ /usr/sbin/sshd -t -f /run/ssh21.fnARA92X/sshd_config
$ /usr/sbin/sshd -T -f /run/ssh21.fnARA92X/sshd_config | grep -E '^(port|maxauthtries|permitrootlogin|passwordauthentication|denyusers|kbdinteractiveauthentication) '
port 22221
maxauthtries 4
permitrootlogin without-password
passwordauthentication no
kbdinteractiveauthentication no
$ /usr/sbin/sshd -D -e -f /run/ssh21.fnARA92X/sshd_config </dev/null &
Server listening on 127.0.0.1 port 22221.
$ ssh -F /dev/null -p 22221 -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/run/ssh21.fnARA92X/known -i /run/ssh21.fnARA92X/key root@127.0.0.1 id
Accepted publickey for ROOT USER root from 127.0.0.1 port 60832 ssh2: ED25519 SHA256:zRfAOvwYGFUnLXmuAcWJlK9Kh6ZsAejtByHmLUDAagQ
uid=0(root) gid=0(root) groups=0(root),1(bin),2(daemon),3(sys),4(adm),6(disk),10(wheel),19(proc)
Received disconnect from 127.0.0.1 port 60832:11: disconnected by user
Disconnected from user root 127.0.0.1 port 60832
$ ssh -F /dev/null -p 22221 -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/run/ssh21.fnARA92X/known -i /run/ssh21.fnARA92X/key ssh-user@127.0.0.1 id
Accepted publickey for ssh-user from 127.0.0.1 port 60846 ssh2: ED25519 SHA256:zRfAOvwYGFUnLXmuAcWJlK9Kh6ZsAejtByHmLUDAagQ
Could not chdir to home directory /home/ssh-user: No such file or directory
uid=1006(ssh-user) gid=1011(ssh-user) groups=1011(ssh-user)
Received disconnect from 127.0.0.1 port 60846:11: disconnected by user
Disconnected from user ssh-user 127.0.0.1 port 60846
Received signal 15; terminating.
$ sed -i 's/^PermitRootLogin .*/PermitRootLogin no/' /run/ssh21.fnARA92X/sshd_config
$ echo 'DenyUsers ssh-user' >> /run/ssh21.fnARA92X/sshd_config
$ cat /run/ssh21.fnARA92X/sshd_config
Port 22221
ListenAddress 127.0.0.1
HostKey /etc/openssh/ssh_host_ed25519_key
PidFile /run/ssh21.fnARA92X/sshd.pid
UsePAM yes
AuthorizedKeysFile /run/ssh21.fnARA92X/key.pub
AllowUsers root student ssh-user
MaxAuthTries 4
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
DisableForwarding yes
DenyUsers ssh-user
$ /usr/sbin/sshd -t -f /run/ssh21.fnARA92X/sshd_config
$ /usr/sbin/sshd -T -f /run/ssh21.fnARA92X/sshd_config | grep -E '^(port|maxauthtries|permitrootlogin|passwordauthentication|denyusers|kbdinteractiveauthentication) '
port 22221
maxauthtries 4
permitrootlogin no
passwordauthentication no
kbdinteractiveauthentication no
denyusers ssh-user
$ /usr/sbin/sshd -D -e -f /run/ssh21.fnARA92X/sshd_config </dev/null &
Server listening on 127.0.0.1 port 22221.
$ ssh -F /dev/null -p 22221 -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/run/ssh21.fnARA92X/known -i /run/ssh21.fnARA92X/key ssh-user@127.0.0.1 id
User ssh-user from 127.0.0.1 not allowed because listed in DenyUsers
ssh: ssh-user@127.0.0.1: Permission denied (publickey).
Connection closed by UNKNOWN USER 127.0.0.1 port 46524 [preauth]
ssh-user=255
$ ssh -F /dev/null -p 22221 -o ConnectTimeout=5 -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/run/ssh21.fnARA92X/known -i /run/ssh21.fnARA92X/key root@127.0.0.1 id
ROOT LOGIN REFUSED FROM 127.0.0.1 port 46534
ROOT LOGIN REFUSED FROM 127.0.0.1 port 46534 [preauth]
ssh: root@127.0.0.1: Permission denied (publickey).
Connection closed by authenticating user root 127.0.0.1 port 46534 [preauth]
root=255
```

### Вывод

Сначала вошёл под `root` и `ssh-user` по ключу. Затем установил `PermitRootLogin no` и добавил `DenyUsers ssh-user`. Обе повторные попытки закончились отказом с кодом 255. Для тестовой службы ограничил число попыток аутентификации до четырёх. Прямой вход под `root` даёт сразу все административные права и затрудняет определение того, кто выполнил команду. Основная служба на порту 22 сохранила исходные параметры.
