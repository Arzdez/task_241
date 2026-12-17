# Работа в консоли

1) Переместиться между директориями.

```bash
pwd

cd /tmp

cd -
```
pwd - отображает полный путь к текущей рабочей директории.

cd /tmp - выполняет переход в каталог /tmp.

cd - - возвращает пользователя в предыдущую рабочую директорию.

![](1.png)

2) Вывести список файлов в директории. 

```bash
ls

ls ~

ls -l ~
```
ls - отображает список файлов и каталогов в текущей директории.

ls ~ - выводит содержимое домашней директории текущего пользователя.

ls -l ~ - отображает содержимое домашней директории в подробном формате.

![](2.png)

3) Вывести список всех файлов, включая скрытые. 

```bash
cd ~

ls -a

ls -la
```
cd ~ - переход в домашнюю директорию пользователя.

ls -a - отображает все файлы и каталоги, включая скрытые.

ls -la - отображает все объекты в подробном формате.

![](3.png)

4) Создать папку с несколькими уровнями подпапками

```bash
cd ~

mkdir -p lab1_console/documents/drafts lab1_console/archive

ls -R lab1_console
```

mkdir - создание каталогов.

-p - параметр, позволяющий создавать несколько уровней вложенных каталогов, автоматически создавая родительские директории при необходимости.

ls -R - рекурсивный вывод содержимого каталогов и всех вложенных директорий.

![](4.png)

5) Внутри папки создать файл и записать в него несколько строк текста.

```bash
cd ~/lab1_console/documents/drafts

printf "Не смотря на разногласия мы примем вас как своих\nКаких своих?\nСВОИХ?\nСВО\nГОЙДА" > notes.txt

cat notes.txt

ls -l
```

![](5.png)

6) Переместить файл из одной директории в другую.

```bash
mv ~/lab1_console/documents/drafts/notes.txt ~/lab1_console/archive/

ls ~/lab1_console/documents/drafts/

ls ~/lab1_console/archive/

cat ~/lab1_console/archive/notes.txt
```
![](6.png)

7) Скопировать файл из одной директории в другую.

```bash
cp ~/lab1_console/archive/notes.txt ~/lab1_console/documents/drafts/

ls ~/lab1_console/archive/

ls ~/lab1_console/documents/drafts/

cat ~/lab1_console/documents/drafts/notes.txt
```
![](7.png)

8) Переименовать файл.

```bash
cd ~/lab1_console/documents/drafts

mv notes.txt draft_notes.txt

ls -l
```
![](8.png)

9)  Сравнить содержимое двух файлов.

```bash
printf "Не смотря на разногласия мы примем вас как своих\nКаких СВОИХ?\nСВОИХ?\nСВО\nГОЙДА" > nice_cock.txt

cat ~/lab1_console/archive/notes.txt

cat nice_cock.txt

diff ~/lab1_console/archive/notes.txt nice_cock.txt

diff ~/lab1_console/archive/notes.txt draft_notes.txt
```
![](9.png)

10) Отсортировать содержимое файла по возрастанию и убыванию.

```bash
cat ~/lab1_console/archive/notes.txt

sort ~/lab1_console/archive/notes.txt

sort -r ~/lab1_console/archive/notes.txt

sort ~/lab1_console/archive/notes.txt > sorted_asc.txt

sort -r ~/lab1_console/archive/notes.txt > sorted_desc.txt

cat sorted_asc.txt

cat sorted_desc.txt

ls -l
```

![](10.png)

11) Найти созданный файл по имени, не переходя вручную по всей структуре каталогов.
```bash
cd ~

find ~/lab1_console -type f -name "notes.txt"

find ~/lab1_console -type f -name "*.txt"
```
![](11.png)

12) Удалить созданные в ходе задания файлы и каталоги.
```bash
rm -rf ~/lab1_console

ls -ld ~/lab1_console
```
![](12.png)

Абсолютный путь (Absolute Path)
Это полный адрес файла, который начинается от корневого каталога /.
```bash
/home/artem/lab1_console/archive/notes.txt
```

Это путь к файлу относительно нашей текущей директории.
```bash
/home/artem/lab1_console
```
