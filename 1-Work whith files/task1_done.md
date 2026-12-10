# Каржавина Жанна 241 группа
# Работа в консоли

1) Переместиться между директориями.
2) Вывести список файлов в директории.
3) Вывести список всех файлов, включая скрытые.
4) Создать папку с несколькими уровнями подпапок.
5) Внутри папки создать файл и записать в него несколько строк текста.
6) Переместить файл из одной директории в другую.
7) Скопировать файл из одной директории в другую.
8) Переименовать файл.
9) Сравнить содержимое двух файлов.
10) Отсортировать содержимое файла по возрастанию и убыванию.
11) Найти созданный файл по имени, не переходя вручную по всей структуре каталогов.
12) Удалить созданные в ходе задания файлы и каталоги.

## Критерии приёмки

В отчёте должны быть:
- команды, использованные для создания каталогов и файлов;
- итоговая структура созданных каталогов;
- команды перемещения, копирования и переименования файла;
- команда сравнения двух файлов и её результат;
- команды сортировки по возрастанию и убыванию;
- команда поиска файла по имени и результат;
- подтверждение удаления созданных в ходе задания объектов;
- краткое пояснение разницы между абсолютным и относительным путём.

# Отчёт по практической работе: Работа в консоли

## 1–3. Навигация и просмотр списка файлов

**Команды:**
```bash
cd ~
cd ..
pwd
ls
ls -la
```

**Результат:**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ cd /tmp
userzhanna@DESKTOP-4JBV0NQ:/tmp$ pwd
/tmp
userzhanna@DESKTOP-4JBV0NQ:/tmp$ cd ..
userzhanna@DESKTOP-4JBV0NQ:/$ pwd
/
userzhanna@DESKTOP-4JBV0NQ:/$ cd ~
userzhanna@DESKTOP-4JBV0NQ:~$ ls
userzhanna@DESKTOP-4JBV0NQ:~$ ls -la
total 32
drwxr-x--- 5 userzhanna userzhanna 4096 Nov 30 19:26 .
drwxr-xr-x 3 root       root       4096 Nov 30 19:14 ..
-rw-r--r-- 1 userzhanna userzhanna  220 Nov 30 19:14 .bash_logout
-rw-r--r-- 1 userzhanna userzhanna 3771 Nov 30 19:14 .bashrc
drwxr-x--- 4 userzhanna userzhanna 4096 Nov 30 19:15 .cache
drwxr-x--- 3 userzhanna userzhanna 4096 Nov 30 19:15 .config
drwxr-xr-x 2 userzhanna userzhanna 4096 Nov 30 19:15 .landscape
-rw-r--r-- 1 userzhanna userzhanna    0 Nov 30 19:15 .motd_shown
-rw-r--r-- 1 userzhanna userzhanna  807 Nov 30 19:14 .profile
```

**Пояснение:** Команда `cd ~` переводит в домашнюю директорию, `cd ..` поднимает на уровень вверх, `pwd` показывает текущий путь, `ls` выводит список обычных файлов, а флаг `-la` показывает подробный список, включая скрытые файлы (начинающиеся с точки `.`).

---

## 4–5. Создание структуры каталогов и файла

**Команды:**
```bash
mkdir -p ~/lab1/folder1/subfolder ~/lab1/folder2
cat << 'EOF' > ~/lab1/folder1/subfolder/test.txt
banana
apple
cherry
EOF
ls -R ~/lab1
```

**Результат (итоговая структура каталогов):**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ mkdir -p ~/lab1/folder1/subfolder ~/lab1/folder2
userzhanna@DESKTOP-4JBV0NQ:~$ cat << 'EOF' > ~/lab1/folder1/subfolder/test.txt
> banana
> apple
> cherry
> EOF
userzhanna@DESKTOP-4JBV0NQ:~$ ls -R ~/lab1
/home/userzhanna/lab1:
folder1  folder2

/home/userzhanna/lab1/folder1:
subfolder

/home/userzhanna/lab1/folder1/subfolder:
test.txt

/home/userzhanna/lab1/folder2:
```

**Пояснение:** Флаг `-p` у команды `mkdir` позволяет создать сразу всю вложенную цепочку папок. Конструкция `cat << 'EOF' > ...` записывает несколько строк текста в новый файл.

---

