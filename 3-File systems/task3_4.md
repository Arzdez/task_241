# Практическая работа №3 (Часть 4): Программные RAID-массивы в Linux (`mdadm`)

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Понятие RAID и основные уровни массивов
**RAID (Redundant Array of Independent Disks)** — технология объединения нескольких физических или виртуальных дисков в единый логический том для повышения производительности, отказоустойчивости или увеличения суммарного объёма.

### Основные уровни RAID
* **RAID 0 (Striping — чередование):** данные разбиваются на блоки (чанки) и записываются поочерёдно на все диски массива. Максимальная скорость чтения/записи и 100% полезной ёмкости, но **нулевая отказоустойчивость** (при выходе из строя любого диска теряются все данные). Минимум 2 диска.
* **RAID 1 (Mirroring — зеркалирование):** данные полностью дублируются (копируются) одновременно на два диска. Высокая отказоустойчивость (переживает отказ 1 диска) и высокая скорость чтения, но полезная ёмкость равна объёму только **одного** диска (50%). Минимум 2 диска.
* **RAID 5 (чередование с распределённой чётностью):** данные и контрольные суммы чётности распределяются по всем дискам. Переживает отказ любого 1 диска; полезная ёмкость составляет `(N - 1)` дисков. Минимум 3 диска.
* **RAID 6 (двойная распределённая чётность):** хранит две независимые контрольные суммы, выдерживает одновременный выход из строя любых **2 дисков**; полезная ёмкость `(N - 2)` дисков. Минимум 4 диска.
* **RAID 10 (RAID 1+0):** чередование (RAID 0) поверх зеркальных пар (RAID 1). Сочетает высокую скорость работы с базами данных и высокую надёжность; полезная ёмкость 50%. Минимум 4 диска.

---

## 2. Подготовка дисков и создание массива RAID0
Для построения массивов использовались два дополнительных диска объёмом по 1 ГиБ: **`/dev/sdb`** и **`/dev/sdc`**. После установки утилиты `mdadm` и очистки сигнатур (`wipefs -a`) был создан массив **RAID0** (`/dev/md0`), отформатирован в `ext4`, примонтирован в `/mnt/raid`, и на него записан тестовый файл `raid0_test.txt` (итоговый объём массива составил **2.0 ГиБ**).

```text
[student@student-22 ~]$ lsblk -d -o NAME,SIZE,MODEL
NAME   SIZE MODEL
sda     15G QEMU HARDDISK
sdb      1G QEMU HARDDISK
sdc      1G QEMU HARDDISK
sr0   1024M QEMU DVD-ROM

[student@student-22 ~]$ sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sdb /dev/sdc && cat /proc/mdstat && sudo mdadm --detail /dev/md0 | head -n 20 && sudo mkfs.ext4 /dev/md0 && sudo mkdir -p /mnt/raid && sudo mount /dev/md0 /mnt/raid && df -hT /mnt/raid && echo "Test RAID0 data" | sudo tee /mnt/raid/raid0_test.txt && ls -l /mnt/raid
mdadm: chunk size defaults to 512K
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
Personalities : [raid0]
md0 : active raid0 sdc[1] sdb[0]
      2093056 blocks super 1.2 512k chunks

unused devices: <none>
/dev/md0:
           Version : 1.2
     Creation Time : Sun Dec  6 10:45:51 2026
        Raid Level : raid0
        Array Size : 2093056 (2044.00 MiB 2143.29 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Sun Dec  6 10:45:51 2026
             State : clean
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

            Layout : original
        Chunk Size : 512K

Consistency Policy : none
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 523264 4k blocks and 130816 inodes
Filesystem UUID: d503a221-4b87-4074-950b-407ef667dde3
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912

Allocating group tables: done
Writing inode tables: done
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information: done

Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/md0       ext4  2.0G  532K  1.9G   1% /mnt/raid
Test RAID0 data
total 20
drwx------ 2 root root 16384 Dec  6 10:45 lost+found
-rw-r--r-- 1 root root    16 Dec  6 10:45 raid0_test.txt
```

---

## 3. Удаление RAID0, создание RAID1 и проверка чтения/записи
Массив RAID0 был размонтирован, остановлен (`mdadm --stop`), а суперблоки на дисках очищены (`--zero-superblock`). Затем из тех же дисков создан зеркальный массив **RAID1** (`/dev/md0` объёмом **1.0 ГиБ**, состояние `[2/2] [UU]`), отформатирован в `ext4`, примонтирован и проверен записью и чтением файла `raid1_data.txt`:

