# Работа в консоли



## Информация о системе

- Пользователь: `student`
- Домашняя директория: `/home/student`
- Операционная система: ALT Linux
- Версия: `20250612`
- Ветка: `Sisyphus`

## 1. Переместиться между директориями

Для перемещения между директориями использовалась команда `cd`.

Переход в корневую директорию:

```bash
cd /
```

Проверка текущей директории:

```bash
pwd
```

Полученный результат:

```text
/
```

Возвращение в домашнюю директорию:

```bash
cd /home/student
```

Результат: переход между директориями выполнен успешно.

## 2. Вывести список файлов в директории

Использовалась команда:

```bash
ls
```

Полученный результат: вывод пустой, отображаемых обычных файлов и каталогов в домашней директории не обнаружено.

## 3. Вывести список всех файлов, включая скрытые

Использовалась команда:

```bash
ls -a
```

Полученный результат:

```text
.
..
.bash_history
.bash_logout
.bash_profile
.bashrc
.cache
.config
.lesshst
.local
.lpoptions
.mutt
.rpmmacros
.ssh
.xprofile
.xsession.d
```

Команда `ls -a` позволяет отображать все файлы и каталоги, включая скрытые, имена которых начинаются с точки.

## 4. Создать папку с несколькими уровнями подпапок

Для создания многоуровневой структуры каталогов использовалась команда:

```bash
mkdir -p ~/lab_linux/documents/projects/files
```

Для проверки структуры каталогов использовалась команда:

```bash
find ~/lab_linux -type d
```

Полученный результат:

```text
/home/student/lab_linux
/home/student/lab_linux/documents
/home/student/lab_linux/documents/projects
/home/student/lab_linux/documents/projects/files
```

Итоговая структура:

```text
lab_linux/
└── documents/
    └── projects/
        └── files/
```

Утилита `tree` в системе отсутствовала, поэтому для проверки структуры использовалась команда `find`.

## 5. Внутри папки создать файл и записать в него несколько строк текста

Для создания файла `data.txt` и записи в него текста использовалась команда:

```bash
cat > ~/lab_linux/documents/projects/files/data.txt <<'EOF'
Linux
Administration
Terminal
EOF
```

Для проверки содержимого использовалась команда:

```bash
cat ~/lab_linux/documents/projects/files/data.txt
```

Полученный результат:

```text
Linux
Administration
Terminal
```

Файл успешно создан и содержит три строки текста.

## 6. Переместить файл из одной директории в другую

Для перемещения файла из каталога `files` в каталог `projects` использовалась команда:

```bash
mv ~/lab_linux/documents/projects/files/data.txt ~/lab_linux/documents/projects/
```

Для проверки использовалась команда:

```bash
ls -l ~/lab_linux/documents/projects/
```

Полученный результат:

```text
total 8
-rw-r--r-- 1 student student   30 Nov 30 06:24 data.txt
drwxr-xr-x 2 student student 4096 Nov 30 06:25 files
```

Файл `data.txt` успешно перемещён в каталог `projects`.

## 7. Скопировать файл из одной директории в другую

Для копирования файла использовалась команда:

```bash
cp ~/lab_linux/documents/projects/data.txt ~/lab_linux/documents/projects/files/
```

Для проверки использовалась команда:

```bash
ls -l ~/lab_linux/documents/projects/ ~/lab_linux/documents/projects/files/
```

Полученный результат:

```text
/home/student/lab_linux/documents/projects/:
total 8
-rw-r--r-- 1 student student   30 Nov 30 06:24 data.txt
drwxr-xr-x 2 student student 4096 Nov 30 06:25 files

/home/student/lab_linux/documents/projects/files/:
total 4
-rw-r--r-- 1 student student 30 Nov 30 06:25 data.txt
```

Копирование выполнено успешно. Исходный файл сохранился, в каталоге `files` появилась его копия.

## 8. Переименовать файл

Для переименования копии `data.txt` в `backup.txt` использовалась команда:

```bash
mv ~/lab_linux/documents/projects/files/data.txt ~/lab_linux/documents/projects/files/backup.txt
```

Для проверки использовалась команда:

```bash
ls -l ~/lab_linux/documents/projects/files/
```

Полученный результат:

```text
total 4
-rw-r--r-- 1 student student 30 Nov 30 06:25 backup.txt
```

Переименование выполнено успешно.

## 9. Сравнить содержимое двух файлов

Для сравнения исходного файла `data.txt` и копии `backup.txt` использовалась команда:

```bash
diff ~/lab_linux/documents/projects/data.txt ~/lab_linux/documents/projects/files/backup.txt
```

Полученный результат:

```text
(пустой вывод)
```

Команда `diff` не обнаружила различий между файлами.

Это означает, что содержимое двух файлов полностью совпадает. При отсутствии различий команда `diff` завершается с кодом возврата `0`.

## 10. Отсортировать содержимое файла по возрастанию и убыванию

Для сортировки по возрастанию использовалась команда:

```bash
sort ~/lab_linux/documents/projects/data.txt
```

Полученный результат:

```text
Administration
Linux
Terminal
```

Для сортировки по убыванию использовалась команда:

```bash
sort -r ~/lab_linux/documents/projects/data.txt
```

Полученный результат:

```text
Terminal
Linux
Administration
```

Сортировка выполнена успешно.

- `sort` — сортировка по возрастанию.
- `sort -r` — сортировка в обратном порядке.

## 11. Найти созданный файл по имени, не переходя вручную по всей структуре каталогов

Для поиска файла `backup.txt` использовалась команда:

```bash
find ~/lab_linux -type f -name "backup.txt"
```

Полученный результат:

```text
/home/student/lab_linux/documents/projects/files/backup.txt
```

Файл успешно найден с помощью команды `find` без ручного перехода по каталогам.

## 12. Удалить созданные в ходе задания файлы и каталоги

Для удаления созданной структуры каталогов и всех находившихся внутри файлов использовалась команда:

```bash
rm -r ~/lab_linux
```

Система последовательно запрашивала подтверждение удаления файлов и каталогов. Все запросы были подтверждены ответом `y`.

Для проверки удаления использовалась команда:

```bash
ls -ld ~/lab_linux
```

Полученный результат:

```text
ls: cannot access '/home/student/lab_linux': No such file or directory
```

Каталог `lab_linux` отсутствует. Удаление всех созданных в ходе лабораторной работы файлов и каталогов подтверждено.

## 13. Разница между абсолютным и относительным путём

**Абсолютный путь** — полный путь к файлу или каталогу, начинающийся от корневого каталога `/`.

Пример:

```text
/home/student/lab_linux/documents/projects/data.txt
```

**Относительный путь** — путь, указываемый относительно текущей рабочей директории.

Например, если текущая директория `/home/student`, относительный путь к тому же файлу будет выглядеть так:

```text
lab_linux/documents/projects/data.txt
```

Основное различие заключается в том, что абсолютный путь не зависит от текущей директории, а относительный зависит от неё.