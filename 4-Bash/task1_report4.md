# Брандт Егор, 241 группа

# Скриптуем по полной

1. Объяснить, что такое shebang.
2. Проверить, нужен ли исполняемому скрипту суффикс .sh.
3. Написать скрипт для основных операций с файлами. Рабочий каталог передаётся первым аргументом. Скрипт использует строгий режим Bash, сохраняет существующие данные при повторном запуске и записывает основные действия в журнал.
4. Показать коды возврата успешного и ошибочного запуска.

## Критерии приёмки

- Полный текст скрипта с shebang и set -euo pipefail.
- Пояснение параметров -e, -u и -o pipefail.
- Пример запуска с рабочим каталогом и код 0.
- Пример запуска без аргумента, сообщение об ошибке и ненулевой код.
- Повторный запуск с проверкой сохранности файла.
- Фрагмент журнала.

# Отчёт по практической работе «Скриптуем по полной»

## 1. Для чего нужен shebang

Shebang находится в первой строке скрипта и начинается с #!. Он указывает, какой интерпретатор используется при прямом запуске. Строка #!/usr/bin/env bash запускает Bash, который env находит в PATH.

## 2. Запуск скрипта без расширения

### Рабочий каталог

**Команды**

```bash
lab=$(mktemp -d "$HOME/bash-lab.XXXXXXXX")
cd -- "$lab"
pwd
```

**Результат**

```text
[student@student-08 ~]$ lab=$(mktemp -d "$HOME/bash-lab.XXXXXXXX")
[student@student-08 ~]$ cd -- "$lab"
[student@student-08 bash-lab.82VTrK7f]$ pwd
/home/student/bash-lab.82VTrK7f
```

**Пояснение**

Для работы создал отдельный каталог в домашней директории и перешёл в него.

### Пример запуска

**Команды**

```bash
cat > greet <<'GREET'
#!/usr/bin/env bash
printf '%s\n' 'Привет из скрипта без расширения'
GREET
chmod +x greet
head -n 1 greet
./greet
```

**Результат**

```text
[student@student-08 bash-lab.82VTrK7f]$ cat > greet <<'GREET'
#!/usr/bin/env bash
printf '%s\n' 'Привет из скрипта без расширения'
GREET
chmod +x greet
head -n 1 greet
./greet
#!/usr/bin/env bash
Привет из скрипта без расширения
```

**Пояснение**

Файл greet запустился через ./greet после chmod +x. Расширение .sh для прямого запуска здесь не требуется. Нужны права на выполнение и корректный shebang.

## 3. Скрипт для работы с файлами

**Команды**

```bash
cat > fileflow.sh <<'SCRIPT'
#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || -z "$1" ]]; then
    printf 'Ошибка: укажи рабочий каталог.\n' >&2
    exit 1
fi
mkdir -p -- "$1"
base=$(cd -- "$1" && pwd -P)
src="$base/source"
copies="$base/copies"
result="$base/result"
log="$base/fileflow.log"

for path in "$src" "$copies" "$result" "$log"; do
    if [[ -L "$path" ]]; then
        printf 'Ошибка: символьная ссылка %s\n' "$path" >&2
        exit 2
    fi
done
mkdir -p -- "$src" "$copies" "$result"
if [[ -e "$log" && ! -f "$log" ]]; then
    printf 'Ошибка: %s не является обычным файлом.\n' "$log" >&2
    exit 2
fi

note() { printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a -- "$log"; }
occupied() { [[ -e "$1" || -L "$1" ]]; }

create() {
    if occupied "$1"; then
        note "ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий $1"
    else
        (set -C; printf '%s\n' "$2" > "$1")
        chmod 600 -- "$1"
        note "Создан $1 с правами 600"
    fi
}

transfer() {
    if occupied "$3"; then
        note "ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий $3"
    elif [[ -f "$2" && ! -L "$2" ]]; then
        "$1" -nT -- "$2" "$3"
        note "$1: $2 -> $3"
    fi
}

note "Начало работы в $base"
create "$src/readme.txt" 'Описание работы'
occupied "$src/items_done.csv" || create "$src/items.csv" 'id,name'
occupied "$result/summary.txt" || create "$src/summary.txt" 'Итог'
transfer cp "$src/readme.txt" "$copies/readme.txt"
transfer mv "$src/items.csv" "$src/items_done.csv"
transfer mv "$src/summary.txt" "$result/summary.txt"

temp=$(mktemp "$src/.scratch.XXXXXXXX")
note "Создан временный файл $temp"
rm -- "$temp"
note "Удалён временный файл $temp"
find "$base" -type f ! -path "$log" -printf '%P\n' | sort | tee -a -- "$log"
note 'Работа завершена'
SCRIPT
```

