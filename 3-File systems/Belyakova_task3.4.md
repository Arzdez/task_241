# RAID-массивы

## 1. Что такое RAID и основные уровни RAID

**RAID** (*Redundant Array of Independent Disks* — избыточный массив независимых дисков) — технология виртуализации хранения данных, объединяющая несколько физических дисков в один логический элемент для повышения отказоустойчивости, производительности или обоих показателей одновременно.

Основные уровни RAID:
- **RAID 0 (Striping / Чередование):** данные разбиваются на блоки (чанки) и записываются поочерёдно на все диски массива. Максимальная скорость чтения/записи и 100% полезной ёмкости, но **нулевая отказоустойчивость** (при выходе из строя любого диска теряются все данные).
- **RAID 1 (Mirroring / Зеркалирование):** идентичная копия данных записывается одновременно на два (или более) диска. Высокая отказоустойчивость (массив продолжает работать при отказе одного диска), ускоренное чтение, но полезная ёмкость равна объёму одного диска (50% при 2 дисках).
- **RAID 5 (Striping с распределённой чётностью):** минимум 3 диска; данные и блоки контрольных сумм равномерно распределяются по всем дискам. Выдерживает отказ одного диска, полезный объём равен $(N - 1) \times S$.
- **RAID 6 (Striping с двойной чётностью):** минимум 4 диска; выдерживает одновременный выход из строя любых двух дисков, полезный объём равен $(N - 2) \times S$.
- **RAID 10 (RAID 1+0):** минимум 4 диска; объединяет несколько зеркальных пар (RAID 1) в чередующийся массив (RAID 0). Сочетает высокую скорость работы и высокую надёжность, полезный объём равен 50%.

## 2. Подготовка двух дополнительных дисков в виртуальной машине

После установки утилиты `mdadm` и очистки разметки на дополнительных виртуальных дисках выведен список блочных устройств:

```bash
lsblk
```

Полученный результат:

```text
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0    1G  0 disk
sdb      8:16   0    1G  0 disk
sdc      8:32   0   15G  0 disk
└─sdc1   8:33   0   15G  0 part /
sr0     11:0    1 1024M  0 rom
```

Для построения RAID-массивов используются два чистых диска объёмом по `1G`: **`/dev/sda`** и **`/dev/sdb`**.

## 3. Создание RAID0-массива средствами Linux software RAID

Использованная команда:

```bash
sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sda /dev/sdb
```

Полученный результат:

```text
mdadm: chunk size defaults to 512K
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
```

## 4. Проверка состояния массива RAID0

Использованные команды:

```bash
cat /proc/mdstat && sudo mdadm --detail /dev/md0
```

Полученный результат:

```text
Personalities : [raid0]
md0 : active raid0 sdb[1] sda[0]
      2093056 blocks super 1.2 512k chunks

unused devices: <none>
/dev/md0:
           Version : 1.2
     Creation Time : Tue Dec  8 12:29:51 2026
        Raid Level : raid0
        Array Size : 2093056 (2044.00 MiB 2143.29 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Tue Dec  8 12:29:51 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

            Layout : original
        Chunk Size : 512K

Consistency Policy : none

              Name : student-05:0  (local to host student-05)
              UUID : 940ead1a:f1c86287:5b59f17e:cd7557ff
            Events : 0

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       1       8       16        1      active sync   /dev/sdb
```

Краткое пояснение результата: массив `/dev/md0` уровня `raid0` активен (`State : clean`), суммарный объём двух дисков по 1 ГБ составил `2044.00 MiB` (~2 ГБ).

## 5–6. Создание файловой системы `ext4` на RAID0, монтирование и запись тестовых файлов

Использованные команды:

```bash
sudo mkfs.ext4 -F /dev/md0 && sudo mkdir -p /mnt/raid_test && sudo mount /dev/md0 /mnt/raid_test && sudo touch /mnt/raid_test/raid0_file1.txt /mnt/raid_test/raid0_file2.txt && df -hT /mnt/raid_test && ls -la /mnt/raid_test
```

Полученный результат:

```text
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 523264 4k blocks and 130816 inodes
Filesystem UUID: 53721608-a0ec-4c56-b40a-dd2ab99a802b
...
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md0       ext4  2.0G  532K  1.9G   1% /mnt/raid_test
total 24
drwxr-xr-x 3 root root  4096 Dec  8 12:29 .
drwxr-xr-x 4 root root  4096 Dec  8 12:29 ..
drwx------ 2 root root 16384 Dec  8 12:29 lost+found
-rw-r--r-- 1 root root     0 Dec  8 12:29 raid0_file1.txt
-rw-r--r-- 1 root root     0 Dec  8 12:29 raid0_file2.txt
```

