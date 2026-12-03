# 2. Перенаправление и конвейеры

[Исполняемый сценарий](task2_sol_assets/check.sh) создаёт отдельный временный каталог. Функция `emit` намеренно пишет разный текст в два потока, чтобы было видно, куда каждый попал.

```bash
emit() {
    printf 'data to stdout\n'
    printf 'diagnostic to stderr\n' >&2
}

printf '3\n1\n' > numbers.txt
printf '2\n1\n' >> numbers.txt
cat numbers.txt

emit > only-out.txt
emit 2> only-err.txt
emit > combined.txt 2>&1
emit > stdout.txt 2> stderr.txt
cat only-out.txt only-err.txt combined.txt stdout.txt stderr.txt

sort -n < numbers.txt
emit > /dev/null 2>&1
cat numbers.txt | sort -n | uniq -c
```

| Поток | Дескриптор | Назначение |
| --- | --- | --- |
| `stdin` | 0 | Входные данные. Здесь `sort` получает их из файла через `<`. |
| `stdout` | 1 | Обычный результат. В `only-out.txt` оказалась только строка `data to stdout`. |
| `stderr` | 2 | Диагностика. В `only-err.txt` оказалась только строка `diagnostic to stderr`. |

`>` записывает поток в файл с заменой прежнего содержимого; `>>` дописывает в конец. `2>&1` отправляет диагностику в то же место, куда уже направлен обычный вывод, поэтому порядок операторов важен. В примере с `/dev/null` оба потока отбрасываются. В отличие от `>`, оператор `|` подаёт stdout одной программы прямо на stdin другой. В конвейере `cat` читает файл, `sort -n` сортирует числа, а `uniq -c` считает повторы:

```text
      2 1
      1 2
      1 3
```

Сценарий дополнительно сравнивает файлы и проверяет, что раздельный вывод и объединённый вывод совпадают с ожидаемыми.

## Подтверждение

[Фактический вывод команд](task2_sol_assets/console.txt). [Условие задания](https://github.com/Arzdez/task_241/blob/master2/1-Work%20whith%20files/task2.md).

![Консоль, фрагмент 1](task2_sol_BASIC_STREAMS_REDIRECT.png)

![Консоль, фрагмент 2](task2_sol_BASIC_STREAMS.png)
