# 1. Работа в консоли

Временный каталог создаётся командой `mktemp -d`. Все изменения делаются в нём; по завершении остаётся только протокол. Полный сценарий: [check.sh](task1_sol_assets/check.sh).

```bash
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
diff -u archive/original.txt backup/copy.txt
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
```

Скрытый файл `.note` виден в `ls -a`, но не в обычном `ls`. Итоговая структура до удаления:

```text
.
./.note
./archive
./archive/original.txt
./backup
./backup/copy.txt
./inbox
./inbox/2026
```

`diff` ничего не вывел и вернул **0**: файлы одинаковы. Числовая сортировка: **1, 2, 3** и **3, 2, 1**. `find` нашёл `./backup/copy.txt`. После удаления проверка `test ! -e lab` успешна, в выделенном каталоге остались только `.` и `..`.

Абсолютный путь начинается с корня `/` и не зависит от того, где я нахожусь. Например, `pwd` выводит абсолютный путь. Относительный путь отсчитывается от текущего каталога: `backup/copy.txt` из каталога `lab`.

## Подтверждение

[Фактический вывод команд](task1_sol_assets/console.txt). [Условие задания](https://github.com/Arzdez/task_241/blob/master2/1-Work%20whith%20files/task1.md).

![Консоль, фрагмент 1](task1_sol_BASIC_FILES.png)

![Консоль, фрагмент 2](task1_sol_BASIC_FILES_RESULTS.png)
