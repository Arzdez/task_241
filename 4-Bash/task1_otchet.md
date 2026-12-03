# Рассохацкий Вадим 241 группа
# Скриптуем по полной

1) Что такое shebang?
2) Обязательно ли исполняемый файл должен иметь расширение `.sh`?
3) Напишите скрипт, который автоматически выполняет основные действия из блока «Работа с файлами».
   3.1) Скрипт должен использовать `set -euo pipefail`.
   3.2) Объясните назначение каждого из этих параметров.
   3.3) Каталог для работы должен передаваться первым аргументом скрипта.
   3.4) Если аргумент не передан — скрипт должен завершаться с понятной ошибкой и ненулевым кодом возврата.
   3.5) Повторный запуск скрипта не должен уничтожать уже существующие данные без предупреждения.
   3.6) Основные действия скрипта должны записываться в лог-файл.
4) Покажите код возврата успешно завершившегося скрипта и скрипта, завершившегося с ошибкой.

## Критерий приёмки

В отчёте должны быть:
- полный текст созданного скрипта;
- указанный shebang;
- использование `set -euo pipefail`;
- пример запуска скрипта с корректным аргументом;
- пример запуска без аргумента и код возврата;
- пример повторного запуска;
- фрагмент созданного лог-файла;
- вывод кода возврата успешного и ошибочного завершения;
- краткое описание назначения `-e`, `-u`, `-o pipefail`.

# Отчёт по практической работе: Скриптуем по полной
---

## Окружение

**Команды:**

```bash
echo "$SHELL"
bash --version | head -n 1
command -v bash env
mkdir -p ~/scripts && cd ~/scripts && pwd
```

**Результат:**

```text
[student@student-25 ~]$ echo "$SHELL"
/bin/bash
[student@student-25 ~]$ bash --version | head -n 1
GNU bash, версия 5.2.37(1)-release (x86_64-alt-linux-gnu)
[student@student-25 ~]$ command -v bash env
/usr/bin/bash
/usr/bin/env
[student@student-25 ~]$ mkdir -p ~/scripts && cd ~/scripts && pwd
/home/student/scripts

```

**Пояснение:** `bash` и `env` найдены в системе, поэтому в скрипте можно использовать `#!/usr/bin/env bash`.

---

## 1. Что такое shebang

**Shebang** (шебанг) это первая строка скрипта, которая начинается с символов `#!` и содержит путь к интерпретатору, которым нужно выполнять файл:

```bash
#!/usr/bin/env bash
```

Когда скрипт запускают как программу (`./script`), ядро Linux читает начало файла. Если там `#!`, ядро запускает указанный интерпретатор и передаёт ему путь к скрипту. Самому интерпретатору эта строка не мешает, потому что для него она обычный комментарий.

Два распространённых варианта:

| Запись | Особенность |
|--------|-------------|
| `#!/bin/bash` | путь к `bash` задан жёстко |
| `#!/usr/bin/env bash` | `env` ищет `bash` в `PATH`, поэтому запись переносимее между системами |

В работе используется `#!/usr/bin/env bash`.

---

## 2. Обязательно ли расширение `.sh`

**Нет, не обязательно.** Проверим на файле `greet` без расширения.

**Команды:**

```bash
cat > greet <<'EOF'
#!/usr/bin/env bash
echo "Привет из скрипта без расширения"
echo "Версия bash: $BASH_VERSION"
EOF
head -n 1 greet
ls -l greet
./greet; echo "rc=$?"
bash greet; echo "rc=$?"
chmod +x greet
ls -l greet
./greet; echo "rc=$?"
```

**Результат:**