**Результат**

Скрипт сохранён в fileflow.sh. Ниже показаны результаты его запуска.

**Пояснение**

Первый аргумент становится рабочим каталогом. Без него скрипт выводит ошибку и возвращает 1. В рабочем каталоге создаются source, copies и result. Затем скрипт создаёт файлы, меняет права новых файлов, копирует readme, переименовывает CSV и переносит итоговый файл. Временный файл создаётся с уникальным именем и удаляется после записи в журнал.

Перед созданием и переносом скрипт проверяет, свободен ли целевой путь. Если там уже есть файл, он сохраняет его и пишет предупреждение. Функция note выводит сообщения в терминал и добавляет их в fileflow.log через tee -a.

- **-e** завершает скрипт, если команда вернула ошибку вне проверяемых условий, например после неудачного копирования.
- **-u** считает ошибкой обращение к незаданной переменной. Проверка количества аргументов идёт до чтения первого аргумента.
- **-o pipefail** возвращает ошибку для всего конвейера, если сбой произошёл на одном из его этапов. Например, ошибка find сохранится, даже если tee отработала.

## 4. Запуски и коды возврата

### Подготовка

**Команды**

```bash
chmod +x fileflow.sh
bash -n fileflow.sh
```

**Результат**

Отдельный вывод проверки синтаксиса в журнале не сохранился. Прямой запуск ./fileflow.sh подтверждён следующим блоком.

**Пояснение**

chmod +x даёт право на прямой запуск. bash -n проверяет синтаксис без выполнения команд скрипта.

### Запуск с рабочим каталогом

**Команды**

```bash
./fileflow.sh "$lab/work"
printf 'Код возврата: %s\n' "$?"
stat -c '%a %n' "$lab/work/source/readme.txt"
```

**Результат**

```text
[student@student-08 bash-lab.82VTrK7f]$ ./fileflow.sh "$lab/work"
2026-12-10 15:58:13 Начало работы в /home/student/bash-lab.82VTrK7f/work
2026-12-10 15:58:13 Создан /home/student/bash-lab.82VTrK7f/work/source/readme.txt с правами 600
2026-12-10 15:58:13 Создан /home/student/bash-lab.82VTrK7f/work/source/items.csv с правами 600
2026-12-10 15:58:13 Создан /home/student/bash-lab.82VTrK7f/work/source/summary.txt с правами 600
2026-12-10 15:58:13 cp: /home/student/bash-lab.82VTrK7f/work/source/readme.txt -> /home/student/bash-lab.82VTrK7f/work/copies/readme.txt
2026-12-10 15:58:13 mv: /home/student/bash-lab.82VTrK7f/work/source/items.csv -> /home/student/bash-lab.82VTrK7f/work/source/items_done.csv
2026-12-10 15:58:13 mv: /home/student/bash-lab.82VTrK7f/work/source/summary.txt -> /home/student/bash-lab.82VTrK7f/work/result/summary.txt
2026-12-10 15:58:13 Создан временный файл /home/student/bash-lab.82VTrK7f/work/source/.scratch.Q5QHPlCN
2026-12-10 15:58:13 Удалён временный файл /home/student/bash-lab.82VTrK7f/work/source/.scratch.Q5QHPlCN
copies/readme.txt
result/summary.txt
source/items_done.csv
source/readme.txt
2026-12-10 15:58:13 Работа завершена
[student@student-08 bash-lab.82VTrK7f]$ printf 'Код возврата: %s\n' "$?"
Код возврата: 0
[student@student-08 bash-lab.82VTrK7f]$ stat -c '%a %n' "$lab/work/source/readme.txt"
600 /home/student/bash-lab.82VTrK7f/work/source/readme.txt
```

