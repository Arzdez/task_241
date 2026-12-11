# Каржавина Жанна 241 группа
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

## Критерий приёмки

В отчёте должны быть:
- команды создания `user1`, `user2` и группы `labusers`;
- вывод, подтверждающий оболочки пользователей;
- вывод `id` или аналогичный для подтверждения UID, GID и групп;
- команда и результат настройки прав на созданный файл;
- состояние прав файла до и после возврата от `777` к минимально необходимым;
- команда изменения владельца и группы файла;
- подтверждение удаления `user2`;
- краткое пояснение назначения `r`, `w`, `x` для файла и каталога.

# Отчёт по практической работе: Управление пользователями

## Теоретические вопросы (пункты 3, 4.2, 5, 6, 7)

* **Что такое права доступа и что означают `r`, `w`, `x`:**
  Права доступа определяют, какие действия разрешены владельцу файла, его группе и всем остальным пользователям.
  * Для **файла**: `r` (read) — чтение содержимого файла; `w` (write) — изменение и запись в файл; `x` (execute) — запуск файла как программы или скрипта.
  * Для **каталога (папки)**: `r` — просмотр списка файлов внутри папки; `w` — создание, переименовывание и удаление файлов внутри папки; `x` — разрешение войти в папку (`cd`) и обратиться к её содержимому.
* **Почему права `777` избыточны и опасны (пункт 4.2):**
  Права `777` (`rwxrwxrwx`) дают абсолютно любому пользователю в системе полный доступ: читать, изменять, удалять и запускать файл. Это нарушает безопасность — посторонний пользователь может подменить содержимое файла или внедрить туда вредоносный код.
* **Встроенная учётная запись администратора (пункт 5):**
  Суперпользователь (главный администратор) в Linux называется **`root`** (имеет идентификатор `UID = 0`).
* **Как выполнить одну команду с правами администратора (пункт 6):**
  Перед командой нужно дописать префикс **`sudo`** (например: `sudo useradd ...`). Система запросит пароль текущего пользователя и выполнит только эту одну команду с правами `root`.
* **Ограничения суперпользователя `root` (пункт 7):**
  Нет, `root` не всесилен. Даже суперпользователь не сможет изменить или удалить файл, если:
  1) файловая система или диск смонтированы в режиме **только для чтения** (`read-only`);
  2) действуют ограничения механизмов безопасности ядра, например SElinux, которые могут запрещать выполнение определенных операций даже суперпользователю;
  3) действуют ограничения модулей безопасности ядра (например, <TappableEntity>SELinux</TappableEntity>).

---

## Практика 1: Создание пользователей, групп и проверка UID/GID (пункты 1, 2, 10)

**Команды:**
```bash
sudo useradd -m -s /bin/bash user1
sudo useradd -m -s /bin/sh user2
echo "user1:1234" | sudo chpasswd
echo "user2:1234" | sudo chpasswd
sudo groupadd labusers
sudo usermod -aG wheel user1
sudo usermod -aG labusers user1
sudo usermod -aG labusers user2
grep -E "user1|user2" /etc/passwd
id user1
id user2
```

**Результат:**
```text
[student@student-15 ~]$ sudo useradd -m -s /bin/bash user1
[student@student-15 ~]$ sudo useradd -m -s /bin/sh user2
[student@student-15 ~]$ echo "user1:1234" | sudo chpasswd
[student@student-15 ~]$ echo "user2:1234" | sudo chpasswd
[student@student-15 ~]$ sudo groupadd labusers
[student@student-15 ~]$ sudo usermod -aG wheel user1
[student@student-15 ~]$ sudo usermod -aG labusers user1
[student@student-15 ~]$ sudo usermod -aG labusers user2
[student@student-15 ~]$ grep -E "user1|user2" /etc/passwd
user1:x:1001:1002::/home/user1:/bin/bash
user2:x:1002:1003::/home/user2:/bin/sh
[student@student-15 ~]$ id user1
uid=1001(user1) gid=1002(user1) groups=1002(user1),10(wheel),1004(labusers)
[student@student-15 ~]$ id user2
uid=1002(user2) gid=1003(user2) groups=1003(user2),1004(labusers)
```

**Пояснение:** Флаг `-m` при создании пользователя автоматически создаёт для него домашнюю папку, а `-s` задаёт командную оболочку (`bash` или `sh`). Команда `usermod -aG` добавляет пользователя в дополнительные группы (`wheel` — группа, используемая в некоторых дистрибутивах Linux для предоставления административных прав, `labusers` — созданная нами группа), не удаляя его из текущих. Файл `/etc/passwd` подтверждает назначенные оболочки, а команда `id` выводит UID, основной GID и все группы.

