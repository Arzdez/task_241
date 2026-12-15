# Брандт Егор, группа 241

## Настраиваем SSH-сервер

### Задание

1. Назовите стандартный порт SSH.
2. Объясните, где и как поменять порт.
3. Определите, какая служба принимает SSH-подключения.
4. Найдите файл настроек сервера SSH.
5. Подключитесь к выделенному серверу через SSH.
6. Временно разрешите вход root, проверьте его и снова запретите. Объясните, почему этот доступ не стоит оставлять включённым.
7. Измените лимит попыток аутентификации и покажите итоговое значение.
8. Создайте учебного пользователя ssh-user и проверьте вход под ним.
9. Запретите этому пользователю вход через SSH.
10. Покажите настройку запрета и объясните, как она действует.
11. Объясните назначение known_hosts.
12. Найдите в known_hosts ключ своего сервера.
13. Проверьте синтаксис настроек sshd до перезапуска.

### Критерии приёмки

- Порт SSH, используемый сервером.
- Путь к серверному конфигу.
- Команда подключения к учебному серверу.
- Фрагмент настройки root-login и вывод, подтверждающий возврат безопасного значения.
- Заданное число попыток аутентификации.
- Команды создания учебного пользователя.
- Настройка, запрещающая вход учебному пользователю.
- Вывод проверки синтаксиса sshd перед перезапуском.
- Запись о ключе используемого сервера в known_hosts.
- Краткое объяснение назначения known_hosts.

## Отчёт по практической работе «Настраиваем SSH-сервер»

### 1. Порт SSH по умолчанию

**Команда**

~~~bash
sudo ss -tlnp | grep sshd
~~~

**Вывод терминала**

~~~text
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=674,fd=3))
LISTEN 0      128             [::]:22           [::]:*    users:(("sshd",pid=674,fd=4))
~~~

**Пояснение**

Из вывода **ss** видно, что процесс **sshd** слушает стандартный TCP-порт **22**. Адрес **0.0.0.0** относится ко всем IPv4-интерфейсам, а **[::]** — ко всем IPv6-интерфейсам.

### 2. Изменение порта

**Команда**

~~~bash
sudo /usr/sbin/sshd -T | grep -E '^(port|permitrootlogin|maxauthtries) '
~~~

**Вывод терминала**

~~~text
port 22
maxauthtries 6
permitrootlogin without-password
~~~

**Конфигурация**

~~~sshconfig
Port 2222
ListenAddress 127.0.0.1
~~~

**Команда**

~~~bash
sudo ss -tlnp | grep ':2222'
~~~

**Вывод терминала**

~~~text
LISTEN 0      128        127.0.0.1:2222      0.0.0.0:*    users:(("sshd",pid=4543,fd=3))
~~~

**Пояснение**

Параметр **Port** задаёт порт прослушивания. Чтобы применить изменение к службе, нужно сначала проверить её конфигурацию и затем перечитать настройки или перезапустить службу. Я проверил настройку на отдельном экземпляре из пункта 6. Для него **ListenAddress 127.0.0.1** ограничил подключение самой ВМ, а **ss** показал, что процесс действительно слушал **127.0.0.1:2222**. Основной экземпляр принимал подключения на порту **22**.

### 3. Служба SSH

**Команда**

~~~bash
systemctl status sshd --no-pager
~~~

**Вывод терминала**

~~~text
● sshd.service - OpenSSH server daemon
     Loaded: loaded (/usr/lib/systemd/system/sshd.service; enabled; preset: enabled)
     Active: active (running) since Thu 2026-12-10 15:46:36 UTC; 1 day 19h ago
 Invocation: 25a789a38c2a41afba679a8badb667db
   Main PID: 674 (sshd)
      Tasks: 1 (limit: 1728)
     Memory: 6.6M (peak: 7.7M)
        CPU: 165ms
     CGroup: /system.slice/sshd.service
             └─674 "sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups"

