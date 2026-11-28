# Скрипты в Linux

## 1. Shebang и расширение .sh
**Shebang** (`#!`) — это специальная строка в начале скрипта, указывающая, какой интерпретатор использовать. Например, `#!/bin/bash`.
**Обязательно ли расширение `.sh`?** Нет, Linux определяет исполняемый файл по правам доступа (`chmod +x`) и shebang, а расширение нужно только для удобства человека.

## 2. Написание скрипта
Создадим скрипт `file_manager.sh`.

### Полный код скрипта:
```shell
#!/bin/bash

# 3.1 и 3.2: Включаем строгий режим
set -euo pipefail

# 3.3 и 3.4: Проверка аргумента
if [ -z "${1:-}" ]; then
    echo "Ошибка: Не передан каталог для работы."
    echo "Использование: $0 <каталог>"
    exit 1
fi

WORK_DIR="$1"
LOG_FILE="$WORK_DIR/script.log"

# 3.5: Защита от перезаписи
if [ -d "$WORK_DIR" ]; then
    echo "Внимание: Каталог '$WORK_DIR' уже существует."
    read -p "Продолжить и перезаписать данные? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        echo "Операция отменена."
        exit 0
    fi
fi

# Создаем каталог
mkdir -p "$WORK_DIR"

# 3.6: Функция логирования
log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log_action "Начало работы скрипта в каталоге $WORK_DIR"

# Основные действия из задания "Работа с файлами"
log_action "Создание структуры каталогов..."
mkdir -p "$WORK_DIR/lab1/level1/level2"

log_action "Создание файла и запись текста..."
printf "apple\nbanana\ncherry\n" > "$WORK_DIR/lab1/level1/level2/fruits.txt"

log_action "Перемещение файла..."
mkdir -p "$WORK_DIR/lab1/moved"
mv "$WORK_DIR/lab1/level1/level2/fruits.txt" "$WORK_DIR/lab1/moved/"

log_action "Копирование файла..."
mkdir -p "$WORK_DIR/lab1/copied"
cp "$WORK_DIR/lab1/moved/fruits.txt" "$WORK_DIR/lab1/copied/fruits_copy.txt"

log_action "Переименование файла..."
mv "$WORK_DIR/lab1/copied/fruits_copy.txt" "$WORK_DIR/lab1/copied/fruits_renamed.txt"

log_action "Скрипт успешно завершен!"

## 3. Запуск скрипта
Сначала сделаем файл исполняемым:

chmod +x file_manager.sh
```

### 3.1. Запуск с корректным аргументом

./file_manager.sh my_new_project

<img width="562" height="141" alt="image" src="https://github.com/user-attachments/assets/14860c26-b369-488e-818a-7e92dd3e4fcd" />


### 3.2. Запуск без аргумента (Ошибка)

./file_manager.sh
echo $?

<img width="392" height="87" alt="image" src="https://github.com/user-attachments/assets/d547c768-e17b-4c05-9f41-9889a36ff93a" />


### 3.3. Повторный запуск

./file_manager.sh my_new_project

<img width="581" height="180" alt="image" src="https://github.com/user-attachments/assets/a0ceeb33-9f1a-4851-bc3a-5358d07e4f40" />


## 4. Код возврата успешного скрипта

./file_manager.sh another_project
echo $?

<img width="574" height="183" alt="image" src="https://github.com/user-attachments/assets/d0991a62-ec60-4ff9-bf7a-ead4a7f8cc36" />


## 5. Фрагмент лог-файла

cat my_new_project/script.log

<img width="585" height="276" alt="image" src="https://github.com/user-attachments/assets/1feb4623-5d74-440e-828b-d5217867a2e7" />


---

## Краткое описание параметров set
*   **`-e` (errexit):** Немедленно завершает скрипт при ошибке любой команды.
*   **`-u` (nounset):** Вызывает ошибку при попытке использовать необъявленную переменную.
*   **`-o pipefail`:** Позволяет конвейеру возвращать ошибку, если хотя бы одна команда в нем завершилась неудачно.