## 7–8. Удаление RAID0, создание RAID1, форматирование и проверка чтения/записи

Использованные команды (остановка RAID0, очистка суперблоков, создание RAID1, создание `ext4`, монтирование и проверка записи/чтения):

```bash
sudo umount /mnt/raid_test && sudo mdadm --stop /dev/md0 && sudo mdadm --zero-superblock /dev/sda /dev/sdb && sudo mdadm --create --verbose --run /dev/md0 --level=1 --raid-devices=2 /dev/sda /dev/sdb && cat /proc/mdstat && sudo mdadm --detail /dev/md0 && sudo mkfs.ext4 -F /dev/md0 && sudo mount /dev/md0 /mnt/raid_test && echo "Важные данные в RAID1" | sudo tee /mnt/raid_test/important_data.txt && cat /mnt/raid_test/important_data.txt && df -hT /mnt/raid_test
```

Полученный результат:

```text
mdadm: stopped /dev/md0
...
mdadm: size set to 1046528K
mdadm: creation continuing despite oddities due to --run
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[1] sda[0]
      1046528 blocks super 1.2 [2/2] [UU]
      [>....................]  resync =  0.7% (7936/1046528) finish=2.1min speed=7936K/sec

unused devices: <none>
/dev/md0:
           Version : 1.2
     Creation Time : Tue Dec  8 12:32:09 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Tue Dec  8 12:32:09 2026
             State : clean, resyncing
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : resync

     Resync Status : 6% complete

              Name : student-05:0  (local to host student-05)
              UUID : 1ad70a1b:4e3a3981:4c5aa5a9:6dfeb913
            Events : 0

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       1       8       16        1      active sync   /dev/sdb
...
Важные данные в RAID1
Важные данные в RAID1
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md0       ext4  988M  280K  921M   1% /mnt/raid_test
```

## 9. Практическая разница между RAID0 и RAID1

| Характеристика | RAID 0 (Striping) | RAID 1 (Mirroring) |
| :--- | :--- | :--- |
| **Полезная ёмкость (из $N$ дисков объёмом $S$)** | Суммарная ёмкость всех дисков ($N \times S$, в нашем случае ~2.0 ГБ из двух дисков по 1 ГБ). | Объём одного диска ($1 \times S$, в нашем случае ~1.0 ГБ; 50% уходит на зеркало). |
| **Производительность** | Максимальная скорость линейного чтения и записи (параллельная работа всех дисков). | Скорость чтения выше, чем у одного диска (чтение с двух дисков), скорость записи равна скорости одного диска. |
| **Отказоустойчивость** | **Отсутствует:** при сбое любого диска разрушается весь массив и теряются все данные. | **Высокая:** выдерживает выход из строя одного диска без потери данных и без остановки работы. |
| **Сценарий применения** | Временные файлы, кэш, рендеринг, некритичные данные, где важна скорость и объём. | Системные разделы, базы данных, критически важные хранилища, требующие непрерывной работы. |

## 10. Имитация отказа одного диска RAID1 и проверка доступности данных

### 10.1–10.3) Пометка диска как неисправного, удаление из массива и проверка данных

Использованная команда:

```bash
sudo mdadm /dev/md0 --fail /dev/sdb && sudo mdadm /dev/md0 --remove /dev/sdb && cat /proc/mdstat && sudo mdadm --detail /dev/md0 && cat /mnt/raid_test/important_data.txt
```

Полученный результат:

```text
mdadm: hot removed /dev/sdb from /dev/md0
Personalities : [raid0] [raid1]
md0 : active raid1 sda[0]
      1046528 blocks super 1.2 [2/1] [U_]

unused devices: <none>
/dev/md0:
           Version : 1.2
     Creation Time : Tue Dec  8 12:32:09 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 1
       Persistence : Superblock is persistent

       Update Time : Tue Dec  8 12:32:57 2026
             State : clean, degraded
    Active Devices : 1
   Working Devices : 1
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : resync

              Name : student-05:0  (local to host student-05)
              UUID : 1ad70a1b:4e3a3981:4c5aa5a9:6dfeb913
            Events : 23

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       -       0        0        1      removed
Важные данные в RAID1
```

Краткое пояснение результата: диск `/dev/sdb` был помечен сбойным и удалён, массив перешёл в деградированный режим (`State : clean, degraded`, `[2/1] [U_]`), но продолжил работать на оставшемся диске `/dev/sda` — файл `important_data.txt` успешно прочитался без ошибок.

