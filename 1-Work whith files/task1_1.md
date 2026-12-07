# Практическая работа №1 (Часть 1): Работа в консоли Linux

**Выполнила:** Мукушева Анжела Михайловна, 241 группа

**Логин:** student22  

---

## 1. Перемещение между директориями и просмотр файлов
Для перемещения по каталогам использовалась команда `cd`, для проверки текущей рабочей директории — `pwd`, для вывода списка файлов — `ls`, а для отображения всех файлов, включая скрытые (начинающиеся с `.`) — `ls -la`.

```text
[student@student-22 ~]$ cd ~
[student@student-22 ~]$ pwd
/home/student
[student@student-22 ~]$ cd /tmp
[student@student-22 tmp]$ pwd
/tmp
[student@student-22 tmp]$ cd ~
[student@student-22 ~]$ ls
[student@student-22 ~]$ ls -la
total 56
drwx------ 8 student student 4096 Sep 14 22:43 .
drwxr-xr-x 3 root    root    4096 Sep 14 22:43 ..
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

---

## 2. Создание вложенных каталогов и файла с текстом
Для создания дерева вложенных каталогов одной командой использовался ключ `-p` утилиты `mkdir`. Запись нескольких строк текста в файл выполнена с помощью перенаправления вывода `cat`.

```text
[student@student-22 ~]$ mkdir -p practice1/level1/level2/level3
[student@student-22 ~]$ cat << 'EOF' > practice1/level1/data.txt
> cherry
> apple
> banana
> date
> EOF
```

### Итоговая структура созданных каталогов
```text
[student@student-22 ~]$ find practice1
practice1
practice1/level1
practice1/level1/data.txt
practice1/level1/level2
practice1/level1/level2/level3
```

---

## 3. Копирование, перемещение и переименование файла
* Копирование файла выполнено командой `cp`.
* Перемещение файла в другую директорию и его последующее переименование выполнены командой `mv`.

```text
[student@student-22 ~]$ cp practice1/level1/data.txt practice1/level1/level2/data_copy.txt
[student@student-22 ~]$ mv practice1/level1/level2/data_copy.txt practice1/level1/level2/level3/
[student@student-22 ~]$ mv practice1/level1/level2/level3/data_copy.txt practice1/level1/level2/level3/data_new.txt
[student@student-22 ~]$ find practice1
practice1
practice1/level1
practice1/level1/data.txt
practice1/level1/level2
practice1/level1/level2/level3
practice1/level1/level2/level3/data_new.txt
```

---

## 4. Сравнение содержимого двух файлов
Во второй файл была добавлена новая строка (`elderberry`), после чего выполнено построчное сравнение с помощью утилиты `diff -u`. Символ `+` в выводе указывает на строку, присутствующую во втором файле и отсутствующую в первом.

```text
[student@student-22 ~]$ echo "elderberry" >> practice1/level1/level2/level3/data_new.txt
[student@student-22 ~]$ diff -u practice1/level1/data.txt practice1/level1/level2/level3/data_new.txt
--- practice1/level1/data.txt   2026-12-06 10:07:44.293000000 +0000
+++ practice1/level1/level2/level3/data_new.txt 2026-12-06 10:07:44.363000000 +0000
@@ -2,3 +2,4 @@
 apple
 banana
 date
+elderberry
```

---

## 5. Сортировка содержимого файла
Сортировка строк файла `data.txt` по возрастанию (`sort`) и в обратном порядке — по убыванию (`sort -r`):

```text
[student@student-22 ~]$ sort practice1/level1/data.txt
apple
banana
cherry
date
[student@student-22 ~]$ sort -r practice1/level1/data.txt
date
cherry
banana
apple
```

---

## 6. Поиск файла по имени
Поиск файла `data_new.txt` без ручного перехода по каталогам выполнен с помощью утилиты `find`:

```text
[student@student-22 ~]$ find ~ -name "data_new.txt"
/home/student/practice1/level1/level2/level3/data_new.txt
```

---

## 7. Удаление созданных файлов и каталогов
Рекурсивное удаление директории `practice1` со всем её содержимым выполнено командой `rm -rf`, после чего командой `ls -la` подтверждено, что каталог полностью удалён.

```text
[student@student-22 ~]$ rm -rf practice1
[student@student-22 ~]$ ls -la
total 56
drwx------ 8 student student 4096 Dec  6 10:07 .
drwxr-xr-x 3 root    root    4096 Sep 14 22:43 ..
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

---

## 8. Разница между абсолютным и относительным путём
* **Абсолютный путь** — это полный маршрут к файлу или каталогу, который всегда начинается от корневой директории файловой системы (`/`). Он однозначно указывает на расположение объекта независимо от того, в какой папке в данный момент находится пользователь (например: `/home/student/practice1/level1/data.txt`).
* **Относительный путь** — это маршрут к объекту относительно текущей рабочей директории пользователя. Он не начинается со слэша `/` и строится от текущего местоположения с использованием имён вложенных папок или специальных обозначений `.` (текущий каталог) и `..` (родительский каталог) (например: `practice1/level1/data.txt` или `../data.txt`).