```text
[student@student-25 scripts]$ cat > greet <<'EOF'
> #!/usr/bin/env bash
> echo "Привет из скрипта без расширения"
> echo "Версия bash: $BASH_VERSION"
> EOF
[student@student-25 scripts]$ head -n 1 greet
#!/usr/bin/env bash
[student@student-25 scripts]$ ls -l greet
-rw-r--r-- 1 student student 132 дек  2 13:28 greet
[student@student-25 scripts]$ ./greet; echo "rc=$?"
-bash: ./greet: Отказано в доступе
rc=126
[student@student-25 scripts]$ bash greet; echo "rc=$?"
Привет из скрипта без расширения
Версия bash: 5.2.37(1)-release
rc=0
[student@student-25 scripts]$ chmod +x greet
[student@student-25 scripts]$ ls -l greet
-rwxr-xr-x 1 student student 132 дек  2 13:28 greet
[student@student-25 scripts]$ ./greet; echo "rc=$?"
Привет из скрипта без расширения
Версия bash: 5.2.37(1)-release
rc=0

```

**Пояснение:**
- без бита исполнения `./greet` не запустился (`Отказано в доступе`, код возврата `126`), хотя первая строка файла содержит корректный shebang;
- `bash greet` сработал, потому что интерпретатор указан явно и бит исполнения не нужен;
- после `chmod +x` файл без расширения запускается как обычная программа.

Чтобы файл можно было запускать как программу, нужны бит исполнения и корректный shebang. Расширение `.sh` это только соглашение, которое помогает человеку и редакторам кода.

---

## 3. Скрипт для блока «Работа с файлами»

Скрипт `fileflow.sh` автоматизирует основные действия блока «Работа с файлами»: создание каталогов и файлов, копирование, переименование, перемещение, смену прав, удаление временного файла и вывод итогового списка.

| Шаг | Действие | Команда |
|-----|----------|---------|
| 1 | Создаёт каталоги `src`, `copies`, `final` | `mkdir -p` |
| 2 | Создаёт тестовые файлы `readme.txt`, `table.csv`, `summary.txt` | `printf >` |
| 3 | Копирует `readme.txt` в `copies` | `cp` |
| 4 | Переименовывает `table.csv` в `table_v2.csv` | `mv` |
| 5 | Перемещает `summary.txt` в `final` | `mv` |
| 6 | Меняет права на `readme.txt` (600) | `chmod` |
| 7 | Создаёт и удаляет временный файл `scratch.tmp` | `rm` |
| 8 | Выводит итоговый список файлов | `find`, `sort` |

### Полный текст скрипта