---

## Практика 2: Права доступа и смена владельца файла (пункты 3, 4, 9)

**Команды:**
```bash
sudo ls -la /home/user1
sudo touch /tmp/test_perm.txt
sudo chmod 644 /tmp/test_perm.txt
ls -l /tmp/test_perm.txt
sudo chmod 777 /tmp/test_perm.txt
ls -l /tmp/test_perm.txt
sudo chmod 644 /tmp/test_perm.txt
ls -l /tmp/test_perm.txt
sudo chown user1:labusers /tmp/test_perm.txt
ls -l /tmp/test_perm.txt
```

**Результат:**
```text
[student@student-15 ~]$ sudo ls -la /home/user1
total 56
drwx------ 8 user1 user1 4096 Dec  6 14:03 .
drwxr-xr-x 5 root  root  4096 Dec  6 14:04 ..
-rw------- 1 user1 user1  217 Jul 26  2021 .bash_logout
-rw------- 1 user1 user1  259 Jul 26  2021 .bash_profile
-rw------- 1 user1 user1  188 Jul 26  2021 .bashrc
drwx------ 2 user1 user1 4096 Jul 26  2021 .cache
drwx------ 2 user1 user1 4096 Jul 26  2021 .config
drwx------ 3 user1 user1 4096 Oct  7  2025 .local
-rw------- 1 user1 user1   17 Jul 26  2021 .lpoptions
drwx------ 3 user1 user1 4096 Oct  7  2025 .mutt
-rw------- 1 user1 user1  121 Jul 26  2021 .rpmmacros
drwx------ 2 user1 user1 4096 Oct  7  2025 .ssh
-rwx------ 1 user1 user1  319 Jul 26  2021 .xprofile
drwx------ 2 user1 user1 4096 Jul 26  2021 .xsession.d
[student@student-15 ~]$ sudo touch /tmp/test_perm.txt
[student@student-15 ~]$ sudo chmod 644 /tmp/test_perm.txt
[student@student-15 ~]$ ls -l /tmp/test_perm.txt
-rw-r--r-- 1 root root 0 Dec  6 14:07 /tmp/test_perm.txt
[student@student-15 ~]$ sudo chmod 777 /tmp/test_perm.txt
[student@student-15 ~]$ ls -l /tmp/test_perm.txt
-rwxrwxrwx 1 root root 0 Dec  6 14:07 /tmp/test_perm.txt
[student@student-15 ~]$ sudo chmod 644 /tmp/test_perm.txt
[student@student-15 ~]$ ls -l /tmp/test_perm.txt
-rw-r--r-- 1 root root 0 Dec  6 14:07 /tmp/test_perm.txt
[student@student-15 ~]$ sudo chown user1:labusers /tmp/test_perm.txt
[student@student-15 ~]$ ls -l /tmp/test_perm.txt
-rw-r--r-- 1 user1 labusers 0 Dec  6 14:07 /tmp/test_perm.txt
```

**Пояснение:** Команда `chmod 644` (`rw-r--r--`) даёт владельцу право на чтение и запись (`6 = 4+2`), а группе и остальным — только на чтение (`4`). После временного выставления `777` (`rwxrwxrwx`) мы вернули минимально необходимые права `644`. Команда `chown user1:labusers` сменила владельца файла на `user1`, а группу-владельца на `labusers`.

---

## Практика 3: Удаление пользователя `user2` с сохранением домашнего каталога (пункт 8)

**Команды:**
```bash
sudo userdel user2
id user2
ls -ld /home/user2
sudo userdel -r user1
sudo groupdel labusers
sudo rm -f /tmp/test_perm.txt
```

**Результат:**
```text
[student@student-15 ~]$ sudo userdel user2
[student@student-15 ~]$ id user2
id: ‘user2’: no such user
[student@student-15 ~]$ ls -ld /home/user2
drwx------ 8 1002 1003 4096 Dec  6 14:04 /home/user2
[student@student-15 ~]$ sudo userdel -r user1
[student@student-15 ~]$ sudo groupdel labusers
[student@student-15 ~]$ sudo rm -f /tmp/test_perm.txt
```

**Пояснение:** Команда `userdel` без флага `-r` удаляет учётную запись пользователя, но оставляет его домашнюю директорию `/home/user2` нетронутой. Проверка `id user2` выдаёт ошибку *«no such user»*, что подтверждает удаление пользователя, а `ls -ld /home/user2` показывает, что каталог сохранился. В конце мы очистили систему от временных тестовых объектов.
