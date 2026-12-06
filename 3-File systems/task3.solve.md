# Продолжаем

**Выполнил:** Глушков Ярослав Алексеевич

## 1. Содержимое /etc/fstab до изменений

```text
[student@student-12 ~]$ cat /etc/fstab
proc    /proc     proc    nosuid,noexec,gid=proc                               0 0
devpts  /dev/pts  devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666           0 0
tmpfs   /tmp      tmpfs   nosuid                                               0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab  /  ext4  defaults                    1 1
```

В `/etc/fstab` хранятся настройки монтирования файловых систем. Каждая запись задаёт источник, точку монтирования, тип файловой системы, параметры монтирования и два числовых поля для `dump` и порядка проверки `fsck`. До изменений в файле были записи для `/proc`, `/dev/pts`, `/tmp` и корня `/`. Корневая файловая система ext4 указана по UUID.

## 2. Дополнительный виртуальный диск

В учебной ВМ к началу работы уже были подключены два дополнительных диска по 1 ГиБ. Для задания использован один из них — `/dev/sdb`. Диск `/dev/sdc` использовался только при проверке сигнатур.

## 3. Определение диска и список блочных устройств

```text
[student@student-12 ~]$ lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,MOUNTPOINTS
NAME   PATH       SIZE TYPE FSTYPE MOUNTPOINTS
sda    /dev/sda    15G disk
└─sda1 /dev/sda1   15G part ext4   /
sdb    /dev/sdb     1G disk
sdc    /dev/sdc     1G disk
sr0    /dev/sr0  1024M rom
[student@student-12 ~]$ sudo wipefs -n /dev/sdb /dev/sdc
[student@student-12 ~]$
```

Система видит дополнительный диск как `/dev/sdb`. До разметки у него в выводе `lsblk` не было дочерних разделов. Команда `wipefs -n` завершилась без вывода: распознаваемых сигнатур таблиц разделов и файловых систем на проверяемых дисках не обнаружено.

## 4. Создание таблицы разделов и одного раздела

Для разметки запущена команда:

```text
[student@student-12 ~]$ sudo /sbin/fdisk /dev/sdb
```

В `fdisk` команда `g` создала таблицу GPT, а команда `n` — раздел № 1. Начальный и конечный секторы оставлены по умолчанию. Команда `p` показала таблицу перед записью, команда `w` сохранила изменения.

```text
[student@student-12 ~]$ sudo /sbin/fdisk -l /dev/sdb
Disk /dev/sdb: 1 GiB, 1073741824 bytes, 2097152 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: 9017B756-A530-48A4-9AB8-B5905C6D2848

Device     Start     End Sectors  Size Type
/dev/sdb1   2048 2095103 2093056 1022M Linux filesystem
```

На диске создан один раздел `/dev/sdb1` размером 1022 МиБ.

## 5. Создание файловой системы ext4

```text
[student@student-12 ~]$ sudo /sbin/mkfs.ext4 /dev/sdb1
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: 71854cc5-1f26-49d8-90e5-c3a7ccc8a85d
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done
```

Проверка типа и UUID файловой системы:

```text
[student@student-12 ~]$ sudo /sbin/blkid /dev/sdb1
/dev/sdb1: UUID="71854cc5-1f26-49d8-90e5-c3a7ccc8a85d" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="686d9846-4b51-4eed-9d8d-1bcf54cd246e"
```

## 6. Создание каталога и ручное монтирование

```text
[student@student-12 ~]$ sudo mkdir -p /mnt/task3 && sudo mount /dev/sdb1 /mnt/task3 && findmnt --mountpoint /mnt/task3
TARGET     SOURCE    FSTYPE OPTIONS
/mnt/task3 /dev/sdb1 ext4   rw,relatime
```

`findmnt` подтвердил, что `/dev/sdb1` смонтирован в `/mnt/task3` с типом `ext4` и доступом на запись (`rw`).

## 7. Создание тестовых файлов

```text
[student@student-12 ~]$ printf '%s\n' 'Тестовый файл для задания 3' | sudo tee /mnt/task3/notes.txt && sudo touch /mnt/task3/check.txt && ls -l /mnt/task3
Тестовый файл для задания 3
total 20
-rw-r--r-- 1 root root     0 Dec  6 11:00 check.txt
drwx------ 2 root root 16384 Dec  6 10:59 lost+found
-rw-r--r-- 1 root root    50 Dec  6 11:00 notes.txt
```