```bash
#!/usr/bin/env bash
#
# fileflow.sh - автоматизация основных действий блока «Работа с файлами».
# Использование: ./fileflow.sh <рабочий_каталог>
#
# Скрипт:
#   1. создаёт каталоги src, copies, final;
#   2. создаёт тестовые файлы;
#   3. копирует, переименовывает и перемещает файлы;
#   4. меняет права доступа;
#   5. создаёт и удаляет временный файл (только свой);
#   6. выводит итоговый список файлов.
# Существующие файлы не перезаписываются: если цель уже есть,
# действие пропускается с предупреждением.

set -euo pipefail

PROG=$(basename "$0")

print_usage() {
    echo "Использование: $PROG <рабочий_каталог>" >&2
}

# --- проверка аргумента --------------------------------------------------
if [ "$#" -lt 1 ] || [ -z "$1" ]; then
    echo "Ошибка: не передан рабочий каталог." >&2
    print_usage
    exit 1
fi

BASE=$1

if [ -e "$BASE" ] && [ ! -d "$BASE" ]; then
    echo "Ошибка: '$BASE' существует, но это не каталог." >&2
    exit 2
fi

mkdir -p "$BASE"
LOG="$BASE/fileflow.log"

# --- запись в лог и на экран ---------------------------------------------
note() {
    printf '%s [%s] %s\n' "$(date '+%F %T')" "$PROG" "$*" | tee -a "$LOG"
}

# --- создание файла без перезаписи ---------------------------------------
make_file() {
    local path=$1 text=$2
    if [ -e "$path" ]; then
        note "ПРЕДУПРЕЖДЕНИЕ: $path уже существует, не перезаписываю"
    else
        printf '%s\n' "$text" > "$path"
        note "Создан файл: $path"
    fi
}

# --- копирование без перезаписи ------------------------------------------
copy_safe() {
    local from=$1 to=$2
    if [ ! -e "$from" ]; then
        note "Пропуск: $from отсутствует, копировать нечего"
    elif [ -e "$to" ]; then
        note "ПРЕДУПРЕЖДЕНИЕ: $to уже существует, копирование пропущено"
    else
        cp "$from" "$to"
        note "Скопирован: ${from#"$BASE"/} -> ${to#"$BASE"/}"
    fi
}

# --- перемещение/переименование без перезаписи ---------------------------
move_safe() {
    local from=$1 to=$2
    if [ ! -e "$from" ]; then
        note "Пропуск: $from отсутствует, перемещать нечего"
    elif [ -e "$to" ]; then
        note "ПРЕДУПРЕЖДЕНИЕ: $to уже существует, перемещение пропущено"
    else
        mv "$from" "$to"
        note "Перемещён: ${from#"$BASE"/} -> ${to#"$BASE"/}"
    fi
}

note "=== Старт. Рабочий каталог: $BASE ==="

# 1. Каталоги (mkdir -p не трогает уже существующие)
mkdir -p "$BASE/src" "$BASE/copies" "$BASE/final"
note "Каталоги src, copies, final готовы"

# 2. Тестовые файлы. Если файл уже был переименован или перемещён
#    при прошлом запуске, заново его не создаём.
make_file "$BASE/src/readme.txt" "Описание лабораторной работы"

if [ -e "$BASE/src/table_v2.csv" ]; then
    note "ПРЕДУПРЕЖДЕНИЕ: table_v2.csv уже есть, table.csv заново не создаю"
else
    make_file "$BASE/src/table.csv" "id,name,value"
fi

if [ -e "$BASE/final/summary.txt" ]; then
    note "ПРЕДУПРЕЖДЕНИЕ: summary.txt уже в final, заново не создаю"
else
    make_file "$BASE/src/summary.txt" "Краткий итог"
fi

# 3. Копирование
copy_safe "$BASE/src/readme.txt" "$BASE/copies/readme.txt"

# 4. Переименование
move_safe "$BASE/src/table.csv" "$BASE/src/table_v2.csv"

# 5. Перемещение
move_safe "$BASE/src/summary.txt" "$BASE/final/summary.txt"

# 6. Права доступа (операция повторяема и данные не стирает)
if [ -e "$BASE/src/readme.txt" ]; then
    chmod 600 "$BASE/src/readme.txt"
    note "Права src/readme.txt: 600"
fi

# 7. Временный файл: удаляем только тот, который создали сами
TMP="$BASE/src/scratch.tmp"
if [ -e "$TMP" ]; then
    note "ПРЕДУПРЕЖДЕНИЕ: $TMP уже существует (не наш файл), не удаляю"
else
    : > "$TMP"
    note "Создан временный файл: $TMP"
    rm "$TMP"
    note "Удалён временный файл: $TMP"
fi

# 8. Итоговый список (pipefail: сбой find не останется незамеченным)
note "Итоговый список файлов:"
find "$BASE" -type f ! -name 'fileflow.log' | sort | while read -r f; do
    note "  ${f#"$BASE"/}"
done

note "=== Завершено успешно ==="
```

**Подготовка и проверка:**

```bash
chmod +x ~/scripts/fileflow.sh
head -n 1 ~/scripts/fileflow.sh
ls -l ~/scripts/fileflow.sh
bash -n ~/scripts/fileflow.sh && echo "Синтаксис OK"
```

**Результат:**

