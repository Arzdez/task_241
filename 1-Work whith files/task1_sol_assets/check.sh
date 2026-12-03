#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
PS4='+ '
set -x
pwd
mkdir -p lab/inbox/2026 lab/archive lab/backup
touch lab/.note
ls lab
ls -a lab
cd lab/inbox/2026
pwd
printf '3\n1\n2\n' > original.txt
cat original.txt
cd ../..
pwd
mv inbox/2026/original.txt archive/
cp archive/original.txt backup/
mv backup/original.txt backup/copy.txt
if diff -u archive/original.txt backup/copy.txt; then
    printf 'diff exit=0 (identical)\n'
else
    printf 'diff exit=%s\n' "$?"
    exit 1
fi
sort -n archive/original.txt
sort -nr archive/original.txt
find . -type f -name copy.txt
find . -print | LC_ALL=C sort
rm archive/original.txt backup/copy.txt .note
rmdir inbox/2026 inbox archive backup
cd ..
rmdir lab
test ! -e lab
ls -la
