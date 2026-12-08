# Работа в консоли

## 1. Переместиться между директориями

Использованная команда:

```bash
pwd && cd /tmp && pwd && cd ~ && pwd
```

Полученный результат:

```text
/home/student
/tmp
/home/student
```

Краткое пояснение результата: команда `pwd` вывела текущую домашнюю директорию `/home/student`, затем `cd /tmp` выполнила переход во временный каталог `/tmp`, а `cd ~` вернула пользователя обратно в домашнюю директорию.

## 2. Вывести список файлов в директории

Использованная команда:

```bash
ls -l
```

Полученный результат:

```text
total 0
```

Краткое пояснение результата: в домашней директории `/home/student` на момент проверки отсутствовали видимые (обычные) файлы и каталоги.

## 3. Вывести список всех файлов, включая скрытые

Использованная команда:

```bash
ls -la
```

Полученный результат:

```text
total 56
drwx------ 8 student student 4096 Sep 14 22:34 .
drwxr-xr-x 3 root    root    4096 Sep 14 22:34 ..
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

Краткое пояснение результата: флаг `-a` позволил отобразить все скрытые конфигурационные файлы и директории (имена которых начинаются с точки `.`), а также ссылки на текущий (`.`) и родительский (`..`) каталоги.

## 4. Создать папку с несколькими уровнями подпапок

Использованная команда:

```bash
mkdir -p lab_work/level1/level2/level3 && ls -R lab_work
```

Полученный результат:

```text
lab_work:
level1

lab_work/level1:
level2

lab_work/level1/level2:
level3

lab_work/level1/level2/level3:
```

Краткое пояснение результата: ключ `-p` команды `mkdir` рекурсивно создал всю цепочку вложенных каталогов `lab_work/level1/level2/level3`, что подтверждено выводом `ls -R`.

## 5. Внутри папки создать файл и записать в него несколько строк текста

Использованная команда:

```bash
cat > lab_work/level1/data.txt <<'EOF'
zebra
apple
orange
banana
mango
EOF
cat lab_work/level1/data.txt
```

Полученный результат:

```text
zebra
apple
orange
banana
mango
```

Краткое пояснение результата: с помощью перенаправления вывода `cat >` и конструкции `heredoc` в каталоге `lab_work/level1/` создан файл `data.txt` с пятью строками текста; команда `cat` подтвердила корректность записи.

## 6. Переместить файл из одной директории в другую

Использованная команда:

```bash
mv lab_work/level1/data.txt lab_work/level1/level2/
```

Краткое пояснение результата: файл `data.txt` был перемещён из директории `lab_work/level1/` в поддиректорию `lab_work/level1/level2/` (итоговая структура подтверждена в пункте 8).

## 7. Скопировать файл из одной директории в другую

Использованная команда:

```bash
cp lab_work/level1/level2/data.txt lab_work/level1/level2/level3/
```

Краткое пояснение результата: создана копия файла `data.txt` внутри каталога `lab_work/level1/level2/level3/`.

## 8. Переименовать файл

Использованная команда:

```bash
mv lab_work/level1/level2/level3/data.txt lab_work/level1/level2/level3/data_renamed.txt && ls -R lab_work
```

Полученный результат:

```text
lab_work:
level1

lab_work/level1:
level2

lab_work/level1/level2:
data.txt  level3

lab_work/level1/level2/level3:
data_renamed.txt
```

Краткое пояснение результата: команда `mv` в пределах одного каталога переименовала файл `data.txt` в `data_renamed.txt`. Рекурсивный вывод `ls -R` подтвердил итоговую структуру каталогов и расположение обоих файлов.

## 9. Сравнить содержимое двух файлов

Использованная команда:

```bash
diff -u lab_work/level1/level2/data.txt lab_work/level1/level2/level3/data_renamed.txt && echo "Файлы идентичны" && echo "pear" >> lab_work/level1/level2/level3/data_renamed.txt && diff -u lab_work/level1/level2/data.txt lab_work/level1/level2/level3/data_renamed.txt
```

Полученный результат:

```text
Файлы идентичны
--- lab_work/level1/level2/data.txt     2026-12-06 18:26:39.914000000 +0000
+++ lab_work/level1/level2/level3/data_renamed.txt      2026-12-06 18:29:44.096000000 +0000
@@ -3,3 +3,4 @@
 orange
 banana
 mango
