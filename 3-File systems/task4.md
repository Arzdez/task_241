# RAID-массивы

1) Что такое RAID и какие основные уровни RAID вы знаете?
2) Добавьте в виртуальную машину два дополнительных диска.
3) На двух дисках создайте RAID0-массив средствами Linux software RAID.
4) Проверьте состояние массива.
5) Создайте файловую систему ext4 уже на RAID-устройстве и примонтируйте её.
6) Запишите на массив тестовые файлы.
7) Удалите RAID0 и создайте RAID1.
8) Создайте файловую систему на RAID1 и снова проверьте чтение/запись.
9) В чём практическая разница между RAID0 и RAID1?
10) Имитируйте отказ одного диска RAID1:
    10.1) пометьте диск как неисправный;
    10.2) удалите его из массива;
    10.3) убедитесь, что данные остаются доступны.
11) Верните диск в массив или добавьте новый и наблюдайте процесс восстановления.
12) Какие файловые системы могут самостоятельно обеспечивать функции, похожие на RAID?
13) Можно ли создать RAID во время установки Linux?

## Критерий приёмки

В отчёте должны быть:
- вывод списка дисков, используемых для RAID;
- команды создания RAID0;
- вывод состояния RAID0;
- команда создания ext4 на RAID-устройстве;
- подтверждение монтирования и записи тестовых файлов;
- команды удаления RAID0 и создания RAID1;
- вывод состояния RAID1;
- команды имитации отказа одного диска;
- подтверждение доступности данных после отказа;
- вывод процесса восстановления массива после возврата или замены диска;
- краткое сравнение RAID0 и RAID1 по производительности, ёмкости и отказоустойчивости.


# RAID-массивы

## 1. Что такое RAID и какие основные уровни RAID вы знаете?

RAID (Redundant Array of Independent Disks) — технология
объединения нескольких физических дисков в один логический
массив для повышения производительности, надёжности хранения
данных или достижения обеих целей.

Основные уровни RAID:

- **RAID 0** — распределение данных между дисками.
  Повышает скорость чтения и записи, но не обеспечивает
  отказоустойчивость.
- **RAID 1** — зеркалирование данных на нескольких дисках.
  Обеспечивает сохранность данных при отказе одного диска.
- **RAID 5** — распределение данных и информации чётности
  между тремя и более дисками. Выдерживает отказ одного диска.
- **RAID 6** — аналог RAID 5, но выдерживает отказ двух дисков.
- **RAID 10** — сочетание RAID 0 и RAID 1.
  В классической конфигурации требует минимум четыре диска.

## 2. Добавление двух дополнительных дисков в виртуальную машину

В настройках виртуальной машины QEMU были созданы
и подключены два дополнительных виртуальных диска
объёмом по 5 ГБ каждый.

После запуска Ubuntu проверено наличие подключённых
дисков с помощью команды:

```bash
lsblk
```

Результат выполнения команды:

<img width="634" height="445" alt="Список дисков" src="https://github.com/user-attachments/assets/cad681a1-e3af-45d3-9b42-12cedd34d2f6" />

Для дальнейшего создания RAID-массивов будут
использоваться следующие диски:

- `/dev/vdc` — 5 ГБ;
- `/dev/vdd` — 5 ГБ.

Таким образом, два дополнительных виртуальных диска
успешно подключены к виртуальной машине.

## 3. Создание RAID0 средствами Linux software RAID

Для создания программного RAID-массива использовалась
утилита `mdadm`.

### Установка mdadm

Для установки утилиты были выполнены команды:

```bash
sudo apt update
sudo apt install mdadm -y
```

Результат установки:

<img width="613" height="389" alt="Установка mdadm" src="https://github.com/user-attachments/assets/bef7df5e-ca55-40b9-8151-02b258179bb6" />

### Создание RAID0

Для создания RAID0 были выбраны два дополнительных
виртуальных диска объёмом по 5 ГБ: `/dev/vdc` и `/dev/vdd`.

Массив был создан с помощью команды:

```bash
sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/vdc /dev/vdd
```

Назначение параметров команды:

- `--create` — создание нового RAID-массива;
- `--verbose` — подробный вывод информации;
- `/dev/md0` — имя создаваемого RAID-устройства;
- `--level=0` — уровень RAID0;
- `--raid-devices=2` — количество дисков в массиве;
- `/dev/vdc /dev/vdd` — диски, входящие в массив.

Результат выполнения команды:

<img width="665" height="113" alt="Создание RAID0" src="https://github.com/user-attachments/assets/c97667a0-8aa4-444d-a267-d2ad6854c245" />

Таким образом, на двух дополнительных виртуальных
дисках был создан программный RAID0-массив `/dev/md0`.
Его суммарная ёмкость составляет приблизительно 10 ГБ.

## 4. Проверка состояния RAID0-массива

Для проверки текущего состояния массива выполнена команда:

```bash
cat /proc/mdstat
```
<img width="508" height="122" alt="image" src="https://github.com/user-attachments/assets/b0ff51ec-03f3-4ed6-8c84-1b1d26168fc3" />


Для получения подробной информации о RAID-массиве
выполнена команда:

```bash
sudo mdadm --detail /dev/md0
```

<img width="742" height="577" alt="image" src="https://github.com/user-attachments/assets/26308723-38e4-4ab3-b41c-fd54e8598c74" />


Для проверки структуры дисков выполнена команда:

```bash
lsblk
```

