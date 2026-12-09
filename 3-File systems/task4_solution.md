## 1. Что такое RAID и основные уровни RAID

**RAID** (*Redundant Array of Independent Disks*) - технология объединения нескольких физических дисков в единый логический массив для повышения производительности, отказоустойчивости или обеих характеристик.

Основные уровни RAID:
- **RAID 0 (striping)** - чередование блоков данных по дискам. Максимальная скорость и 100% полезной ёмкости, но нет отказоустойчивости (выход 1 диска уничтожает весь массив).
- **RAID 1 (mirroring)** - зеркалирование (полная копия данных на двух и более дисках). Полезная ёмкость равна ёмкости одного диска; массив сохраняет работоспособность при отказе диска.
- **RAID 5** - чередование с распределённой чётностью (минимум 3 диска). Выдерживает отказ 1 диска, полезная ёмкость `(N - 1) * размер_диска`.
- **RAID 6** - чередование с двойной распределённой чётностью (минимум 4 диска). Выдерживает отказ 2 дисков, полезная ёмкость `(N - 2) * размер_диска`.
- **RAID 10 (1+0)** - страйп из зеркалированных пар (минимум 4 диска). Высокая производительность и отказоустойчивость, полезная ёмкость 50%.

## 2. Подготовка двух дополнительных дисков для RAID

После установки `mdadm` и очистки `/dev/sdb` список блочных устройств проверен командой `lsblk`:

```bash
lsblk
```

Полученный результат:

```text
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk
sdc      8:32   0    1G  0 disk
sr0     11:0    1 1024M  0 rom
```

Для создания RAID-массивов используются два свободных диска размером по 1 GiB: `/dev/sdb` и `/dev/sdc`.

## 3 и 4. Создание RAID0-массива и проверка его состояния

Использованные команды:

```bash
sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sdb /dev/sdc
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

Полученный результат:

```text
mdadm: chunk size defaults to 512K
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
```

```text
Personalities : [raid0]
md0 : active raid0 sdc[1] sdb[0]
      2093056 blocks super 1.2 512k chunks

