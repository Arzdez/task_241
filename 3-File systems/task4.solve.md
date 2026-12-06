# RAID-массивы

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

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
    - 10.1) пометьте диск как неисправный;
    - 10.2) удалите его из массива;
    - 10.3) убедитесь, что данные остаются доступны.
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

## Выполнение задания

### 1. Что такое RAID и какие существуют уровни

RAID объединяет несколько блочных устройств в один логический массив. В зависимости от уровня он увеличивает доступную ёмкость, позволяет распределить ввод-вывод между устройствами или сохраняет доступ к данным при отказе диска. В Linux программные массивы подсистемы `md` управляются утилитой `mdadm`.

| Уровень | Принцип | Сколько дисков может отказать |
|---|---|---|
| RAID0 | Блоки данных распределяются между дисками (чередование). | 0 |
| RAID1 | Данные зеркалируются. В этой работе используются два участника. | 1 из 2 |
| RAID5 | Данные и блоки чётности распределяются по дискам. | 1 |
| RAID6 | Используется двойная распределённая чётность. | 2 |
| RAID10 | Чередование блоков сочетается с зеркалированием. | Зависит от расположения отказавших дисков. |

### 2. Подготовка двух дополнительных устройств

На учебной ВМ системный раздел `/dev/sda1` смонтирован в `/`, а `/dev/sdb1` используется в задании 3 и смонтирован в `/mnt/task3`. Для этого задания два файла-образа по 256 МиБ в `/tmp` подключены как блочные loop-устройства. Оба образа расположены на одном `tmpfs`, поэтому эксперимент демонстрирует отказ отдельного **участника массива** и его восстановление средствами Linux.

Фрагмент первоначальной проверки:

```text
[student@student-12 ~]$ cat /proc/mdstat
Personalities :
unused devices: <none>
[student@student-12 ~]$ ls -l /sbin/mdadm /usr/sbin/mdadm
ls: cannot access '/sbin/mdadm': No such file or directory
ls: cannot access '/usr/sbin/mdadm': No such file or directory
[student@student-12 ~]$ df -h /tmp
Filesystem      Size  Used Avail Use% Mounted on
tmpfs           734M     0  734M   0% /tmp
```

```text
[student@student-12 ~]$ raid_dir=$(mktemp -d /tmp/task4-raid.XXXXXX) && truncate -s 256M "$raid_dir/disk1.img" "$raid_dir/disk2.img"
[student@student-12 ~]$ sudo /sbin/losetup --find --show "$raid_dir/disk1.img"
/dev/loop0
[student@student-12 ~]$ sudo /sbin/losetup --find --show "$raid_dir/disk2.img"
/dev/loop1
[student@student-12 ~]$ lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,MOUNTPOINTS
NAME   PATH       SIZE TYPE FSTYPE MOUNTPOINTS
loop0  /dev/loop0 256M loop
loop1  /dev/loop1 256M loop
sda    /dev/sda    15G disk
└─sda1 /dev/sda1   15G part ext4   /
sdb    /dev/sdb     1G disk
└─sdb1 /dev/sdb1 1022M part ext4   /mnt/task3
sdc    /dev/sdc     1G disk
sr0    /dev/sr0  1024M rom
```

### 3. Установка mdadm и создание RAID0

Первый пробный запуск `sudo apt-get install -s mdadm` вернул `E: Couldn't find package mdadm`. После обновления списков пакетов повторная проверка нашла `mdadm` и показала три новых пакета и семь обновлений зависимостей.

```text
[student@student-12 ~]$ sudo apt-get update
[student@student-12 ~]$ sudo apt-get install -s mdadm
...
7 upgraded, 3 newly installed, 0 removed and 179 not upgraded.
[student@student-12 ~]$ sudo apt-get install mdadm
...
[student@student-12 ~]$ sudo /sbin/mdadm --version
mdadm - v4.6 - 2026-03-16
```

RAID0 создан на двух подготовленных устройствах:

```bash
sudo /sbin/mdadm --create /dev/md0 --level=0 --raid-devices=2 /dev/loop0 /dev/loop1
```

### 4. Состояние RAID0

