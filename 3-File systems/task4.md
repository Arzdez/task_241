# RAID-массивы

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/3-File%20systems/task4.md)

## 1. что такое RAID и какие уровни существуют?

RAID объединяет диски в массив. RAID0 чередует полосы, RAID1 зеркалирует, RAID5 и RAID6 используют чётность, RAID10 сочетает чередование и зеркалирование.

## 2. какие два диска подключены?

Выбрал два диска по серийным номерам. `wipefs` удалил старые подписи с ранее размеченного учебного диска перед его использованием в массиве.

```bash
lsblk -o NAME,SIZE,RO,TYPE,FSTYPE,SERIAL,MOUNTPOINTS
```

```text
NAME     SIZE RO TYPE FSTYPE SERIAL     MOUNTPOINTS
sr0     1024M  1 rom         QM00005    
vda       24G  0 disk                   
|-vda1  23.9G  0 part ext4              /
|-vda14    3M  0 part                   
`-vda15  124M  0 part vfat              /boot/efi
vdb        2G  0 disk        AOS_DISK_1 
`-vdb1     2G  0 part ext4              
vdc        2G  0 disk        AOS_DISK_2 
vdd        4M  1 disk vfat              
`-vdd1     4M  1 part vfat
```

```bash
wipefs -a /dev/disk/by-id/virtio-AOS_DISK_1-part1
```

```text
/dev/disk/by-id/virtio-AOS_DISK_1-part1: 2 bytes were erased at offset 0x00000438 (ext4): 53 ef
```

```bash
wipefs -a /dev/disk/by-id/virtio-AOS_DISK_1
```

```text
/dev/disk/by-id/virtio-AOS_DISK_1: 8 bytes were erased at offset 0x00000200 (gpt): 45 46 49 20 50 41 52 54
/dev/disk/by-id/virtio-AOS_DISK_1: 8 bytes were erased at offset 0x7ffffe00 (gpt): 45 46 49 20 50 41 52 54
/dev/disk/by-id/virtio-AOS_DISK_1: 2 bytes were erased at offset 0x000001fe (PMBR): 55 aa
/dev/disk/by-id/virtio-AOS_DISK_1: calling ioctl to re-read partition table: Success
```

## 3. как создать RAID0 средствами Linux?

`mdadm --create` создал блочное устройство `/dev/md/aos-array`. Параметры `--level=0` и `--raid-devices=2` задают чередование полос данных между двумя дисками.

```bash
mkdir -p /mnt/aos-raid
mdadm --create /dev/md/aos-array --metadata=1.2 --name=aos-array --level=0 --raid-devices=2 --run /dev/disk/by-id/virtio-AOS_DISK_1 /dev/disk/by-id/virtio-AOS_DISK_2
```

```text
mdadm: array /dev/md/aos-array started.
```

## 4. как проверить состояние RAID0?

Уровень и участников видно в `/proc/mdstat` и выводе `mdadm --detail`.

```bash
cat /proc/mdstat
```

```text
Personalities : [raid0] [raid1] [raid6] [raid5] [raid4] [raid10] 
md127 : active raid0 vdc[1] vdb[0]
      4188160 blocks super 1.2 512k chunks
      
unused devices: <none>
```

```bash
mdadm --detail /dev/md/aos-array
```

```text
[фрагмент вывода]
        Raid Level : raid0
        Array Size : 4188160 (3.99 GiB 4.29 GB)
      Raid Devices : 2
             State : clean 
    Active Devices : 2
    Failed Devices : 0
       0     254       16        0      active sync   /dev/vdb
       1     254       32        1      active sync   /dev/vdc
```

## 5. как создать и смонтировать ext4 на массиве?

Создал ext4 на устройстве массива `/dev/md/aos-array`. Файловая система работает с ним как с одним диском, а распределением данных по участникам занимается RAID. `findmnt -M` подтвердил монтирование массива в `/mnt/aos-raid`.

```bash
mkfs.ext4 -F -L aos-raid0 /dev/md/aos-array
```

```text
mke2fs 1.47.2 (1-Jan-2025)
Discarding device blocks:       0/1047040               done                            
Creating filesystem with 1047040 4k blocks and 262144 inodes
Filesystem UUID: e81c5f91-3566-49b6-9fd7-53d9e8dc3996
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376, 294912, 819200, 884736

