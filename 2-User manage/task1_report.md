# Брандт Егор, 241 группа

# Управление пользователями

1. Создать `user1` с оболочкой Bash и `user2` с оболочкой sh. Задать обоим пароли.
2. Создать группу `labusers`. Добавить в неё обоих пользователей, а `user1` также добавить в группу администраторов.
3. Объяснить, что такое права доступа, и показать права на файлы в домашнем каталоге.
4. Создать файл, который все могут читать, а менять может только владелец. Временно дать права `777`, объяснить, почему они избыточны, и вернуть нужные права.
5. Назвать встроенную учётную запись администратора.
6. Показать, как выполнить одну команду с административными правами.
7. Привести пример ограничения для суперпользователя, которое не связано с обычными правами файла.
8. Удалить `user2` и подтвердить, что его домашний каталог сохранился.
9. Показать, как меняются владелец и группа файла.
10. Показать UID, основной GID и дополнительные группы `user1`.

## Критерии приёмки

- Команды создания `user1`, `user2` и `labusers`.
- Вывод, подтверждающий оболочки пользователей.
- Вывод `id` с UID, GID и группами.
- Команды настройки прав и вывод для `644`, `777` и возврата к `644`.
- Команда смены владельца и группы файла.
- Подтверждение удаления `user2` и сохранения домашнего каталога.
- Пояснение прав `r`, `w` и `x` для файла и каталога.

# Отчёт по практической работе «Управление пользователями»

## 1. Создание пользователей и установка паролей

### Учётные записи и оболочки

**Команды**

```bash
sudo useradd -m -s /bin/bash user1
sudo useradd -m -s /bin/sh user2
getent passwd user1 user2
```

**Результат**

```text
[student@student-08 ~]$ sudo useradd -m -s /bin/bash user1
useradd: пользователь «user1» уже существует
[student@student-08 ~]$ sudo useradd -m -s /bin/sh user2
useradd: warning: the home directory /home/user2 already exists.
useradd: Not copying any file from skel directory into it.
Создание почтового ящика: Файл существует
[student@student-08 ~]$ getent passwd user1 user2
user1:x:1001:1002::/home/user1:/bin/bash
user2:x:1002:1005::/home/user2:/bin/sh
```

**Пояснение**

user1 уже существовал после предыдущего прогона. Для user2 команда нашла прежний домашний каталог и не копировала туда файлы шаблона. Вывод getent подтвердил обе записи. У user1 указана оболочка /bin/bash, у user2 указана /bin/sh. Повторная попытка создания user2 с другим каталогом была отклонена, поскольку запись уже существовала.

### Установка паролей

**Команды**

```bash
sudo passwd user1
sudo passwd user2
```

**Результат**

```text
[student@student-08 ~]$ sudo passwd user1
Weak password: too short.
Re-type new password:
passwd: all authentication tokens updated successfully.
[student@student-08 ~]$ sudo passwd user2
Weak password: too short.
Re-type new password:
passwd: all authentication tokens updated successfully.
```

**Пояснение**

Сообщение об успешном обновлении появилось для обоих пользователей. Система предупредила о коротких паролях, но приняла их.

## 2. Группа labusers и членство

**Команды**

```bash
sudo groupadd labusers
sudo usermod -aG wheel,labusers user1
sudo usermod -aG labusers user2
getent group wheel labusers
id user1
id user2
```

**Результат**

```text
[student@student-08 ~]$ sudo groupadd labusers
groupadd: группа «labusers» уже существует
[student@student-08 ~]$ sudo usermod -aG wheel,labusers user1
[student@student-08 ~]$ sudo usermod -aG labusers user2
[student@student-08 ~]$ getent group wheel labusers
wheel:x:10:root,student,user1
labusers:x:1004:user1,user2
[student@student-08 ~]$ id user1
uid=1001(user1) gid=1002(user1) группы=1002(user1),10(wheel),1004(labusers)
[student@student-08 ~]$ id user2
uid=1002(user2) gid=1005(user2) группы=1005(user2),1004(labusers)
```

**Пояснение**

Группа labusers уже существовала. После проверки в неё входили оба пользователя. user1 также включён в wheel. Ключ -aG добавляет группы к существующим.

## 3. Права доступа в домашнем каталоге

**Команды**

```bash
home1=$(getent passwd user1 | cut -d: -f6)
sudo ls -la -- "${home1:?}"
```

**Результат**

