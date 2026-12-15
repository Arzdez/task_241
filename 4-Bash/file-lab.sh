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
