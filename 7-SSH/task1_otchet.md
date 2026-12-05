# Рассохацкий Вадим 241 группа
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

## 1. Порт SSH по умолчанию

```bash
sudo ss -tlnp | grep sshd
```

```text
[student@student-25 ~]$ sudo ss -tlnp | grep sshd
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=622,fd=3))            
LISTEN 0      128             [::]:22           [::]:*    users:(("sshd",pid=622,fd=4)) 
```

SSH-сервер принимает подключения на порту **22/tcp** (IPv4 и IPv6).

## 2. Можно ли изменить порт

```bash
sudo grep -nEi '^\s*#?\s*Port\b' /etc/openssh/sshd_config
sudo /usr/sbin/sshd -T | grep -i '^port'
```

```text
[student@student-25 ~]$ sudo grep -nEi '^\s*#?\s*Port\b' /etc/openssh/sshd_config
13:#Port 22
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -i '^port'
port 22
```

Да, порт меняется директивой `Port` в конфигурации `sshd`. Нужно раскомментировать строку и указать новый номер (например, `Port 2222`), проверить конфиг через `sshd -t` и перечитать службу. Клиент подключается с ключом `-p <порт>`. В работе порт не менялся.

## 3. Служба, обрабатывающая подключения

```bash
systemctl status sshd --no-pager
```

```text
[student@student-25 ~]$ systemctl status sshd --no-pager
● sshd.service - OpenSSH server daemon
     Loaded: loaded (/usr/lib/systemd/system/sshd.service; enabled; preset: enabled)
     Active: active (running) since Mon 2026-11-30 18:03:28 UTC; 1 day 23h ago
 Invocation: d15d144dcd554b04a35f937f6ec29721
   Main PID: 622 (sshd)
      Tasks: 1 (limit: 1728)
     Memory: 6.6M (peak: 7.6M)
        CPU: 183ms
     CGroup: /system.slice/sshd.service
             └─622 "sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups"

ноя 30 18:03:28 student-25 sshd[622]: Server listening on :: port 22.
ноя 30 18:03:53 student-25 sshd[692]: pam_tcb(sshd:auth): Authentication passed for studen…uid=0)
ноя 30 18:03:53 student-25 sshd[692]: Accepted password for student from 192.168.6.83 port…8 ssh2
ноя 30 18:03:53 student-25 sshd[692]: pam_tcb(sshd:session): Session opened for student by…uid=0)
дек 02 12:59:43 student-25 sshd[3536]: pam_tcb(sshd:auth): Authentication passed for stude…uid=0)
дек 02 12:59:43 student-25 sshd[3536]: Accepted password for student from 192.168.6.83 por…6 ssh2
дек 02 12:59:43 student-25 sshd[3536]: pam_tcb(sshd:session): Session opened for student b…uid=0)
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:auth): Authentication passed for stude…uid=0)
дек 02 17:04:24 student-25 sshd[4912]: Accepted password for student from 192.168.6.83 por…8 ssh2
дек 02 17:04:24 student-25 sshd[4912]: pam_tcb(sshd:session): Session opened for student b…uid=0)
Hint: Some lines were ellipsized, use -l to show in full.
```

Входящие подключения обрабатывает служба `sshd.service` (демон `/usr/sbin/sshd`), она запущена и включена в автозагрузку.

## 4. Файл конфигурации SSH-сервера

```bash
ls -l /etc/openssh/sshd_config /etc/ssh/sshd_config
sudo cp -a /etc/openssh/sshd_config /etc/openssh/sshd_config.bak
sudo grep -nEi '^\s*#?\s*(Port|PermitRootLogin|MaxAuthTries|AllowUsers|AllowGroups|DenyUsers|Match)\b' /etc/openssh/sshd_config
sudo /usr/sbin/sshd -T | grep -Ei '^(port|permitrootlogin|maxauthtries|allowusers|allowgroups|denyusers)'
```