```text
[student@student-12 ~]$ cat /proc/mdstat
Personalities : [raid0]
md0 : active raid0 loop1[1] loop0[0]
      520192 blocks super 1.2 512k chunks

unused devices: <none>
[student@student-12 ~]$ sudo /sbin/mdadm --detail /dev/md0
/dev/md0:
...
        Raid Level : raid0
        Array Size : 520192 (508.00 MiB 532.68 MB)
      Raid Devices : 2
     Total Devices : 2
...
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
...
        Chunk Size : 512K
...
    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
```

Оба участника активны. Ёмкость массива — 508 МиБ, размер полосы на одном участнике (`chunk size`) — 512 КиБ.

### 5. Создание ext4 на RAID0 и монтирование

```text
[student@student-12 ~]$ sudo /sbin/mkfs.ext4 /dev/md0
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 520192 1k blocks and 130048 inodes
...
Writing superblocks and filesystem accounting information: done
[student@student-12 ~]$ sudo mkdir -p /mnt/task4-raid0 && sudo mount /dev/md0 /mnt/task4-raid0 && findmnt --mountpoint /mnt/task4-raid0
TARGET           SOURCE   FSTYPE OPTIONS
/mnt/task4-raid0  /dev/md0 ext4   rw,relatime,stripe=1024
```

Файловая система создана на устройстве массива `/dev/md0` и смонтирована в `/mnt/task4-raid0` с доступом на запись.

### 6. Запись тестового файла на RAID0

```text
[student@student-12 ~]$ printf '%s\n' 'Проверка записи на RAID0' | sudo tee /mnt/task4-raid0/test.txt && ls -l /mnt/task4-raid0 && cat /mnt/task4-raid0/test.txt
Проверка записи на RAID0
total 13
drwx------ 2 root root 12288 Dec  6 11:29 lost+found
-rw-r--r-- 1 root root    41 Dec  6 11:29 test.txt
Проверка записи на RAID0
```

### 7. Удаление RAID0 и создание RAID1

RAID0 размонтирован и остановлен, его RAID-метаданные очищены с обоих loop-устройств. Затем на этих же устройствах создан RAID1. При создании включён внутренний `write-intent bitmap`, который отмечает области с изменениями для последующей синхронизации.

```text
[student@student-12 ~]$ sudo umount /mnt/task4-raid0 && sudo /sbin/mdadm --stop /dev/md0 && sudo /sbin/mdadm --zero-superblock /dev/loop0 /dev/loop1
mdadm: stopped /dev/md0
[student@student-12 ~]$ sudo /sbin/mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/loop0 /dev/loop1
To optimize recovery speed, it is recommended to enable write-intent bitmap, do you want to enable it now? [y/N]? y
...
Continue creating array [y/N]? y
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
[student@student-12 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1]
md0 : active raid1 loop1[1] loop0[0]
      261120 blocks super 1.2 [2/2] [UU]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
[student@student-12 ~]$ sudo /sbin/mdadm --detail /dev/md0
/dev/md0:
...
        Raid Level : raid1
        Array Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 2
...
     Intent Bitmap : Internal
...
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
```

Обозначение `[UU]` показывает, что обе позиции в зеркале заняты рабочими участниками.

### 8. Создание ext4 и проверка чтения и записи на RAID1

```text
[student@student-12 ~]$ sudo /sbin/mkfs.ext4 /dev/md0
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261120 1k blocks and 65280 inodes
...
Writing superblocks and filesystem accounting information: done
[student@student-12 ~]$ sudo mkdir -p /mnt/task4-raid1 && sudo mount /dev/md0 /mnt/task4-raid1 && findmnt --mountpoint /mnt/task4-raid1
TARGET           SOURCE   FSTYPE OPTIONS
/mnt/task4-raid1  /dev/md0 ext4   rw,relatime
[student@student-12 ~]$ printf '%s\n' 'Проверка записи на RAID1' | sudo tee /mnt/task4-raid1/test.txt && ls -l /mnt/task4-raid1 && cat /mnt/task4-raid1/test.txt
Проверка записи на RAID1
total 13
drwx------ 2 root root 12288 Dec  6 11:31 lost+found
-rw-r--r-- 1 root root    41 Dec  6 11:31 test.txt
Проверка записи на RAID1
```

### 9. Практическая разница между RAID0 и RAID1