**Пояснение**

Код 0 подтверждает успешное выполнение. В списке видны копия readme, переименованный CSV и перенесённый итоговый файл. stat показала права 600 у исходного readme.

### Запуск без аргумента

**Команды**

```bash
./fileflow.sh
printf 'Код возврата: %s\n' "$?"
```

**Результат**

```text
[student@student-08 bash-lab.82VTrK7f]$ ./fileflow.sh
Ошибка: укажи рабочий каталог.
[student@student-08 bash-lab.82VTrK7f]$ printf 'Код возврата: %s\n' "$?"
Код возврата: 1
```

**Пояснение**

Скрипт сообщил, какого аргумента не хватает, и завершился с кодом 1.

### Повторный запуск

**Команды**

```bash
printf '%s\n' 'Метка повторного запуска' >> "$lab/work/source/readme.txt"
./fileflow.sh "$lab/work"
printf 'Код возврата: %s\n' "$?"
cat -- "$lab/work/source/readme.txt"
```

**Результат**

```text
[student@student-08 bash-lab.82VTrK7f]$ printf '%s\n' 'Метка повторного запуска' >> "$lab/work/source/readme.txt"
[student@student-08 bash-lab.82VTrK7f]$ ./fileflow.sh "$lab/work"
2026-12-10 15:58:50 Начало работы в /home/student/bash-lab.82VTrK7f/work
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/source/readme.txt
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/copies/readme.txt
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/source/items_done.csv
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/result/summary.txt
2026-12-10 15:58:50 Создан временный файл /home/student/bash-lab.82VTrK7f/work/source/.scratch.0CV3C2jD
2026-12-10 15:58:50 Удалён временный файл /home/student/bash-lab.82VTrK7f/work/source/.scratch.0CV3C2jD
copies/readme.txt
result/summary.txt
source/items_done.csv
source/readme.txt
2026-12-10 15:58:50 Работа завершена
[student@student-08 bash-lab.82VTrK7f]$ printf 'Код возврата: %s\n' "$?"
Код возврата: 0
[student@student-08 bash-lab.82VTrK7f]$ cat -- "$lab/work/source/readme.txt"
Описание работы
Метка повторного запуска
```

**Пояснение**

Существующие файлы были пропущены. Код снова равен 0, а команда cat показала исходную строку и добавленную перед проверкой метку.

### Фрагмент журнала

**Команды**

```bash
tail -n 16 -- "$lab/work/fileflow.log"
```

**Результат**

```text
[student@student-08 bash-lab.82VTrK7f]$ tail -n 16 -- "$lab/work/fileflow.log"
result/summary.txt
source/items_done.csv
source/readme.txt
2026-12-10 15:58:13 Работа завершена
2026-12-10 15:58:50 Начало работы в /home/student/bash-lab.82VTrK7f/work
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/source/readme.txt
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/copies/readme.txt
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/source/items_done.csv
2026-12-10 15:58:50 ПРЕДУПРЕЖДЕНИЕ: сохраняю существующий /home/student/bash-lab.82VTrK7f/work/result/summary.txt
2026-12-10 15:58:50 Создан временный файл /home/student/bash-lab.82VTrK7f/work/source/.scratch.0CV3C2jD
2026-12-10 15:58:50 Удалён временный файл /home/student/bash-lab.82VTrK7f/work/source/.scratch.0CV3C2jD
copies/readme.txt
result/summary.txt
source/items_done.csv
source/readme.txt
2026-12-10 15:58:50 Работа завершена
```

**Пояснение**

В конце журнала осталась строка завершения первого запуска. Следом идут записи второго запуска, включая предупреждения и удаление временного файла.