```text
[student@student-25 ~]$ ls -l /etc/openssh/sshd_config /etc/ssh/sshd_config
ls: невозможно получить доступ к '/etc/ssh/sshd_config': Нет такого файла или каталога
-rw------- 1 root root 4013 сен 14 22:45 /etc/openssh/sshd_config
[student@student-25 ~]$ sudo cp -a /etc/openssh/sshd_config /etc/openssh/sshd_config.bak
[student@student-25 ~]$ sudo grep -nEi '^\s*#?\s*(Port|PermitRootLogin|MaxAuthTries|AllowUsers|AllowGroups|DenyUsers|Match)\b' /etc/openssh/sshd_config
13:#Port 22
32:#PermitRootLogin without-password
34:#MaxAuthTries 6
110:#AllowGroups wheel users
118:#Match User anoncvs
123:#Match Group secured
125:#Match Group !secured,*
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -Ei '^(port|permitrootlogin|maxauthtries|allowusers|allowgroups|denyusers)'
port 22
maxauthtries 6
permitrootlogin without-password
```

Настройки сервера лежат в `/etc/openssh/sshd_config` (каталога `/etc/ssh/` в системе нет). Перед правками сделана резервная копия `sshd_config.bak`, в выводе выше зафиксированы исходные значения.

## 5. Подключение к серверу

Команда на моём компьютере (через jump-хост):

```bash
ssh -J student25@ternar.io:8053 student@192.168.6.125
```

Проверка уже на сервере:

```bash
echo $SSH_CONNECTION; whoami; hostname
```

```text
vadim@MacBook-Air-Vadim ~ % ssh -J student25@ternar.io:8053 student@192.168.6.125

student25@ternar.io's password:
Permission denied, please try again.
student25@ternar.io's password:
student@192.168.6.125's password:
Last login: Thu Dec  3 08:49:46 2026 from 192.168.6.83
[student@student-25 ~]$ echo $SSH_CONNECTION; whoami; hostname
192.168.6.83 33272 192.168.6.125 22
student
student-25
```

**Пояснение:** подключение выполнено с моего компьютера через промежуточный сервер `ternar.io:8053` (первая попытка ввода пароля для него была неверной, вторая успешной). После входа `SSH_CONNECTION` показывает адрес `192.168.6.83`: это адрес, с которого сервер видит подключение, то есть адрес промежуточного сервера во внутренней сети, а не моего компьютера. Далее идут порт клиента `33272`, адрес сервера `192.168.6.125` и порт сервера `22`. Команда `whoami` возвращает `student`, а `hostname` `student-25`.

## 6. Временный вход root и возврат безопасного значения

Чтобы продемонстрировать вход root, сначала задаём ему пароль:

```bash
sudo passwd root
```

```text
[student@student-25 ~]$ sudo passwd root
passwd: updating all authentication tokens for user root.

You can now choose the new password or passphrase.

A valid password should be a mix of upper and lower case letters, digits, and
other characters.  You can use a password containing at least 7 characters
from all of these classes, or a password containing at least 8 characters
from just 3 of these 4 classes.
An upper case letter that begins the password and a digit that ends it do not
count towards the number of character classes used.

A passphrase should be of at least 3 words, 11 to 72 characters long, and
contain enough different characters.

Alternatively, if no one else can see your terminal now, you can pick this as
your password: <скрыто>.

Enter new password: 
Re-type new password: 
passwd: all authentication tokens updated successfully.
```

Вход root до изменений (должен быть отклонён):

```bash
ssh -o PreferredAuthentications=password root@localhost
```

```text
[student@student-25 ~]$ ssh -o PreferredAuthentications=password root@localhost
The authenticity of host 'localhost (::1)' can't be established.
ED25519 key fingerprint is SHA256:TMufRnBrmx8itkBsgcS92vnBe29Sxc3IHvc1bTTF8To.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'localhost' (ED25519) to the list of known hosts.
root@localhost's password: 
ssh: root@localhost: Permission denied (publickey,password).
```

До изменений действовало значение по умолчанию `PermitRootLogin without-password` (в пункте 4 видно в `sshd -T`): root мог входить только по ключу, а по паролю сервер отвечает `Permission denied`. Параметр `yes` разрешает и пароль, а `no` запрещает вход root совсем.

Временно разрешаем вход root:

```bash
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/openssh/sshd_config
sudo grep -n '^PermitRootLogin' /etc/openssh/sshd_config
sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
sudo /usr/sbin/sshd -T | grep -i permitrootlogin
```

