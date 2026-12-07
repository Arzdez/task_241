# Практическая работа №3 (Часть 3): Разметка дисков, монтирование и настройка `/etc/fstab`

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Содержимое файла `/etc/fstab` и список блочных устройств
**Файл `/etc/fstab` (File Systems Table)** — это системный конфигурационный файл, в котором описываются статические правила автоматического монтирования файловых систем (локальных разделов, swap, виртуальных и сетевых ФС) при загрузке операционной системы. Каждая строка содержит 6 полей:
1. Устройство или его идентификатор (`UUID=...`, `/dev/sdX`).
2. Точка монтирования (каталог в дереве ФС).
3. Тип файловой системы (`ext4`, `tmpfs`, `proc` и др.).
4. Опции монтирования (`defaults`, `nosuid`, `noexec` и др.).
5. Флаг резервного копирования утилитой `dump` (`0` или `1`).
6. Порядок проверки целостности утилитой `fsck` при загрузке (`0` — не проверять, `1` — корневая ФС, `2` — остальные дисковые ФС).

### Вывод `/etc/fstab` до изменений и список блочных устройств (с подключённым диском `sdb`):
```text
[student@student-22 ~]$ cat /etc/fstab && lsblk -f
proc            /proc                   proc    nosuid,noexec,gid=proc
                0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666        0 0
tmpfs           /tmp                    tmpfs   nosuid
                0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4  defaults     1 1
NAME FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda
└─sda1
     ext4   1.0         93c203a1-7a96-4cd1-a5f8-ed900f7b23ab   13.2G     6% /
sdb
sdc
sr0
```

---

## 2. Создание таблицы разделов, раздела `/dev/sdb1` и файловой системы `ext4`
С помощью утилиты `fdisk` на новом диске `/dev/sdb` (объёмом 1 ГиБ) создана таблица разделов типа **GPT** и один основной раздел **`/dev/sdb1`** (типа `Linux filesystem`), после чего командой `mkfs.ext4 /dev/sdb1` на разделе создана файловая система **`ext4`** (с присвоенным `UUID=4ebc7225-6f7c-40c7-aadd-63fe11212422`):

```text
[student@student-22 ~]$ printf "g\nn\n1\n\n\nw\n" | sudo fdisk /dev/sdb && sudo fdisk -l /dev/sdb && sudo mkfs.ext4 /dev/sdb1

Welcome to fdisk (util-linux 2.39.2).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS (MBR) disklabel with disk identifier 0xf97f5010.

Command (m for help): Created a new GPT disklabel (GUID: 23E8E50F-84BE-4B54-9ABA-A1BC1B5AF9BD).

Command (m for help): Partition number (1-128, default 1): First sector (2048-2097118, default 2048): Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-2097118, default 2095103):
Created a new partition 1 of type 'Linux filesystem' and of size 1022 MiB.

Command (m for help): The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.

Disk /dev/sdb: 1 GiB, 1073741824 bytes, 2097152 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: 23E8E50F-84BE-4B54-9ABA-A1BC1B5AF9BD

Device     Start     End Sectors  Size Type
/dev/sdb1   2048 2095103 2093056 1022M Linux filesystem
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: 4ebc7225-6f7c-40c7-aadd-63fe11212422
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done
```

---

## 3. Ручное монтирование, создание файлов и проверка после размонтирования
* Создан каталог `/mnt/disk2` и выполнено ручное монтирование раздела `/dev/sdb1` командой `sudo mount /dev/sdb1 /mnt/disk2`.
* На примонтированном разделе созданы тестовые файлы `file1.txt`, `file2.txt`, `file3.txt`.
* После размонтирования командой `sudo umount /mnt/disk2` каталог `/mnt/disk2` оказался пустым (`total 8` — только ссылки `.` и `..`).

