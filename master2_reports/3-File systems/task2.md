# Структура каталогов

1) Какая структура каталогов используется в Linux? Выведите список объектов в корне системы.
2) Где обычно хранятся домашние каталоги обычных пользователей?
3) Где находится домашний каталог суперпользователя?
4) Где обычно хранятся основные системные конфигурационные файлы?
5) Объясните назначение каталогов:
   - `/bin`
   - `/sbin`
   - `/usr/bin`
   - `/usr/sbin`
   - `/etc`
   - `/var`
   - `/tmp`
   - `/home`
   - `/root`
   - `/proc`
   - `/sys`
6) Проверьте, являются ли `/bin` и `/sbin` реальными каталогами или символическими ссылками в вашей системе.
7) Найдите, где физически расположен исполняемый файл одной из команд, которой вы пользовались ранее.

## Критерий приёмки

В отчёте должны быть:
- список объектов в корне `/`;
- краткое назначение каталогов `/bin`, `/sbin`, `/usr/bin`, `/usr/sbin`, `/etc`, `/var`, `/tmp`, `/home`, `/root`, `/proc`, `/sys`;
- вывод, показывающий, являются ли `/bin` и `/sbin` каталогами или символическими ссылками;
- команда и результат поиска исполняемого файла выбранной команды;
- краткое пояснение различий между обычным каталогом, символической ссылкой и виртуальной файловой системой.

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Посмотрел содержимое корня и проверил, куда ведут ссылки `/bin` и `/sbin`. Для примера нашёл исполняемый файл команды `ls`.

```console
$ ls -la /
итого 68
drwxr-xr-x  19 root root  4096 окт 29 20:40 .
drwxr-xr-x  19 root root  4096 окт 29 20:40 ..
lrwxrwxrwx   1 root root     7 апр  6  2024 bin -> usr/bin
drwx------   3 root root  4096 окт  7  2025 boot
drwxr-xr-x  18 root root  3820 ноя 15 23:01 dev
drwxr-xr-x  74 root root  4096 дек 10 14:50 etc
drwxr-xr-x   3 root root  4096 сен 14 22:43 home
lrwxrwxrwx   1 root root     7 апр  6  2024 lib -> usr/lib
lrwxrwxrwx   1 root root     9 апр  6  2024 lib64 -> usr/lib64
lrwxrwxrwx   1 root root    10 апр  6  2024 libx32 -> usr/libx32
drwx------   2 root root 16384 окт  7  2025 lost+found
drwxr-xr-x   2 root root  4096 апр  6  2024 media
drwxr-xr-x   2 root root  4096 апр  6  2024 mnt
drwxr-xr-x   2 root root  4096 апр  6  2024 opt
dr-xr-xr-x 169 root root     0 ноя 15 23:00 proc
drwxr-xr-x   8 root root  4096 ноя 16 13:38 root
drwxr-xr-x  20 root root   520 дек 10 14:50 run
lrwxrwxrwx   1 root root     8 апр  6  2024 sbin -> usr/sbin
dr-xr-xr-x   2 root root  4096 апр  6  2024 selinux
drwxr-xr-x   2 root root  4096 апр  6  2024 srv
dr-xr-xr-x  13 root root     0 ноя 15 23:00 sys
drwxrwxrwt   4 root root    80 дек 10 14:51 tmp
drwxr-xr-x  14 root root  4096 окт  7  2025 usr
drwxr-xr-x  16 root root  4096 окт  7  2025 var
$ ls -ld /bin /sbin /usr/bin /usr/sbin /etc /var /tmp /home /root /proc /sys
lrwxrwxrwx   1 root root     7 апр  6  2024 /bin -> usr/bin
drwxr-xr-x  74 root root  4096 дек 10 14:50 /etc
drwxr-xr-x   3 root root  4096 сен 14 22:43 /home
dr-xr-xr-x 169 root root     0 ноя 15 23:00 /proc
drwxr-xr-x   8 root root  4096 ноя 16 13:38 /root
lrwxrwxrwx   1 root root     8 апр  6  2024 /sbin -> usr/sbin
dr-xr-xr-x  13 root root     0 дек 10 15:01 /sys
drwxrwxrwt   4 root root    80 дек 10 14:51 /tmp
drwxr-xr-x   2 root root 20480 дек 10 14:50 /usr/bin
drwxr-xr-x   2 root root 12288 дек 10 14:50 /usr/sbin
drwxr-xr-x  16 root root  4096 окт  7  2025 /var
$ readlink -f /bin /sbin
/usr/bin
/usr/sbin
$ getent passwd student root | cut -d: -f1,6
student:/home/student
root:/root
$ type -a ls
ls является /bin/ls
ls является /usr/bin/ls
$ type -P ls
$ readlink -f /bin/ls
/usr/bin/ls
```

### Пояснения

В Linux каталоги образуют единое дерево с корнем `/`. Абсолютный путь начинается с корня, относительный отсчитывается от текущего каталога. Команды общего назначения обычно лежат в `/bin` и `/usr/bin`, административные — в `/sbin` и `/usr/sbin`.

В `/etc` лежат настройки, в `/var` — журналы и другие изменяемые данные служб, в `/tmp` — временные файлы. Домашние каталоги пользователей обычно находятся в `/home`, у root это `/root`. Обычный каталог содержит записи о файлах и подкаталогах. Символическая ссылка хранит путь к другому объекту. Каталоги `/proc` и `/sys` показывают данные ядра через файловый интерфейс.

### Вывод

В ALT Regular каталоги /bin и /sbin реализованы как ссылки на /usr/bin и /usr/sbin. Команда ls расположена в /usr/bin/ls. Домашние каталоги student и root имеют пути /home/student и /root.
