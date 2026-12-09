## 1. Переместиться между директориями

Использованные команды:

```bash
pwd
cd /tmp && pwd
cd ~ && pwd
```

Полученный результат:

```text
[student@student-10 ~]$ pwd
/home/student
[student@student-10 ~]$
[student@student-10 ~]$ cd /tmp && pwd
/tmp
[student@student-10 tmp]$ cd ~ && pwd
/home/student
```

Определена исходная директория, выполнен переход в `/tmp` и возврат в домашнюю директорию `~` (`/home/student`).

## 2. Вывести список файлов в директории

Использованная команда:

```bash
ls -l
```

Полученный результат:

```text
total 0
```

В домашней директории видимые файлы и каталоги отсутствуют.

## 3. Вывести список всех файлов, включая скрытые

Использованная команда:

```bash
ls -la
```

Полученный результат:

```text
total 56
drwx------ 8 student student 4096 Sep 14 22:36 .
drwxr-xr-x 3 root    root    4096 Sep 14 22:36 ..
-rw------- 1 student student  217 Jul 26  2021 .bash_logout
-rw------- 1 student student  259 Jul 26  2021 .bash_profile
-rw------- 1 student student  188 Jul 26  2021 .bashrc
drwx------ 2 student student 4096 Jul 26  2021 .cache
drwx------ 2 student student 4096 Jul 26  2021 .config
drwx------ 3 student student 4096 Oct  7  2025 .local
-rw------- 1 student student   17 Jul 26  2021 .lpoptions
drwx------ 3 student student 4096 Oct  7  2025 .mutt
-rw------- 1 student student  121 Jul 26  2021 .rpmmacros
drwx------ 2 student student 4096 Oct  7  2025 .ssh
-rwx------ 1 student student  319 Jul 26  2021 .xprofile
drwx------ 2 student student 4096 Jul 26  2021 .xsession.d
```

Отображены все скрытые файлы и каталоги.

## 4. Создать папку с несколькими уровнями подпапок

Использованные команды:

```bash
mkdir -p ~/lab_work/dir_a/sub_1 ~/lab_work/dir_b
find ~/lab_work
```

Полученный результат:

```text
/home/student/lab_work
/home/student/lab_work/dir_b
/home/student/lab_work/dir_a
/home/student/lab_work/dir_a/sub_1
```

С помощью ключа `-p` создана вложенная структура каталогов внутри `~/lab_work`.

## 5. Внутри папки создать файл и записать в него несколько строк текста

Использованные команды:

```bash
find ~/lab_work
cat ~/lab_work/dir_a/sub_1/notes.txt
```

Полученный результат:

```text
/home/student/lab_work
/home/student/lab_work/dir_b
/home/student/lab_work/dir_a
/home/student/lab_work/dir_a/sub_1
/home/student/lab_work/dir_a/sub_1/notes.txt
```

Содержимое файла `notes.txt`:

```text


pwd
fd
fds
```

Внутри каталога `~/lab_work/dir_a/sub_1/` создан файл `notes.txt` с несколькими строками текста.

## 6. Переместить файл из одной директории в другую

Использованные команды:

```bash
mv ~/lab_work/dir_a/sub_1/notes.txt ~/lab_work/dir_b/
find ~/lab_work
```

Полученный результат:

```text
/home/student/lab_work
/home/student/lab_work/dir_b
/home/student/lab_work/dir_b/notes.txt
/home/student/lab_work/dir_a
/home/student/lab_work/dir_a/sub_1
```

Файл `notes.txt` перемещён из `dir_a/sub_1` в `dir_b`.

## 7. Скопировать файл из одной директории в другую

Использованные команды:

```bash
cp ~/lab_work/dir_b/notes.txt ~/lab_work/dir_a/sub_1/
find ~/lab_work
```

Полученный результат:

```text
/home/student/lab_work
/home/student/lab_work/dir_b
/home/student/lab_work/dir_b/notes.txt
/home/student/lab_work/dir_a
/home/student/lab_work/dir_a/sub_1
/home/student/lab_work/dir_a/sub_1/notes.txt
```

Копия файла `notes.txt` создана в `dir_a/sub_1` при сохранении исходного файла в `dir_b`.

## 8. Переименовать файл

Использованные команды:

```bash
mv ~/lab_work/dir_a/sub_1/notes.txt ~/lab_work/dir_a/sub_1/notes_copy.txt
find ~/lab_work
```

Полученный результат:

```text
/home/student/lab_work
/home/student/lab_work/dir_b
/home/student/lab_work/dir_b/notes.txt
/home/student/lab_work/dir_a
/home/student/lab_work/dir_a/sub_1
/home/student/lab_work/dir_a/sub_1/notes_copy.txt
```

Файл `~/lab_work/dir_a/sub_1/notes.txt` переименован в `notes_copy.txt`.

## 9. Сравнить содержимое двух файлов

Использованная команда:

```bash
diff -s ~/lab_work/dir_b/notes.txt ~/lab_work/dir_a/sub_1/notes_copy.txt
```

Полученный результат:

```text
Files /home/student/lab_work/dir_b/notes.txt and /home/student/lab_work/dir_a/sub_1/notes_copy.txt are identical
```

Утилита `diff -s` подтвердила, что оба файла идентичны.

## 10. Отсортировать содержимое файла по возрастанию и убыванию

Использованные команды:

```bash
sort ~/lab_work/dir_b/notes.txt
sort -r ~/lab_work/dir_b/notes.txt
```

Полученный результат (по возрастанию):

```text


fd
fds
pwd
```

Полученный результат (по убыванию):

```text
pwd
fds
fd


```

Выполнена сортировка строк файла в прямом и обратном порядке.

## 11. Найти созданный файл по имени, не переходя вручную по всей структуре каталогов

Использованная команда:

```bash
find ~ -name "notes_copy.txt"
```

Полученный результат:

```text
/home/student/lab_work/dir_a/sub_1/notes_copy.txt
```

Файл найден по точному имени в домашней директории без ручного обхода подкаталогов.

## 12. Удалить созданные в ходе задания файлы и каталоги

Использованные команды:

```bash
rm -rf ~/lab_work
ls -l ~
```

Полученный результат:

```text
total 0
```

Каталог `~/lab_work` со всеми подкаталогами и файлами удалён, что подтверждается выводом `total 0`.

## Разница между абсолютным и относительным путём

**Абсолютный путь** всегда начинается от корневого каталога `/` и однозначно указывает расположение файла или директории независимо от того, в каком каталоге сейчас находится пользователь.

**Относительный путь** задаётся относительно текущей рабочей директории (`pwd`). Например, если пользователь находится в `/home/student`, то относительный путь `lab_work/dir_b/notes.txt` ведёт к тому же файлу, а `..` обозначает родительский каталог.

