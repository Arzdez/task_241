# Дополнительный диск, раздел, файловая система и автомонтирование

## 1. Просмотр файла /etc/fstab

Для просмотра конфигурации файловых систем была выполнена команда:

```bash
cat /etc/fstab
```

Исходное содержимое:

```text
proc            /proc                   proc    nosuid,noexec,gid=proc 0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666    0 0
tmpfs           /tmp                    tmpfs   nosuid                 0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4    defaults1 1
```

Файл `/etc/fstab` содержит информацию о файловых системах, устройствах, точках монтирования и параметрах подключения. В нём также задаются параметры проверки файловых систем при загрузке.

## 2. Обнаружение дополнительных дисков

Для просмотра блочных устройств была выполнена команда:

```bash
lsblk
```

Результат:

```text
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk
sdc      8:32   0    1G  0 disk
sr0     11:0    1 1024M  0 rom
```

Был выбран дополнительный диск `/dev/sdb` размером 1 ГБ. Системный диск `/dev/sda` не изменялся.

Также была выполнена команда:

```bash
sudo fdisk -l
```

Она показала, что `/dev/sdb` - дополнительный диск QEMU размером 1 GiB без таблицы разделов.

## 3. Создание раздела

Для разметки диска была запущена команда:

```bash
sudo fdisk /dev/sdb
```

В интерактивном режиме были выполнены действия:

- `n` - создание нового раздела;
- `p` - выбор основного раздела;
- `1` - номер раздела;
- Enter - выбор начального сектора по умолчанию;
- Enter - использование оставшегося пространства диска;
- `w` - запись таблицы разделов.

В результате создан раздел `/dev/sdb1` размером 1023 МиБ.

Проверка:

```bash
lsblk
```

```text
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk
└─sdb1   8:17   0 1023M  0 part
sdc      8:32   0    1G  0 disk
sr0     11:0    1 1024M  0 rom
```

## 4. Создание файловой системы ext4

На созданном разделе была создана файловая система ext4:

```bash
sudo mkfs.ext4 /dev/sdb1
```

Результат:

```text
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261888 4k blocks and 65536 inodes
Filesystem UUID: 1e7f14fe-45d5-4151-a6b2-2a0042f9688e
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done
```

UUID созданной файловой системы:

`1e7f14fe-45d5-4151-a6b2-2a0042f9688e`

## 5. Создание точки монтирования и подключение диска

Был создан каталог для монтирования:

```bash
sudo mkdir /mnt/data_disk
```

Затем раздел был подключён:

```bash
sudo mount /dev/sdb1 /mnt/data_disk
```

Проверка:

```bash
findmnt /mnt/data_disk
```

Результат:

```text
TARGET         SOURCE    FSTYPE OPTIONS
/mnt/data_disk /dev/sdb1 ext4   rw,relatime
```

Раздел успешно смонтирован с файловой системой ext4.

## 6. Создание тестовых файлов

На дополнительном диске были созданы три файла:

```bash
sudo touch /mnt/data_disk/file1.txt /mnt/data_disk/file2.txt /mnt/data_disk/file3.txt
```

Проверка содержимого:

```bash
ls -l /mnt/data_disk
```

Результат:

```text
total 16
-rw-r--r-- 1 root root     0 Dec  6 13:41 file1.txt
-rw-r--r-- 1 root root     0 Dec  6 13:41 file2.txt
-rw-r--r-- 1 root root     0 Dec  6 13:41 file3.txt
drwx------ 2 root root 16384 Dec  6 13:40 lost+found
```

## 7. Отмонтирование файловой системы

Для отключения раздела была выполнена команда:

```bash
sudo umount /mnt/data_disk
```

После этого была проверена точка монтирования:

```bash
ls -la /mnt/data_disk
```

Результат:

```text
total 8
drwxr-xr-x 2 root root 4096 Dec  6 13:40 .
drwxr-xr-x 4 root root 4096 Dec  6 13:40 ..
```

