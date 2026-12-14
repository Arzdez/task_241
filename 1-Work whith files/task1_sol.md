# Работа в консоли

## 1. Навигация и список файлов
Здесь отрабатывается перемещение по системе и просмотр содержимого. `ls -la` показывает скрытые файлы.
```shell
pwd
cd ..
cd ~
ls
ls -la
```
<img width="756" height="592" alt="image" src="https://github.com/user-attachments/assets/0aa5e3e0-58f2-4922-a4b0-5a6ee73e1939" />

## 2. Создание структуры каталогов и файлов
Создаем многоуровневую папку, записываем в файл текст и проверяем его командой `cat`.
```shell
mkdir -p lab1/level1/level2
printf "apple\nbanana\ncherry\n" > lab1/level1/level2/fruits.txt
cat lab1/level1/level2/fruits.txt
```
<img width="535" height="111" alt="image" src="https://github.com/user-attachments/assets/3b81d85f-3f22-4b9d-a0b3-01fc005f3663" />

## 3. Перемещение, копирование и переименование
Командой `mv` перемещаем файл в новую папку, командой `cp` копируем его, а затем `mv` используем для переименования копии.
```shell
mkdir -p lab1/moved
mv lab1/level1/level2/fruits.txt lab1/moved/
mkdir -p lab1/copied
cp lab1/moved/fruits.txt lab1/copied/fruits_copy.txt
mv lab1/copied/fruits_copy.txt lab1/copied/fruits_renamed.txt
```
<img width="520" height="86" alt="image" src="https://github.com/user-attachments/assets/e8f1013d-03ad-4091-af97-7cfdab995026" />

### Итоговая структура каталогов
Команда `ls -R` рекурсивно показывает всю созданную структуру папок.
```shell
ls -R lab1
```
<img width="237" height="254" alt="image" src="https://github.com/user-attachments/assets/f8cff310-a5f3-45d6-bc93-6443364c88a1" />

## 4. Сравнение, сортировка и поиск
`diff` сравнивает файлы, `sort` сортирует по алфавиту (и в обратном порядке), а `find` ищет файл по имени.
```shell
diff lab1/moved/fruits.txt lab1/copied/fruits_renamed.txt
sort lab1/moved/fruits.txt
sort -r lab1/moved/fruits.txt
find lab1 -name "fruits_renamed.txt"
```
<img width="469" height="198" alt="image" src="https://github.com/user-attachments/assets/e2c5c7a4-c06a-4da9-a64e-da266c14d358" />

## 5. Удаление объектов
Удаляем папку со всем содержимым. Ошибка в `ls lab1` подтверждает, что папка удалена.
```shell
rm -rf lab1
ls lab1
```
<img width="412" height="58" alt="image" src="https://github.com/user-attachments/assets/dad9423c-d404-49be-a85e-1a52356fc6b1" />

## Абсолютный и относительный путь

Абсолютный путь начинается с `/` и идет от корня системы (например, `/home/vboxuser/lab1/fruits.txt`).
Относительный путь пишется от текущей папки и не начинается со слэша (например, `lab1/fruits.txt`).