## 6–8. Копирование, перемещение и переименование файла

**Команды:**
```bash
cp ~/lab1/folder1/subfolder/test.txt ~/lab1/folder2/test_copy.txt
mv ~/lab1/folder1/subfolder/test.txt ~/lab1/folder1/test.txt
mv ~/lab1/folder1/test.txt ~/lab1/folder1/fruits.txt
ls -R ~/lab1
```

**Результат:**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ cp ~/lab1/folder1/subfolder/test.txt ~/lab1/folder2/test_copy.txt
userzhanna@DESKTOP-4JBV0NQ:~$ mv ~/lab1/folder1/subfolder/test.txt ~/lab1/folder1/test.txt
userzhanna@DESKTOP-4JBV0NQ:~$ mv ~/lab1/folder1/test.txt ~/lab1/folder1/fruits.txt
userzhanna@DESKTOP-4JBV0NQ:~$ ls -R ~/lab1
/home/userzhanna/lab1:
folder1  folder2

/home/userzhanna/lab1/folder1:
fruits.txt  subfolder

/home/userzhanna/lab1/folder1/subfolder:

/home/userzhanna/lab1/folder2:
test_copy.txt
```

**Пояснение:** Команда `cp` создала копию файла в `folder2`. Команда `mv` сначала переместила исходный файл на уровень выше, а затем переименовала его в `fruits.txt`.

---

## 9. Сравнение содержимого двух файлов

**Команды:**
```bash
echo "elderberry" >> ~/lab1/folder2/test_copy.txt
diff ~/lab1/folder1/fruits.txt ~/lab1/folder2/test_copy.txt
```

**Результат:**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ echo "elderberry" >> ~/lab1/folder2/test_copy.txt
userzhanna@DESKTOP-4JBV0NQ:~$ diff ~/lab1/folder1/fruits.txt ~/lab1/folder2/test_copy.txt3a4
> elderberry
```

**Пояснение:** Мы добавили новую строку в копию файла, и утилита `diff` показала отличие (строка `elderberry` присутствует только во втором файле). Обозначение > указывает на добавленную строку во втором файле.

---

## 10. Сортировка содержимого файла

**Команды:**
```bash
sort ~/lab1/folder1/fruits.txt
sort -r ~/lab1/folder1/fruits.txt
```

**Результат:**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ sort ~/lab1/folder1/fruits.txt
apple
banana
cherry
userzhanna@DESKTOP-4JBV0NQ:~$ sort -r ~/lab1/folder1/fruits.txt
cherry
banana
apple
```

**Пояснение:** Команда `sort` сортирует строки по алфавиту (по возрастанию), а добавление флага `-r` (reverse) выводит их в обратном порядке (по убыванию).

---

## 11. Поиск файла по имени

**Команды:**
```bash
find ~/lab1 -name "fruits.txt"
```

**Результат:**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ find ~/lab1 -name "fruits.txt"
/home/userzhanna/lab1/folder1/fruits.txt
```

**Пояснение:** Утилита `find` рекурсивно проверила все вложенные папки внутри `~/lab1` и нашла нужный файл без ручного перехода по директориям.

---

## 12. Удаление созданных файлов и каталогов

**Команды:**
```bash
rm -rf ~/lab1
ls ~/lab1
```

**Результат (подтверждение удаления):**
```text
userzhanna@DESKTOP-4JBV0NQ:~$ rm -rf ~/lab1
userzhanna@DESKTOP-4JBV0NQ:~$ ls ~/lab1
ls: cannot access '/home/userzhanna/lab1': No such file or directory
```

**Пояснение:** Команда `rm -rf` удалила каталог `lab1` вместе со всем содержимым. Повторная проверка через `ls` подтвердила, что папка больше не существует.

---

## Разница между абсолютным и относительным путём

* **Абсолютный путь** — это полный маршрут к файлу или папке от самого корня файловой системы (`/`). Он всегда начинается со слеша `/` и работает одинаково из любой точки системы (например: `/home/user/lab1/folder1/fruits.txt`).
* **Относительный путь** — это маршрут относительно текущей рабочей директории, в которой сейчас находится пользователь. Он не начинается со слеша и может использовать символы `.` (текущая папка) и `..` (родительская папка) (например: `folder1/fruits.txt` или `../folder2/test_copy.txt`).
