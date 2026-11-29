# Решение задач


## 1. Переместиться между директориями
Перемещение между директориями осуществлялось с помощью команды `cd` (change directory).
Для перехода в директорию Documents использовалась команда:
```shell
cd ~/Documents
```
Для перехода на один уровень выше использовалась команда:
```shell
cd ..
```
Для возвращения в домашнюю директорию пользователя использовалась команда:
```shell
cd ~
```
![Screenshot example](images/image.png)

**Разница между абсолютным и относительным путём**

Абсолютный путь - полный путь к файлу или директории, который начинается от корневого каталога `/`. Например:
```shell
cd /home/ubuntu/Documents
```
![Screenshot example](images/image1.png)
Относительный путь - путь, который указывается относительно текущей директории. Например:
```shell
cd Documents
cd ..
```
![Screenshot example](images/image2.png)
- `Documents` - переход в папку Documents относительно текущей директории.
- `..` — переход на один уровень выше.
- `.` — обозначение текущей директории.
- `~` — обозначение домашней директории пользователя.


## 2. Вывести список файлов в директории.
Для вывода списка файлов и каталогов текущей директории использовалась команда `ls`.

```shell
ls
```
![Screenshot example](images/image3.png)
Команда `ls` выводит список видимых файлов и каталогов текущей директории.


## 3. Вывести список всех файлов, включая скрытые
Для отображения всех файлов и каталогов, включая скрытые, использовалась команда `ls -a`.
```shell
ls -a
```
**Результат выполнения команды:**
В домашней директории были обнаружены следующие скрытые файлы и каталоги:
- `.bash_logout`
- `.bashrc`
- `.cache`
- `.config`
- `.gvfs`
- `.local`
- `.profile`

Также команда отобразила обычные каталоги: Desktop, Documents, Downloads, Music, Pictures, Public, Templates, Videos, lab_work и snap.
Скрытые файлы и каталоги в Linux обычно обозначаются точкой в начале имени.
![Screenshot example](images/image4.png)


## 4. Создать папку с несколькими уровнями подпапок
Для создания нескольких вложенных каталогов использовалась команда `mkdir` с параметром `-p`.
```shell
mkdir -p ~/lab_console/documents/projects/linux
```
Параметр `-p` позволяет создавать каталоги вместе со всеми необходимыми родительскими директориями.
![Screenshot example](images/image5.png)
**Результат:** создана следующая структура каталогов:
```text
lab_console/
└── documents/
    └── projects/
        └── linux/
```
![Screenshot example](images/image6.png)
![Screenshot example](images/image7.png)


## 5. Внутри папки создать файл и записать в него несколько строк текста
Для создания файла и записи в него текста использовалась команда `cat` с перенаправлением вывода `>`.
```shell
cat > ~/lab_console/documents/projects/linux/text1.txt
```
После выполнения команды в файл были записаны следующие строки:
```text
a
b
c
d
oh my god
```
![Screenshot example](images/image8.png)
Для завершения ввода и сохранения содержимого файла использовалась комбинация клавиш `Ctrl + D`.

**Результат:** создан файл `text1.txt`, содержащий несколько строк текста.
![Screenshot example](images/image9.png)


## 6. Переместить файл из одной директории в другую
Для перемещения файла использовалась команда `mv`.
Сначала была выполнена команда создания каталога:
```shell
mkdir ~/lab_console/archive
```
![Screenshot example](images/image10.png)
![Screenshot example](images/image12.png)
Затем файл `text1.txt` был перемещён из каталога `linux` в каталог `archive`:
```shell
mv ~/lab_console/documents/projects/linux/text1.txt ~/lab_console/archive/
```
![Screenshot example](images/image11.png)
![Screenshot example](images/image13.png)
**Результат:** файл `text1.txt` перемещён из директории `documents/projects/linux` в директорию `archive`.


## 7. Скопировать файл из одной директории в другую
Для копирования файла использовалась команда `cp`.
```shell
cp ~/lab_console/archive/text1.txt ~/lab_console/documents/projects/linux/
```
![Screenshot example](images/image14.png)
Команда `cp` копирует файл из одной директории в другую, сохраняя исходный файл.