```text
[student@student-25 scripts]$ head -n 1 ~/scripts/fileflow.sh
#!/usr/bin/env bash
[student@student-25 scripts]$ ls -l ~/scripts/fileflow.sh
-rwxr-xr-x 1 student student 4455 дек  2 13:34 /home/student/scripts/fileflow.sh
[student@student-25 scripts]$ bash -n ~/scripts/fileflow.sh && echo "Синтаксис OK"
Синтаксис OK

```

**Пояснение:** `bash -n` только проверяет синтаксис и скрипт не выполняет.

### 3.1–3.2. `set -euo pipefail` и назначение параметров

В начале скрипта (после shebang и комментариев) указана строка:

```bash
set -euo pipefail
```

| Параметр | Назначение |
|----------|------------|
| `-e` (`errexit`) | Скрипт сразу завершается, если любая команда вернула ненулевой код. Ошибка не остаётся незамеченной, и скрипт не продолжает работу с неверным состоянием. |
| `-u` (`nounset`) | Обращение к неопределённой переменной считается ошибкой. Это защищает от опечаток в именах переменных. |
| `-o pipefail` | Код возврата конвейера (`a \| b \| c`) становится ненулевым, если ошибкой завершилась любая из команд, а не только последняя. |

**Проверка каждого параметра на практике:**

```bash
bash -c 'echo до; false; echo после'; echo "rc=$?"
bash -c 'set -e; echo до; false; echo после'; echo "rc=$?"
bash -c 'echo "[$UNDEF_VAR]"; echo "без -u идёт дальше"'; echo "rc=$?"
bash -c 'set -u; echo "[$UNDEF_VAR]"; echo после'; echo "rc=$?"
bash -c 'false | true'; echo "rc=$?"
bash -c 'set -o pipefail; false | true'; echo "rc=$?"
```

**Результат:**

```text
[student@student-25 scripts]$ bash -c 'echo до; false; echo после'; echo "rc=$?"
до
после
rc=0
[student@student-25 scripts]$ bash -c 'set -e; echo до; false; echo после'; echo "rc=$?"
до
rc=1
[student@student-25 scripts]$ bash -c 'echo "[$UNDEF_VAR]"; echo "без -u идёт дальше"'; echo "rc=$?"
[]
без -u идёт дальше
rc=0
[student@student-25 scripts]$ bash -c 'set -u; echo "[$UNDEF_VAR]"; echo после'; echo "rc=$?"
bash: строка 1: UNDEF_VAR: не заданы границы переменной
rc=127
[student@student-25 scripts]$ bash -c 'false | true'; echo "rc=$?"
rc=0
[student@student-25 scripts]$ bash -c 'set -o pipefail; false | true'; echo "rc=$?"
rc=1

```

**Пояснение:**
- без `-e` команда `false` не останавливает скрипт (выводится `после`), а с `-e` скрипт остановился на ней;
- без `-u` неопределённая переменная даёт пустую строку, с `-u` скрипт остановлен сообщением `UNDEF_VAR: не заданы границы переменной` (код возврата в этой версии bash `127`);
- без `pipefail` ошибка `false` в конвейере `false | true` скрыта (`rc=0`), а с `pipefail` она видна (`rc=1`).

В скрипте это важно, например, для конвейера `find ... | sort | while read ...`: если `find` завершится с ошибкой, благодаря `pipefail` скрипт не сообщит об успехе.

### 3.3–3.4. Каталог первым аргументом и обработка ошибки

Каталог берётся из `$1`. Проверка числа аргументов выполняется до обращения к `$1`, иначе `set -u` остановил бы скрипт с малопонятным сообщением. Если аргумента нет или он пустой, скрипт выводит понятную ошибку и подсказку в `stderr` и завершается с кодом `1`. Если указанный путь существует, но это не каталог, возвращается код `2`.

```bash
if [ "$#" -lt 1 ] || [ -z "$1" ]; then
    echo "Ошибка: не передан рабочий каталог." >&2
    print_usage
    exit 1
fi
```

### 3.5. Защита существующих данных