## 11. Возврат диска в массив и наблюдение за процессом восстановления

Использованные команды:

```bash
sudo mdadm /dev/md0 --add /dev/sdb && cat /proc/mdstat && sudo mdadm --detail /dev/md0 && sleep 4 && cat /proc/mdstat
```

Полученный результат (в процессе перестроения и после его завершения):

```text
mdadm: added /dev/sdb
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[2](S) sda[0]
      1046528 blocks super 1.2 [2/1] [U_]

unused devices: <none>
/dev/md0:
...
             State : clean, degraded, recovering
Используйте код с осторожностью.
Active Devices : 1
Working Devices : 2
Failed Devices : 0
Spare Devices : 1
Rebuild Status : 1% complete
...
Number   Major   Minor   RaidDevice State
0       8        0        0      active sync   /dev/sda
2       8       16        1      spare rebuilding   /dev/sdb
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[2] sda[0]
1046528 blocks super 1.2 [2/1] [U_]
[===============>.....]  recovery = 76.5% (801280/1046528) finish=0.0min speed=200320K/sec
unused devices: 

Финальная проверка `cat /proc/mdstat` после завершения синхронизации:

```text
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[2] sda[0]
      1046528 blocks super 1.2 [2/2] [UU]

unused devices: <none>
Краткое пояснение результата: сразу после добавления диска /dev/sdb ядро автоматически запустило фоновую синхронизацию (recovering, spare rebuilding), которая скопировала данные с /dev/sda на /dev/sdb и вернула массив в полностью исправное состояние [2/2] [UU].

12. Файловые системы с встроенной функциональностью RAID

Функции, аналогичные программному RAID (зеркалирование, чередование, распределённая чётность, защита от битовой деградации и самовосстановление данных по контрольным суммам), самостоятельно на уровне файловой системы обеспечивают:
• ZFS — поддерживает программные пулы хранения (zpool) с аналогами RAID0 (stripe), RAID1 (mirror), RAID5 (raidz1), RAID6 (raidz2) и RAID7 (raidz3).
• Btrfs — поддерживает профили распределения данных и метаданных single, raid0, raid1, raid1c3, raid1c4, raid10, raid5, raid6 непосредственно средствами самой файловой системы без необходимости использовать mdadm.

13. Можно ли создать RAID во время установки Linux?

Да, большинство установщиков серверных и десктопных дистрибутивов Linux (включая установщик ALT Linux, Debian/Ubuntu Server, RHEL/Rocky/AlmaLinux) позволяют создать программные RAID-массивы (mdadm) прямо на этапе разметки дисков до начала копирования файлов системы. В этом случае корневой раздел / (а при необходимости и /boot с метаданными версии 0.90 или 1.0) сразу размещается на отказоустойчивом устройстве /dev/mdX.

Критерий приёмки

• Вывод списка дисков, используемых для RAID: приведён (lsblk, диски /dev/sda и /dev/sdb по 1G, пункт 2).
• Команды создания RAID0: приведены (sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sda /dev/sdb, пункт 3).
• Вывод состояния RAID0: приведён (cat /proc/mdstat и sudo mdadm --detail /dev/md0, пункт 4).
• Команда создания ext4 на RAID-устройстве: приведена (sudo mkfs.ext4 -F /dev/md0, пункт 5).
• Подтверждение монтирования и записи тестовых файлов: приведено (df -hT /mnt/raid_test и ls -la /mnt/raid_test, пункты 5–6).
• Команды удаления RAID0 и создания RAID1: приведены (umount, mdadm --stop, mdadm --zero-superblock, mdadm --create ... --level=1, пункты 7–8).
• Вывод состояния RAID1: приведён (cat /proc/mdstat и sudo mdadm --detail /dev/md0, пункты 7–8).
• Команды имитации отказа одного диска: приведены (sudo mdadm /dev/md0 --fail /dev/sdb и sudo mdadm /dev/md0 --remove /dev/sdb, пункт 10).
• Подтверждение доступности данных после отказа: приведено чтение файла important_data.txt в деградированном режиме [2/1] [U_] (пункт 10).
• Вывод процесса восстановления массива после возврата диска: приведён (Rebuild Status : 1%, recovery = 76.5% и финальное [2/2] [UU], пункт 11).
• Краткое сравнение RAID0 и RAID1 по производительности, ёмкости и отказоустойчивости: приведено в сравнительной таблице (пункт 9).