### Объяснение результата после размонтирования
Созданные файлы физически записаны в файловую систему раздела `/dev/sdb1`, а каталог `/mnt/disk2` на корневой ФС (`/dev/sda1`) служит лишь «точкой входа» (точкой монтирования). Когда раздел отмонтирован, связь между деревом каталогов и файловой системой `/dev/sdb1` разрывается, поэтому через `/mnt/disk2` отображается только пустой каталог корневого раздела; сами файлы при этом не удаляются и снова становятся видны после повторного монтирования.

```text
[student@student-22 ~]$ sudo mkdir -p /mnt/disk2 && sudo mount /dev/sdb1 /mnt/disk2 && df -hT /mnt/disk2 && sudo touch /mnt/disk2/file1.txt /mnt/disk2/file2.txt /mnt/disk2/file3.txt && ls -l /mnt/disk2 && sudo umount /mnt/disk2 && ls -la /mnt/disk2
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/disk2
total 16
-rw-r--r-- 1 root root     0 Dec  6 10:34 file1.txt
-rw-r--r-- 1 root root     0 Dec  6 10:34 file2.txt
-rw-r--r-- 1 root root     0 Dec  6 10:34 file3.txt
drwx------ 2 root root 16384 Dec  6 10:34 lost+found
total 8
drwxr-xr-x 2 root root 4096 Dec  6 10:34 .
drwxr-xr-x 3 root root 4096 Dec  6 10:34 ..
```

---

## 4. Настройка автоматического монтирования через `/etc/fstab` (по UUID) и проверка до перезагрузки
* С помощью команды `blkid /dev/sdb1` получен уникальный идентификатор файловой системы: **`UUID=4ebc7225-6f7c-40c7-aadd-63fe11212422`** (использование UUID вместо `/dev/sdb1` защищает от сбоев при изменении порядка определения дисков в системе).
* В `/etc/fstab` добавлена строка:
  `UUID=4ebc7225-6f7c-40c7-aadd-63fe11212422 /mnt/disk2 ext4 defaults 0 2`
* Корректность файла `/etc/fstab` проверена до перезагрузки командой **`sudo mount -a`**, которая без ошибок примонтировала раздел согласно новой записи.

```text
[student@student-22 ~]$ sudo blkid /dev/sdb1 && echo "UUID=$(sudo blkid -s UUID -o value /dev/sdb1) /mnt/disk2 ext4 defaults 0 2" | sudo tee -a /etc/fstab && cat /etc/fstab && sudo mount -a && df -hT /mnt/disk2
/dev/sdb1: UUID="4ebc7225-6f7c-40c7-aadd-63fe11212422" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="ed2e7cee-ee26-4727-b3c9-0ddbe09a3ac9"
UUID=4ebc7225-6f7c-40c7-aadd-63fe11212422 /mnt/disk2 ext4 defaults 0 2
proc            /proc                   proc    nosuid,noexec,gid=proc
                0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666        0 0
tmpfs           /tmp                    tmpfs   nosuid
                0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4  defaults     1 1
UUID=4ebc7225-6f7c-40c7-aadd-63fe11212422 /mnt/disk2 ext4 defaults 0 2
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/disk2
```

---

## 5. Проверка автоматического монтирования после перезагрузки системы
После выполнения перезагрузки (`sudo reboot`) и повторного входа в систему команды `df -hT /mnt/disk2` и `ls -l /mnt/disk2` подтверждают, что раздел `/dev/sdb1` примонтировался автоматически, а все созданные ранее файлы сохранились на месте:

```text
[student@student-22 ~]\$ sudo reboot

Broadcast message from root@student-22 on pts/1 (Sun 2026-12-06 10:35:19 UTC):

The system will reboot now!

[student@student-22 ~]\$ df -hT /mnt/disk2 && ls -l /mnt/disk2
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/disk2
total 16
-rw-r--r-- 1 root root     0 Dec  6 10:34 file1.txt
-rw-r--r-- 1 root root     0 Dec  6 10:34 file2.txt
-rw-r--r-- 1 root root     0 Dec  6 10:34 file3.txt
drwx------ 2 root root 16384 Dec  6 10:34 lost+found
```
