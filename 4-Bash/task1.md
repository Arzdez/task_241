# скриптуем по полной

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/4-Bash/task1.md)

## 1. что такое shebang?

Shebang — первая строка скрипта, начинающаяся с `#!`. При прямом запуске система использует указанный в ней интерпретатор. В строке `#!/usr/bin/env bash` программа `env` находит `bash` по `PATH`.

## 2. нужно ли расширение .sh?

Расширение `.sh` необязательно. Для прямого запуска нужен исполняемый файл.

## 3. как автоматизировать работу с файлами?

Скрипт создаёт, переносит, копирует и проверяет файл. При каждом действии он дописывает строку в журнал.

```bash
#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || -z $1 ]]; then
    echo "Использование: $0 РАБОЧИЙ_КАТАЛОГ" >&2
    exit 2
fi

mkdir -p -- "$1"
if ! mkdir -- "$1/file-lab"; then
    echo "Не удалось создать $1/file-lab. Существующие файлы сохранены." >&2
    exit 1
fi

cd -- "$1/file-lab"
mkdir input output
echo 'Созданы каталоги input и output' > operations.log

echo pear > input/fruit.txt
echo apple >> input/fruit.txt
echo 'Создан файл fruit.txt' >> operations.log

mv input/fruit.txt output/fruit.txt
cp output/fruit.txt input/fruit-copy.txt
echo 'Файл перенесён и скопирован' >> operations.log

diff output/fruit.txt input/fruit-copy.txt
sort input/fruit-copy.txt
find . -name fruit-copy.txt
echo 'Копия сравнена, отсортирована и найдена' >> operations.log
```

### 3.1-3.2. что меняет set -euo pipefail?

`-e` завершает скрипт при ненулевом коде обычной команды. Проверка `if ! mkdir ...` обрабатывает код явно, поэтому сообщение об ошибке успевает вывестись. `-u` делает обращение к незаданной переменной ошибкой. С `pipefail` конвейер получает код последней завершившейся с ошибкой команды по порядку записи.

### 3.3. как передать рабочий каталог?

Рабочий каталог передаётся первым аргументом.

```bash
/home/lab/aos-file-lab.sh /tmp/tmp.WqYnjjwpbI
```

```text
apple
pear
./input/fruit-copy.txt
```

```bash
echo $?
```

```text
0
```

### 3.4. что происходит, если аргумент отсутствует?

`$#` содержит число аргументов. При отсутствии аргумента первая часть условия уже истинна, поэтому Bash пропускает проверку `$1`. Скрипт отправляет подсказку в stderr через `>&2` и возвращает код `2`.

```bash
/home/lab/aos-file-lab.sh
```

```text
Использование: /home/lab/aos-file-lab.sh РАБОЧИЙ_КАТАЛОГ
```

```bash
echo $?
```

```text
2
```

### 3.5. что происходит при повторном запуске?

Если подкаталог `file-lab` уже существует, скрипт прекращает работу с кодом 1 до записи файлов.

```bash
/home/lab/aos-file-lab.sh /tmp/tmp.WqYnjjwpbI
```

```text
mkdir: cannot create directory '/tmp/tmp.WqYnjjwpbI/file-lab': File exists
Не удалось создать /tmp/tmp.WqYnjjwpbI/file-lab. Существующие файлы сохранены.
```

```bash
echo $?
```

```text
1
```

### 3.6. что попало в журнал работы?

В журнале остались основные действия первого запуска.

```bash
cat /tmp/tmp.WqYnjjwpbI/file-lab/operations.log
```

```text
Созданы каталоги input и output
Создан файл fruit.txt
Файл перенесён и скопирован
Копия сравнена, отсортирована и найдена
```

## 4. какие коды возврата показаны при успехе и ошибке?

`echo $?` показал 0 при успехе, 1 при повторном запуске и 2 без аргумента.