дек 10 15:46:36 student-08 sshd[674]: Server listening on 0.0.0.0 port 22.
дек 10 15:46:36 student-08 sshd[674]: Server listening on :: port 22.
дек 10 15:50:51 student-08 sshd[688]: error: PAM: Application needs to call libpam again for student from 19…168.6.83
дек 10 15:51:02 student-08 sshd[688]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 10 15:51:02 student-08 sshd[688]: Accepted password for student from 192.168.6.83 port 56490 ssh2
дек 10 15:51:02 student-08 sshd[688]: pam_tcb(sshd:session): Session opened for student by (uid=0)
дек 12 10:39:21 student-08 sshd[3588]: error: PAM: Application needs to call libpam again for student from 1…168.6.83
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:auth): Authentication passed for student from (uid=0)
дек 12 10:39:31 student-08 sshd[3588]: Accepted password for student from 192.168.6.83 port 37246 ssh2
дек 12 10:39:31 student-08 sshd[3588]: pam_tcb(sshd:session): Session opened for student by (uid=0)
Hint: Some lines were ellipsized, use -l to show in full.
~~~

**Пояснение**

За входящие SSH-подключения отвечает **sshd.service**. Статус **active (running)** и PID **674** совпадают с данными о слушающем процессе из пункта 1. В журнале этой же службы есть строка об успешной парольной аутентификации пользователя **student**.

### 4. Файл конфигурации сервера

**Команда**

~~~bash
ls -l /etc/openssh/sshd_config /etc/ssh/sshd_config
~~~

**Вывод терминала**

~~~text
ls: невозможно получить доступ к '/etc/ssh/sshd_config': Нет такого файла или каталога
-rw------- 1 root root 4225 ноя 16 13:37 /etc/openssh/sshd_config
~~~

**Пояснение**

На учебной ВМ серверный файл найден по пути **/etc/openssh/sshd_config**. Проверка альтернативного пути **/etc/ssh/sshd_config** вернула сообщение об отсутствии файла. Для экспериментов с аутентификацией я передавал отдельный файл **/etc/sshd-lab08.conf** через параметр **-f**.

### 5. Подключение к серверу

**Команда**

~~~bash
ssh -J student08@ternar.io:8053 student@192.168.6.108
~~~

**Вывод терминала**

~~~text
egor@MacBook-Air-Egor-2 ~ % ssh -J student08@ternar.io:8053 student@192.168.6.108
student08@ternar.io's password:
student@192.168.6.108's password:
Last login: Thu Dec 10 15:51:04 2026 from 192.168.6.83
~~~

**Команды**

~~~bash
whoami
hostname
echo "$SSH_CONNECTION"
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ whoami
student
student-08
192.168.6.83 37246 192.168.6.108 22
~~~

**Пояснение**

Команду с **-J** запустил на Mac. Клиент сначала подключился к **ternar.io:8053** под **student08**, а оттуда — к **192.168.6.108:22** под **student**. Ответы **whoami** и **hostname** подтверждают, что команды выполнились от имени **student** на **student-08**. В строке **SSH_CONNECTION** адрес **192.168.6.83** относится к источнику соединения, который видит ВМ, а последняя пара значений — к самой ВМ и её SSH-порту.

### 6. Временный вход root и возврат запрета

**Команды**

~~~bash
hostkey=$(sudo /usr/sbin/sshd -T | awk '$1=="hostkey" && /ed25519/ {print $2; exit}')
lab=/etc/sshd-lab08.conf
sudo install -d -m 755 /etc/ssh-lab08
sudo ssh-keygen -t ed25519 -N '' -f /root/ssh-lab08
sudo install -m 644 /root/ssh-lab08.pub /etc/ssh-lab08/root
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ hostkey=$(sudo /usr/sbin/sshd -T | awk '$1=="hostkey" && /ed25519/ {print $2; exit}')
Generating public/private ed25519 key pair.
Your identification has been saved in /root/ssh-lab08
Your public key has been saved in /root/ssh-lab08.pub
The key fingerprint is:
SHA256:HrXhSqimaTUsntTxeNbgbPWORcLpn0xuB6Lw484rkPM root@student-08
The key's randomart image is:
+--[ED25519 256]--+
|                 |
|                 |
|       . .o      |
|    . ..=o.o     |
|   + *.=S+o      |
|  * B.Bo+o=      |
| o BoB .oX o     |
|  ++E.+ . B .    |
| .o  +=o . .     |
+----[SHA256]-----+
~~~