Скрипт ничего не перезаписывает и не удаляет без предупреждения:
- `mkdir -p` не ругается и не трогает уже существующий каталог;
- файлы создаются функцией `make_file`, которая при существующем файле пишет `ПРЕДУПРЕЖДЕНИЕ` и пропускает действие;
- перед `cp` и `mv` функции `copy_safe` и `move_safe` проверяют, что целевого файла ещё нет;
- файлы, которые при первом запуске были переименованы или перемещены (`table_v2.csv`, `final/summary.txt`), при повторном запуске заново не создаются;
- `scratch.tmp` удаляется, только если скрипт сам создал его в этом запуске.

### 3.6. Лог-файл

Функция `note` записывает каждое действие в файл `<рабочий_каталог>/fileflow.log` (с датой и временем) и одновременно выводит его на экран через `tee -a`. Ключ `-a` дописывает в конец, поэтому история всех запусков сохраняется.

---

## 4. Запуск скрипта и коды возврата

### Запуск с корректным аргументом (первый запуск)

Сначала убедимся, что каталога ещё нет.

**Команды:**

```bash
ls -d ~/work_lab
./fileflow.sh ~/work_lab
echo "Код возврата: $?"
ls -lR ~/work_lab
```

**Результат:**

```text
[student@student-25 scripts]$ ls -d ~/work_lab
ls: невозможно получить доступ к '/home/student/work_lab': Нет такого файла или каталога
[student@student-25 scripts]$ ./fileflow.sh ~/work_lab
2026-12-02 13:41:24 [fileflow.sh] === Старт. Рабочий каталог: /home/student/work_lab ===
2026-12-02 13:41:24 [fileflow.sh] Каталоги src, copies, final готовы
2026-12-02 13:41:24 [fileflow.sh] Создан файл: /home/student/work_lab/src/readme.txt
2026-12-02 13:41:24 [fileflow.sh] Создан файл: /home/student/work_lab/src/table.csv
2026-12-02 13:41:24 [fileflow.sh] Создан файл: /home/student/work_lab/src/summary.txt
2026-12-02 13:41:24 [fileflow.sh] Скопирован: src/readme.txt -> copies/readme.txt
2026-12-02 13:41:24 [fileflow.sh] Перемещён: src/table.csv -> src/table_v2.csv
2026-12-02 13:41:24 [fileflow.sh] Перемещён: src/summary.txt -> final/summary.txt
2026-12-02 13:41:24 [fileflow.sh] Права src/readme.txt: 600
2026-12-02 13:41:24 [fileflow.sh] Создан временный файл: /home/student/work_lab/src/scratch.tmp
2026-12-02 13:41:24 [fileflow.sh] Удалён временный файл: /home/student/work_lab/src/scratch.tmp
2026-12-02 13:41:24 [fileflow.sh] Итоговый список файлов:
2026-12-02 13:41:24 [fileflow.sh]   copies/readme.txt
2026-12-02 13:41:24 [fileflow.sh]   final/summary.txt
2026-12-02 13:41:24 [fileflow.sh]   src/readme.txt
2026-12-02 13:41:24 [fileflow.sh]   src/table_v2.csv
2026-12-02 13:41:24 [fileflow.sh] === Завершено успешно ===
[student@student-25 scripts]$ echo "Код возврата: $?"
Код возврата: 0
[student@student-25 scripts]$ ls -lR ~/work_lab
/home/student/work_lab:
итого 16
drwxr-xr-x 2 student student 4096 дек  2 13:41 copies
-rw-r--r-- 1 student student 1408 дек  2 13:41 fileflow.log
drwxr-xr-x 2 student student 4096 дек  2 13:41 final
drwxr-xr-x 2 student student 4096 дек  2 13:41 src

/home/student/work_lab/copies:
итого 4
-rw-r--r-- 1 student student 55 дек  2 13:41 readme.txt

/home/student/work_lab/final:
итого 4
-rw-r--r-- 1 student student 24 дек  2 13:41 summary.txt

/home/student/work_lab/src:
итого 8
-rw------- 1 student student 55 дек  2 13:41 readme.txt
-rw-r--r-- 1 student student 14 дек  2 13:41 table_v2.csv
```

