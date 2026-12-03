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