**Команды**

~~~bash
sudo tee "$lab" >/dev/null <<EOF
Port 2222
ListenAddress 127.0.0.1
HostKey $hostkey
UsePAM yes
AuthorizedKeysFile .ssh/authorized_keys /etc/ssh-lab08/%u
PermitRootLogin no
MaxAuthTries 6
EOF
sudo /usr/sbin/sshd -t -f "$lab" &&
  sudo systemd-run --unit=sshd-lab08 /usr/sbin/sshd -D -e -f "$lab"
sudo ss -tlnp | grep ':2222'
sudo ssh-keygen -lf "$hostkey.pub"
~~~

**Вывод терминала**

~~~text
Running as unit: sshd-lab08.service; invocation ID: 29c4c00473444eef97655a508b54a233
LISTEN 0      128        127.0.0.1:2222      0.0.0.0:*    users:(("sshd",pid=4543,fd=3))
256 SHA256:K2YXC7n2qGYxoEaJlWwzQs63IBG7oNaBj6WgwbONzoE root@student-08 (ED25519)
~~~

**Команды**

~~~bash
sudo sed -i 's/^PermitRootLogin no$/PermitRootLogin prohibit-password/' "$lab"
sudo /usr/sbin/sshd -t -f "$lab" && sudo systemctl restart sshd-lab08
sudo /usr/sbin/sshd -T -f "$lab" | grep '^permitrootlogin '
sudo ssh -p 2222 -i /root/ssh-lab08 -o IdentitiesOnly=yes root@127.0.0.1 whoami
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ sudo sed -i 's/^PermitRootLogin no$/PermitRootLogin prohibit-password/' "$lab"
permitrootlogin without-password
The authenticity of host '[127.0.0.1]:2222 ([127.0.0.1]:2222)' can't be established.
ED25519 key fingerprint is SHA256:K2YXC7n2qGYxoEaJlWwzQs63IBG7oNaBj6WgwbONzoE.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '[127.0.0.1]:2222' (ED25519) to the list of known hosts.
root
~~~

**Команды**

~~~bash
sudo sed -i 's/^PermitRootLogin prohibit-password$/PermitRootLogin no/' "$lab"
sudo /usr/sbin/sshd -t -f "$lab" && sudo systemctl restart sshd-lab08
sudo /usr/sbin/sshd -T -f "$lab" | grep '^permitrootlogin '
sudo ssh -p 2222 -i /root/ssh-lab08 -o IdentitiesOnly=yes -o BatchMode=yes root@127.0.0.1 whoami
~~~

**Вывод терминала**

~~~text
permitrootlogin no
ssh: root@127.0.0.1: Permission denied (publickey,password).
~~~

**Пояснение**

Для опыта я запустил **sshd-lab08.service** на loopback-адресе. Сначала действовало **PermitRootLogin no**. После изменения на **prohibit-password** команда **sshd -T** показала эквивалентное значение **without-password**, затем удалённый **whoami** вернул **root**. После возврата **PermitRootLogin no** новая попытка с тем же ключом завершилась отказом.

Прямой вход под **root** сразу даёт полные административные права тому, кто получит доступ к этому ключу. Обычная учётная запись с **sudo** позволяет выдавать повышенные права для конкретных действий. В основном экземпляре исходный вывод показывал **without-password**. Результат с **no** относится к учебному экземпляру на порту **2222**.

### 7. Лимит попыток аутентификации

**Команды**

~~~bash
sudo sed -i 's/^MaxAuthTries 6$/MaxAuthTries 3/' "$lab"
sudo /usr/sbin/sshd -t -f "$lab" && sudo systemctl restart sshd-lab08
sudo /usr/sbin/sshd -T -f "$lab" | grep '^maxauthtries '
~~~

**Вывод терминала**

~~~text
[student@student-08 ~]$ sudo sed -i 's/^MaxAuthTries 6$/MaxAuthTries 3/' "$lab"
maxauthtries 3
~~~

**Пояснение**