```text
[student@student-08 ~]$ home1=$(getent passwd user1 | cut -d: -f6)
[student@student-08 ~]$ sudo ls -la -- "${home1:?}"
итого 56
drwx------ 8 user1 user1 4096 дек 10 12:48 .
drwxr-xr-x 5 root  root  4096 дек 10 12:48 ..
-rw------- 1 user1 user1  217 июл 26  2021 .bash_logout
-rw------- 1 user1 user1  259 июл 26  2021 .bash_profile
-rw------- 1 user1 user1  188 июл 26  2021 .bashrc
drwx------ 2 user1 user1 4096 июл 26  2021 .cache
drwx------ 2 user1 user1 4096 июл 26  2021 .config
drwx------ 3 user1 user1 4096 окт  7  2025 .local
-rw------- 1 user1 user1   17 июл 26  2021 .lpoptions
drwx------ 3 user1 user1 4096 окт  7  2025 .mutt
-rw------- 1 user1 user1  121 июл 26  2021 .rpmmacros
drwx------ 2 user1 user1 4096 окт  7  2025 .ssh
-rwx------ 1 user1 user1  319 июл 26  2021 .xprofile
drwx------ 2 user1 user1 4096 июл 26  2021 .xsession.d
```

**Пояснение**

У домашнего каталога права 700. Полный доступ есть у владельца, поэтому для просмотра от имени student я использовал sudo.

### Что означают права r, w и x

Права доступа задают, что могут делать с файлом или каталогом его владелец, участники группы и остальные пользователи.

| Право | Для файла | Для каталога |
| --- | --- | --- |
| r | Читать содержимое | Читать список имён |
| w | Менять содержимое | Вместе с x создавать, удалять и переименовывать записи |
| x | Запускать файл | Проходить в каталог и обращаться к записям по имени |

## 4. Настройка прав на обычный файл

**Команды**

```bash
demo_dir=$(mktemp -d /tmp/user-manage.XXXXXXXX)
demo_file="$demo_dir/perm_demo.txt"
chmod 755 "$demo_dir"
printf '%s\n' 'Проверка прав доступа' > "$demo_file"
chmod 644 "$demo_file"
stat -c '%a %A %U:%G %n' "$demo_file"
chmod 777 "$demo_file"
stat -c '%a %A %U:%G %n' "$demo_file"
chmod 644 "$demo_file"
stat -c '%a %A %U:%G %n' "$demo_file"
```

**Результат**

```text
[student@student-08 ~]$ demo_dir=$(mktemp -d /tmp/user-manage.XXXXXXXX)
[student@student-08 ~]$ demo_file="$demo_dir/perm_demo.txt"
[student@student-08 ~]$ chmod 755 "$demo_dir"
[student@student-08 ~]$ printf '%s\n' 'Проверка прав доступа' > "$demo_file"
[student@student-08 ~]$ chmod 644 "$demo_file"
[student@student-08 ~]$ stat -c '%a %A %U:%G %n' "$demo_file"
644 -rw-r--r-- student:student /tmp/user-manage.HXhDPdlN/perm_demo.txt
[student@student-08 ~]$ chmod 777 "$demo_file"
[student@student-08 ~]$ stat -c '%a %A %U:%G %n' "$demo_file"
777 -rwxrwxrwx student:student /tmp/user-manage.HXhDPdlN/perm_demo.txt
[student@student-08 ~]$ chmod 644 "$demo_file"
[student@student-08 ~]$ stat -c '%a %A %U:%G %n' "$demo_file"
644 -rw-r--r-- student:student /tmp/user-manage.HXhDPdlN/perm_demo.txt
```

**Пояснение**

С правами 644 любой может прочитать файл, а изменить его может владелец. Права 777 временно дали всем возможность менять и запускать файл. Текстовому файлу это не нужно, поэтому я вернул 644.

## 5. Встроенная учётная запись администратора

**Команды**

```bash
id root
```

**Результат**

```text
[student@student-08 ~]$ id root
uid=0(root) gid=0(root) группы=0(root),1(bin),2(daemon),3(sys),4(adm),6(disk),10(wheel),19(proc)
```

**Пояснение**

Встроенная учётная запись администратора называется `root`. Команда `id root` показала её UID 0.

## 6. Одна команда с административными правами

**Команды**

```bash
whoami
sudo whoami
```

**Результат**

```text
[student@student-08 ~]$ whoami
student
[student@student-08 ~]$ sudo whoami
root
```

**Пояснение**

Обычная команда `whoami` показала `student`. Через `sudo` та же команда выполнилась от имени `root`.

## 7. Ограничение для суперпользователя

