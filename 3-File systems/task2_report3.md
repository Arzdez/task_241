# Брандт Егор, 241 группа

# Структура каталогов

1. Описать структуру каталогов Linux и вывести список объектов в корне.
2. Указать, где обычно находятся домашние каталоги обычных пользователей.
3. Определить домашний каталог суперпользователя.
4. Указать, где находятся основные системные настройки.
5. Объяснить назначение /bin, /sbin, /usr/bin, /usr/sbin, /etc, /var, /tmp, /home, /root, /proc и /sys.
6. Проверить, являются ли /bin и /sbin каталогами или символьными ссылками.
7. Найти, где расположен исполняемый файл одной из использованных команд.

## Критерии приёмки

- Список объектов в корневом каталоге /.
- Назначение всех перечисленных системных каталогов.
- Вывод, показывающий, чем являются /bin и /sbin.
- Команда поиска исполняемого файла и найденный путь.
- Пояснение различий между обычным каталогом, символьной ссылкой и виртуальной файловой системой.

# Отчёт по практической работе «Структура каталогов»

## 1. Что находится в корне Linux

**Команды**

```bash
ls /
ls -l /
```

**Результат**

```text
[student@student-08 ~]$ ls /
bin   dev  home  lib64   lost+found  mnt  proc  run   selinux  sys  usr
boot  etc  lib   libx32  media       opt  root  sbin  srv      tmp  var
[student@student-08 ~]$ ls -l /
итого 60
lrwxrwxrwx   1 root root     7 апр  6  2024 bin -> usr/bin
drwx------   3 root root  4096 окт  7  2025 boot
drwxr-xr-x  18 root root  3820 ноя 15 22:54 dev
drwxr-xr-x  70 root root  4096 дек 10 13:21 etc
drwxr-xr-x   5 root root  4096 дек 10 12:48 home
lrwxrwxrwx   1 root root     7 апр  6  2024 lib -> usr/lib
lrwxrwxrwx   1 root root     9 апр  6  2024 lib64 -> usr/lib64
lrwxrwxrwx   1 root root    10 апр  6  2024 libx32 -> usr/libx32
drwx------   2 root root 16384 окт  7  2025 lost+found
drwxr-xr-x   2 root root  4096 апр  6  2024 media
drwxr-xr-x   2 root root  4096 дек 10 14:48 mnt
drwxr-xr-x   2 root root  4096 апр  6  2024 opt
dr-xr-xr-x 164 root root     0 ноя 15 22:54 proc
drwxr-xr-x   8 root root  4096 ноя 16 13:37 root
drwxr-xr-x  19 root root   500 дек 10 14:45 run
lrwxrwxrwx   1 root root     8 апр  6  2024 sbin -> usr/sbin
dr-xr-xr-x   2 root root  4096 апр  6  2024 selinux
drwxr-xr-x   2 root root  4096 апр  6  2024 srv
dr-xr-xr-x  13 root root     0 дек 10 14:30 sys
drwxrwxrwt   5 root root   100 дек 10 14:48 tmp
drwxr-xr-x  14 root root  4096 окт  7  2025 usr
drwxr-xr-x  16 root root  4096 окт  7  2025 var
```

**Пояснение**

В Linux файлы и каталоги образуют дерево с корнем /. Короткий список показал имена, а ls -l добавила тип объекта и права. Например, у bin и sbin стрелки указывают на каталоги под /usr.

## 2. Домашние каталоги пользователей

**Команды**

```bash
ls /home
echo $HOME
```

**Результат**

```text
[student@student-08 ~]$ ls /home
student  user1  user2
[student@student-08 ~]$ echo $HOME
/home/student
```

**Пояснение**

Домашние каталоги обычных пользователей обычно находятся в /home. Для текущей учётной записи student переменная HOME показала /home/student. Наличие каталога в /home само по себе не подтверждает наличие соответствующей учётной записи.

## 3. Домашний каталог root

**Команды**

```bash
getent passwd root
ls -ld /root
```

**Результат**

```text
[student@student-08 ~]$ getent passwd root
root:x:0:0:System Administrator:/root:/bin/bash
[student@student-08 ~]$ ls -ld /root
drwxr-xr-x 8 root root 4096 ноя 16 13:37 /root
```

**Пояснение**

В строке getent для root указан путь /root. Команда ls -ld подтвердила, что каталог существует и принадлежит root.

## 4. Где лежат настройки системы

**Команды**

```bash
ls -d /etc/passwd /etc/group /etc/fstab /etc/hostname
ls -d /etc/ssh /etc/openssh
ls -l /etc/shadow
```

**Результат**