Изменил **MaxAuthTries** с **6** на **3** в учебном конфиге. Строка **maxauthtries 3** показывает, что **sshd** прочитал новое значение. Лимит относится к одному соединению и учитывает попытки аутентификации, включая попытки с ключами.

### 8. Создание пользователя и проверка входа

**Команды**

~~~bash
lab=/etc/sshd-lab08.conf
sudo /usr/sbin/sshd -t -f "$lab" &&
  (sudo systemctl start sshd-lab08 2>/dev/null ||
   sudo systemd-run --unit=sshd-lab08 /usr/sbin/sshd -D -e -f "$lab")
sudo useradd -m -s /bin/bash ssh-user && sudo passwd ssh-user
id ssh-user
ssh -p 2222 ssh-user@127.0.0.1 whoami
~~~

**Вывод терминала**

~~~text
Running as unit: sshd-lab08.service; invocation ID: b003e25833564221b1497c49bf560235
passwd: updating all authentication tokens for user ssh-user.
Enter new password:
Re-type new password:
passwd: all authentication tokens updated successfully.
uid=1004(ssh-user) gid=1006(ssh-user) группы=1006(ssh-user)
ssh-user@127.0.0.1's password:
ssh-user
~~~

**Пояснение**

Я запустил учебный экземпляр **sshd** на порту **2222** и создал пользователя **ssh-user**. Параметр **-m** создаёт домашний каталог, а **-s /bin/bash** задаёт оболочку. Команда **id** показала UID **1004** и GID **1006**. После ввода пароля удалённая команда **whoami** вернула **ssh-user**.

### 9. Запрет входа учебному пользователю

**Команды**

~~~bash
printf '%s\n' 'DenyUsers ssh-user' | sudo tee -a "$lab"
sudo /usr/sbin/sshd -t -f "$lab" &&
  echo 'Конфигурация проверена, ошибок нет' &&
  sudo systemctl restart sshd-lab08 &&
  sudo systemctl is-active sshd-lab08
~~~

**Вывод терминала**

~~~text
DenyUsers ssh-user
Конфигурация проверена, ошибок нет
active
~~~

**Пояснение**

Директива **DenyUsers ssh-user** запрещает этой учётной записи вход через учебный экземпляр SSH независимо от способа аутентификации. Перезапуск выполнился после успешной проверки, а команда **is-active** подтвердила, что служба снова работает.

### 10. Проверка запрета

**Команды**

~~~bash
ssh -p 2222 -o NumberOfPasswordPrompts=1 ssh-user@127.0.0.1 whoami
sudo journalctl -u sshd-lab08 -n 15 --no-pager
~~~

**Вывод терминала**

~~~text
ssh-user@127.0.0.1's password:
ssh: ssh-user@127.0.0.1: Permission denied (publickey,password).
дек 12 12:53:38 student-08 sshd[5448]: Accepted password for ssh-user from 127.0.0.1 port 48778 ssh2
дек 12 12:53:38 student-08 sshd[5448]: pam_tcb(sshd:session): Session opened for ssh-user by (uid=0)
дек 12 12:53:38 student-08 sshd[5448]: pam_tcb(sshd:session): Session closed for ssh-user
дек 12 12:53:38 student-08 sshd[5465]: Received disconnect from 127.0.0.1 port 48778:11: disconnected by user
дек 12 12:53:38 student-08 sshd[5465]: Disconnected from user ssh-user 127.0.0.1 port 48778
дек 12 12:53:53 student-08 systemd[1]: Stopping sshd-lab08.service - [systemd-run] /usr/sbin/sshd -D -e -f /etc/sshd-lab08.conf...
дек 12 12:53:53 student-08 sshd[5428]: Received signal 15; terminating.
дек 12 12:53:53 student-08 systemd[1]: sshd-lab08.service: Deactivated successfully.
дек 12 12:53:53 student-08 systemd[1]: Stopped sshd-lab08.service - [systemd-run] /usr/sbin/sshd -D -e -f /etc/sshd-lab08.conf.
дек 12 12:53:53 student-08 systemd[1]: Started sshd-lab08.service - [systemd-run] /usr/sbin/sshd -D -e -f /etc/sshd-lab08.conf.
дек 12 12:53:53 student-08 sshd[5490]: Server listening on 127.0.0.1 port 2222.
дек 12 12:53:54 student-08 sshd[5496]: User ssh-user from 127.0.0.1 not allowed because listed in DenyUsers
дек 12 12:54:01 student-08 sshd[5496]: pam_tcb(sshd:auth): Authentication failed for UNKNOWN USER from (uid=0)
дек 12 12:54:04 student-08 sshd[5496]: Failed password for UNKNOWN USER from 127.0.0.1 port 58716 ssh2
дек 12 12:54:04 student-08 sshd[5496]: Connection closed by UNKNOWN USER 127.0.0.1 port 58716 [preauth]
~~~