Созданы пустой файл `check.txt` и файл `notes.txt` с текстом. Каталог `lost+found` создан утилитой `mkfs.ext4`.

## 8. Размонтирование и проверка каталога

```text
[student@student-12 ~]$ sudo umount /mnt/task3 && ls -la /mnt/task3 && { findmnt --mountpoint /mnt/task3; echo "Код findmnt: $?"; }
total 8
drwxr-xr-x 2 root root 4096 Dec  6 11:00 .
drwxr-xr-x 3 root root 4096 Dec  6 11:00 ..
Код findmnt: 1
```

После размонтирования через `/mnt/task3` виден пустой каталог корневой файловой системы. `findmnt` не нашёл эту точку монтирования и вернул код `1`. Файлы остались на `/dev/sdb1` и снова стали видны после монтирования.

## 9. Настройка автомонтирования через /etc/fstab

Перед изменением сделана резервная копия файла. Затем добавлена запись для `/mnt/task3`.

```text
[student@student-12 ~]$ sudo cp -a /etc/fstab "/etc/fstab.task3.$(date +%Y%m%d-%H%M%S).bak"
[student@student-12 ~]$ printf '%s\n' 'UUID=71854cc5-1f26-49d8-90e5-c3a7ccc8a85d /mnt/task3 ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
UUID=71854cc5-1f26-49d8-90e5-c3a7ccc8a85d /mnt/task3 ext4 defaults,nofail 0 2
```

Опция `nofail` позволяет системе продолжить загрузку при недоступности этого дополнительного раздела. Последнее поле со значением `2` задаёт проверку файловой системы после корневой.

## 10. Использование UUID файловой системы

В запись внесён UUID `71854cc5-1f26-49d8-90e5-c3a7ccc8a85d` из поля `UUID` вывода `blkid`. Такой идентификатор позволяет найти файловую систему, даже если изменится имя устройства `/dev/sdb1`.

## 11. Проверка /etc/fstab до перезагрузки

Фрагмент вывода проверки для добавленной записи:

```text
[student@student-12 ~]$ sudo findmnt --verify --verbose
/mnt/task3
   [ ] target exists
   [ ] userspace options: nofail
   [ ] UUID=71854cc5-1f26-49d8-90e5-c3a7ccc8a85d translated to /dev/sdb1
   [ ] source /dev/sdb1 exists
   [ ] FS type is ext4
Success, no errors or warnings detected
```

Дополнительно выполнено монтирование по точке монтирования. Команда `mount` получила источник и параметры из `/etc/fstab`.

```text
[student@student-12 ~]$ sudo mount /mnt/task3 && findmnt --mountpoint /mnt/task3 && ls -l /mnt/task3
TARGET     SOURCE    FSTYPE OPTIONS
/mnt/task3 /dev/sdb1 ext4   rw,relatime
total 20
-rw-r--r-- 1 root root     0 Dec  6 11:00 check.txt
drwx------ 2 root root 16384 Dec  6 10:59 lost+found
-rw-r--r-- 1 root root    50 Dec  6 11:00 notes.txt
```

## 12. Перезагрузка и проверка автомонтирования

До перезагрузки:

```text
[student@student-12 ~]$ cat /proc/sys/kernel/random/boot_id
a0224931-d474-4789-b97b-a69091a76391
[student@student-12 ~]$ sudo reboot
```

После повторного подключения по SSH:

```text
[student@student-12 ~]$ cat /proc/sys/kernel/random/boot_id && findmnt --mountpoint /mnt/task3 && ls -l /mnt/task3
5a212967-fd64-4d58-bb47-66a87bd92b04
TARGET     SOURCE    FSTYPE OPTIONS
/mnt/task3 /dev/sdb1 ext4   rw,relatime
total 20
-rw-r--r-- 1 root root     0 Dec  6 11:00 check.txt
drwx------ 2 root root 16384 Dec  6 10:59 lost+found
-rw-r--r-- 1 root root    50 Dec  6 11:00 notes.txt
```

Идентификатор загрузки изменился, что подтверждает перезагрузку. Сразу после входа `findmnt` показал `/dev/sdb1` в `/mnt/task3`. Оба тестовых файла были доступны без ручного монтирования после загрузки.