**Пояснение:** `readme.txt` получил права 600 (`-rw-------`), `table.csv` переименован в `table_v2.csv`, `summary.txt` перемещён в `final`, копия `readme.txt` лежит в `copies`, временный файл создан и удалён. Код возврата `0` означает успешное завершение. Итоговый список содержит четыре файла: `copies/readme.txt`, `final/summary.txt`, `src/readme.txt`, `src/table_v2.csv` (`scratch.tmp` создан и сразу удалён, `table.csv` и `summary.txt` переименован и перемещён соответственно).

### Запуск без аргумента и с некорректными аргументами

**Команды:**

```bash
./fileflow.sh; echo "Код возврата: $?"
./fileflow.sh ""; echo "Код возврата: $?"
./fileflow.sh ~/scripts/greet; echo "Код возврата: $?"
```

**Результат:**

```text
[student@student-25 scripts]$ ./fileflow.sh; echo "Код возврата: $?"
Ошибка: не передан рабочий каталог.
Использование: fileflow.sh <рабочий_каталог>
Код возврата: 1
[student@student-25 scripts]$ ./fileflow.sh ""; echo "Код возврата: $?"
Ошибка: не передан рабочий каталог.
Использование: fileflow.sh <рабочий_каталог>
Код возврата: 1
[student@student-25 scripts]$ ./fileflow.sh ~/scripts/greet; echo "Код возврата: $?"
Ошибка: '/home/student/scripts/greet' существует, но это не каталог.
Код возврата: 2

```

**Пояснение:** без аргумента и с пустым аргументом скрипт выводит понятную ошибку и завершается с кодом `1`. Если передан путь к файлу, а не к каталогу, код возврата `2`.

### Повторный запуск

Чтобы показать, что существующие данные не уничтожаются, в `readme.txt` перед запуском дописывается строка-маркер. Права файла 600 позволяют владельцу и читать, и писать.

**Команды:**

```bash
echo "МАРКЕР: не затирать" >> ~/work_lab/src/readme.txt
cat ~/work_lab/src/readme.txt
./fileflow.sh ~/work_lab; echo "Код возврата: $?"
cat ~/work_lab/src/readme.txt
```

**Результат:**

```text
[student@student-25 scripts]$ echo "МАРКЕР: не затирать" >> ~/work_lab/src/readme.txt
[student@student-25 scripts]$ cat ~/work_lab/src/readme.txt
Описание лабораторной работы
МАРКЕР: не затирать
[student@student-25 scripts]$ ./fileflow.sh ~/work_lab; echo "Код возврата: $?"
2026-12-02 13:42:30 [fileflow.sh] === Старт. Рабочий каталог: /home/student/work_lab ===
2026-12-02 13:42:30 [fileflow.sh] Каталоги src, copies, final готовы
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: /home/student/work_lab/src/readme.txt уже существует, не перезаписываю
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: table_v2.csv уже есть, table.csv заново не создаю
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: summary.txt уже в final, заново не создаю
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: /home/student/work_lab/copies/readme.txt уже существует, копирование пропущено
2026-12-02 13:42:30 [fileflow.sh] Пропуск: /home/student/work_lab/src/table.csv отсутствует, перемещать нечего
2026-12-02 13:42:30 [fileflow.sh] Пропуск: /home/student/work_lab/src/summary.txt отсутствует, перемещать нечего
2026-12-02 13:42:30 [fileflow.sh] Права src/readme.txt: 600
2026-12-02 13:42:30 [fileflow.sh] Создан временный файл: /home/student/work_lab/src/scratch.tmp
2026-12-02 13:42:30 [fileflow.sh] Удалён временный файл: /home/student/work_lab/src/scratch.tmp
2026-12-02 13:42:30 [fileflow.sh] Итоговый список файлов:
2026-12-02 13:42:30 [fileflow.sh]   copies/readme.txt
2026-12-02 13:42:30 [fileflow.sh]   final/summary.txt
2026-12-02 13:42:30 [fileflow.sh]   src/readme.txt
2026-12-02 13:42:30 [fileflow.sh]   src/table_v2.csv
2026-12-02 13:42:30 [fileflow.sh] === Завершено успешно ===
Код возврата: 0
[student@student-25 scripts]$ cat ~/work_lab/src/readme.txt
Описание лабораторной работы
МАРКЕР: не затирать

```