**Результат:** файл `text1.txt` скопирован из каталога `archive` в каталог `documents/projects/linux`. Исходный файл остался в каталоге `archive`.
![Screenshot example](images/image15.png)
![Screenshot example](images/image16.png)


## 8. Переименовать файл
Для переименования файла использовалась команда `mv`.
```shell
mv ~/lab_console/documents/projects/linux/text1.txt ~/lab_console/documents/projects/linux/text2.txt
```
![Screenshot example](images/image17.png)
Команда `mv` позволяет изменить имя файла, указав старое и новое название.

**Результат:** файл `text1.txt` переименован в `text2.txt`.
![Screenshot example](images/image18.png)


## 9. Сравнить содержимое двух файлов
Для сравнения содержимого двух файлов использовалась команда `diff`.

```shell
diff ~/lab_console/archive/text1.txt ~/lab_console/documents/projects/linux/text2.txt
```
Команда `diff` сравнивает содержимое файлов построчно и выводит различия, если они обнаружены.

Если содержимое файлов совпадает, команда не выводит никаких сообщений.

Если файлы различаются, команда выводит строки, в которых обнаружены изменения.
![Screenshot example](images/image19.png)

Здесь:
- `4c4` — обозначает, что четвёртая строка первого файла отличается от четвёртой строки второго файла;
- `< d` — строка из первого файла;
- `> x` — строка из второго файла.

**Результат:** при сравнении файлов было обнаружено различие в четвёртой строке: в первом файле записано `d`, во втором - `x`.

![Screenshot example](images/image20.png)
![Screenshot example](images/image21.png)

## 10. Отсортировать содержимое файла по возрастанию и убыванию

![Screenshot example](images/image24.png)

Для сортировки содержимого файла использовалась команда `sort`.

**Сортировка по возрастанию:**

```shell
sort ~/lab_console/archive/text1.txt
```
![Screenshot example](images/image22.png)


**Сортировка по убыванию:**

```shell
sort -r ~/lab_console/archive/text1.txt
```
![Screenshot example](images/image23.png)

Команда `sort` сортирует строки в алфавитно-лексикографическом порядке. Параметр `-r` выполняет сортировку в обратном порядке.

Чтобы сортировать числа нужно указать параметр `-n` для сортировки по возрастанию или `-nr` для сортировки по убыванию.

**Результат:** содержимое файла было отсортировано по возрастанию и убыванию. Исходный файл при этом не изменился.


## 11. Найти созданный файл по имени, не переходя вручную по всей структуре каталогов

Для поиска файла по имени использовалась команда `find`.

```shell
find ~/lab_console -name "text1.txt"
```
![Screenshot example](images/image25.png)

Команда `find` выполняет поиск файлов и каталогов внутри указанной директории и всех её вложенных каталогов.

Параметры команды:
- `~/lab_console` - директория, в которой выполняется поиск;
- `-name` - параметр поиска по имени;
- `"text1.txt"` - имя искомого файла.

**Результат выполнения команды:**

```text
/home/ubuntu/lab_console/archive/text1.txt
```

**Результат:** файл `text1.txt` успешно найден в директории `/home/ubuntu/lab_console/archive` без необходимости вручную переходить по структуре каталогов.


## 12. Удалить созданные в ходе задания файлы и каталоги
Для удаления созданного каталога вместе со всеми вложенными файлами и подкаталогами использовалась команда `rm` с параметром `-r`.

```shell
rm -r ~/lab_console
```
![Screenshot example](images/image26.png)

Для проверки удаления была использована команда:

```shell
ls ~/lab_console
```
![Screenshot example](images/image27.png)

**Результат выполнения команды:**

```text id="0pp0f8"
ls: cannot access '/home/ubuntu/lab_console': No such file or directory
```

Сообщение означает, что каталог `lab_console` не существует.

**Результат:** все созданные в ходе лабораторной работы файлы и каталоги успешно удалены.