```text
[student@student-25 ~]$ sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/openssh/sshd_config
[student@student-25 ~]$ sudo grep -n '^PermitRootLogin' /etc/openssh/sshd_config
32:PermitRootLogin yes
[student@student-25 ~]$ sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
CONFIG OK
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -i permitrootlogin
permitrootlogin yes
```

Демонстрация входа:

```bash
ssh -o PreferredAuthentications=password root@localhost
whoami; hostname
exit
```

```text
[student@student-25 ~]$ ssh -o PreferredAuthentications=password root@localhost
root@localhost's password: 
[root@student-25 ~]# whoami; hostname
root
student-25
[root@student-25 ~]# exit
выход
Connection to localhost closed.
```

Возвращаем безопасное значение:

```bash
sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/openssh/sshd_config
sudo grep -n '^PermitRootLogin' /etc/openssh/sshd_config
sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
sudo /usr/sbin/sshd -T | grep -i permitrootlogin
ssh -o PreferredAuthentications=password root@localhost
```

```text
[student@student-25 ~]$ sudo sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/openssh/sshd_config
[student@student-25 ~]$ sudo grep -n '^PermitRootLogin' /etc/openssh/sshd_config
32:PermitRootLogin no
[student@student-25 ~]$ sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
CONFIG OK
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -i permitrootlogin
permitrootlogin no
[student@student-25 ~]$ ssh -o PreferredAuthentications=password root@localhost
root@localhost's password: 
ssh: root@localhost: Permission denied (publickey,password).
```

**Почему постоянный root-login нежелателен:**
- учётная запись `root` есть в любой системе, поэтому атакующему остаётся подобрать только пароль, и такие подборы идут постоянно;
- утечка или подбор пароля даёт полный контроль над сервером;
- все действия идут от одного имени, и в журнале не видно, кто именно работал, а при входе обычным пользователем с `sudo` действия привязаны к человеку.

## 7. Количество ошибок аутентификации (`MaxAuthTries`)

```bash
sudo sed -i 's/^#\?MaxAuthTries.*/MaxAuthTries 3/' /etc/openssh/sshd_config
sudo grep -n '^MaxAuthTries' /etc/openssh/sshd_config
sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
sudo /usr/sbin/sshd -T | grep -i maxauthtries
```

```text
[student@student-25 ~]$ sudo sed -i 's/^#\?MaxAuthTries.*/MaxAuthTries 3/' /etc/openssh/sshd_config
[student@student-25 ~]$ sudo grep -n '^MaxAuthTries' /etc/openssh/sshd_config
34:MaxAuthTries 3
[student@student-25 ~]$ sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
CONFIG OK
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -i maxauthtries
maxauthtries 3
```

По умолчанию было 6 попыток, теперь соединение разрывается после 3 неудачных, что усложняет подбор пароля.

## 8. Пользователь `ssh-user` и подключение

```bash
sudo useradd -m -s /bin/bash ssh-user
sudo passwd ssh-user
id ssh-user
ssh ssh-user@localhost
whoami; hostname
exit
```

```text
[student@student-25 ~]$ sudo useradd -m -s /bin/bash ssh-user
useradd: пользователь «ssh-user» уже существует
[student@student-25 ~]$ sudo passwd ssh-user
passwd: updating all authentication tokens for user ssh-user.

You can now choose the new password or passphrase.

A valid password should be a mix of upper and lower case letters, digits, and
other characters.  You can use a password containing at least 7 characters
from all of these classes, or a password containing at least 8 characters
from just 3 of these 4 classes.
An upper case letter that begins the password and a digit that ends it do not
count towards the number of character classes used.

A passphrase should be of at least 3 words, 11 to 72 characters long, and
contain enough different characters.

Alternatively, if no one else can see your terminal now, you can pick this as
your password: <скрыто>.

Enter new password: 
Re-type new password: 
passwd: all authentication tokens updated successfully.
[student@student-25 ~]$ id ssh-user
uid=1002(ssh-user) gid=1003(ssh-user) группы=1003(ssh-user)
[student@student-25 ~]$ ssh ssh-user@localhost
ssh-user@localhost's password: 
[ssh-user@student-25 ~]$ whoami; hostname
ssh-user
student-25
[ssh-user@student-25 ~]$ exit
выход
Connection to localhost closed.
```