**Пояснение:** существующие файлы не перезаписаны: скрипт выдал четыре предупреждения (`readme.txt`, `table_v2.csv`, `summary.txt`, `copies/readme.txt`), а строка-маркер в `readme.txt` осталась на месте. Строки `Пропуск: ... отсутствует` появились потому, что `table.csv` и `summary.txt` при первом запуске уже были переименован и перемещён, и переименовывать с перемещением в этот раз нечего. Временный файл создан и удалён заново. Код возврата `0`.

### Фрагмент лог-файла

**Команды:**

```bash
wc -l ~/work_lab/fileflow.log
head -n 9 ~/work_lab/fileflow.log
grep ПРЕДУПРЕЖДЕНИЕ ~/work_lab/fileflow.log
```

**Результат:**

```text
[student@student-25 scripts]$ wc -l ~/work_lab/fileflow.log
34 /home/student/work_lab/fileflow.log
[student@student-25 scripts]$ head -n 9 ~/work_lab/fileflow.log
2026-12-02 13:41:24 [fileflow.sh] === Старт. Рабочий каталог: /home/student/work_lab ===
2026-12-02 13:41:24 [fileflow.sh] Каталоги src, copies, final готовы
2026-12-02 13:41:24 [fileflow.sh] Создан файл: /home/student/work_lab/src/readme.txt
2026-12-02 13:41:24 [fileflow.sh] Создан файл: /home/student/work_lab/src/table.csv
2026-12-02 13:41:24 [fileflow.sh] Создан файл: /home/student/work_lab/src/summary.txt
2026-12-02 13:41:24 [fileflow.sh] Скопирован: src/readme.txt -> copies/readme.txt
2026-12-02 13:41:24 [fileflow.sh] Перемещён: src/table.csv -> src/table_v2.csv
2026-12-02 13:41:24 [fileflow.sh] Перемещён: src/summary.txt -> final/summary.txt
2026-12-02 13:41:24 [fileflow.sh] Права src/readme.txt: 600
[student@student-25 scripts]$ grep ПРЕДУПРЕЖДЕНИЕ ~/work_lab/fileflow.log
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: /home/student/work_lab/src/readme.txt уже существует, не перезаписываю
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: table_v2.csv уже есть, table.csv заново не создаю
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: summary.txt уже в final, заново не создаю
2026-12-02 13:42:30 [fileflow.sh] ПРЕДУПРЕЖДЕНИЕ: /home/student/work_lab/copies/readme.txt уже существует, копирование пропущено
```

**Пояснение:** лог накапливает записи обоих запусков: 34 строки (по 17 на каждый запуск). Записи первого запуска (13:41:24) показывают создание, копирование, переименование и перемещение, а через `grep` видны четыре предупреждения повторного запуска (13:42:30).

### Сводка кодов возврата

| Ситуация | Код возврата |
|----------|--------------|
| Успешное выполнение (первый и повторный запуск) | `0` |
| Аргумент не передан или пустой | `1` |
| Указанный путь не является каталогом | `2` |

Код возврата последней команды хранится в переменной `$?`: `0` означает успех, любое ненулевое значение ошибку.

---