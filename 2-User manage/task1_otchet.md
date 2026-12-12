# Рассохацкий Вадим 241 группа

# Управление пользователями

1) Добавьте пользователей `user1` и `user2`:
   1.1) `user1` — оболочка bash;
   1.2) `user2` — оболочка sh;
   1.3) установите им пароли.

2) Создайте отдельную группу `labusers`.
   2.1) Добавьте `user1` в группу администраторов системы.
   2.2) Добавьте `user1` и `user2` в группу `labusers`.

3) Что такое права доступа? Выведите права доступа на файлы в домашней директории одного из пользователей.

4) Создайте файл, доступный на чтение всем пользователям, а на запись только владельцу.
   4.1) Временно выставьте права `777`.
   4.2) Объясните, почему такая настройка обычно избыточна.
   4.3) Верните минимально необходимые права.

5) Как называется встроенная учётная запись администратора в Linux?

6) Как выполнить одну команду с административными правами?

7) Есть ли у суперпользователя абсолютная возможность выполнить любую операцию? Приведите пример ограничения, существующего не из-за обычных файловых прав.

8) Удалите пользователя `user2`, сохранив его домашний каталог. Затем покажите, что пользователь действительно удалён.

9) Как изменить владельца и группу файла или каталога? Измените владельца созданного в пункте 4 файла.

10) Покажите UID, основной GID и дополнительные группы `user1`.


# Отчёт по практической работе: Управление пользователями

---

## 1. Добавление пользователей `user1` и `user2`

Сначала проверим, что пользователей и группы ещё нет, и посмотрим, какие оболочки доступны и как называется группа администраторов.

**Команды:**

```bash
whoami
grep -E '^(NAME|VERSION)=' /etc/os-release
getent passwd user1 user2
getent group labusers sudo wheel
cat /etc/shells
```

**Результат:**

```text
[student@student-25 ~]$ whoami
student
[student@student-25 ~]$ grep -E '^(NAME|VERSION)=' /etc/os-release
NAME="ALT Linux"
VERSION="20250612"
[student@student-25 ~]$ getent passwd user1 user2
[student@student-25 ~]$ getent group labusers sudo wheel
wheel:x:10:root,student
[student@student-25 ~]$ cat /etc/shells
/bin/sh
/usr/bin/sh
/bin/bash
/usr/bin/bash
/bin/ash
/usr/bin/ash
/bin/bsh
/usr/bin/bsh
/bin/csh
/usr/bin/csh
/bin/tcsh
/usr/bin/tcsh
/bin/ksh
/usr/bin/ksh
/bin/zsh
/usr/bin/zsh
/bin/xonsh
/usr/bin/xonsh

```

**Пояснение:** `getent passwd user1 user2` и `getent group labusers` ничего не вывели, значит, таких пользователей и группы ещё нет. Из групп администраторов существует только `wheel` (группы `sudo` в этой системе нет), поэтому в пункте 2 используем её.

### 1.1–1.2. Создание пользователей и проверка оболочек

**Команды:**

```bash
sudo useradd -m -s /bin/bash user1
sudo useradd -m -s /bin/sh user2
grep -E '^(user1|user2):' /etc/passwd
```

**Результат:**

```text
[student@student-25 ~]$ sudo useradd -m -s /bin/bash user1
[student@student-25 ~]$ sudo useradd -m -s /bin/sh user2
[student@student-25 ~]$ grep -E '^(user1|user2):' /etc/passwd
user1:x:1001:1002::/home/user1:/bin/bash
user2:x:1002:1003::/home/user2:/bin/sh
```

**Пояснение:** ключ `-m` создаёт домашний каталог, `-s` задаёт оболочку. В последнем поле строк `/etc/passwd` видно оболочку: `/bin/bash` у `user1` и `/bin/sh` у `user2`.

### 1.3. Установка паролей

**Команды:**

```bash
sudo passwd user1
sudo passwd user2
```

**Результат:**