Пользователь `ssh-user` уже был создан ранее командой `useradd -m -s /bin/bash ssh-user`, поэтому повторный запуск сообщил, что он существует. Домашний каталог и оболочка заданы тем же вызовом, административных групп у пользователя нет (`id` показывает только его собственную группу). Новый пароль установлен командой `passwd`, и вход выполнен успешно.

## 9. Ограничение входа `ssh-user`

Директива вставляется сразу после `MaxAuthTries`, то есть в глобальную часть конфига. Если дописать её в конец файла, она может попасть внутрь блока `Match` и не сработать как нужно.

```bash
sudo sed -i '/^MaxAuthTries/a DenyUsers ssh-user' /etc/openssh/sshd_config
sudo grep -n -E '^(MaxAuthTries|DenyUsers)' /etc/openssh/sshd_config
sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
sudo /usr/sbin/sshd -T | grep -i denyusers
```

```text
[student@student-25 ~]$ sudo sed -i '/^MaxAuthTries/a DenyUsers ssh-user' /etc/openssh/sshd_config
[student@student-25 ~]$ sudo grep -n -E '^(MaxAuthTries|DenyUsers)' /etc/openssh/sshd_config
34:MaxAuthTries 3
35:DenyUsers ssh-user
[student@student-25 ~]$ sudo /usr/sbin/sshd -t && echo "CONFIG OK" && sudo systemctl reload sshd
CONFIG OK
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -i denyusers
denyusers ssh-user
```

## 10. Как именно ограничен вход

```bash
ssh ssh-user@localhost
sudo journalctl -u sshd -n 8 --no-pager
```

```text
[student@student-25 ~]$ ssh ssh-user@localhost
ssh-user@localhost's password: 
ssh: Permission denied, please try again.
ssh-user@localhost's password: 

[student@student-25 ~]$ ssh ssh-user@localhost
ssh-user@localhost's password: 
ssh: Permission denied, please try again.
ssh-user@localhost's password: 
ssh: Permission denied, please try again.
ssh-user@localhost's password: 
ssh: Received disconnect from ::1 port 22:2: Too many authentication failures
Disconnected from ::1 port 22
[student@student-25 ~]$ sudo journalctl -u sshd -n 8 --no-pager
дек 02 17:42:25 student-25 sshd[5901]: Failed password for UNKNOWN USER from ::1 port 49486 ssh2
дек 02 17:42:29 student-25 sshd[5901]: Connection closed by UNKNOWN USER ::1 port 49486 [preauth]
дек 02 17:42:35 student-25 sshd[5906]: User ssh-user from ::1 not allowed because listed in DenyUsers
дек 02 17:43:27 student-25 sshd[5906]: Failed none for UNKNOWN USER from ::1 port 35432 ssh2
дек 02 17:43:27 student-25 sshd[5906]: Failed password for UNKNOWN USER from ::1 port 35432 ssh2
дек 02 17:43:28 student-25 sshd[5906]: Failed password for UNKNOWN USER from ::1 port 35432 ssh2
дек 02 17:43:28 student-25 sshd[5906]: error: maximum authentication attempts exceeded for invalid user ssh-user from ::1 port 35432 ssh2 [preauth]
дек 02 17:43:28 student-25 sshd[5906]: Disconnecting UNKNOWN USER ::1 port 35432: Too many authentication failures [preauth]
```

Директива `DenyUsers ssh-user` запрещает этому пользователю вход по SSH. Она проверяется раньше пароля, поэтому вход закрыт и по паролю, и по ключу, даже при верном пароле. В журнале это видно по записи `not allowed because listed in DenyUsers`. Сама учётная запись в системе остаётся, остальные пользователи (включая `student`) не затронуты. Вход по паролю при этом всё равно запрашивается: сервер не сообщает, что именно пользователь запрещён, но отклоняет любой пароль. Последняя попытка закончилась сообщением `Too many authentication failures`, это подтверждает действие `MaxAuthTries 3` из пункта 7 (в журнале: `maximum authentication attempts exceeded`).

## 11. Что хранится в `known_hosts`

```bash
ls -l ~/.ssh/known_hosts
cat ~/.ssh/known_hosts
```

