# Рассохацкий Вадим 241 группа
# Перенаправляем

1) Как работают операторы `>` и `>>`?
2) Что такое стандартные потоки `stdin`, `stdout`, `stderr`?
3) Вывести содержимое файла, не используя текстовые редакторы.
4) Создать файл с содержимым, не используя текстовый редактор.
5) На примере подходящих команд:
   5.1) перенаправить только `stdout` в файл;
   5.2) перенаправить только `stderr` в файл;
   5.3) перенаправить `stdout` и `stderr` в один файл;
   5.4) перенаправить `stdout` и `stderr` в разные файлы.
6) Чем отличаются `stdout` и `stderr`?
7) Что такое `stdin`? Покажите пример передачи данных команде через стандартный ввод.
8) Как отправить весь ненужный вывод команды в `/dev/null`?
9) Чем отличается конвейер `|` от перенаправления `>`?
10) Соберите команду из двух или трёх программ через `|`, чтобы результат одной команды обрабатывался следующей.

## Критерий приёмки

В отчёте должны быть:
- примеры использования `>` и `>>`;
- пример перенаправления только `stdout`;
- пример перенаправления только `stderr`;
- пример объединения `stdout` и `stderr`;
- пример раздельного перенаправления `stdout` и `stderr`;
- пример передачи данных через `stdin`;
- пример использования `/dev/null`;
- пример конвейера из двух или более команд;
- краткое описание назначения `stdin`, `stdout`, `stderr` и файловых дескрипторов 0, 1, 2.

# Отчет по практической работе: Перенаправление ввода-вывода и конвейеры
## 1. Операторы `>` и `>>`

- `>` направляет вывод команды в файл. Если файла нет, он создаётся, если есть, его содержимое заменяется.
- `>>` тоже пишет в файл, но добавляет текст в конец, ничего не стирая.

**Команды:**

```bash
mkdir -p ~/lab_io && cd ~/lab_io
pwd
echo "Строка А" > data.txt
cat data.txt
echo "Строка Б" >> data.txt
cat data.txt
echo "Строка В" > data.txt
cat data.txt
```

**Результат:**

```text
[student@student-25 ~]$ mkdir -p ~/lab_io && cd ~/lab_io
[student@student-25 lab_io]$ pwd
/home/student/lab_io
[student@student-25 lab_io]$ echo "Строка А" > data.txt
[student@student-25 lab_io]$ cat data.txt
Строка А
[student@student-25 lab_io]$ echo "Строка Б" >> data.txt
[student@student-25 lab_io]$ cat data.txt
Строка А
Строка Б
[student@student-25 lab_io]$ echo "Строка В" > data.txt
[student@student-25 lab_io]$ cat data.txt
Строка В
```

**Пояснение:** первая команда с `>` создала `data.txt`, `>>` добавила вторую строку, а повторный `>` стёр всё и оставил только «Строка В».

---

## 2. Стандартные потоки `stdin`, `stdout`, `stderr`

У каждого запущенного процесса есть три потока, которые обозначаются файловыми дескрипторами (числами):

| Поток | Дескриптор | Назначение | Куда идёт по умолчанию |
|-------|-----------|------------|------------------------|
| `stdin` | 0 | входные данные программы | клавиатура |
| `stdout` | 1 | обычный результат работы | экран терминала |
| `stderr` | 2 | сообщения об ошибках и диагностика | экран терминала |

---

## 3. Вывод содержимого файла без текстового редактора

**Команды:**

```bash
echo "Строка Г" >> data.txt
echo "Строка Д" >> data.txt
cat data.txt
head -n 1 data.txt
tail -n 1 data.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ echo "Строка Г" >> data.txt
[student@student-25 lab_io]$ echo "Строка Д" >> data.txt
[student@student-25 lab_io]$ cat data.txt
Строка В
Строка Г
Строка Д
[student@student-25 lab_io]$ head -n 1 data.txt
Строка В
[student@student-25 lab_io]$ tail -n 1 data.txt
Строка Д
```

**Пояснение:** сначала в файл дописаны две строки, поэтому в нём стало три. `cat` печатает файл целиком, `head -n 1` только первую строку («Строка В»), `tail -n 1` только последнюю («Строка Д»).