**Пояснение**

До изменения настроек сервер принял пароль **ssh-user** и открыл сеанс в **12:53:38**. После перезапуска тот же пользователь получил **Permission denied**. Строка журнала **not allowed because listed in DenyUsers** прямо указывает на причину отказа.

### 11. Назначение known_hosts

**Пояснение**

Клиент хранит в **known_hosts** публичные ключи хостов, с которыми устанавливал доверенное соединение. При следующем входе SSH сверяет предъявленный ключ с сохранённым. Предупреждение о несовпадении требует повторной проверки ключа хоста, например после его плановой замены. Список ключей, которыми пользователи подтверждают право входа, хранится на сервере в **authorized_keys**.

### 12. Ключ хоста в known_hosts

**Команды**

~~~bash
ssh-keygen -F 192.168.6.108
ssh-keygen -lF 192.168.6.108
~~~

**Вывод терминала**

~~~text
# Host 192.168.6.108 found: line 5
192.168.6.108 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMAUQrcHyHxqxxjqR75To6vpTpxcgfYFfwWXfKvFA7jx
# Host 192.168.6.108 found: line 5
192.168.6.108 ED25519 SHA256:K2YXC7n2qGYxoEaJlWwzQs63IBG7oNaBj6WgwbONzoE
~~~

**Поиск записи учебного экземпляра**

~~~bash
ssh-keygen -F '[127.0.0.1]:2222'
ssh-keygen -lF '[127.0.0.1]:2222'
~~~

**Результат**

~~~text
[student@student-08 ~]$ ssh-keygen -F '[127.0.0.1]:2222'
# Host [127.0.0.1]:2222 found: line 1
[127.0.0.1]:2222 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMAUQrcHyHxqxxjqR75To6vpTpxcgfYFfwWXfKvFA7jx
# Host [127.0.0.1]:2222 found: line 1
[127.0.0.1]:2222 ED25519 SHA256:K2YXC7n2qGYxoEaJlWwzQs63IBG7oNaBj6WgwbONzoE
~~~

**Пояснение**

Команды выполнены из сессии **student@student-08**. Первая нашла в клиентском **known_hosts** запись для адреса выделенной ВМ **192.168.6.108**. Вторая показала отпечаток ключа **Ed25519**. Он совпал с отпечатком ключа хоста из пункта 6. У учебного экземпляра на порту **2222** есть своя запись **[127.0.0.1]:2222** с тем же ключом.

### 13. Проверка конфигурации до перезапуска

**Команды**

~~~bash
sudo /usr/sbin/sshd -t -f "$lab" &&
  echo 'Конфигурация проверена, ошибок нет' &&
  sudo systemctl restart sshd-lab08 &&
  sudo systemctl is-active sshd-lab08
~~~

**Вывод терминала**

~~~text
Конфигурация проверена, ошибок нет
active
~~~

**Пояснение**

При добавлении **DenyUsers** я проверил файл **/etc/sshd-lab08.conf** командой **sshd -t**. При успешной проверке **sshd -t** завершается без текста, поэтому сообщение об успехе вывела команда **echo**. Связка **&&** разрешила выполнить перезапуск только после успешной проверки. Строка **active** подтвердила состояние службы после перезапуска.

### Итог

Я подтвердил подключение к ВМ на **22/tcp** и нашёл её публичный ключ в **known_hosts**. На учебном экземпляре **sshd** проверил временный вход **root** по ключу и возврат запрета, установил лимит в три попытки и подтвердил действие **DenyUsers** для **ssh-user**.
