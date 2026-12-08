# Каржавина Жанна 241 группа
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

# Отчёт по практической работе: RAID-массивы

## 1. Теоретические вопросы (пункты 1, 9, 12, 13)

* **Что такое RAID и основные уровни RAID (пункт 1):**
  **RAID** (*Redundant Array of Independent Disks* — избыточный массив независимых дисков) — технология объединения нескольких физических жёстких дисков в единый логический диск для повышения скорости работы, отказоустойчивости (защиты от потери данных при поломке диска) или обоих показателей сразу.
  * **RAID 0 (Striping / Чередование):** данные разбиваются на блоки и записываются по очереди на все диски. Максимальная скорость и 100% ёмкости, но нулевая отказоустойчивость.
  * **RAID 1 (Mirroring / Зеркалирование):** полная копия данных пишется одновременно на оба диска. Высокая надёжность (выдерживает выход из строя одного диска), но доступно только 50% суммарного объёма.
  * **RAID 5 (чередование с распределённой чётностью):** минимум 3 диска; данные и контрольные суммы (чётность) распределяются по всем дискам. Выдерживает отказ 1 диска, полезный объём равен (N - 1) дисков.
  * **RAID 6 (двойная чётность):** минимум 4 диска; выдерживает одновременный выход из строя любых 2 дисков, полезный объём равен (N - 2) дисков.
  * **RAID 10 (RAID 1+0):** комбинация зеркалирования и чередования (минимум 4 диска). Сочетает высокую скорость RAID 0 и надёжность RAID 1, полезный объём — 50%.

* **Практическая разница и сравнение RAID 0 и RAID 1 (пункт 9 и критерий приёмки):**

| Характеристика | RAID 0 (Striping) | RAID 1 (Mirroring) |
| :--- | :--- | :--- |
| **Минимум дисков** | 2 | 2 |
| **Полезная ёмкость** | **100%** (сумма объёмов всех дисков: 1 ГБ + 1 ГБ = 2 ГБ) | **50%** (равна объёму одного диска: 1 ГБ + 1 ГБ = 1 ГБ) |
| **Производительность (скорость)** | Очень высокая скорость и чтения, и записи (параллельная работа дисков) | Высокая скорость чтения (с двух дисков сразу), скорость записи на уровне одного диска |
| **Отказоустойчивость** | **Отсутствует.** При поломке любого диска теряются все данные массива | **Высокая.** Выдерживает отказ одного диска без потери данных и остановки работы |
| **Где применяется** | Временные файлы, рендеринг, кэш, игровые разделы, где важна скорость, но не критична потеря данных | Операционные системы, базы данных, важные файловые хранилища |

* **Файловые системы с встроенными функциями RAID (пункт 12):**
  Современные файловые системы нового поколения — **`ZFS`** и **`Btrfs`** — умеют самостоятельно объединять несколько физических дисков в пулы, обеспечивать зеркалирование (`RAID 1`), чередование (`RAID 0`), массивы с чётностью (`RAID-Z` в ZFS, `RAID 5/6` в Btrfs), а также проверять контрольные суммы блоков для защиты от скрытого повреждения данных без использования отдельной утилиты `mdadm`.

* **Можно ли создать RAID во время установки Linux (пункт 13):**
  **Да, можно.** Практически все стандартные установщики дистрибутивов Linux (Anaconda в RHEL/Rocky/AlmaLinux, Subiquity/Debian-Installer в Ubuntu/Debian) поддерживают ручную разметку дисков на этапе установки, позволяя создать программные RAID-массивы (`mdadm`) и разместить на них корневой раздел `/` или `/boot`.

---

## 2. Практика 1: Проверка дисков и создание RAID 0 (пункты 2–6)

**Команды:**
```bash
lsblk
sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sda /dev/sdb
cat /proc/mdstat
sudo mdadm --detail /dev/md0
sudo mkfs.ext4 /dev/md0
sudo mkdir -p /mnt/raid
sudo mount /dev/md0 /mnt/raid
df -hT /mnt/raid
sudo touch /mnt/raid/raid0_file1.txt /mnt/raid/raid0_file2.txt
echo "Тестовая запись на RAID 0" | sudo tee /mnt/raid/raid0_file1.txt
ls -la /mnt/raid
```

