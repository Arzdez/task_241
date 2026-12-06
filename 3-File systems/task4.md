# Cоздание и проверка RAID-массивов в Linux



## 1.

RAID (Redundant Array of Independent Disks) - технология объединения нескольких физических дисков в один логический массив.

Основные уровни RAID:

- **RAID 0** - чередование данных между дисками (striping). Повышает производительность и использует суммарную ёмкость дисков, но не обеспечивает отказоустойчивость.
- **RAID 1** - зеркалирование данных (mirroring). Данные дублируются на двух дисках. Массив сохраняет работоспособность при отказе одного диска.
- **RAID 5** - распределённая контрольная чётность, допускает отказ одного диска.
- **RAID 6** - двойная распределённая чётность, допускает отказ двух дисков.
- **RAID 10** - сочетание зеркалирования и чередования данных.

Для работы использовалась утилита `mdadm`.

## 2. Используемое оборудование

Два дополнительных диска:

- `/dev/sdb` - первый диск, около 1 ГБ.
- `/dev/sdc` - второй диск, около 1 ГБ.

Системный диск `/dev/sda` в работе с RAID не использовался.

## 3. Создание RAID 0

Создание массива RAID 0:

```bash
sudo /sbin/mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sdb /dev/sdc
```

Проверка состояния:

```bash
cat /proc/mdstat
```

Полученный результат:

```text
Personalities : [raid0]
md0 : active raid0 sdc[1] sdb[0]
      2093056 blocks super 1.2 512k chunks

unused devices: <none>
```

Дополнительная проверка:

```bash
sudo /sbin/mdadm --detail /dev/md0
```

Основные результаты:

- Уровень RAID: 0.
- Размер массива: 2044 MiB.
- Количество дисков: 2.
- Активных дисков: 2.
- Неисправных дисков: 0.
- Состояние: clean.

## 4. Создание файловой системы и проверка RAID 0

Создание файловой системы ext4:

```bash
sudo mkfs.ext4 /dev/md0
```

Создание точки монтирования:

```bash
sudo mkdir -p /mnt/raid0
```

Монтирование массива:

```bash
sudo mount /dev/md0 /mnt/raid0
```

Проверка:

```bash
findmnt /mnt/raid0
```

Результат:

```text
/mnt/raid0 /dev/md0 ext4 rw,relatime,stripe=256
```

Создание тестовых файлов:

```bash
sudo touch /mnt/raid0/raid0_file1.txt /mnt/raid0/raid0_file2.txt /mnt/raid0/raid0_file3.txt
```

Проверка содержимого:

```bash
ls -l /mnt/raid0
```

Файлы успешно созданы.

## 5. Удаление RAID 0

Сначала массив был размонтирован:

```bash
sudo umount /mnt/raid0
```

Остановка массива:

```bash
sudo /sbin/mdadm --stop /dev/md0
```

Очистка RAID-суперблоков:

```bash
sudo /sbin/mdadm --zero-superblock /dev/sdb /dev/sdc
```

## 6. Создание RAID 1

Создание зеркального массива:

```bash
sudo /sbin/mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc
```

Проверка:

```bash
cat /proc/mdstat
```

Полученный результат:

```text
Personalities : [raid0] [raid1]
md0 : active raid1 sdc[1] sdb[0]
      1046528 blocks super 1.2 [2/2] [UU]

unused devices: <none>
```

Дополнительная проверка:

```bash
sudo /sbin/mdadm --detail /dev/md0
```

Основные результаты:

- Уровень RAID: 1.
- Размер массива: 1022 MiB.
- Количество дисков: 2.
- Активных дисков: 2.
- Неисправных дисков: 0.
- Состояние: clean.

## 7. Создание файловой системы и проверка RAID 1

Создание ext4:

```bash
sudo mkfs.ext4 /dev/md0
```

Создание точки монтирования:

```bash
sudo mkdir -p /mnt/raid1
```

Монтирование:

```bash
sudo mount /dev/md0 /mnt/raid1
```

Проверка:

```bash
findmnt /mnt/raid1
```

Результат:

```text
TARGET     SOURCE   FSTYPE OPTIONS
/mnt/raid1 /dev/md0 ext4   rw,relatime
```

Создание тестовых файлов:

```bash
sudo touch /mnt/raid1/raid1_file1.txt /mnt/raid1/raid1_file2.txt
```