+pear
```

Краткое пояснение результата: при первом запуске `diff -u` вернула пустой вывод и код `0`, подтвердив полную идентичность копии и оригинала. После добавления строки `pear` в `data_renamed.txt` повторный запуск `diff -u` показал добавленную строку со знаком `+`.

## 10. Отсортировать содержимое файла по возрастанию и убыванию

Использованная команда:

```bash
sort lab_work/level1/level2/data.txt && echo "---" && sort -r lab_work/level1/level2/data.txt
```

Полученный результат:

```text
apple
banana
mango
orange
zebra
---
zebra
orange
mango
banana
apple
```

Краткое пояснение результата: команда `sort` отсортировала строки файла в алфавитном порядке (по возрастанию от `apple` к `zebra`), а `sort -r` — в обратном порядке (по убыванию от `zebra` к `apple`).

## 11. Найти созданный файл по имени, не переходя вручную по всей структуре каталогов

Использованная команда:

```bash
find ~ -name "data*"
```

Полученный результат:

```text
/home/student/lab_work/level1/level2/data.txt
/home/student/lab_work/level1/level2/level3/data_renamed.txt
```

Краткое пояснение результата: утилита `find` рекурсивно просканировала домашний каталог `/home/student` и вывела полные пути ко всем файлам, соответствующим шаблону `data*`.

## 12. Удалить созданные в ходе задания файлы и каталоги

Использованная команда:

```bash
rm -rf lab_work && ls -la
```

Полученный результат:

```text
total 56
drwx------ 8 student student 4096 Dec  6 18:31 .
drwxr-xr-x 3 root    root    4096 Sep 14 22:34 ..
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

Краткое пояснение результата: команда `rm -rf lab_work` рекурсивно удалила каталог `lab_work` вместе со всеми подпапками и файлами. Последующий вывод `ls -la` подтвердил, что созданные объекты полностью удалены и домашняя директория возвращена в исходное состояние.

## Критерий приёмки

- **Команды создания каталогов и файлов:** приведены и выполнены (`mkdir -p lab_work/level1/level2/level3`, `cat > lab_work/level1/data.txt`).
- **Итоговая структура созданных каталогов:** зафиксирована выводом `ls -R lab_work` (`lab_work/level1/level2/data.txt` и `lab_work/level1/level2/level3/data_renamed.txt`).
- **Команды перемещения, копирования и переименования файла:** выполнены (`mv`, `cp`, `mv`) и подтверждены.
- **Команда сравнения двух файлов и её результат:** выполнена (`diff -u`), зафиксировано как полное совпадение, так и вывод различий (`+pear`).
- **Команды сортировки по возрастанию и убыванию:** выполнены (`sort` и `sort -r`), приведён фактический вывод.
- **Команда поиска файла по имени и результат:** выполнена (`find ~ -name "data*"`), получены полные пути к обоим файлам.
- **Подтверждение удаления созданных в ходе задания объектов:** выполнено (`rm -rf lab_work`), отсутствие каталога подтверждено выводом `ls -la`.
- **Разница между абсолютным и относительным путём:**
  - **Абсолютный путь** всегда начинается от корневого каталога файловой системы `/` и однозначно указывает на объект независимо от того, в какой директории сейчас находится пользователь (например, `/home/student/lab_work/level1/level2/data.txt` или `/tmp`).
  - **Относительный путь** строится относительно текущей рабочей директории (`pwd`) и не начинается со слеша `/` (например, `lab_work/level1/data.txt` при нахождении в `/home/student`). Для навигации в относительных путях также используются обозначения `.` (текущий каталог) и `..` (родительский каталог).
