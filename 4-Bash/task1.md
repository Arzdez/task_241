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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Записал команды в `files21.sh`. В качестве первого аргумента передал имя рабочего каталога.

```bash
#!/usr/bin/env bash
set -euo pipefail
if [[ -z ${1:-} ]]; then
  echo 'Укажи каталог первым аргументом' >&2
  exit 2
fi
if ! mkdir -- "$1"; then
  echo 'Создать каталог не удалось. Данные не изменены' >&2
  exit 3
fi
cd -- "$1"
exec > >(tee -a actions.log) 2>&1
set -x
pwd
mkdir -p a/b c/d
printf 'pear\napple\nplum\n' > a/b/fruit.txt
mv a/b/fruit.txt c/d/
cp c/d/fruit.txt a/b/copy.txt
mv a/b/copy.txt a/b/list.txt
ls -la
diff -s a/b/list.txt c/d/fruit.txt
sort a/b/list.txt
sort -r a/b/list.txt
find . -name fruit.txt
rm a/b/list.txt c/d/fruit.txt
rmdir a/b a c/d c
ls -la
```

### Проверка трёх вариантов запуска

```console
$ chmod u+x files21.sh
$ ./files21.sh result
+ pwd
/home/student/sgu21.jf7zAWtz/result
+ mkdir -p a/b c/d
+ printf 'pear\napple\nplum\n'
+ mv a/b/fruit.txt c/d/
+ cp c/d/fruit.txt a/b/copy.txt
+ mv a/b/copy.txt a/b/list.txt
+ ls -la
итого 20
drwx------ 4 student student 4096 дек 10 15:01 .
drwx------ 3 student student 4096 дек 10 15:01 ..
drwx------ 3 student student 4096 дек 10 15:01 a
-rw------- 1 student student  188 дек 10 15:01 actions.log
drwx------ 3 student student 4096 дек 10 15:01 c
+ diff -s a/b/list.txt c/d/fruit.txt
Файлы a/b/list.txt и c/d/fruit.txt идентичны
+ sort a/b/list.txt
apple
pear
plum
+ sort -r a/b/list.txt
plum
pear
apple
+ find . -name fruit.txt
./c/d/fruit.txt
+ rm a/b/list.txt c/d/fruit.txt
+ rmdir a/b a c/d c
+ ls -la
итого 12
drwx------ 2 student student 4096 дек 10 15:01 .
drwx------ 3 student student 4096 дек 10 15:01 ..
-rw------- 1 student student  747 дек 10 15:01 actions.log
$ echo $?
0
$ ./files21.sh
Укажи каталог первым аргументом
$ echo $?
2
$ ./files21.sh result
mkdir: невозможно создать каталог «result»: Файл существует
Создать каталог не удалось. Данные не изменены
$ echo $?
3
$ head -n 15 result/actions.log
+ pwd
/home/student/sgu21.jf7zAWtz/result
+ mkdir -p a/b c/d
+ printf 'pear\napple\nplum\n'
+ mv a/b/fruit.txt c/d/
+ cp c/d/fruit.txt a/b/copy.txt
+ mv a/b/copy.txt a/b/list.txt
+ ls -la
итого 20
drwx------ 4 student student 4096 дек 10 15:01 .
drwx------ 3 student student 4096 дек 10 15:01 ..
drwx------ 3 student student 4096 дек 10 15:01 a
-rw------- 1 student student  188 дек 10 15:01 actions.log
drwx------ 3 student student 4096 дек 10 15:01 c
+ diff -s a/b/list.txt c/d/fruit.txt
```

### Пояснения

Первая строка `#!/usr/bin/env bash` указывает, чем запускать файл. Расширение `.sh` для этого не требуется. `set -e` останавливает выполнение после необработанной ошибки, `-u` выявляет обращение к незаданной переменной, а `pipefail` учитывает сбой любой команды в конвейере. При повторном запуске `mkdir` возвращает ошибку, поэтому скрипт не перезаписывает существующий результат.

### Вывод

Первый запуск завершился с кодом 0. Без аргумента скрипт вернул 2, а при повторном указании каталога result вернул 3. Содержимое первого запуска сохранилось в result/actions.log.
