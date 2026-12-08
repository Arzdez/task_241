# Продолжаем

## 1. Содержимое `/etc/fstab` и его назначение

Использованная команда (вывод `/etc/fstab` до внесения изменений):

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

**Что хранится в `/etc/fstab`:** в этом конфигурационном файле хранится таблица статических правил монтирования файловых систем, которые автоматически подключаются при загрузке ОС или при вызове команды `mount -a`. Каждая строка содержит 6 полей:
1. **Устройство / идентификатор** (`UUID=...`, `LABEL=...`, путь к устройству или имя виртуальной ФС);
2. **Точка монтирования** (каталог в дереве каталогов, например `/` или `/mnt/disk_sdb`);
3. **Тип файловой системы** (`ext4`, `tmpfs`, `proc`, `xfs` и т.д.);
4. **Опции монтирования** (`defaults`, `nosuid`, `noexec`, `ro` и др.);
5. **Флаг резервного копирования (`dump`)** (`0` — не делать дамп, `1` — учитывать при резервном копировании);
6. **Порядок проверки целостности (`fsck`) при загрузке** (`0` — не проверять, `1` — корневая ФС первой очереди, `2` — остальные дисковые ФС).

## 2. Добавление виртуального диска в виртуальную машину

В конфигурацию виртуальной машины подключены дополнительные виртуальные блочные устройства (диски QEMU HARDDISK объёмом `1 GiB`).

## 3. Определение нового диска в системе и список блочных устройств

Использованная команда:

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

Краткое пояснение результата: система распознала новый неразмеченный диск размером `1G` как блочное устройство **`/dev/sdb`**.

## 4. Создание таблицы разделов и одного раздела на новом диске

Использованная команда (создание таблицы разделов DOS/MBR и основного раздела `/dev/sdb1` на весь объём диска с последующей проверкой через `fdisk -l`):

```bash
printf 'o\nn\np\n1\n\n\nw\n' | sudo fdisk /dev/sdb && sudo fdisk -l /dev/sdb
```

Полученный результат:

```text
Device does not contain a recognized partition table.
Created a new DOS (MBR) disklabel with disk identifier 0x725b7b7d.

Command (m for help): Created a new DOS (MBR) disklabel with disk identifier 0x12742d15.
...
Created a new partition 1 of type 'Linux' and of size 1023 MiB.

Command (m for help): The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.

Disk /dev/sdb: 1 GiB, 1073741824 bytes, 2097152 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x12742d15

Device     Boot Start     End Sectors  Size Id Type
/dev/sdb1        2048 2097151 2095104 1023M 83 Linux
```

## 5. Создание файловой системы `ext4` на разделе

Использованная команда:

```bash
sudo mkfs.ext4 -F /dev/sdb1
```

Полученный результат:

```text
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261888 4k blocks and 65536 inodes
Filesystem UUID: 6f69c249-328f-4b13-875b-316e9dfa8491
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done
```

## 6. Создание каталога в `/mnt` и ручное монтирование файловой системы

Использованная команда:

```bash
sudo mkdir -p /mnt/disk_sdb && sudo mount /dev/sdb1 /mnt/disk_sdb && df -hT /mnt/disk_sdb
```