Запись контрольных данных:

```bash
sudo sh -c 'echo "RAID1 test data: data must survive one disk failure" > /mnt/raid1/raid1_file1.txt'
```

Проверка:

```bash
ls -l /mnt/raid1
cat /mnt/raid1/raid1_file1.txt
```

Файл содержал строку:

```text
RAID1 test data: data must survive one disk failure
```

## 8. Имитация отказа диска

Диск `/dev/sdb` был помечен как неисправный:

```bash
sudo /sbin/mdadm /dev/md0 --fail /dev/sdb
```

Проверка состояния:

```bash
cat /proc/mdstat
```

Результат:

```text
Personalities : [raid0] [raid1]
md0 : active raid1 sdc[1] sdb[0](F)
      1046528 blocks super 1.2 [2/1] [_U]

unused devices: <none>
```

Обозначение `(F)` указывает на неисправный диск, а `[2/1]` — на наличие одного работающего диска из двух.

Удаление неисправного диска из массива:

```bash
sudo /sbin/mdadm /dev/md0 --remove /dev/sdb
```

Результат:

```text
mdadm: hot removed /dev/sdb from /dev/md0
```

Проверка доступности данных:

```bash
cat /mnt/raid1/raid1_file1.txt
```

Полученный результат:

```text
RAID1 test data: data must survive one disk failure
```

Данные остались доступны после отказа и удаления одного диска.

## 9. Возвращение диска и восстановление RAID 1

Повторное добавление диска:

```bash
sudo /sbin/mdadm /dev/md0 --add /dev/sdb
```

Результат:

```text
mdadm: added /dev/sdb
```

Проверка состояния:

```bash
cat /proc/mdstat
```

Полученный результат:

```text
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[2] sdc[1]
      1046528 blocks super 1.2 [2/2] [UU]

unused devices: <none>
```

Финальная проверка:

```bash
sudo /sbin/mdadm --detail /dev/md0
```

Основные результаты:

```text
State : clean
Active Devices : 2
Working Devices : 2
Failed Devices : 0
Spare Devices : 0
```

Оба диска имели статус `active sync`.

Повторная проверка контрольного файла:

```bash
cat /mnt/raid1/raid1_file1.txt
```

Результат:

```text
RAID1 test data: data must survive one disk failure
```

Таким образом, после возвращения диска массив снова работал в штатном режиме, а контрольные данные сохранились.

## 10. Сравнение RAID 0 и RAID 1

| Характеристика | RAID 0 | RAID 1 |
|---|---|---|
| Принцип работы | Чередование данных | Зеркалирование |
| Производительность | Высокая | Хорошая скорость чтения, запись дублируется |
| Полезная ёмкость двух дисков | Сумма ёмкостей | Ёмкость одного диска |
| Отказоустойчивость | Отсутствует | Переживает отказ одного диска |
| Надёжность хранения | Низкая | Выше, благодаря копированию данных |

RAID 0 подходит для задач, где важна производительность и потеря данных допустима. RAID 1 подходит для хранения данных, где важна доступность при отказе одного диска.

## 11. Файловые системы с RAID-подобными возможностями

Примеры:

- **Btrfs** - поддерживает профили RAID 0, RAID 1, RAID 10 и другие.
- **ZFS** - поддерживает зеркала и RAID-Z.
- **bcachefs** - современная файловая система с возможностями репликации и распределения данных.

## 12. Создание RAID при установке Linux

Создать RAID-массив можно непосредственно во время установки Linux, если установщик поддерживает настройку программного RAID. Обычно для этого используется режим ручной разметки дисков. Также RAID можно создать после установки системы с помощью `mdadm`.

## 13. Результаты работы

В ходе лабораторной работы:

1. Изучены основные уровни RAID.
2. Создан программный массив RAID 0 из двух дисков.
3. Проверено состояние RAID 0.
4. Создана файловая система ext4 и проверена запись файлов.
5. RAID 0 остановлен и удалён.
6. Создан массив RAID 1.
7. Создана файловая система ext4 и проверена запись данных.
8. Смоделирован отказ диска `/dev/sdb`.
9. Проверена доступность данных после отказа и удаления диска.
10. Диск возвращён в массив.
11. Проверено восстановление штатного состояния RAID 1.

