# структура каталогов

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/3-File%20systems/task2.md)

## 1. как устроено дерево каталогов Linux?

Корень дерева каталогов обозначается `/`. Абсолютный путь начинается с этого символа. Подключённые файловые системы также видны внутри общего дерева, каждая в своей точке монтирования.

```bash
ls -la /
```

```text
total 64
drwxr-xr-x  18 root root  4096 Dec  6 14:14 .
drwxr-xr-x  18 root root  4096 Dec  6 14:14 ..
lrwxrwxrwx   1 root root     7 Nov  8 20:20 bin -> usr/bin
drwxr-xr-x   4 root root  4096 Dec  6 14:42 boot
drwxr-xr-x  17 root root  3260 Dec  6 14:14 dev
drwxr-xr-x  71 root root  4096 Dec  6 14:42 etc
drwxr-xr-x   3 root root  4096 Dec  6 14:14 home
lrwxrwxrwx   1 root root     7 Nov  8 20:20 lib -> usr/lib
lrwxrwxrwx   1 root root     9 Nov  8 20:20 lib64 -> usr/lib64
drwx------   2 root root 16384 Nov 30 04:34 lost+found
drwxr-xr-x   2 root root  4096 Nov 30 04:34 media
drwxr-xr-x   2 root root  4096 Nov 30 04:34 mnt
drwxr-xr-x   2 root root  4096 Nov 30 04:34 opt
dr-xr-xr-x 122 root root     0 Dec  6 14:14 proc
drwx------   3 root root  4096 Nov 30 04:35 root
drwxr-xr-x  24 root root   600 Dec  6 14:44 run
lrwxrwxrwx   1 root root     8 Nov  8 20:20 sbin -> usr/sbin
drwxr-xr-x   2 root root  4096 Nov 30 04:34 srv
dr-xr-xr-x  13 root root     0 Dec  6 14:14 sys
drwxrwxrwt   8 root root   160 Dec  6 14:44 tmp
drwxr-xr-x  12 root root  4096 Nov 30 04:34 usr
drwxr-xr-x  11 root root  4096 Dec  6 14:14 var
```

## 2. где находятся домашние каталоги обычных пользователей?

Домашние каталоги обычных пользователей обычно лежат в `/home`. Фактический путь для каждой записи задаёт шестое поле в выводе `getent passwd`. В примере для `lab` там указано `/home/lab`.

```bash
getent passwd lab root
```

```text
lab:x:1000:1000::/home/lab:/bin/bash
root:x:0:0:root:/root:/bin/bash
```

## 3. где находится домашний каталог root?

У root это `/root`.

## 4. где искать системные конфигурационные файлы?

Общесистемные настройки — в `/etc`.

## 5. для чего нужны основные каталоги?

Основные каталоги и их назначение.

| Путь | Назначение |
|---|---|
| `/bin`, `/usr/bin` | Пользовательские исполняемые программы |
| `/sbin`, `/usr/sbin` | Утилиты системного администрирования |
| `/etc` | Системная конфигурация |
| `/var` | Изменяемые данные, журналы и кэши |
| `/tmp` | Временные файлы |
| `/home`, `/root` | Домашние каталоги пользователей и суперпользователя |
| `/proc`, `/sys` | Интерфейсы ядра через виртуальные ФС |

## 6. являются ли /bin и /sbin символическими ссылками?

`ls -ld` показывает сами записи каталогов и ссылок. В выводе `/bin` и `/sbin` указывают на соответствующие каталоги в `/usr`, поэтому обе формы пути ведут к одним файлам. Содержимое виртуальной ФС `/proc` предоставляет ядро.

```bash
ls -ld /bin /sbin /usr/bin /usr/sbin /etc /var /tmp /home /root /proc /sys
```

```text
lrwxrwxrwx   1 root root     7 Nov  8 20:20 /bin -> usr/bin
drwxr-xr-x  71 root root  4096 Dec  6 14:42 /etc
drwxr-xr-x   3 root root  4096 Dec  6 14:14 /home
dr-xr-xr-x 122 root root     0 Dec  6 14:14 /proc
drwx------   3 root root  4096 Nov 30 04:35 /root
lrwxrwxrwx   1 root root     8 Nov  8 20:20 /sbin -> usr/sbin
dr-xr-xr-x  13 root root     0 Dec  6 14:44 /sys
drwxrwxrwt   8 root root   160 Dec  6 14:44 /tmp
drwxr-xr-x   2 root root 20480 Dec  6 14:42 /usr/bin
drwxr-xr-x   2 root root 12288 Dec  6 14:42 /usr/sbin
drwxr-xr-x  11 root root  4096 Dec  6 14:14 /var
```

## 7. где физически находится исполняемый файл sort?

`command -v` нашёл команду по `PATH`. `readlink -f` раскрыл ссылку и показал `/usr/bin/sort`.

```bash
command -v sort
```

```text
/usr/bin/sort
```

```bash
readlink -f /bin/sort
```

```text
/usr/bin/sort
```