<img width="615" height="520" alt="image" src="https://github.com/user-attachments/assets/9022332d-1353-40bb-ae1a-b8b52616f500" />


 RAID0-массив `/dev/md0` успешно функционирует,
объединяет два диска `/dev/vdc` и `/dev/vdd` и имеет
объём 9.99 GiB. Состояние массива — `clean`,
неисправные диски отсутствуют.

## 5. Создание файловой системы ext4 и монтирование RAID0

Для проверки существующих файловых систем выполнена команда:

```bash
lsblk -f
```
<img width="715" height="697" alt="image" src="https://github.com/user-attachments/assets/f11cfb0b-19e5-45df-98b3-5879d0e4a457" />

На RAID-устройстве создана новая файловая система ext4:

```bash
sudo mkfs.ext4 /dev/md0
```

<img width="613" height="288" alt="image" src="https://github.com/user-attachments/assets/24ec958e-f378-4e4e-b7cc-e778272102f6" />


Создан каталог для монтирования массива:

```bash
sudo mkdir -p /mnt/raid0
```
<img width="560" height="27" alt="image" src="https://github.com/user-attachments/assets/31f103ab-89f8-423e-b482-b05549b97f43" />

Выполнено монтирование RAID-устройства:

```bash
sudo mount /dev/md0 /mnt/raid0
```
<img width="567" height="29" alt="image" src="https://github.com/user-attachments/assets/8cdd654c-5aca-472c-b1c6-4800dd8a2ce1" />

Для проверки успешного монтирования выполнены команды:

```bash
df -h /mnt/raid0
lsblk -f
```

<img width="667" height="711" alt="image" src="https://github.com/user-attachments/assets/9265ff5c-808b-4f8b-a744-506f2253d36f" />


на RAID0-массиве `/dev/md0` успешно создана
файловая система ext4 и выполнено её монтирование
в каталог `/mnt/raid0`. Общий объём файловой системы
составляет 9.8 ГБ.

## 6. Запись тестовых файлов на RAID0-массив

Для проверки возможности записи данных на RAID0
были созданы три тестовых файла:

```bash
echo "Test RAID0 file 1" | sudo tee /mnt/raid0/file1.txt
echo "Test RAID0 file 2" | sudo tee /mnt/raid0/file2.txt
echo "Test RAID0 file 3" | sudo tee /mnt/raid0/file3.txt
```

<img width="732" height="170" alt="image" src="https://github.com/user-attachments/assets/fe100c6b-05e6-429e-8c52-6cfecf85d9e9" />


Для проверки наличия созданных файлов выполнена команда:

```bash
ls -lh /mnt/raid0
```
<img width="476" height="119" alt="image" src="https://github.com/user-attachments/assets/ccda565f-d00f-496e-88d2-7a8a6a2d01e2" />

Для проверки чтения содержимого файлов выполнена команда:

```bash
cat /mnt/raid0/file*.txt
```
<img width="513" height="84" alt="image" src="https://github.com/user-attachments/assets/a106ba7a-5e02-4345-8877-1ce2733fc89c" />

Дополнительно проверено использование дискового пространства:

```bash
df -h /mnt/raid0
```
<img width="496" height="84" alt="image" src="https://github.com/user-attachments/assets/88a57974-df59-482f-b23e-127a1c9b4ebf" />


Tестовые файлы успешно записаны на RAID0-массив.
Чтение данных выполняется без ошибок, что подтверждает
работоспособность массива и файловой системы ext4.

## 7. Удаление RAID0 и создание RAID1

Перед удалением RAID0 выполнено размонтирование
файловой системы:

```bash
sudo umount /mnt/raid0
```
<img width="508" height="17" alt="image" src="https://github.com/user-attachments/assets/494bbd80-5cd4-4e29-9d58-cf6761ed4a1d" />

Выполнена остановка RAID0-массива:

```bash
sudo mdadm --stop /dev/md0
```
<img width="562" height="49" alt="image" src="https://github.com/user-attachments/assets/d66fdde8-1f2c-4788-ba55-7daba5744bae" />


Удалены метаданные старого RAID-массива:

```bash
sudo mdadm --zero-superblock /dev/vdc /dev/vdd
```
<img width="696" height="33" alt="image" src="https://github.com/user-attachments/assets/2f140936-f58c-4890-ab42-9d13775e071a" />

Для проверки удаления массива выполнены команды:

```bash
cat /proc/mdstat
lsblk
```

<img width="566" height="513" alt="image" src="https://github.com/user-attachments/assets/c497c2db-a32f-4d39-b951-d7dc16346d02" />


На тех же двух виртуальных дисках создан RAID1:

```bash
sudo mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/vdc /dev/vdd
```

При создании массива включён write-intent bitmap,
позволяющий ускорить повторную синхронизацию дисков.
<img width="733" height="263" alt="image" src="https://github.com/user-attachments/assets/bd658cf3-c88f-4e57-b1bb-03e6be3f48df" />


Для проверки состояния нового массива выполнены команды:

```bash
cat /proc/mdstat
sudo mdadm --detail /dev/md0
lsblk
```

<img width="690" height="706" alt="image" src="https://github.com/user-attachments/assets/43a8b867-ddbb-4987-924d-e497a19450e6" />

![Uploading image.png…]()


RAID0 успешно удалён. На дисках `/dev/vdc`
и `/dev/vdd` создан RAID1-массив `/dev/md0` объёмом
5 GiB. Оба диска активны, неисправные диски отсутствуют.
После создания массива запущена первоначальная
синхронизация данных.