```text
[student@student-25 ~]$ sudo passwd user1
passwd: updating all authentication tokens for user user1.
Enter new password:
Weak password: not enough different characters or classes for this length.
Re-type new password:
passwd: all authentication tokens updated successfully.

[student@student-25 ~]$ sudo passwd user2
passwd: updating all authentication tokens for user user2.
Enter new password:
Weak password: not enough different characters or classes for this length.
Re-type new password:
passwd: all authentication tokens updated successfully.
```

**Пояснение:** при вводе пароль не отображается. Система проверяет его сложность и предупреждает о слабых паролях. Оба пароля успешно установлены.

---

## 2. Группа `labusers` и членство в группах

**Команды:**

```bash
sudo groupadd labusers
sudo usermod -aG wheel user1
sudo usermod -aG labusers user1
sudo usermod -aG labusers user2
getent group wheel labusers
```

**Результат:**

```text
[student@student-25 ~]$ sudo groupadd labusers
[student@student-25 ~]$ sudo usermod -aG wheel user1
[student@student-25 ~]$ sudo usermod -aG labusers user1
[student@student-25 ~]$ sudo usermod -aG labusers user2
[student@student-25 ~]$ getent group wheel labusers
wheel:x:10:root,student,user1
labusers:x:1004:user1,user2
```

**Пояснение:** группа `labusers` создана. Пользователь `user1` добавлен в группу администраторов `wheel` (п. 2.1), а `user1` и `user2` в `labusers` (п. 2.2). Ключ `-aG` дописывает группу к уже имеющимся, а не заменяет их.

---

## 3. Права доступа

**Что такое права доступа.** Это набор правил, которые определяют, что можно делать с файлом или каталогом: читать (`r`), изменять (`w`) и выполнять (`x`). Права задаются отдельно для трёх категорий: владельца, группы владельца и всех остальных.

**Команды:**

```bash
sudo ls -la /home/user1
```

**Результат:**

```text
[student@student-25 ~]$ sudo ls -la /home/user1
итого 56
drwx------ 8 user1 user1 4096 ноя 27 17:23 .
drwxr-xr-x 5 root  root  4096 ноя 27 17:23 ..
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

**Пояснение:** первый столбец показывает тип и права. Домашний каталог `user1` имеет права `drwx------` (700): `d` означает каталог, а полный доступ есть только у владельца. Файлы имеют права `-rw-------` (600), а `.xprofile` исполняемый (`-rwx------`, 700). Владелец и группа у всех объектов `user1`. Для остальных пользователей, в том числе для `student`, доступа нет, поэтому просматривать этот каталог пришлось через `sudo`.

---

## 4. Файл с правами: читать всем, писать только владельцу

Домашний каталог `user1` закрыт для посторонних, поэтому файл создаём в `/tmp`, куда есть доступ у всех.

**Команды:**

```bash
echo "Проверка прав доступа" > /tmp/perm_demo.txt
ls -l /tmp/perm_demo.txt
chmod 644 /tmp/perm_demo.txt
ls -l /tmp/perm_demo.txt
```

**Результат:**

```text
[student@student-25 ~]$ echo "Проверка прав доступа" > /tmp/perm_demo.txt
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
-rw-r--r-- 1 student student 41 ноя 27 17:27 /tmp/perm_demo.txt
[student@student-25 ~]$ chmod 644 /tmp/perm_demo.txt
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
-rw-r--r-- 1 student student 41 ноя 27 17:27 /tmp/perm_demo.txt
```

**Пояснение:** права `644` (`rw-r--r--`) значат: владелец читает и пишет, группа и остальные только читают. Права файла до `chmod` уже были `644`, потому что при создании файла к максимальным правам `666` применяется маска `umask` (`022`), поэтому `chmod 644` вывод не изменил.

### 4.1. Временная установка прав 777

**Команды:**

```bash
chmod 777 /tmp/perm_demo.txt
ls -l /tmp/perm_demo.txt
```

**Результат:**

```text
[student@student-25 ~]$ chmod 777 /tmp/perm_demo.txt
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
-rwxrwxrwx 1 student student 41 ноя 27 17:27 /tmp/perm_demo.txt
```

### 4.2. Почему 777 обычно избыточна

Права `777` дают всем пользователям системы право читать, изменять и выполнять файл. Запись для группы и остальных позволяет постороннему испортить содержимое, а право выполнения обычному текстовому файлу не нужно. Это противоречит принципу наименьших привилегий: каждому нужно давать только те права, без которых не обойтись.

### 4.3. Возврат минимально необходимых прав

**Команды:**

```bash
chmod 644 /tmp/perm_demo.txt
ls -l /tmp/perm_demo.txt
```

**Результат:**

```text
[student@student-25 ~]$ chmod 644 /tmp/perm_demo.txt
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
-rw-r--r-- 1 student student 41 ноя 27 17:27 /tmp/perm_demo.txt
```

**Состояние прав файла:**

| Этап | Права |
|------|-------|
| До изменения | `644` (`-rw-r--r--`) |
| При временной установке 777 | `777` (`-rwxrwxrwx`) |
| После возврата к 644 | `644` (`-rw-r--r--`) |

---

## 5. Встроенная учётная запись администратора

Встроенная учётная запись администратора называется **root** (суперпользователь), её UID равен 0.

**Команды:**

```bash
id root
```

**Результат:**

```text
[student@student-25 ~]$ id root
uid=0(root) gid=0(root) группы=0(root),1(bin),2(daemon),3(sys),4(adm),6(disk),10(wheel),19(proc)
```

`UID 0` в выводе `id root` подтверждает, что это суперпользователь

---

## 6. Выполнение одной команды с административными правами

Для этого используется `sudo`: команда выполняется от имени `root`, а остальная сессия остаётся у обычного пользователя.

**Команды:**

```bash
sudo whoami
whoami
```

**Результат:**

```text
[student@student-25 ~]$ sudo whoami
root
[student@student-25 ~]$ whoami
student