**Команды**

```bash
locked_dir=$(mktemp -d "$HOME/locked-demo.XXXXXXXX")
locked_file="$locked_dir/test.txt"
touch "$locked_file"
sudo chattr +i "$locked_file" &&
  lsattr "$locked_file" &&
  sudo rm -- "$locked_file"
sudo chattr -i "$locked_file"
rm -- "$locked_file"
rmdir -- "$locked_dir"
```

**Результат**

```text
[student@student-08 ~]$ locked_dir=$(mktemp -d "$HOME/locked-demo.XXXXXXXX")
[student@student-08 ~]$ locked_file="$locked_dir/test.txt"
[student@student-08 ~]$ touch "$locked_file"
[student@student-08 ~]$ sudo chattr +i "$locked_file" &&
>   lsattr "$locked_file" &&
>   sudo rm -- "$locked_file"
----i---------e------- /home/student/locked-demo.zi3aAErD/test.txt
rm: невозможно удалить '/home/student/locked-demo.zi3aAErD/test.txt': Операция не позволена
[student@student-08 ~]$ sudo chattr -i "$locked_file"
[student@student-08 ~]$ rm -- "$locked_file"
rm: удалить пустой обычный файл '/home/student/locked-demo.zi3aAErD/test.txt'? y
[student@student-08 ~]$ rmdir -- "$locked_dir"
```

**Пояснение**

Флаг i сделал файл неизменяемым. Даже команда через sudo получила отказ при удалении. После снятия флага файл удалось удалить.

## 8. Удаление user2 с сохранением домашнего каталога

**Команды**

```bash
home2=$(getent passwd user2 | cut -d: -f6)
sudo userdel user2
id user2
getent passwd user2
sudo ls -ld -- "${home2:?}"
getent group labusers
```

**Результат**

```text
[student@student-08 ~]$ home2=$(getent passwd user2 | cut -d: -f6)
[student@student-08 ~]$ sudo userdel user2
[student@student-08 ~]$ id user2
id: «user2»: такого пользователя нет
[student@student-08 ~]$ getent passwd user2
[student@student-08 ~]$ sudo ls -ld -- "${home2:?}"
drwx------ 8 1002 1003 4096 дек 10 12:48 /home/user2
[student@student-08 ~]$ getent group labusers
labusers:x:1004:user1
```

**Пояснение**

userdel без ключа -r удалил запись user2. Команда id подтвердила удаление, а ls показала, что /home/user2 сохранился. Числа 1002 и 1003 в выводе ls относятся к владельцу и группе сохранившегося каталога.

## 9. Смена владельца и группы файла

**Команды**

```bash
stat -c '%a %A %U:%G %n' "$demo_file"
sudo chown user1:labusers "$demo_file"
stat -c '%a %A %U:%G %n' "$demo_file"
```

**Результат**

```text
[student@student-08 ~]$ stat -c '%a %A %U:%G %n' "$demo_file"
644 -rw-r--r-- student:student /tmp/user-manage.HXhDPdlN/perm_demo.txt
[student@student-08 ~]$ sudo chown user1:labusers "$demo_file"
[student@student-08 ~]$ stat -c '%a %A %U:%G %n' "$demo_file"
644 -rw-r--r-- user1:labusers /tmp/user-manage.HXhDPdlN/perm_demo.txt
```

**Пояснение**

chown меняет владельца и группу. Владельцем файла стал user1, группой стала labusers. Права 644 сохранились.

### Удаление временного файла

**Команды**

```bash
rm -- "${demo_file:?}"
rmdir -- "${demo_dir:?}"
```

**Результат**

```text
[student@student-08 ~]$ rm -- "${demo_file:?}"
rm: удалить защищённый от записи обычный файл '/tmp/user-manage.HXhDPdlN/perm_demo.txt'? yes
[student@student-08 ~]$ rmdir -- "${demo_dir:?}"
```

**Пояснение**

rm запросила подтверждение, поскольку после chown файл был защищён от записи для student.

## 10. UID, GID и группы user1

**Команды**

```bash
id user1
groups user1
getent passwd user1
```

**Результат**

```text
[student@student-08 ~]$ id user1
uid=1001(user1) gid=1002(user1) группы=1002(user1),10(wheel),1004(labusers)
[student@student-08 ~]$ groups user1
user1 : user1 wheel labusers
[student@student-08 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/bin/bash
```

**Пояснение**

UID пользователя равен 1001, основной GID равен 1002. Дополнительные группы wheel и labusers имеют GID 10 и 1004.