```text
[student@student-25 ~]$ ls -l ~/.ssh/known_hosts
-rw------- 1 student student 923 дек  2 17:36 /home/student/.ssh/known_hosts
[student@student-25 ~]$ cat ~/.ssh/known_hosts
[ternar.io]:8053 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMqIKd/gsu40DznyD1pfpQa35ycMYAokITcVefNe9/4m
localhost ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO6W/xIl2ixtNgCgs65PDtPFFnnTmpftf5Bpv2VFU/7F
localhost ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDYDtz0QNITSHYyfGtRVYf1WuwdxOMieGntb5Ks2NZ4ookKZnxzHjNYWWYFX/JBgOLwQL4gSQIIc6tY8Da1EjZEsVUlJ2tBoQrtKIO5r0VdcES7GGaofM9LxYFyJfyCZfzGqjswP0IYsazR4Hy42UxiiqJkbqy4KYNs0wq1nIdpo7H8sU3J2Z9KD60CAtQZRxJKUQeZ9p4+P1G4M5g+iAwSuV+7lZkvDSxCgn8pUgyETkIvyxy24D+pU5XSnhF/r70gxjKXI7uzWPccu7HAP75+9RU5JYpe8Vw0IttPRIF7V5YSsYr1hHxEHFJQgJOPUN9s1ICFd5vneWa1AJuJu0KxwVsJhQWuBrkbMsxzlxcK2aWug/Z5RhRB8DyyUjpXDAkGT+l0fPsxr2jPf8RDSAnl+0kKMzgUlRNazT7+6dJknN+gw94tJ+ctVlXMdT4k+iB9V2sCWHhy5dCVRSZZPritWACLj8VuBlloXq1lKahQpsIu8OuBALJp9N8Kff+6jvE=
localhost ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBONihkaTLH2bXr56KegeBBtyI8/TBWQWBtaWpE52UmLHi6aqoj9kXzkywrXT6mRN5pc7l3D+0U6FXHspveeSBus=
```

`known_hosts` — файл клиента SSH (`~/.ssh/known_hosts`) с открытыми ключами серверов, к которым пользователь уже подключался. В строке записаны имя хоста, тип ключа и сам ключ. При следующем подключении клиент сравнивает ключ сервера с записью и, если он изменился, предупреждает о возможной подмене сервера (атака «человек посередине»). Строка `[ternar.io]:8053` попала в файл при моей случайной попытке выполнить команду подключения через jump-хост уже на самом сервере (в отчёт эта лишняя попытка не включена). Записи `localhost` появились после подключений `ssh localhost` в пунктах 6 и 8. В файле у `localhost` три ключа (`ed25519`, `rsa`, `ecdsa`): после успешного входа современный клиент OpenSSH сам добавляет и остальные ключи хоста (параметр `UpdateHostKeys`).

## 12. Ключ хоста сервера в `known_hosts`

```bash
ssh-keygen -F localhost
sudo cat /etc/openssh/ssh_host_ed25519_key.pub
ssh-keygen -lf /etc/openssh/ssh_host_ed25519_key.pub
ssh-keygen -lF localhost
```

```text
[student@student-25 ~]$ ssh-keygen -F localhost
# Host localhost found: line 2 
localhost ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO6W/xIl2ixtNgCgs65PDtPFFnnTmpftf5Bpv2VFU/7F
# Host localhost found: line 3 
localhost ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDYDtz0QNITSHYyfGtRVYf1WuwdxOMieGntb5Ks2NZ4ookKZnxzHjNYWWYFX/JBgOLwQL4gSQIIc6tY8Da1EjZEsVUlJ2tBoQrtKIO5r0VdcES7GGaofM9LxYFyJfyCZfzGqjswP0IYsazR4Hy42UxiiqJkbqy4KYNs0wq1nIdpo7H8sU3J2Z9KD60CAtQZRxJKUQeZ9p4+P1G4M5g+iAwSuV+7lZkvDSxCgn8pUgyETkIvyxy24D+pU5XSnhF/r70gxjKXI7uzWPccu7HAP75+9RU5JYpe8Vw0IttPRIF7V5YSsYr1hHxEHFJQgJOPUN9s1ICFd5vneWa1AJuJu0KxwVsJhQWuBrkbMsxzlxcK2aWug/Z5RhRB8DyyUjpXDAkGT+l0fPsxr2jPf8RDSAnl+0kKMzgUlRNazT7+6dJknN+gw94tJ+ctVlXMdT4k+iB9V2sCWHhy5dCVRSZZPritWACLj8VuBlloXq1lKahQpsIu8OuBALJp9N8Kff+6jvE=
# Host localhost found: line 4 
localhost ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBONihkaTLH2bXr56KegeBBtyI8/TBWQWBtaWpE52UmLHi6aqoj9kXzkywrXT6mRN5pc7l3D+0U6FXHspveeSBus=
[student@student-25 ~]$ sudo cat /etc/openssh/ssh_host_ed25519_key.pub
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO6W/xIl2ixtNgCgs65PDtPFFnnTmpftf5Bpv2VFU/7F root@student-25
[student@student-25 ~]$ ssh-keygen -lf /etc/openssh/ssh_host_ed25519_key.pub
256 SHA256:TMufRnBrmx8itkBsgcS92vnBe29Sxc3IHvc1bTTF8To root@student-25 (ED25519)
[student@student-25 ~]$ ssh-keygen -lF localhost
# Host localhost found: line 2 
localhost ED25519 SHA256:TMufRnBrmx8itkBsgcS92vnBe29Sxc3IHvc1bTTF8To
# Host localhost found: line 3 
localhost RSA SHA256:WnE5cweUsvIQXkUP8wxNjkYH8DRPbWoOr0oaoYpT2xM
# Host localhost found: line 4 
localhost ECDSA SHA256:Pl4WNZZw6pwnr0CEnLhBE+PQwPp1F68dl9V47ATym6E
```