```text
[student@student-22 ~]$ sudo umount /mnt/raid && sudo mdadm --stop /dev/md0 && sudo mdadm --zero-superblock /dev/sdb /dev/sdc && yes | sudo mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc && cat /proc/mdstat && sudo mkfs.ext4 /dev/md0 && sudo mount /dev/md0 /mnt/raid && echo "Important RAID1 file" | sudo tee /mnt/raid/raid1_data.txt && cat /mnt/raid/raid1_data.txt
mdadm: stopped /dev/md0
To optimize recovery speed, it is recommended to enable write-intent bitmap, do you want to enable it now? [y/N]? mdadm: Note: this array has metadata at the start and
    may not be suitable as a boot device.  If you plan to
    store '/boot' on this device please ensure that
    your boot-loader understands md/v1.x metadata, or use
    --metadata=0.90
mdadm: size set to 1046528K
Continue creating array [y/N]? mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
Personalities : [raid0] [raid1]
md0 : active raid1 sdc[1] sdb[0]
      1046528 blocks super 1.2 [2/2] [UU]
      [>....................]  resync =  0.7% (8064/1046528) finish=2.1min speed=8064K/sec
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
mke2fs 1.47.1 (20-May-2024)
/dev/md0 contains a ext4 file system
        last mounted on /mnt/raid on Sun Dec  6 10:45:52 2026
Proceed anyway? (y,N) y
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: 0a6457ea-4190-42f4-97bc-56ad3a47cf37
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

Important RAID1 file
Important RAID1 file
```

---

## 4. Практическая разница между RAID0 и RAID1

| Критерий | RAID 0 (Striping) | RAID 1 (Mirroring) |
| :--- | :--- | :--- |
| **Полезная ёмкость** | **100%** суммы всех дисков (в эксперименте: `1 ГБ + 1 ГБ = 2.0 ГБ`). | **50%** суммы (равна ёмкости 1 диска; в эксперименте: `1.0 ГБ`). |
| **Производительность** | Максимальный прирост скорости и чтения, и записи за счёт параллельной работы дисков. | Ускоряется только чтение (с двух дисков сразу); запись идёт со скоростью одного диска. |
| **Отказоустойчивость** | **Отсутствует.** Отказ 1 диска приводит к полной потере всех данных. | **Высокая.** При выходе из строя 1 диска массив продолжает штатную работу на втором диске без потери данных. |

---

## 5. Имитация отказа диска в RAID1 и восстановление массива
1. **Имитация отказа и удаление диска:** диск `/dev/sdb` помечен как сбойный (`--fail`) и удалён из массива (`--remove`). В `/proc/mdstat` массив перешёл в деградированный режим `[2/1] [_U]`, но файл `/mnt/raid/raid1_data.txt` остался полностью читаемым благодаря копии на `/dev/sdc`.
2. **Возврат диска и восстановление:** после повторного добавления `/dev/sdb` командой `--add` запустился автоматический процесс синхронизации (`recovery`), по завершении которого оба диска вернулись в состояние `active sync`.

```text
[student@student-22 ~]$ sudo mdadm /dev/md0 --fail /dev/sdb && sudo mdadm /dev/md0 --remove /dev/sdb && cat /proc/mdstat && sudo mdadm --detail /dev/md0 | tail -n 10 && cat /mnt/raid/raid1_data.txt
mdadm: hot removed /dev/sdb from /dev/md0
Personalities : [raid0] [raid1]
md0 : active raid1 sdc[1]
      1046528 blocks super 1.2 [2/1] [_U]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>

Consistency Policy : bitmap

              Name : student-22:0  (local to host student-22)
              UUID : ee2b1878:f87a6f24:6b057662:571d1cc0
            Events : 19

    Number   Major   Minor   RaidDevice State
       -       0        0        0      removed
       1       8       32        1      active sync   /dev/sdc
Important RAID1 file

[student@student-22 ~]$ sudo mdadm /dev/md0 --add /dev/sdb && cat /proc/mdstat && sleep 2 && sudo mdadm --detail /dev/md0 | tail -n 12
mdadm: re-added /dev/sdb
Personalities : [raid0] [raid1]
md0 : active raid1 sdb[0] sdc[1]
      1046528 blocks super 1.2 [2/1] [_U]
      [>....................]  recovery =  0.0% (1/1046528) finish=1090.1min speed=0K/sec
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-22:0  (local to host student-22)
              UUID : ee2b1878:f87a6f24:6b057662:571d1cc0
            Events : 33

    Number   Major   Minor   RaidDevice State
       0       8       16        0      active sync   /dev/sdb
       1       8       32        1      active sync   /dev/sdc
```

---

## 6. Дополнительные вопросы по RAID
* **Какие файловые системы могут самостоятельно обеспечивать функции, похожие на RAID?**
  Современные файловые системы с архитектурой Copy-on-Write — **`Btrfs`** (поддерживает встроенные профили RAID0, RAID1, RAID10, RAID5/6 на уровне томов) и **`ZFS`** (реализует встроенные программные пулы `mirror`, `RAID-Z1`, `RAID-Z2`, `RAID-Z3` с проверкой целостности блоков). Также схожие возможности предоставляет менеджер логических томов **`LVM`** (LVM RAID).
* **Можно ли создать RAID во время установки Linux?**
  **Да.** Практически все современные установщики дистрибутивов Linux (Anaconda в RHEL/Fedora, Alterator в ALT Linux, Subiquity/Debian-Installer в Ubuntu/Debian) позволяют на этапе ручной разметки дисков объединить физические разделы в программные массивы `mdadm` (RAID 0/1/5/6/10) и установить операционную систему непосредственно на устройство `/dev/md0`.
