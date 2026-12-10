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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Создал два образа по 128 МиБ и подключил их как `/dev/loop0` и `/dev/loop1`. Из этих устройств по очереди собрал RAID0 и RAID1. Оба образа создал в одном каталоге ВМ. Отказ одного участника имитировал через `mdadm`.

RAID0 распределяет блоки между дисками. Это позволяет использовать суммарную ёмкость за вычетом служебных данных и может ускорить обмен. При отказе одного участника массив теряется. RAID1 записывает копию на каждый диск, поэтому полезная ёмкость примерно равна одному диску, а при отказе второго данные остаются доступны. Ещё применяют RAID5, RAID6 и RAID10. Btrfs и ZFS умеют хранить данные с избыточностью. Некоторые установщики Linux позволяют настроить программный RAID во время установки.

### Сравнение массивов

| Параметр | RAID0 | RAID1 |
|---|---|---|
| Размер по mdadm | 252 МиБ | 127 МиБ |
| Размер ext4 по df | 231 МиБ | 114 МиБ |
| Производительность | Параллельная работа с блоками может ускорить чтение и запись | Чтение можно распределить между копиями, запись выполняется на оба устройства |
| Отказ одного устройства | Потеря массива | Чтение доступно |

Скорость массива я не измерял. В таблице приведены общие свойства уровней RAID.

### Создание RAID0

```console
/usr/sbin/mdadm
$ mktemp -d /var/tmp/raid21.XXXXXXXX
$ md=/dev/md/sgu21
$ mkdir /var/tmp/raid21.9b7ThOJZ/mnt
$ truncate -s 128M /var/tmp/raid21.9b7ThOJZ/a.img /var/tmp/raid21.9b7ThOJZ/b.img
$ losetup -f --show /var/tmp/raid21.9b7ThOJZ/a.img
$ losetup -f --show /var/tmp/raid21.9b7ThOJZ/b.img
$ lsblk /dev/loop0 /dev/loop1
NAME  MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
loop0   7:0    0  128M  0 loop 
loop1   7:1    0  128M  0 loop 
$ mdadm --create /dev/md/sgu21 --run --metadata=1.2 --level=0 --raid-devices=2 /dev/loop0 /dev/loop1
mdadm: array /dev/md/sgu21 started.
$ udevadm settle
$ mdadm --detail /dev/md/sgu21
/dev/md/sgu21:
           Version : 1.2
     Creation Time : Thu Dec 10 15:25:27 2026
        Raid Level : raid0
        Array Size : 258048 (252.00 MiB 264.24 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Thu Dec 10 15:25:27 2026
             State : clean 
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

            Layout : original
        Chunk Size : 512K

Consistency Policy : none

              Name : student-21:sgu21  (local to host student-21)
              UUID : 84bcc1fd:73d5e6b1:19b44ba0:6e35dfe7
            Events : 0

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
$ cat /proc/mdstat
Personalities : [raid0] 
md127 : active raid0 loop1[1] loop0[0]
      258048 blocks super 1.2 512k chunks
      
unused devices: <none>
$ mkfs.ext4 -F /dev/md/sgu21
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks:      0/258048             done                            
Creating filesystem with 258048 1k blocks and 64512 inodes
Filesystem UUID: 9843513b-f213-4da5-bc75-9a2d3e41be5a
Superblock backups stored on blocks: 
	8193, 24577, 40961, 57345, 73729, 204801, 221185

Allocating group tables:  0/32     done                            
Writing inode tables:  0/32     done                            
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information:  0/32     done

$ mount /dev/md/sgu21 /var/tmp/raid21.9b7ThOJZ/mnt
$ findmnt -M /var/tmp/raid21.9b7ThOJZ/mnt
TARGET                       SOURCE     FSTYPE OPTIONS
/var/tmp/raid21.9b7ThOJZ/mnt /dev/md127 ext4   rw,relatime,stripe=1024
$ df -h /var/tmp/raid21.9b7ThOJZ/mnt
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/md127         231M          77K  214M            1% /var/tmp/raid21.9b7ThOJZ/mnt
$ echo RAID0 | tee /var/tmp/raid21.9b7ThOJZ/mnt/one /var/tmp/raid21.9b7ThOJZ/mnt/two
RAID0
$ cat /var/tmp/raid21.9b7ThOJZ/mnt/one
RAID0
$ sync
$ umount /var/tmp/raid21.9b7ThOJZ/mnt
$ mdadm --stop /dev/md/sgu21
mdadm: stopped /dev/md/sgu21
$ mdadm --zero-superblock /dev/loop0 /dev/loop1
$ udevadm settle
```

### Создание RAID1

