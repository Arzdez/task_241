# 4. Bash: автоматизация работы с файлами

[Полный код программы — file_lab.sh](task1_sol_assets/file_lab.sh). [Сценарий проверки — check.sh](task1_sol_assets/check.sh).

Shebang — первая строка `#!/usr/bin/env bash`: при непосредственном запуске исполняемого файла она указывает, какой интерпретатор нужен. Суффикс `.sh` не обязателен. Для запуска как программы нужны право на выполнение и подходящий shebang, либо можно явно вызвать `bash file_lab.sh`.

- `-e`: Bash завершает скрипт при необработанном ненулевом коде возврата, с исключениями (например, условие `if`).
- `-u`: обращение к неустановленной переменной рассматривается как ошибка.
- `-o pipefail`: код конвейера становится кодом последней неуспешной команды, а не обязательно последнего звена.

Скрипт принимает путь к **существующему** каталогу. Внутри он создаёт новое поддерево `file-lab-run`, переносит и копирует файл, сравнивает копии, сортирует числа и находит копию по имени. Если путь для результата уже занят, скрипт завершает работу с предупреждением, не изменяя существующие файлы. Основные операции записываются в `actions.log`.

```bash
base=$(mktemp -d)
bash file_lab.sh "$base"; echo "$?"
bash file_lab.sh "$base"; echo "$?"
bash file_lab.sh; echo "$?"
cat "$base/file-lab-run/actions.log"
```

| Сценарий | Код возврата | Что получилось |
| --- | --- | --- |
| Корректный аргумент | 0 | Набор файлов и журнал созданы. |
| Повторный запуск | 73 | Скрипт предупредил, что не перезаписывает существующий результат. SHA-256 журнала и контрольного файла не изменились. |
| Нет аргумента | 64 | Выведена подсказка по запуску. |

Фрагмент журнала:

```text
Start: isolated work directory created
Create inbox/nested, archive and backup
Write source.txt with sample numbers
Move source, copy it and rename the copy
diff: identical files
Sort numerically in ascending and descending order
...
Search: locate the copy
Done
```

## Подтверждение

[Фактический вывод команд](task1_sol_assets/console.txt). [Условие задания](https://github.com/Arzdez/task_241/blob/master2/4-Bash/task1.md).

![Консоль, фрагмент 1](task1_sol_BASIC_BASH.png)


## Полный текст скрипта

```bash
#!/usr/bin/env bash
set -euo pipefail
usage() { printf 'Использование: %s РАБОЧИЙ_КАТАЛОГ\n' "$0" >&2; }
if (( $# != 1 )); then
    usage
    exit 64
fi
if [[ ! -d $1 ]]; then
    printf 'Не найден каталог: %s\n' "$1" >&2
    exit 66
fi
base=$(cd -- "$1" && pwd -P)
run="$base/file-lab-run"
# mkdir reserves the entire private output directory in one step.
# Do not follow an existing file, directory or symlink.
if ! mkdir -- "$run"; then
    printf 'Не перезаписываю существующий путь: %s\n' "$run" >&2
    exit 73
fi
log="$run/actions.log"
exec 3>>"$log"
note() { printf '%s\n' "$*" >&3; }
note 'Start: isolated work directory created'
mkdir -p -- "$run/inbox/nested" "$run/archive" "$run/backup"
note 'Create inbox/nested, archive and backup'
printf '30\n2\n11\n' > "$run/inbox/nested/source.txt"
note 'Write source.txt with sample numbers'
mv -- "$run/inbox/nested/source.txt" "$run/archive/source.txt"
cp -- "$run/archive/source.txt" "$run/backup/source.txt"
mv -- "$run/backup/source.txt" "$run/backup/copy.txt"
note 'Move source, copy it and rename the copy'
diff -u -- "$run/archive/source.txt" "$run/backup/copy.txt" >&3
note 'diff: identical files'
sort -n -- "$run/archive/source.txt" > "$run/ascending.txt"
sort -nr -- "$run/archive/source.txt" > "$run/descending.txt"
note 'Sort numerically in ascending and descending order'
find "$run" -type f -name copy.txt | tee "$run/search.txt" >&3
note 'Search: locate the copy'
note 'Done'
printf 'Готово. Лог: %s\n' "$log"

```
