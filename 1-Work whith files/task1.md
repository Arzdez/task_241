# работа в консоли

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/1-Work%20whith%20files/task1.md)

## 1. как перемещаться между каталогами?

Команда `cd input` ищет каталог `input` внутри текущего каталога и делает его рабочим. `pwd` до и после перехода показывает абсолютные пути, которые начинаются с корня `/`.

```bash
pwd
```

```text
/tmp/tmp.ivrAXZW92U
```

```bash
cd input
pwd
```

```text
/tmp/tmp.ivrAXZW92U/input
```

## 2. как вывести список файлов?

`ls` вывел обычные имена.

```bash
ls
```

```text
notes
```

## 3. как показать скрытые файлы?

`touch` создал пустой файл `.hidden`. По соглашению имена с начальной точкой скрыты в обычном выводе `ls`. Ключ `-a` показывает их вместе с `.` и `..`, которые обозначают текущий и родительский каталоги.

```bash
touch .hidden
ls -a
```

```text
.
..
.hidden
notes
```

## 4. как создать вложенные каталоги?

`mkdir -p` создаёт и недостающие родительские каталоги.

```bash
mkdir -p input/notes/drafts output
```

## 5. как создать файл с несколькими строками?

`echo` записал три строки. Проверил содержимое через `cat`.

```bash
echo pear > notes/drafts/fruit.txt
echo apple >> notes/drafts/fruit.txt
echo plum >> notes/drafts/fruit.txt
cat notes/drafts/fruit.txt
```

```text
pear
apple
plum
```

## 6. как переместить файл?

Перенёс файл в соседний каталог.

```bash
mv notes/drafts/fruit.txt ../output/fruit.txt
```

## 7. как скопировать файл?

Скопировал файл обратно под новым именем.

```bash
cp ../output/fruit.txt notes/drafts/copy.txt
```

## 8. как переименовать копию?

Переименовал копию.

```bash
mv notes/drafts/copy.txt notes/drafts/sorted-source.txt
```

## 9. как сравнить содержимое файлов?

`diff` сравнивает содержимое файлов построчно. Пустой вывод и код `0` означают, что содержимое совпало. Команда `echo $?` показала код завершения предыдущей команды.

```bash
diff ../output/fruit.txt notes/drafts/sorted-source.txt
echo $?
```

```text
0
```

## 10. как отсортировать строки в обе стороны?

`sort -r` меняет порядок сортировки на обратный.

```bash
sort notes/drafts/sorted-source.txt
```

```text
apple
pear
plum
```

```bash
sort -r notes/drafts/sorted-source.txt
```

```text
plum
pear
apple
```

## 11. как найти файл по имени?

`find . -name sorted-source.txt` начал поиск в текущем каталоге (`.`) и прошёл по его подкаталогам. В `ls -aR` ключ `-R` включает рекурсивный обход, а `-a` добавляет скрытые записи.

```bash
cd ..
find . -name sorted-source.txt
```

```text
./input/notes/drafts/sorted-source.txt
```

```bash
ls -aR
```

```text
.:
.
..
input
output

./input:
.
..
.hidden
notes

./input/notes:
.
..
drafts

./input/notes/drafts:
.
..
sorted-source.txt

./output:
.
..
fruit.txt
```

## 12. как удалить созданные файлы и каталоги?

Удалил учебное дерево. `rmdir` удаляет пустой каталог.

```bash
rm -r input output
ls -a
```

```text
.
..
```

```bash
rmdir /tmp/tmp.ivrAXZW92U
```