Полученный результат:

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  989M  276K  921M   1% /mnt/disk_sdb
```

Краткое пояснение результата: создан каталог `/mnt/disk_sdb`, раздел `/dev/sdb1` примонтирован в него, что подтверждено выводом `df -hT`.

## 7. Создание тестовых файлов на примонтированном диске

Использованная команда:

```bash
sudo touch /mnt/disk_sdb/file1.txt /mnt/disk_sdb/file2.txt /mnt/disk_sdb/file3.txt && ls -la /mnt/disk_sdb
```

Полученный результат:

```text
total 24
drwxr-xr-x 3 root root  4096 Dec  8 12:17 .
drwxr-xr-x 3 root root  4096 Dec  8 12:17 ..
-rw-r--r-- 1 root root     0 Dec  8 12:17 file1.txt
-rw-r--r-- 1 root root     0 Dec  8 12:17 file2.txt
-rw-r--r-- 1 root root     0 Dec  8 12:17 file3.txt
drwx------ 2 root root 16384 Dec  8 12:16 lost+found
```

## 8. Размонтирование диска и проверка содержимого каталога монтирования

Использованная команда:

```bash
sudo umount /mnt/disk_sdb && ls -la /mnt/disk_sdb
```

Полученный результат:

```text
total 8
drwxr-xr-x 2 root root 4096 Dec  8 12:17 .
drwxr-xr-x 3 root root 4096 Dec  8 12:17 ..
```

**Объяснение результата:** после выполнения `umount` файлы `file1.txt`, `file2.txt` и `file3.txt` перестали отображаться в `/mnt/disk_sdb`. Это происходит потому, что сами файлы физически записаны на файловой системе раздела `/dev/sdb1`, а каталог `/mnt/disk_sdb` на корневом разделе `/` является лишь точкой входа (шлюзом). После отключения диска `/mnt/disk_sdb` снова отображает своё собственное пустое содержимое на корневой файловой системе.

## 9–10. Настройка автоматического монтирования через `/etc/fstab` с использованием UUID

Узнаём `UUID` файловой системы на `/dev/sdb1`:

```bash
lsblk -f /dev/sdb
```

Результат:

```text
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb
└─sdb1 ext4   1.0         6f69c249-328f-4b13-875b-316e9dfa8491
```

Добавляем запись в `/etc/fstab` по `UUID` (использование `UUID` вместо имени устройства `/dev/sdb1` защищает от сбоев при изменении порядка подключения дисков в системе):

```bash
echo 'UUID=6f69c249-328f-4b13-875b-316e9dfa8491 /mnt/disk_sdb ext4 defaults 0 2' | sudo tee -a /etc/fstab
```

Добавленная строка из `/etc/fstab`:

```text
UUID=6f69c249-328f-4b13-875b-316e9dfa8491 /mnt/disk_sdb ext4 defaults 0 2
```

## 11. Проверка корректности `/etc/fstab` до перезагрузки

Использованная команда:

```bash
sudo mount -a && findmnt /mnt/disk_sdb
```

Полученный результат:

```text
TARGET        SOURCE    FSTYPE OPTIONS
/mnt/disk_sdb /dev/sdb1 ext4   rw,relatime
```

Краткое пояснение результата: команда `sudo mount -a` прочитала `/etc/fstab` и без ошибок примонтировала все указанные в нём файловые системы, а `findmnt` подтвердила успешное подключение `/dev/sdb1` в `/mnt/disk_sdb`.

## 12. Перезагрузка системы и проверка автоматического монтирования

После перезагрузки (`sudo reboot`) выполнена проверка точки монтирования и наличия файлов:

```bash
df -hT /mnt/disk_sdb && ls -la /mnt/disk_sdb
```

Полученный результат:

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda1      ext4  989M  276K  921M   1% /mnt/disk_sdb
total 24
drwxr-xr-x 3 root root  4096 Dec  8 12:17 .
drwxr-xr-x 3 root root  4096 Dec  8 12:17 ..
-rw-r--r-- 1 root root     0 Dec  8 12:17 file1.txt
-rw-r--r-- 1 root root     0 Dec  8 12:17 file2.txt
-rw-r--r-- 1 root root     0 Dec  8 12:17 file3.txt
drwx------ 2 root root 16384 Dec  8 12:16 lost+found
```

Краткое пояснение результата: после перезагрузки системы виртуальный диск сменил имя устройства ядра с `/dev/sdb1` на `/dev/sda1`, однако благодаря привязке по неизменному `UUID` (`6f69c249-328f-4b13-875b-316e9dfa8491`) в `/etc/fstab` файловая система `ext4` была безошибочно и автоматически примонтирована в `/mnt/disk_sdb`, а все созданные файлы сохранились на месте.

## Критерий приёмки

- **Вывод `/etc/fstab` до изменений:** приведён в пункте 1.
- **Вывод списка блочных устройств после добавления диска:** приведён (`lsblk`, диск `sdb` размером `1G`, пункт 3).
- **Информация о созданной таблице разделов и разделе:** приведена (`fdisk -l /dev/sdb`, раздел `/dev/sdb1` типа `83 Linux` размером `1023M`, пункт 4).
- **Команда создания `ext4`:** приведена (`sudo mkfs.ext4 -F /dev/sdb1`, пункт 5).
- **Команда ручного монтирования и вывод подтверждения:** приведены (`sudo mount /dev/sdb1 /mnt/disk_sdb` и `df -hT /mnt/disk_sdb`, пункт 6).
- **Список тестовых файлов на примонтированном диске:** приведён (`file1.txt`, `file2.txt`, `file3.txt`, пункт 7).
- **Результат проверки после размонтирования:** приведён пустой каталог `/mnt/disk_sdb` после `umount` с объяснением (пункт 8).
- **UUID созданной файловой системы:** `6f69c249-328f-4b13-875b-316e9dfa8491` (пункты 5, 9–10).
- **Добавленная строка из `/etc/fstab`:** `UUID=6f69c249-328f-4b13-875b-316e9dfa8491 /mnt/disk_sdb ext4 defaults 0 2` (пункт 10).