unused devices: <none>
```

```text
/dev/md0:
           Version : 1.2
     Creation Time : Sun Dec  6 17:36:01 2026
        Raid Level : raid0
        Array Size : 2093056 (2044.00 MiB 2143.29 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Sun Dec  6 17:36:01 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

            Layout : original
        Chunk Size : 512K

Consistency Policy : none

              Name : student-10:0  (local to host student-10)
              UUID : fd1e823b:b52f1828:3e2bbe1f:4953e9e8
            Events : 0

    Number   Major   Minor   RaidDevice State
       0       8       16        0      active sync   /dev/sdb
       1       8       32        1      active sync   /dev/sdc
```

Массив `/dev/md0` уровня `raid0` создан в состоянии `clean`, суммарный объём - `2044.00 MiB`.

## 5. Создание файловой системы `ext4` на RAID0 и монтирование

Использованные команды:

```bash
sudo mkfs.ext4 /dev/md0
sudo mkdir -p /mnt/raid && sudo mount /dev/md0 /mnt/raid
df -hT /mnt/raid
```

Полученный результат:

```text
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 523264 4k blocks and 130816 inodes
Filesystem UUID: 8df9613b-9c8d-48a7-9299-9f5f07741b13
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912

Allocating group tables: done
Writing inode tables: done
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information: done
```

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md0       ext4  2.0G  532K  1.9G   1% /mnt/raid
```

## 6. Запись тестовых файлов на RAID0

Использованные команды:

```bash
echo "RAID0 test 1" | sudo tee /mnt/raid/test1.txt
echo "RAID0 test 2" | sudo tee /mnt/raid/test2.txt
ls -la /mnt/raid
```

Полученный результат:

```text
total 32
drwxr-xr-x 3 root root  4096 Dec  6 17:37 .
drwxr-xr-x 4 root root  4096 Dec  6 17:36 ..
drwx------ 2 root root 16384 Dec  6 17:36 lost+found
-rw-r--r-- 1 root root    13 Dec  6 17:37 test1.txt
-rw-r--r-- 1 root root    13 Dec  6 17:37 test2.txt
```

## 7. Удаление RAID0 и создание RAID1

### Удаление RAID0

Использованные команды:

```bash
sudo umount /mnt/raid
sudo mdadm --stop /dev/md0
sudo mdadm --zero-superblock /dev/sdb /dev/sdc && cat /proc/mdstat
```

Полученный результат:

```text
mdadm: stopped /dev/md0
Personalities : [raid0]
unused devices: <none>
```

### Создание RAID1 и проверка состояния

Использованные команды:

```bash
sudo mdadm --create --verbose --run /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

Полученный результат:

```text
Personalities : [raid0] [raid1]
md0 : active raid1 sdc[1] sdb[0]
      1046528 blocks super 1.2 [2/2] [UU]
      [=================>...]  resync = 88.6% (927744/1046528) finish=0.0min speed=231936K/sec

unused devices: <none>
```

```text
/dev/md0:
           Version : 1.2
     Creation Time : Sun Dec  6 17:38:51 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Sun Dec  6 17:38:57 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : resync

              Name : student-10:0  (local to host student-10)
              UUID : d19bcb71:4164ec3d:674d09d6:750ecd73
            Events : 17

    Number   Major   Minor   RaidDevice State
       0       8       16        0      active sync   /dev/sdb
       1       8       32        1      active sync   /dev/sdc
```

## 8. Создание `ext4` на RAID1 и проверка чтения/записи

Использованные команды:

```bash
sudo mkfs.ext4 /dev/md0
sudo mount /dev/md0 /mnt/raid
echo "RAID1 important data" | sudo tee /mnt/raid/raid1_test.txt && cat /mnt/raid/raid1_test.txt
```

Полученный результат:

```text
RAID1 important data
RAID1 important data
```

## 9. Практическая разница между RAID0 и RAID1

**Ёмкость:**

**RAID 0:** суммируется объём всех дисков.

**RAID 1:** равна объёму одного (наименьшего) диска.
**Производительность:**

**RAID 0:** выше скорость как чтения, так и записи за счёт параллельного чередования блоков данных между дисками.

**RAID 1:** чтение может ускоряться за счёт чтения с двух дисков, а скорость записи остаётся на уровне одного диска (данные пишутся синхронно на оба диска).

**Отказоустойчивость:**

**RAID 0:** отсутствует - выход из строя любого диска приводит к полной потере данных всего массива.

**RAID 1:** высокая - массив продолжает работу при отказе одного из двух дисков без потери данных.

## 10. Имитация отказа одного диска RAID1

### 10.1, 10.2 и 10.3. Пометка диска как сбойного, удаление из массива и проверка данных

Использованные команды:

```bash
sudo mdadm --manage /dev/md0 --fail /dev/sdc
sudo mdadm --manage /dev/md0 --remove /dev/sdc
cat /proc/mdstat && cat /mnt/raid/raid1_test.txt
```

Полученный результат:

```text
mdadm: hot removed /dev/sdc from /dev/md0
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[0]
      1046528 blocks super 1.2 [2/1] [U_]

unused devices: <none>
RAID1 important data
```

Массив перешёл в деградированный режим `[2/1] [U_]`, но данные (`RAID1 important data`) полностью доступны с оставшегося диска `/dev/sdb`.

## 11. Возврат диска в массив и восстановление

Использованные команды:

```bash
sudo mdadm --manage /dev/md0 --add /dev/sdc
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

Полученный результат:

```text
mdadm: added /dev/sdc
Personalities : [raid0] [raid1]
md0 : active raid1 sdc[2] sdb[0]
      1046528 blocks super 1.2 [2/2] [UU]

unused devices: <none>
```

```text
/dev/md0:
           Version : 1.2
     Creation Time : Sun Dec  6 17:38:51 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Sun Dec  6 17:41:39 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : resync

              Name : student-10:0  (local to host student-10)
              UUID : d19bcb71:4164ec3d:674d09d6:750ecd73
            Events : 41

    Number   Major   Minor   RaidDevice State
       0       8       16        0      active sync   /dev/sdb
       2       8       32        1      active sync   /dev/sdc
```

После добавления `/dev/sdc` зеркало быстро синхронизировалось и вернулось в состояние `[2/2] [UU]`, `State : clean`.

## 12. Какие файловые системы могут самостоятельно обеспечивать функции, похожие на RAID?

Функции программного RAID (объединение нескольких дисков, зеркалирование, чередование, контроль целостности/чётности) встроены в файловые системы **Btrfs** (поддержка профилей `raid0`, `raid1`, `raid10`, `raid5/6`) и **ZFS** (поддержка `mirror`, `stripe`, `raidz1`, `raidz2`, `raidz3`).

## 13. Можно ли создать RAID во время установки Linux?

Да, большинство современных установщиков дистрибутивов Linux поддерживают создание программного RAID (`mdadm`) на этапе разметки дисков, включая размещение на RAID-массиве корневого раздела `/`, `/boot` и области подкачки `swap`.