Allocating group tables:  0/32     done                            
Writing inode tables:  0/32     done                            
Creating journal (16384 blocks): done
Writing superblocks and filesystem accounting information:  0/32     done
```

```bash
mount /dev/md/aos-array /mnt/aos-raid
findmnt -M /mnt/aos-raid
```

```text
TARGET        SOURCE     FSTYPE OPTIONS
/mnt/aos-raid /dev/md127 ext4   rw,relatime,stripe=256
```

## 6. как проверить запись и чтение файла на RAID0?

Записал строку и прочитал её обратно.

Для такой записи достаточно `echo 'striped data' > /mnt/aos-raid/raid0.txt`. Фактическое чтение:

```bash
cat /mnt/aos-raid/raid0.txt
```

```text
striped data
```

## 7. как остановить RAID0 и создать RAID1?

Остановил RAID0, очистил его метаданные и создал RAID1. `mdadm --wait` дождался синхронизации.

```bash
umount /mnt/aos-raid
mdadm --stop /dev/md/aos-array
```

```text
mdadm: stopped /dev/md/aos-array
```

```bash
mdadm --zero-superblock /dev/disk/by-id/virtio-AOS_DISK_1 /dev/disk/by-id/virtio-AOS_DISK_2
mdadm --create /dev/md/aos-array --metadata=1.2 --name=aos-array --level=1 --raid-devices=2 --run /dev/disk/by-id/virtio-AOS_DISK_1 /dev/disk/by-id/virtio-AOS_DISK_2
```

```text
mdadm: array /dev/md/aos-array started.
```

```bash
mdadm --wait /dev/md/aos-array
mdadm --detail /dev/md/aos-array
```

```text
[фрагмент вывода]
        Raid Level : raid1
        Array Size : 2094080 (2045.00 MiB 2144.34 MB)
      Raid Devices : 2
             State : clean 
    Active Devices : 2
    Failed Devices : 0
       0     254       16        0      active sync   /dev/vdb
       1     254       32        1      active sync   /dev/vdc
```

## 8. как проверить файловую систему на RAID1?

Создал новую ext4 на RAID1 и проверил файл.

```bash
mkfs.ext4 -F -L aos-raid1 /dev/md/aos-array
```

```text
mke2fs 1.47.2 (1-Jan-2025)
Discarding device blocks:      0/523520             done                            
Creating filesystem with 523520 4k blocks and 131072 inodes
Filesystem UUID: 534d8d36-5322-4631-90c6-219aab960f0c
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376, 294912

Allocating group tables:  0/16     done                            
Writing inode tables:  0/16     done                            
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information:  0/16     done
```

```bash
mount /dev/md/aos-array /mnt/aos-raid
findmnt -M /mnt/aos-raid
```

```text
TARGET        SOURCE     FSTYPE OPTIONS
/mnt/aos-raid /dev/md127 ext4   rw,relatime
```

Для такой записи достаточно `echo 'mirrored data' > /mnt/aos-raid/raid1.txt`. Фактическое чтение:

```bash
cat /mnt/aos-raid/raid1.txt
```

```text
mirrored data
```

## 9. в чём практическая разница между RAID0 и RAID1?

RAID0 использует ёмкость обоих дисков, но теряет данные при отказе одного. RAID1 хранит две копии и даёт ёмкость одного диска. Чередование может ускорить доступ. Зеркало позволяет читать с обоих дисков, но требует записи обеих копий.

## 10. что произойдёт при отказе одного диска RAID1?

С помощью `--fail` пометил второй диск неисправным, затем `--remove` исключил его из массива. В `[U_]` символ `U` соответствует работающему участнику, а `_` показывает отсутствующего. Файл читался с оставшегося диска, на котором была зеркальная копия.

```bash
mdadm /dev/md/aos-array --fail /dev/disk/by-id/virtio-AOS_DISK_2
mdadm /dev/md/aos-array --remove /dev/disk/by-id/virtio-AOS_DISK_2
```

```text
mdadm: hot removed /dev/disk/by-id/virtio-AOS_DISK_2 from /dev/md/aos-array
```

```bash
cat /proc/mdstat
```

```text
Personalities : [raid0] [raid1] [raid6] [raid5] [raid4] [raid10] 
md127 : active raid1 vdb[0]
      2094080 blocks super 1.2 [2/1] [U_]
      
unused devices: <none>
```

```bash
cat /mnt/aos-raid/raid1.txt
```

```text
mirrored data
```

## 11. как вернуть диск и проследить за восстановлением?

`--add` вернул диск. При повторном замере `/proc/mdstat` показал ход восстановления. После синхронизации `[UU]` показало два активных диска.

```bash
mdadm /dev/md/aos-array --add /dev/disk/by-id/virtio-AOS_DISK_2
```

```text
mdadm: added /dev/disk/by-id/virtio-AOS_DISK_2
```

```bash
cat /proc/mdstat
```

```text
Personalities : [raid0] [raid1] [raid6] [raid5] [raid4] [raid10] 
md127 : active raid1 vdc[2] vdb[0]
      2094080 blocks super 1.2 [2/1] [U_]
      [=========>...........]  recovery = 47.0% (985088/2094080) finish=0.1min speed=98508K/sec
      
unused devices: <none>
```

```bash
mdadm --detail /dev/md/aos-array
```

```text
[фрагмент вывода]
        Raid Level : raid1
        Array Size : 2094080 (2045.00 MiB 2144.34 MB)
      Raid Devices : 2
             State : active 
    Active Devices : 2
    Failed Devices : 0
       0     254       16        0      active sync   /dev/vdb
       2     254       32        1      active sync   /dev/vdc
```

После завершения восстановления:

```text
Personalities : [raid0] [raid1] [raid6] [raid5] [raid4] [raid10] 
md127 : active raid1 vdc[2] vdb[0]
      2094080 blocks super 1.2 [2/2] [UU]
      
unused devices: <none>
```

## 12. какие файловые системы поддерживают похожие функции?

Btrfs и ZFS поддерживают зеркалирование на уровне файловой системы.

## 13. можно ли создать RAID при установке Linux?

Да, если установщик поддерживает программный RAID. Массив создают при разметке.