```console
$ mdadm --create /dev/md/sgu21 --run --metadata=1.2 --level=1 --raid-devices=2 /dev/loop0 /dev/loop1
mdadm: array /dev/md/sgu21 started.
$ udevadm settle
$ timeout 60 mdadm --wait /dev/md/sgu21
$ mdadm --detail /dev/md/sgu21
/dev/md/sgu21:
           Version : 1.2
     Creation Time : Thu Dec 10 15:25:29 2026
        Raid Level : raid1
        Array Size : 130048 (127.00 MiB 133.17 MB)
     Used Dev Size : 130048 (127.00 MiB 133.17 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Thu Dec 10 15:25:32 2026
             State : clean 
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : resync

              Name : student-21:sgu21  (local to host student-21)
              UUID : cba4b356:c887a276:aa3c3a6a:6ab61320
            Events : 17

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md127 : active raid1 loop1[1] loop0[0]
      130048 blocks super 1.2 [2/2] [UU]
      
unused devices: <none>
$ mkfs.ext4 -F /dev/md/sgu21
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks:      0/130048             done                            
Creating filesystem with 130048 1k blocks and 32512 inodes
Filesystem UUID: 10f7b045-4c7b-4214-bca0-f7ffb6f900ba
Superblock backups stored on blocks: 
	8193, 24577, 40961, 57345, 73729

Allocating group tables:  0/16     done                            
Writing inode tables:  0/16     done                            
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information:  0/16     done

$ mount /dev/md/sgu21 /var/tmp/raid21.9b7ThOJZ/mnt
$ findmnt -M /var/tmp/raid21.9b7ThOJZ/mnt
TARGET                       SOURCE     FSTYPE OPTIONS
/var/tmp/raid21.9b7ThOJZ/mnt /dev/md127 ext4   rw,relatime
$ df -h /var/tmp/raid21.9b7ThOJZ/mnt
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/md127         114M          46K  105M            1% /var/tmp/raid21.9b7ThOJZ/mnt
$ echo RAID1 | tee /var/tmp/raid21.9b7ThOJZ/mnt/one /var/tmp/raid21.9b7ThOJZ/mnt/two
RAID1
$ cat /var/tmp/raid21.9b7ThOJZ/mnt/one
RAID1
$ sync
$ mdadm --detail /dev/md/sgu21
```

### Отказ диска и восстановление

```console
$ mdadm /dev/md/sgu21 --fail /dev/loop1
$ mdadm /dev/md/sgu21 --remove /dev/loop1
mdadm: hot removed /dev/loop1 from /dev/md/sgu21
$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md127 : active raid1 loop0[0]
      130048 blocks super 1.2 [2/1] [U_]
      
unused devices: <none>
$ cat /var/tmp/raid21.9b7ThOJZ/mnt/one
RAID1
$ mdadm /dev/md/sgu21 --add /dev/loop1
mdadm: added /dev/loop1
$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md127 : active raid1 loop1[2] loop0[0]
      130048 blocks super 1.2 [2/1] [U_]
      [>....................]  recovery =  0.0% (1/130048) finish=135.4min speed=0K/sec
      
unused devices: <none>
$ timeout 60 mdadm --wait /dev/md/sgu21
$ mdadm --detail /dev/md/sgu21
/dev/md/sgu21:
           Version : 1.2
     Creation Time : Thu Dec 10 15:25:29 2026
        Raid Level : raid1
        Array Size : 130048 (127.00 MiB 133.17 MB)
     Used Dev Size : 130048 (127.00 MiB 133.17 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Thu Dec 10 15:25:42 2026
             State : clean 
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : resync

              Name : student-21:sgu21  (local to host student-21)
              UUID : cba4b356:c887a276:aa3c3a6a:6ab61320
            Events : 41

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       2       7        1        1      active sync   /dev/loop1
$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md127 : active raid1 loop1[2] loop0[0]
      130048 blocks super 1.2 [2/2] [UU]
      
unused devices: <none>
$ umount /var/tmp/raid21.9b7ThOJZ/mnt
$ mdadm --detail /dev/md/sgu21
$ mdadm --stop /dev/md/sgu21
mdadm: stopped /dev/md/sgu21
$ losetup -d /dev/loop0 /dev/loop1
$ rm -f /var/tmp/raid21.9b7ThOJZ/a.img /var/tmp/raid21.9b7ThOJZ/b.img
```

### Вывод

После отключения `/dev/loop1` я смог прочитать файл с текстом `RAID1`. После возврата устройства началось восстановление. В конце `/proc/mdstat` показал `[2/2] [UU]`, а `mdadm` — два активных устройства и ни одного неисправного. Затем я размонтировал и остановил массив.
