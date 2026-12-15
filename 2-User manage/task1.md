# управление пользователями

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/2-User%20manage/task1.md)

## 1. как создать user1 и user2 с разными оболочками?

В `useradd` ключ `-m` создаёт домашний каталог, а `-s` задаёт оболочку для входа. Для `user1` выбрал `/bin/bash`, который поддерживает расширения Bash, например массивы. Для `user2` выбрал `/bin/sh`, стандартный путь к оболочке для команд и скриптов POSIX. В Debian по этому пути обычно запускается Dash.

Ключ `-S` команды `passwd` выводит состояние пароля. Буква `P` во втором поле вывода означает, что у учётной записи есть установленный и незаблокированный пароль.

Команда `getent passwd user1 user2 root` ищет указанные учётные записи в системной базе `passwd` через источники, заданные в `/etc/nsswitch.conf`, например локальный файл `/etc/passwd`. Поля разделены двоеточиями. В последнем поле указан путь к оболочке для входа.

```bash
useradd -m -s /bin/bash user1
useradd -m -s /bin/sh user2
passwd -S user1
```

```text
user1 P 2026-12-06 0 99999 7 -1
```

```bash
passwd -S user2
```

```text
user2 P 2026-12-06 0 99999 7 -1
```

```bash
getent passwd user1 user2 root
```

```text
user1:x:1001:1001::/home/user1:/bin/bash
user2:x:1002:1002::/home/user2:/bin/sh
root:x:0:0:root:/root:/bin/bash
```

## 2. как создать группу и добавить в неё пользователей?

`groupadd` создал группу `labusers`. В `usermod -aG` ключ `-G` задаёт список дополнительных групп, а `-a` добавляет их к прежним. `getent group labusers` показал обоих участников. Для `user1` дополнительно указал группу `sudo`.

```bash
groupadd labusers
usermod -aG sudo,labusers user1
usermod -aG labusers user2
getent group labusers
```

```text
labusers:x:1003:user1,user2
```

```bash
id user2
```

```text
uid=1002(user2) gid=1002(user2) groups=1002(user2),1003(labusers)
```

## 3. что означают права и как посмотреть их в домашнем каталоге?

Для файла `r` — чтение, `w` — запись, `x` — запуск. Для каталога это список имён, изменение записей и проход к объекту. `runuser` запускает команду от указанной учётной записи.

```bash
runuser -u user1 -- touch /home/user1/lab-notes.txt
ls -la /home/user1
```

```text
total 20
drwx------ 2 user1 user1 4096 Dec  6 14:44 .
drwxr-xr-x 5 root  root  4096 Dec  6 14:44 ..
-rw-r--r-- 1 user1 user1  220 Jul 12 16:58 .bash_logout
-rw-r--r-- 1 user1 user1 3526 Jul 12 16:58 .bashrc
-rw-r--r-- 1 user1 user1  807 Jul 12 16:58 .profile
-rw-r--r-- 1 user1 user1    0 Dec  6 14:44 lab-notes.txt
```

## 4. как выдать всем право чтения и оставить запись владельцу?

Цифры режима задают права владельца, группы и остальных. Каждая цифра складывается из `4` (чтение), `2` (запись) и `1` (выполнение или проход). У файла с режимом `644` владелец может читать и писать, остальные могут читать. Режим `777` временно дал все три права всем. У домашнего каталога режим `711` разрешил `nobody` пройти к файлу по известному пути. Право на запись определялось режимом файла `644`, поэтому попытка записи завершилась отказом.

```bash
chmod 644 /home/user1/lab-notes.txt
stat -c '%A %a %U:%G' /home/user1/lab-notes.txt
```

```text
-rw-r--r-- 644 user1:user1
```

```bash
chmod 777 /home/user1/lab-notes.txt
stat -c '%A %a %U:%G' /home/user1/lab-notes.txt
```

```text
-rwxrwxrwx 777 user1:user1
```

```bash
chmod 644 /home/user1/lab-notes.txt
stat -c '%A %a %U:%G' /home/user1/lab-notes.txt
```

```text
-rw-r--r-- 644 user1:user1
```

```bash
chmod 711 /home/user1
```

```bash
stat -c '%A %a %U:%G' /home/user1/lab-notes.txt
```

```text
-rw-r--r-- 644 user1:labusers
```

```bash
runuser -u nobody -- cat /home/user1/lab-notes.txt
```

```text
owner can write
```

```bash
runuser -u nobody -- sh -c 'echo test >> /home/user1/lab-notes.txt'
```

```text
sh: 1: cannot create /home/user1/lab-notes.txt: Permission denied
exit=2
```

## 5. как называется встроенная учётная запись администратора?

`root` с UID 0.

## 6. как выполнить одну команду с правами администратора?

Например, `sudo id -u`. Команда `sudo -l -U user1` показывает, что разрешено этому пользователю.

```bash
sudo -l -U user1
```

```text
Matching Defaults entries for user1 on aos-debian13:
    env_reset, mail_badpass, secure_path=/usr/local/sbin\:/usr/local/bin\:/usr/sbin\:/usr/bin\:/sbin\:/bin, use_pty

User user1 may run the following commands on aos-debian13:
    (ALL : ALL) ALL
```

## 7. какие ограничения действуют даже для root?

Обычная запись на файловую систему, смонтированную только для чтения, запрещена и для root.

## 8. как удалить user2 и сохранить домашний каталог?

Удалил учётную запись без `-r`. Домашний каталог сохранился.

```bash
userdel user2
getent passwd user2
```

```text
exit=2
```

```bash
ls -ld /home/user2
```

```text
drwx------ 2 1002 1002 4096 Dec  6 14:44 /home/user2
```

## 9. как сменить владельца и группу файла?

В `chown root:labusers` указал нового владельца и группу.

```bash
chown root:labusers /home/user1/lab-notes.txt
```

```bash
stat -c '%A %a %U:%G' /home/user1/lab-notes.txt
```

```text
-rw-r--r-- 644 root:labusers
```

## 10. какие UID, GID и группы у user1?

Команда `id user1` показала UID пользователя и GID его основной группы. Здесь оба идентификатора равны `1001`. Поле `groups` содержит основную группу `user1` и дополнительные группы `sudo` и `labusers`.

```bash
id user1
```

```text
uid=1001(user1) gid=1001(user1) groups=1001(user1),27(sudo),1003(labusers)
```