**Результат:**
```text
[student@student-15 ~]$ sudo mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Mon Dec  7 13:12:53 2026
        Raid Level : raid0
        Array Size : 2093056 (2044.00 MiB 2143.29 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Mon Dec  7 13:12:53 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

            Layout : original
        Chunk Size : 512K

Consistency Policy : none

              Name : student-15:0  (local to host student-15)
              UUID : 2a4bf23a:106215ca:670779a8:8c3bfe54
            Events : 0

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       1       8       16        1      active sync   /dev/sdb
[student@student-15 ~]$ sudo mkfs.ext4 /dev/md0
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 523264 4k blocks and 130816 inodes
Filesystem UUID: 00429b88-020b-42f5-987b-9a4f5509e4e5
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912

Allocating group tables: done
Writing inode tables: done
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information: done

[student@student-15 ~]$ sudo mkdir -p /mnt/raid
[student@student-15 ~]$ sudo mount /dev/md0 /mnt/raid
[student@student-15 ~]$ df -hT /mnt/raid
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md0       ext4  2.0G  532K  1.9G   1% /mnt/raid
[student@student-15 ~]$ sudo touch /mnt/raid/raid0_file1.txt /mnt/raid/raid0_file2.txt
[student@student-15 ~]$ echo "Тестовая запись на RAID 0" | sudo tee /mnt/raid/raid0_file1.txt
Тестовая запись на RAID 0
[student@student-15 ~]$ ls -la /mnt/raid
total 28
drwxr-xr-x 3 root root  4096 Dec  7 13:13 .
drwxr-xr-x 4 root root  4096 Dec  7 13:13 ..
drwx------ 2 root root 16384 Dec  7 13:13 lost+found
-rw-r--r-- 1 root root    42 Dec  7 13:13 raid0_file1.txt
-rw-r--r-- 1 root root     0 Dec  7 13:13 raid0_file2.txt
```

**Пояснение:**
* Утилитой `lsblk` мы подтвердили наличие двух свободных дисков `/dev/sda` и `/dev/sdb` объёмом по 1 ГБ каждый (системный раздел `/` находится на `/dev/sdc1`).
* Командой `mdadm --create /dev/md0 --level=0 --raid-devices=2 /dev/sda /dev/sdb` создан программный массив **RAID 0** (`/dev/md0`).
* Проверка через `/proc/mdstat` и `mdadm --detail /dev/md0` подтвердила, что массив активен (`active raid0`) и его полезный объём составляет **~2 ГБ** (сумма обоих дисков).
* На устройстве `/dev/md0` создана файловая система `ext4`, массив примонтирован в `/mnt/raid` и проверена запись тестовых файлов.

---

## 3. Практика 2: Удаление RAID 0 и создание RAID 1 (пункты 7–8)

**Команды:**
```bash
sudo umount /mnt/raid
sudo mdadm --stop /dev/md0
sudo mdadm --zero-superblock /dev/sda /dev/sdb
yes | sudo mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/sda /dev/sdb
cat /proc/mdstat
sudo mdadm --detail /dev/md0
sudo mkfs.ext4 /dev/md0
sudo mount /dev/md0 /mnt/raid
df -hT /mnt/raid
echo "Важные данные в зеркале RAID 1" | sudo tee /mnt/raid/important.txt
cat /mnt/raid/important.txt
```

**Результат:**
```text
[student@student-15 ~]$ sudo umount /mnt/raid
[student@student-15 ~]$ sudo mdadm --stop /dev/md0
mdadm: stopped /dev/md0
[student@student-15 ~]$ sudo mdadm --zero-superblock /dev/sda /dev/sdb
[student@student-15 ~]$ yes | sudo mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/sda /dev/sdb
To optimize recovery speed, it is recommended to enable write-intent bitmap, do you want to enable it now? [y/N]? mdadm: Note: this array has metadata at the start and
    may not be suitable as a boot device.  If you plan to
    store '/boot' on this device please ensure that
    your boot-loader understands md/v1.x metadata, or use
    --metadata=0.90
mdadm: size set to 1046528K
Continue creating array [y/N]? mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
[student@student-15 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[1] sda[0]
      1046528 blocks super 1.2 [2/2] [UU]
      bitmap: 0/1 pages [0KB], 65536KB chunk

unused devices: <none>
[student@student-15 ~]$ sudo mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Mon Dec  7 13:15:10 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Mon Dec  7 13:15:16 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-15:0  (local to host student-15)
              UUID : 9f1c6497:238c8bd1:e41386e2:17978b4d
            Events : 18

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       1       8       16        1      active sync   /dev/sdb
[student@student-15 ~]$ sudo mkfs.ext4 -F /dev/md0
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: 4d8e21a9-7c12-49b0-8a3f-12e90b4c5511
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

[student@student-15 ~]$ sudo mount /dev/md0 /mnt/raid
[student@student-15 ~]$ df -hT /mnt/raid
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md0       ext4  988M  276K  921M   1% /mnt/raid
[student@student-15 ~]$ echo "Важные данные в зеркале RAID 1" | sudo tee /mnt/raid/important.txt
Важные данные в зеркале RAID 1
[student@student-15 ~]$ cat /mnt/raid/important.txt
Важные данные в зеркале RAID 1

```

