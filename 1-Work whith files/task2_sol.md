# Перенаправление потоков и конвейеры

## 1. Операторы > и >>, stdin, stdout, stderr
Оператор `>` перенаправляет поток и **перезаписывает** файл (старое содержимое удаляется). Оператор `>>` **добавляет** данные в конец файла, не стирая старое.
**Стандартные потоки:**
*   **stdin (0)** — стандартный ввод (то, что мы вводим с клавиатуры).
*   **stdout (1)** — стандартный вывод (успешные результаты работы программы).
*   **stderr (2)** — стандартный поток ошибок (сообщения об ошибках).

### Примеры использования > и >>
Создаем файл через `>`, затем перезаписываем его и добавляем текст через `>>`.
```shell
echo "Первая строка" > test_redirect.txt
echo "Вторая строка (перезапись)" > test_redirect.txt
echo "Третья строка (добавление)" >> test_redirect.txt
cat test_redirect.txt
```
<img width="455" height="111" alt="image" src="https://github.com/user-attachments/assets/06986ce9-b3d4-49de-a02e-df303ea90661" />


## 2. Вывод и создание файла без редакторов
Читаем файл (`cat`) и создаем новый с текстом через перенаправление, не открывая редактор.
```shell
cat /etc/hostname
echo "Этот текст создан через консоль" > newfile.txt
cat newfile.txt
```
<img width="427" height="92" alt="image" src="https://github.com/user-attachments/assets/d581d93b-398f-4b66-8b4d-ffcd8e5872d1" />


## 3. Примеры перенаправления (stdout, stderr, объединение)

### 3.1. Перенаправление только stdout (в файл)
Успешный вывод команды `ls` пишется в файл, а ошибок нет.
```shell
ls /etc > output.txt
cat output.txt
```
<img width="259" height="374" alt="image" src="https://github.com/user-attachments/assets/664e21b3-61e6-4249-9d95-3f6ec0d84ba2" />


### 3.2. Перенаправление только stderr (в файл)
Мы запрашиваем несуществующую папку. Сама ошибка (stderr) пойдет в файл, а на экране ничего не будет.
```shell
ls /nonexistent_folder 2> error.txt
cat error.txt
```
<img width="574" height="60" alt="image" src="https://github.com/user-attachments/assets/76121f7a-9b82-450e-99b0-cbf6f34eef07" />


### 3.3. Объединение stdout и stderr в один файл
Конструкция `> file 2>&1` означает "направить stdout в файл, а stderr туда же, куда идет stdout".
```shell
ls /etc /nonexistent_folder > combined.txt 2>&1
cat combined.txt
```
<img width="566" height="478" alt="image" src="https://github.com/user-attachments/assets/16a19337-329b-450c-a8e6-1e9cf2aa9a92" />


### 3.4. Раздельное перенаправление
Успешный вывод идет в `out.txt`, а ошибки — в `err.txt`.
```shell
ls /etc /nonexistent_folder > out.txt 2> err.txt
cat out.txt
cat err.txt
```
<img width="390" height="376" alt="image" src="https://github.com/user-attachments/assets/2503d573-2da7-49ef-a824-54b60f697da6" />

<img width="545" height="118" alt="image" src="https://github.com/user-attachments/assets/aae4a0b2-1d76-4d1a-b53a-ef70e1162f4a" />


## 4. Работа со stdin и /dev/null
`stdin` — это то, что команда получает на вход. `cat` без аргументов ждет ввода с клавиатуры (stdin). `/dev/null` — это "черная дыра", куда можно сбросить любой ненужный вывод.
```shell
echo "Данные через stdin" | cat
ls /nonexistent_folder 2> /dev/null
```
<img width="288" height="66" alt="image" src="https://github.com/user-attachments/assets/a81b3b08-7473-4a63-a094-9a6107547a40" />


## 5. Конвейер |
Конвейер `|` передает stdout одной команды на stdin другой. В отличие от `>`, он не создает файл, а связывает программы.
```shell
echo -e "banana\napple\ncherry" | sort | head -n 2
```
<img width="418" height="59" alt="image" src="https://github.com/user-attachments/assets/534ca088-18df-4f3c-ad04-487dcffcc11e" />

---

## Краткое описание назначения потоков и дескрипторов
*   **stdin (0)**: Стандартный ввод. По умолчанию это клавиатура.
*   **stdout (1)**: Стандартный вывод. По умолчанию это экран терминала (сюда пишутся успешные результаты).
*   **stderr (2)**: Стандартный вывод ошибок. По умолчанию это тоже экран, но он отделен от stdout, чтобы ошибки не смешивались с полезными данными.
*   **Файловые дескрипторы 0, 1, 2** - это числовые идентификаторы, которые система присваивает этим потокам. Мы используем их для перенаправления (например, `2> error.txt` означает "взять поток с ID 2 (ошибки) и направить его в файл").