После отмонтирования файлы перестали отображаться в каталоге. Они не были удалены, а остались на дополнительном диске. Каталог `/mnt/data_disk` снова отображал содержимое основной файловой системы.

## 8. Настройка автоматического монтирования

Перед изменением конфигурации была создана резервная копия:

```bash
sudo cp -a /etc/fstab /etc/fstab.bak
```

Для проверки исходной конфигурации использовалась команда:

```bash
sudo findmnt --verify --verbose
```

Результат проверки:

```text
Success, no errors or warnings detected
```

В файле `/etc/fstab` была исправлена запись корневой файловой системы и добавлена запись дополнительного раздела:

```text
proc            /proc                   proc    nosuid,noexec,gid=proc 0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666    0 0
tmpfs           /tmp                    tmpfs   nosuid                 0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab / ext4 defaults 0 1
UUID=1e7f14fe-45d5-4151-a6b2-2a0042f9688e /mnt/data_disk ext4 defaults,nofail 0 2
```

Новая запись использует UUID, поэтому для монтирования не требуется полагаться только на имя устройства `/dev/sdb1`.

Параметр `nofail` позволяет продолжить загрузку системы, даже если дополнительный диск недоступен.

## 9. Проверка конфигурации

Для проверки файла была выполнена команда:

```bash
sudo findmnt --verify --verbose
```

Результат:

```text
/proc
   [ ] target exists
   [ ] VFS options: nosuid,noexec
   [ ] FS options: gid=proc
   [ ] do not check proc source (pseudo/net)
   [ ] do not check proc FS type (pseudo/net)
/dev/pts
   [ ] target exists
   [ ] VFS options: nosuid,noexec
   [ ] FS options: gid=tty,mode=620,ptmxmode=0666
   [ ] do not check devpts source (pseudo/net)
   [ ] do not check devpts FS type (pseudo/net)
/tmp
   [ ] target exists
   [ ] VFS options: nosuid
   [ ] do not check tmpfs source (pseudo/net)
   [ ] do not check tmpfs FS type (pseudo/net)
/
   [ ] target exists
   [ ] UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab translated to /dev/sda1
   [ ] source /dev/sda1 exists
   [ ] FS type is ext4
/mnt/data_disk
   [ ] target exists
   [ ] userspace options: nofail
   [ ] UUID=1e7f14fe-45d5-4151-a6b2-2a0042f9688e translated to /dev/sdb1
   [ ] source /dev/sdb1 exists
   [ ] FS type is ext4
Success, no errors or warnings detected
```

Ошибок и предупреждений не обнаружено.

Для проверки автоматического монтирования без перезагрузки была выполнена команда:

```bash
sudo mount -a
```

Команда завершилась без ошибок.

Проверка:

```bash
findmnt /mnt/data_disk
```

```text
TARGET         SOURCE    FSTYPE OPTIONS
/mnt/data_disk /dev/sdb1 ext4   rw,relatime
```

Тестовые файлы сохранились после повторного монтирования.

## 10. Проверка автомонтирования после перезагрузки

Для проверки автоматического подключения файловой системы система была перезагружена:

```bash
sudo reboot
```

После перезагрузки SSH-подключение было восстановлено.

Выполнена команда:

```bash
findmnt /mnt/data_disk
```

Результат:

```text
TARGET         SOURCE    FSTYPE OPTIONS
/mnt/data_disk /dev/sdb1 ext4   rw,relatime
```

Раздел автоматически подключился после перезагрузки.

Последняя проверка содержимого:

```bash
ls -l /mnt/data_disk
```

Результат:

```text
total 16
-rw-r--r-- 1 root root     0 Dec  6 13:41 file1.txt
-rw-r--r-- 1 root root     0 Dec  6 13:41 file2.txt
-rw-r--r-- 1 root root     0 Dec  6 13:41 file3.txt
drwx------ 2 root root 16384 Dec  6 13:40 lost+found
```

Все три тестовых файла сохранились после перезагрузки системы.