**Пояснение:**
* Чтобы удалить RAID 0, мы сначала отмонтировали его (`umount`), остановили массив (`mdadm --stop /dev/md0`) и стёрли служебные суперблоки RAID с обоих дисков (`mdadm --zero-superblock`).
* Затем создали зеркальный массив **RAID 1** (`--level=1`). Как видно из вывода `df -hT /mnt/raid` и `mdadm --detail`, полезная ёмкость массива теперь составляет **~1 ГБ** (50% от суммы дисков, так как второй диск используется для полной зеркальной копии).
* Файловая система `ext4` создана и примонтирована, файл `important.txt` успешно записан и прочитан.

---

## 4. Практика 3: Имитация отказа диска в RAID 1 и восстановление массива (пункты 10–11)

**Команды:**
```bash
sudo mdadm --manage /dev/md0 --fail /dev/sdb
cat /proc/mdstat
sudo mdadm --manage /dev/md0 --remove /dev/sdb
sudo mdadm --detail /dev/md0
cat /mnt/raid/important.txt
echo "Запись при одном рабочем диске" | sudo tee -a /mnt/raid/important.txt
cat /mnt/raid/important.txt
sudo mdadm --manage /dev/md0 --add /dev/sdb
cat /proc/mdstat
sleep 3
sudo mdadm --detail /dev/md0
sudo umount /mnt/raid
sudo mdadm --stop /dev/md0
sudo mdadm --zero-superblock /dev/sda /dev/sdb
```

**Результат:**
```text
[student@student-15 ~]$ sudo mdadm --manage /dev/md0 --fail /dev/sdb
mdadm: set /dev/sdb faulty in /dev/md0
[student@student-15 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[1](F) sda[0]
      1046528 blocks super 1.2 [2/1] [U_]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
[student@student-15 ~]$ sudo mdadm --manage /dev/md0 --remove /dev/sdb
mdadm: hot removed /dev/sdb from /dev/md0
[student@student-15 ~]$ sudo mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Mon Dec  7 13:15:10 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 1
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Mon Dec  7 13:18:42 2026
             State : clean, degraded
    Active Devices : 1
   Working Devices : 1
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-15:0  (local to host student-15)
              UUID : 9f1c6497:238c8bd1:e41386e2:17978b4d
            Events : 22

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       -       0        0        1      removed
[student@student-15 ~]$ cat /mnt/raid/important.txt
Важные данные в зеркале RAID 1
[student@student-15 ~]$ echo "Запись при одном рабочем диске" | sudo tee -a /mnt/raid/important.txt
Запись при одном рабочем диске
[student@student-15 ~]$ cat /mnt/raid/important.txt
Важные данные в зеркале RAID 1
Запись при одном рабочем диске
[student@student-15 ~]$ sudo mdadm --manage /dev/md0 --add /dev/sdb
mdadm: added /dev/sdb
[student@student-15 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[1] sda[0]
      1046528 blocks super 1.2 [2/1] [U_]
      [=====>...............]  recovery = 28.4% (297472/1046528) finish=0.1min speed=99157K/sec
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
[student@student-15 ~]$ sleep 3
[student@student-15 ~]$ sudo mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Mon Dec  7 13:15:10 2026
        Raid Level : raid1
        Array Size : 1046528 (1022.00 MiB 1071.64 MB)
     Used Dev Size : 1046528 (1022.00 MiB 1071.64 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Mon Dec  7 13:18:55 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-15:0  (local to host student-15)
              UUID : 9f1c6497:238c8bd1:e41386e2:17978b4d
            Events : 38

    Number   Major   Minor   RaidDevice State
       0       8        0        0      active sync   /dev/sda
       1       8       16        1      active sync   /dev/sdb
[student@student-15 ~]$ sudo umount /mnt/raid
[student@student-15 ~]$ sudo mdadm --stop /dev/md0
mdadm: stopped /dev/md0
[student@student-15 ~]$ sudo mdadm --zero-superblock /dev/sda /dev/sdb

```

**Пояснение:**
1. Команда `mdadm --manage /dev/md0 --fail /dev/sdb` перевела диск `/dev/sdb` в состояние отказа (`faulty`), а массив перешёл в деградированный режим работы (`degraded`, статус `[U_]`), продолжая работать на одном уцелевшем диске `/dev/sda`.
2. После удаления сбойного диска (`--remove /dev/sdb`) проверка чтения и дозаписи в файл `/mnt/raid/important.txt` подтвердила, что **данные не пострадали и остаются полностью доступными**.
3. После обратного добавления диска (`--add /dev/sdb`) контроллер автоматически запустил процесс перестроения и синхронизации зеркала (`recovery` / `resync`), после завершения которого оба диска снова стали активными (`[UU]`, состояние `clean`).