```text
[student@student-08 ~]$ ls -d /etc/passwd /etc/group /etc/fstab /etc/hostname
/etc/fstab  /etc/group  /etc/hostname  /etc/passwd
[student@student-08 ~]$ ls -d /etc/ssh /etc/openssh
ls: невозможно получить доступ к '/etc/ssh': Нет такого файла или каталога
/etc/openssh
[student@student-08 ~]$ ls -l /etc/shadow
-r-------- 1 root root 535 окт  7  2025 /etc/shadow
```

**Пояснение**

Настройки системы находятся в /etc. Например, fstab описывает монтирование, hostname хранит имя машины, а passwd и group содержат сведения о пользователях и группах. На этом сервере есть /etc/openssh, а /etc/ssh отсутствует. Последняя команда показала права на /etc/shadow. Содержимое файла не читалось.

## 5. Назначение основных каталогов

**Пояснение**

- **Команды.** В /bin находятся основные команды вроде cat, в /sbin системные утилиты. На этом сервере эти пути ведут в /usr/bin и /usr/sbin. В /usr/bin находятся исполняемые файлы программ, а в /usr/sbin находятся утилиты администрирования.
- **Настройки и данные.** В /etc хранятся настройки, в /var изменяемые данные вроде журналов и кэша, а в /tmp временные файлы.
- **Домашние каталоги.** У обычных пользователей они обычно в /home, у root в /root.
- **Данные ядра.** В /proc есть информация о процессах и состоянии системы, а /sys показывает устройства и другие объекты ядра.

## 6. Проверка ссылок /bin и /sbin

**Команды**

```bash
ls -ld /bin /sbin /usr/bin /usr/sbin
readlink -f /bin
readlink -f /sbin
```

**Результат**

```text
[student@student-08 ~]$ ls -ld /bin /sbin /usr/bin /usr/sbin
lrwxrwxrwx 1 root root     7 апр  6  2024 /bin -> usr/bin
lrwxrwxrwx 1 root root     8 апр  6  2024 /sbin -> usr/sbin
drwxr-xr-x 2 root root 20480 окт  7  2025 /usr/bin
drwxr-xr-x 2 root root 12288 окт  7  2025 /usr/sbin
[student@student-08 ~]$ readlink -f /bin
/usr/bin
[student@student-08 ~]$ readlink -f /sbin
/usr/sbin
```

**Пояснение**

У /bin и /sbin в выводе ls первый символ l, а после имён стоят стрелки. Это символьные ссылки. readlink -f показала конечные пути /usr/bin и /usr/sbin. Строки этих двух каталогов начинаются с d.

## 7. Поиск исполняемого файла cat

**Команды**

```bash
which cat
type -a cat
whereis cat
readlink -f /bin/cat
rpm -qf $(which cat)
```

**Результат**

```text
[student@student-08 ~]$ which cat
/usr/bin/cat
[student@student-08 ~]$ type -a cat
cat является /usr/bin/cat
cat является /bin/cat
[student@student-08 ~]$ whereis cat
cat: /usr/bin/cat /usr/share/man/man1/cat.1.xz
[student@student-08 ~]$ readlink -f /bin/cat
/usr/bin/cat
[student@student-08 ~]$ rpm -qf $(which cat)
coreutils-9.4.0.75.7f2c97-alt1.x86_64
coreutils-9.4.0.75.7f2c97-alt1.x86_64
```

**Пояснение**

which показала /usr/bin/cat. type -a также нашла /bin/cat, но readlink -f подтвердила, что этот путь ведёт к тому же файлу. whereis дополнительно нашла страницу справки. rpm -qf дважды вывела одно и то же имя пакета coreutils.

### Как отличить каталог, ссылку и виртуальную файловую систему

**Команды**

```bash
findmnt /proc
findmnt /sys
```

**Результат**

```text
[student@student-08 ~]$ findmnt /proc
TARGET
      SOURCE
           FSTYPE OPTIONS
/proc proc proc   rw,nosuid,noexec,relatime,gid=19
[student@student-08 ~]$ findmnt /sys
TARGET
     SOURCE
           FSTYPE OPTIONS
/sys sysfs sysfs  rw,nosuid,nodev,noexec,relatime
```

**Пояснение**

Обычный каталог содержит записи о файлах и подкаталогах. Символьная ссылка хранит путь к другому объекту. findmnt показала, что за путями /proc и /sys подключены отдельные виртуальные файловые системы proc и sysfs.

### Пример виртуального файла

**Команды**

```bash
ls -l /proc/cpuinfo
head -n 3 /proc/cpuinfo
```

**Результат**

```text
[student@student-08 ~]$ ls -l /proc/cpuinfo
-r--r--r-- 1 root root 0 ноя 15 23:01 /proc/cpuinfo
[student@student-08 ~]$ head -n 3 /proc/cpuinfo
processor	: 0
vendor_id	: GenuineIntel
cpu family	: 6
```

**Пояснение**

ls показала нулевой размер /proc/cpuinfo. При чтении head всё равно получила сведения о процессоре, потому что ядро формирует эти данные по запросу.