```

**Пояснение:** `sudo whoami` вернула `root`, а следующая `whoami` снова показала вашего пользователя. Права повышены только на одну команду.

---

## 7. Возможности суперпользователя

Нет, у `root` нет безусловной возможности сделать что угодно. Пример ограничения, которое не связано с обычными правами `rwx`, это атрибут неизменяемости `i` (`chattr +i`): пока он стоит на файле, его нельзя удалить, переименовать или изменить, даже от имени `root`. Есть и другие примеры: системы мандатного доступа (SELinux, AppArmor) и файловые системы, смонтированные только для чтения.

**Команды:**

```bash
touch ~/locked_demo.txt
sudo chattr +i ~/locked_demo.txt
lsattr ~/locked_demo.txt
sudo rm -f ~/locked_demo.txt
sudo chattr -i ~/locked_demo.txt
sudo rm -f ~/locked_demo.txt
ls -l ~/locked_demo.txt
```

**Результат:**

```text
[student@student-25 ~]$ touch ~/locked_demo.txt
[student@student-25 ~]$ sudo chattr +i ~/locked_demo.txt
[student@student-25 ~]$ lsattr ~/locked_demo.txt
----i---------e------- /home/student/locked_demo.txt
[student@student-25 ~]$ sudo rm -f ~/locked_demo.txt
rm: невозможно удалить '/home/student/locked_demo.txt': Операция не позволена
[student@student-25 ~]$ sudo chattr -i ~/locked_demo.txt
[student@student-25 ~]$ sudo rm -f ~/locked_demo.txt
[student@student-25 ~]$ ls -l ~/locked_demo.txt
ls: невозможно получить доступ к '/home/student/locked_demo.txt': Нет такого файла или каталога
```

**Пояснение:** `lsattr` показывает флаг `i` (неизменяемый). При установленном атрибуте удаление завершилось ошибкой `Операция не позволена`, хотя команда выполнялась от `root`. После снятия атрибута (`chattr -i`) файл удалился, а последняя команда `ls` подтверждает, что его больше нет.

---

## 8. Удаление `user2` с сохранением домашнего каталога

Команда `userdel` без ключа `-r` удаляет учётную запись, но оставляет домашний каталог.

**Команды:**

```bash
sudo userdel user2
id user2
getent passwd user2
ls -ld /home/user2
getent group labusers
```

**Результат:**

```text
[student@student-25 ~]$ sudo userdel user2
[student@student-25 ~]$ id user2
id: «user2»: такого пользователя нет
[student@student-25 ~]$ getent passwd user2
[student@student-25 ~]$ ls -ld /home/user2
drwx------ 8 1002 1003 4096 ноя 27 17:23 /home/user2
[student@student-25 ~]$ getent group labusers
labusers:x:1004:user1
```

**Пояснение:** `id` сообщает, что такого пользователя нет, а `getent passwd` ничего не выводит, значит, учётная запись удалена. Из группы `labusers` он тоже пропал. Каталог `/home/user2` остался, но владелец и группа показаны числами, потому что имён с такими идентификаторами в системе больше нет.

---

## 9. Изменение владельца и группы файла

Владельца и группу меняет команда `chown владелец:группа объект`, выполнять её нужно от `root`. Для каталога вместе с содержимым добавляют ключ `-R`.

**Команды:**

```bash
ls -l /tmp/perm_demo.txt
sudo chown user1:labusers /tmp/perm_demo.txt
ls -l /tmp/perm_demo.txt
```

**Результат:**

```text
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
-rw-r--r-- 1 student student 41 ноя 27 17:27 /tmp/perm_demo.txt
[student@student-25 ~]$ sudo chown user1:labusers /tmp/perm_demo.txt
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
-rw-r--r-- 1 user1 labusers 41 ноя 27 17:27 /tmp/perm_demo.txt
```

**Пояснение:** владелец файла сменился на `user1`, группа на `labusers`, а права доступа остались прежними.


Только группу можно сменить командой chgrp, а только владельца командой chown user1 файл

---

## 10. UID, основной GID и дополнительные группы `user1`

**Команды:**

```bash
id user1
groups user1
getent passwd user1
```

**Результат:**

```text
[student@student-25 ~]$ id user1
uid=1001(user1) gid=1002(user1) группы=1002(user1),10(wheel),1004(labusers)
[student@student-25 ~]$ groups user1
user1 : user1 wheel labusers
[student@student-25 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/bin/bash
```

**Пояснение:** в выводе `id` поле `uid` это идентификатор пользователя, `gid` его основная группа, а список после `группы=` включает дополнительные. У `user1`: UID `1001`, основной GID `1002` (группа `user1`), дополнительные группы `wheel` (GID 10) и `labusers` (GID 1004).

---

## Назначение прав `r`, `w`, `x`

**Для файлов:**

- `r` (read): чтение содержимого файла;
- `w` (write): изменение и перезапись содержимого;
- `x` (execute): запуск файла как программы или скрипта.

**Для каталогов:**

- `r` (read): просмотр списка файлов внутри каталога;
- `w` (write): создание, удаление и переименование файлов внутри каталога;
- `x` (execute): вход в каталог (`cd`) и доступ к файлам внутри по известным именам.

---

## Очистка

**Команды:**

```bash
sudo rm -f /tmp/perm_demo.txt
ls -l /tmp/perm_demo.txt
```

**Результат:**

```text
[student@student-25 ~]$ sudo rm -f /tmp/perm_demo.txt
[student@student-25 ~]$ ls -l /tmp/perm_demo.txt
ls: невозможно получить доступ к '/tmp/perm_demo.txt': Нет такого файла или каталога
```

**Пояснение:** тестовый файл удалён, `ls` сообщает, что его нет.

---

## Критерий приёмки

- команды создания `user1`, `user2` и группы `labusers`: пункты 1 и 2;
- вывод, подтверждающий оболочки пользователей: пункт 1.1–1.2 (`/etc/passwd`);
- вывод `id` для подтверждения UID, GID и групп: пункт 10;
- команда и результат настройки прав на созданный файл: пункт 4;
- состояние прав файла до и после возврата от `777` к минимально необходимым: пункт 4 (таблица);
- команда изменения владельца и группы файла: пункт 9;
- подтверждение удаления `user2`: пункт 8;
- краткое пояснение назначения `r`, `w`, `x` для файла и каталога: раздел «Назначение прав `r`, `w`, `x`».