---

## 4. Создание файла с содержимым без текстового редактора

**Команды:**

```bash
echo "Файл создан через echo" > hello.txt
cat hello.txt
cat > fruits.txt <<'EOF'
яблоко
груша
банан
EOF
cat fruits.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ echo "Файл создан через echo" > hello.txt
[student@student-25 lab_io]$ cat hello.txt
Файл создан через echo
[student@student-25 lab_io]$ cat > fruits.txt <<'EOF'
> яблоко
> груша
> банан
> EOF
[student@student-25 lab_io]$ cat fruits.txt
яблоко
груша
банан
```

**Пояснение:** однострочный файл создан через `echo` и `>`, многострочный через here-document (`<<'EOF'`): текст читается до строки `EOF`.

---

## 5. Перенаправление потоков

Для примеров нужна команда, которая даёт и результат, и ошибку. Файл `data.txt` существует, а `missing.txt` нет.

### 5.1. Только `stdout` в файл

**Команды:**

```bash
ls -l data.txt 1> out_only.txt
cat out_only.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ ls -l data.txt 1> out_only.txt
[student@student-25 lab_io]$ cat out_only.txt
-rw-r--r-- 1 student student 48 ноя 27 16:43 data.txt
```

**Пояснение:** на экран ничего не вышло, результат `ls` оказался в файле.

### 5.2. Только `stderr` в файл

**Команды:**

```bash
ls missing.txt 2> err_only.txt
cat err_only.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ ls missing.txt 2> err_only.txt
[student@student-25 lab_io]$ cat err_only.txt
ls: невозможно получить доступ к 'missing.txt': Нет такого файла или каталога
```

**Пояснение:** сообщение об ошибке записано в файл через `2>`, на экране пусто.

### 5.3. `stdout` и `stderr` в один файл

**Команды:**

```bash
ls -l data.txt missing.txt &> both.txt
cat both.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ ls -l data.txt missing.txt &> both.txt
[student@student-25 lab_io]$ cat both.txt
ls: невозможно получить доступ к 'missing.txt': Нет такого файла или каталога
-rw-r--r-- 1 student student 48 ноя 27 16:43 data.txt
```

**Пояснение:** `&>` собрал оба потока в один файл (в классической записи это `> both.txt 2>&1`). Ошибка стоит выше результата, потому что `ls` сначала сообщает об отсутствующем файле, а потом печатает список.

### 5.4. `stdout` и `stderr` в разные файлы

**Команды:**

```bash
ls -l data.txt missing.txt 1> ok.log 2> fail.log
cat ok.log
cat fail.log
```

**Результат:**

```text
[student@student-25 lab_io]$ ls -l data.txt missing.txt 1> ok.log 2> fail.log
[student@student-25 lab_io]$ cat ok.log
-rw-r--r-- 1 student student 48 ноя 27 16:43 data.txt
[student@student-25 lab_io]$ cat fail.log
ls: невозможно получить доступ к 'missing.txt': Нет такого файла или каталога
```

**Пояснение:** результат попал в `ok.log`, ошибка в `fail.log`.

---

## 6. Чем отличаются `stdout` и `stderr`

`stdout` предназначен для полезного результата команды, `stderr` для ошибок и диагностики. Это два независимых потока, поэтому их можно направлять в разные места: результат обрабатывать дальше или сохранять, а ошибки смотреть отдельно либо скрывать. Пример из пункта 5.4 это показывает.

---

## 7. `stdin` и передача данных через стандартный ввод

`stdin` (дескриптор 0) это поток, из которого программа читает данные. Оператор `<` подаёт на него содержимое файла.

**Команды:**

```bash
sort < fruits.txt
wc -l < fruits.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ sort < fruits.txt
банан
груша
яблоко
[student@student-25 lab_io]$ wc -l < fruits.txt
3
```

**Пояснение:** `sort` и `wc` получили данные не как имя файла в аргументе, а через `stdin`. Это видно по выводу `wc -l`: он напечатал только число `3`, без имени файла (с аргументом `wc -l fruits.txt` имя было бы выведено).

---

## 8. Отправка ненужного вывода в `/dev/null`