| Критерий | RAID0 | RAID1 из двух устройств |
|---|---|---|
| Ёмкость в работе | 508 МиБ | 255 МиБ |
| Производительность | Параллельный ввод-вывод может ускорять и чтение, и запись. | Чтения можно распределять между копиями, запись выполняется на оба устройства. |
| Отказоустойчивость | При отказе одного участника массив теряет доступ к данным. | При отказе одного участника данные остаются доступны на втором. |

Производительность сравнивается по принципу работы уровней. В этой лабораторной измерялась ёмкость массива, а проверка чтения и записи подтверждала доступность данных.

### 10. Имитация отказа одного участника RAID1

#### 10.1. Пометка устройства как неисправного

```text
[student@student-12 ~]$ sudo /sbin/mdadm /dev/md0 --fail /dev/loop1 && cat /proc/mdstat
Personalities : [raid0] [raid1]
md0 : active raid1 loop1[1](F) loop0[0]
      261120 blocks super 1.2 [2/1] [U_]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
```

Метка `(F)` показывает, что `/dev/loop1` помечен неисправным. Состояние `[U_]` означает, что из двух позиций работает только одна.

#### 10.2. Удаление неисправного устройства

```text
[student@student-12 ~]$ sudo /sbin/mdadm /dev/md0 --remove /dev/loop1 && cat /proc/mdstat
mdadm: hot removed /dev/loop1 from /dev/md0
Personalities : [raid0] [raid1]
md0 : active raid1 loop0[0]
      261120 blocks super 1.2 [2/1] [U_]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
```

#### 10.3. Проверка доступности данных

```text
[student@student-12 ~]$ findmnt --mountpoint /mnt/task4-raid1 && cat /mnt/task4-raid1/test.txt
TARGET           SOURCE   FSTYPE OPTIONS
/mnt/task4-raid1  /dev/md0 ext4   rw,relatime
Проверка записи на RAID1
```

Массив оставался смонтированным, тестовый файл прочитан после удаления `/dev/loop1`.

### 11. Возврат устройства и восстановление RAID1

Метаданные удалённого `/dev/loop1` очищены, затем устройство добавлено как замена. В выводе `/proc/mdstat` появился процесс `recovery`.

```text
[student@student-12 ~]$ sudo /sbin/mdadm --zero-superblock /dev/loop1 && sudo /sbin/mdadm /dev/md0 --add /dev/loop1 && cat /proc/mdstat
mdadm: added /dev/loop1
Personalities : [raid0] [raid1]
md0 : active raid1 loop1[2] loop0[0]
      261120 blocks super 1.2 [2/1] [U_]
      [>....................]  recovery =  0.1% (512/261120) finish=8.2min speed=512K/sec
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
```

После завершения восстановления:

```text
[student@student-12 ~]$ cat /proc/mdstat && sudo /sbin/mdadm --detail /dev/md0 && cat /mnt/task4-raid1/test.txt
Personalities : [raid0] [raid1]
md0 : active raid1 loop1[2] loop0[0]
      261120 blocks super 1.2 [2/2] [UU]
      bitmap: 0/1 pages [0KB], 65536KB chunk

unused devices: <none>
/dev/md0:
...
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
...
    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       2       7        1        1      active sync   /dev/loop1
Проверка записи на RAID1
```

Восстановление завершилось: состояние `clean`, оба участника снова активны (`[UU]`), файл читается.

### 12. Файловые системы с функциями, похожими на RAID

**Btrfs** может работать с несколькими устройствами и поддерживает профили распределения данных и метаданных, в том числе RAID0 и RAID1. **OpenZFS** управляет устройствами через пул хранения и позволяет строить зеркала и группы RAID-Z. Эти функции входят в механизмы управления хранением самой системы. В данной лабораторной ext4 была создана поверх отдельного массива Linux `md`.

### 13. Создание RAID во время установки Linux

Да, если установщик дистрибутива поддерживает программный RAID. Обычно в режиме ручной разметки выбирают диски или разделы, задают уровень RAID, собирают массив и указывают, какие файловые системы и точки монтирования создать на нём. При установке системы на RAID нужно также предусмотреть загрузку с учётом возможностей установщика и загрузчика.