Отпечаток ed25519 из `known_hosts` (`SHA256:TMufRn…`) совпадает с отпечатком публичного ключа хоста `/etc/openssh/ssh_host_ed25519_key.pub`, значит, запись относится именно к этому серверу.

## 13. Проверка конфигурации `sshd` до перезапуска

```bash
sudo /usr/sbin/sshd -t; echo "код возврата: $?"
```

```text
[student@student-25 ~]$ sudo /usr/sbin/sshd -t; echo "код возврата: $?"
код возврата: 0
```

При успехе `sshd -t` молчит и возвращает 0. Реакция на ошибку на копии конфига (рабочий файл не затрагивается):

```bash
sudo cp /etc/openssh/sshd_config /tmp/sshd_config_test
echo "BadDirective yes" | sudo tee -a /tmp/sshd_config_test
sudo /usr/sbin/sshd -t -f /tmp/sshd_config_test; echo "код возврата: $?"
sudo rm -f /tmp/sshd_config_test
```

```text
[student@student-25 ~]$ sudo cp /etc/openssh/sshd_config /tmp/sshd_config_test
[student@student-25 ~]$ echo "BadDirective yes" | sudo tee -a /tmp/sshd_config_test
BadDirective yes
[student@student-25 ~]$ sudo /usr/sbin/sshd -t -f /tmp/sshd_config_test; echo "код возврата: $?"
sshd: /tmp/sshd_config_test: line 129: Bad configuration option: BadDirective
sshd: /tmp/sshd_config_test: terminating, 1 bad configuration options
код возврата: 255
[student@student-25 ~]$ sudo rm -f /tmp/sshd_config_test
```

`sshd -t` указывает на строку с ошибкой и возвращает ненулевой код. В таком случае службу перезагружать нельзя: с неверным конфигом `sshd` может не запуститься, и при удалённой работе доступ будет потерян.

## Итоговое состояние

```bash
sudo diff /etc/openssh/sshd_config.bak /etc/openssh/sshd_config
sudo /usr/sbin/sshd -T | grep -Ei '^(port|permitrootlogin|maxauthtries|denyusers)'
```

```text
[student@student-25 ~]$ sudo diff /etc/openssh/sshd_config.bak /etc/openssh/sshd_config
32c32
< #PermitRootLogin without-password
---
> PermitRootLogin no
34c34,35
< #MaxAuthTries 6
---
> MaxAuthTries 3
> DenyUsers ssh-user
[student@student-25 ~]$ sudo /usr/sbin/sshd -T | grep -Ei '^(port|permitrootlogin|maxauthtries|denyusers)'
port 22
maxauthtries 3
permitrootlogin no
denyusers ssh-user
```

Значение `PermitRootLogin yes` в итоговом конфиге отсутствует. Резервная копия сохранена как `sshd_config.bak`, пользователь `ssh-user` и ограничение `DenyUsers` оставлены.