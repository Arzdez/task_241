## 1. Содержимое `/etc/fstab` до изменений и назначение файла

Использованная команда:

```bash
cat /etc/fstab
```

Полученный результат:

```text
proc            /proc                   proc    nosuid,noexec,gid=proc                          0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666    0 0
tmpfs           /tmp                    tmpfs   nosuid                                          0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4    defaults        1 1
```

В файле `/etc/fstab` (*file systems table*) хранится таблица статических правил монтирования файловых систем при загрузке ОС: источник, точка монтирования, тип файловой системы, опции монтирования и параметры резервного копирования/проверки (`dump`, `pass`).

## 2 и 3. Добавление нового виртуального диска и вывод блочных устройств

В настройки виртуальной машины добавлены дополнительные виртуальные диски. Список блочных устройств получен командой `lsblk`:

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

Для дальнейшей работы выбран новый неразмеченный диск `/dev/sdb` размером 1 GiB.

## 4. Создание таблицы разделов и одного раздела

Использованные команды:

```bash
sudo fdisk /dev/sdb <<'EOF'
g
n
1


w
EOF
sudo fdisk -l /dev/sdb
```

Полученный результат:

```text
Disk /dev/sdb: 1 GiB, 1073741824 bytes, 2097152 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: F75631B6-731C-47EB-ADE8-E7484C6832DE

Device     Start     End Sectors  Size Type
/dev/sdb1   2048 2095103 2093056 1022M Linux filesystem
```

На диске `/dev/sdb` создана таблица разделов `gpt` и один раздел `/dev/sdb1` размером `1022M`.

## 5. Создание файловой системы `ext4`

Использованные команды:

```bash
sudo mkfs.ext4 /dev/sdb1
sudo blkid /dev/sdb1
```

Полученный результат:

```text
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: cea130fd-0354-405f-b24b-650fd5f1b231
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done
```

```text
/dev/sdb1: UUID="cea130fd-0354-405f-b24b-650fd5f1b231" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="3fc34ae0-c8ec-4723-9b23-73abcf72422d"
```

На разделе `/dev/sdb1` создана файловая система `ext4`, её `UUID`: `cea130fd-0354-405f-b24b-650fd5f1b231`.

## 6. Создание каталога в `/mnt` и ручное монтирование

Использованные команды:

```bash
sudo mkdir -p /mnt/data
sudo mount /dev/sdb1 /mnt/data
df -hT /mnt/data
```

Полученный результат:

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/data
```

Раздел `/dev/sdb1` успешно примонтирован в `/mnt/data`.

## 7. Создание тестовых файлов на примонтированном диске

Использованные команды:

```bash
sudo touch /mnt/data/file1.txt /mnt/data/file2.txt /mnt/data/file3.txt
ls -la /mnt/data
```

Полученный результат:

```text
total 24
drwxr-xr-x 3 root root  4096 Dec  5 22:13 .
drwxr-xr-x 3 root root  4096 Dec  5 22:13 ..
-rw-r--r-- 1 root root     0 Dec  5 22:13 file1.txt
-rw-r--r-- 1 root root     0 Dec  5 22:13 file2.txt
-rw-r--r-- 1 root root     0 Dec  5 22:13 file3.txt
drwx------ 2 root root 16384 Dec  5 22:12 lost+found
```

Созданы тестовые файлы `file1.txt`, `file2.txt`, `file3.txt`.

## 8. Размонтирование диска и проверка каталога монтирования

Использованные команды:

```bash
sudo umount /mnt/data
ls -la /mnt/data
```

Полученный результат:

```text
total 8
drwxr-xr-x 2 root root 4096 Dec  5 22:13 .
drwxr-xr-x 3 root root 4096 Dec  5 22:13 ..
```

**Объяснение результата:** после размонтирования созданные файлы в `/mnt/data` не видны, так как они записаны в файловую систему на разделе `/dev/sdb1`, а сам каталог `/mnt/data` на корневом разделе `/` является лишь пустой точкой монтирования.

## 9 и 10. Настройка автоматического монтирования в `/etc/fstab` по UUID

Перед изменением создана резервная копия `/etc/fstab.bak`, затем добавлена запись с использованием `UUID` файловой системы (чтобы привязка не зависела от порядка именования устройств):

Использованные команды:

```bash
sudo cp /etc/fstab /etc/fstab.bak
sudo tee -a /etc/fstab <<'EOF'
UUID=cea130fd-0354-405f-b24b-650fd5f1b231       /mnt/data       ext4    defaults        0 2
EOF
cat /etc/fstab
```

Полученный результат:

```text
proc            /proc                   proc    nosuid,noexec,gid=proc                          0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666    0 0
tmpfs           /tmp                    tmpfs   nosuid                                          0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4    defaults        1 1
UUID=cea130fd-0354-405f-b24b-650fd5f1b231       /mnt/data       ext4    defaults        0 2
```

## 11. Проверка корректности `/etc/fstab` до перезагрузки

Использованные команды:

```bash
sudo findmnt --verify
sudo mount -a
df -hT /mnt/data
```

Полученный результат:

```text
Success, no errors or warnings detected
```

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/data
```

Синтаксис `/etc/fstab` проверен без ошибок, а `sudo mount -a` успешно примонтировал раздел.

## 12. Перезагрузка и проверка автоматического монтирования

После выполнения `sudo reboot` проведена проверка:

```bash
df -hT /mnt/data
ls -la /mnt/data
```

Полученный результат:

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/data
```

```text
total 24
drwxr-xr-x 3 root root  4096 Dec  5 22:13 .
drwxr-xr-x 3 root root  4096 Dec  5 22:13 ..
-rw-r--r-- 1 root root     0 Dec  5 22:13 file1.txt
-rw-r--r-- 1 root root     0 Dec  5 22:13 file2.txt
-rw-r--r-- 1 root root     0 Dec  5 22:13 file3.txt
drwx------ 2 root root 16384 Dec  5 22:12 lost+found
```

Раздел `/dev/sdb1` примонтировался автоматически в `/mnt/data`, все тестовые файлы сохранились и доступны.