`/dev/null` это специальный файл, который отбрасывает всё, что в него записывают.

**Команды:**

```bash
ls missing.txt &> /dev/null
echo $?
ls -l data.txt missing.txt 2> /dev/null
```

**Результат:**

```text
[student@student-25 lab_io]$ ls missing.txt &> /dev/null
[student@student-25 lab_io]$ echo $?
2
[student@student-25 lab_io]$ ls -l data.txt missing.txt 2> /dev/null
-rw-r--r-- 1 student student 48 ноя 27 16:43 data.txt
```

**Пояснение:** чтобы отбросить весь вывод команды, нужно направить в `/dev/null` оба потока: `&> /dev/null` (в классической записи `> /dev/null 2>&1`). В первой команде был только поток ошибок, поэтому на экране не осталось ничего. Код возврата `$?` равен `2`, то есть команда всё равно завершилась с ошибкой, а `/dev/null` скрыл только вывод. Во второй команде `2> /dev/null` скрыл только ошибку, а результат для `data.txt` остался на экране.

---

## 9. Чем отличается конвейер `|` от перенаправления `>`

- Конвейер `|` передаёт `stdout` одной команды на `stdin` другой, промежуточный файл не нужен.
- Перенаправление `>` сохраняет вывод команды в файл на диске.

**Команды:**

```bash
ls | sort -r
ls > files.txt
cat files.txt
```

**Результат:**

```text
[student@student-25 lab_io]$ ls | sort -r
out_only.txt
ok.log
hello.txt
fruits.txt
fail.log
err_only.txt
data.txt
both.txt
[student@student-25 lab_io]$ ls > files.txt
[student@student-25 lab_io]$ cat files.txt
both.txt
data.txt
err_only.txt
fail.log
files.txt
fruits.txt
hello.txt
ok.log
out_only.txt
```

**Пояснение:** в первом случае вывод `ls` обработала команда `sort -r` и результат сразу вышел на экран. Во втором вывод сохранён в `files.txt`. Сам `files.txt` попадает в список, потому что оболочка создаёт файл до запуска `ls`.

---

## 10. Конвейер из нескольких программ

**Команды:**

```bash
cat data.txt fruits.txt | grep "а" | wc -l
```

**Результат:**

```text
[student@student-25 lab_io]$ cat data.txt fruits.txt | grep "а" | wc -l
5
```

**Пояснение:** `cat` выводит содержимое двух файлов (6 строк), `grep` оставляет строки с буквой «а», `wc -l` их считает. Подходят 3 строки из `data.txt` и «груша», «банан» из `fruits.txt`, а «яблоко» буквы «а» не содержит, поэтому результат 5.

---

## Удаление рабочего каталога

**Команды:**

```bash
cd ~ && rm -r ~/lab_io && ls -d ~/lab_io
```

**Результат:**

```text
[student@student-25 lab_io]$ cd ~ && rm -r ~/lab_io && ls -d ~/lab_io
rm: спуститься в каталог '/home/student/lab_io'? y
rm: удалить обычный файл '/home/student/lab_io/data.txt'? y
rm: удалить обычный файл '/home/student/lab_io/both.txt'? y
rm: удалить обычный файл '/home/student/lab_io/fruits.txt'? y
rm: удалить обычный файл '/home/student/lab_io/out_only.txt'? y
rm: удалить обычный файл '/home/student/lab_io/hello.txt'? y
rm: удалить обычный файл '/home/student/lab_io/fail.log'? y
rm: удалить обычный файл '/home/student/lab_io/files.txt'? y
rm: удалить обычный файл '/home/student/lab_io/ok.log'? y
rm: удалить обычный файл '/home/student/lab_io/err_only.txt'? y
rm: удалить каталог '/home/student/lab_io'? y
ls: невозможно получить доступ к '/home/student/lab_io': Нет такого файла или каталога
```

**Пояснение:** `rm -r` удалил каталог `lab_io` со всеми файлами. На сервере `rm` запрашивает подтверждение перед каждым удалением, поэтому на каждый вопрос был дан ответ `y`. Последняя команда `ls -d` сообщает, что каталога больше нет, значит, удаление прошло успешно.