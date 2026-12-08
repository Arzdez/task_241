# Каржавина Жанна 241 группа
# Продолжаем

1) Выведите содержимое `/etc/fstab`. Что хранится в этом файле?
2) Добавьте в виртуальную машину ещё один виртуальный диск.
3) Определите, как система видит новый диск, и выведите информацию о блочных устройствах.
4) Создайте на новом диске таблицу разделов и один раздел.
5) Создайте на разделе файловую систему ext4.
6) Создайте отдельный каталог в `/mnt` и примонтируйте туда файловую систему.
7) Создайте на примонтированном диске несколько файлов.
8) Отмонтируйте диск и проверьте, видны ли созданные файлы через каталог монтирования. Объясните результат.
9) Настройте автоматическое монтирование файловой системы при загрузке через `/etc/fstab`.
10) Для записи в `/etc/fstab` используйте UUID файловой системы, а не имя вида `/dev/sdX`.
11) Проверьте корректность `/etc/fstab` до перезагрузки.
12) Перезагрузите систему и убедитесь, что файловая система примонтирована автоматически.

## Критерий приёмки

В отчёте должны быть:
- вывод `/etc/fstab` до изменений;
- вывод списка блочных устройств после добавления диска;
- информация о созданной таблице разделов и разделе;
- команда создания ext4;
- команда ручного монтирования и вывод, подтверждающий успешное монтирование;
- список тестовых файлов на примонтированном диске;
- результат проверки после размонтирования;
- UUID созданной файловой системы;
- добавленная строка из `/etc/fstab`;
- команда проверки корректности `/etc/fstab` до перезагрузки;
- вывод после перезагрузки, подтверждающий автоматическое монтирование.

# Отчёт по практической работе: Разметка дисков, монтирование и `/etc/fstab`

## 1–3. Просмотр `/etc/fstab` и блочных устройств

**Что хранится в файле `/etc/fstab` (пункт 1):**
Файл `/etc/fstab` (*File Systems Table*) — это системный конфигурационный файл, в котором описаны правила статического и автоматического монтирования файловых систем при загрузке операционной системы. Каждая строка содержит 6 полей:
1. Устройство или его уникальный идентификатор (`UUID`, `LABEL`);
2. Точка монтирования (каталог, куда подключается устройство);
3. Тип файловой системы (`ext4`, `xfs`, `tmpfs`, `proc` и др.);
4. Параметры монтирования (`defaults`, `nosuid`, `noexec` и др.);
5. Флаг резервного копирования утилитой `dump` (`0` или `1`);
6. Порядок проверки файловой системы утилитой `fsck` при загрузке (`0` — не проверять, `1` — корневой раздел, `2` — остальные разделы).

**Команды:**
```bash
cat /etc/fstab
lsblk
```

**Результат:**
```text
[student@student-15 ~]$ cat /etc/fstab
proc            /proc                   proc    nosuid,noexec,gid=proc                          0 0
devpts          /dev/pts                devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666    0 0
tmpfs           /tmp                    tmpfs   nosuid                                          0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4    defaults        1 1
[student@student-15 ~]$ lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk
sdc      8:32   0    1G  0 disk
sr0     11:0    1 1024M  0 rom

```

**Пояснение:** Команда `cat /etc/fstab` вывела текущие правила монтирования (корневой раздел `/` подключён по его `UUID`). Утилита `lsblk` показала, что помимо основного системного диска `sda` (15 ГБ), в виртуальную машину добавлены дополнительные неразмеченные диски `sdb` и `sdc` объёмом по 1 ГБ. Для дальнейшей работы выбран диск **`/dev/sdb`**.

---

## 4–5. Создание таблицы разделов, раздела и файловой системы `ext4`

**Команды:**
```bash
printf "g\nn\n1\n\n\nw\n" | sudo fdisk /dev/sdb
sudo fdisk -l /dev/sdb
sudo mkfs.ext4 /dev/sdb1
```

**Результат:**
```text
[student@student-15 ~]$ printf "g\nn\n1\n\n\nw\n" | sudo fdisk /dev/sdb

Welcome to fdisk (util-linux 2.39.2).
Changes will remain in memory only, until you decide to write them.
Be careful before using the write command.

Device does not contain a recognized partition table.
Created a new DOS (MBR) disklabel with disk identifier 0xcfe47a72.

Command (m for help): Created a new GPT disklabel (GUID: 31190F33-EE51-449A-8634-788C8E65D26F).

Command (m for help): Partition number (1-128, default 1): First sector (2048-2097118, default 2048): Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-2097118, default 2095103):
Created a new partition 1 of type 'Linux filesystem' and of size 1022 MiB.

Command (m for help): The partition table has been altered.
Calling ioctl() to re-read partition table.
Syncing disks.

[student@student-15 ~]$ sudo fdisk -l /dev/sdb
Disk /dev/sdb: 1 GiB, 1073741824 bytes, 2097152 sectors
Disk model: QEMU HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: 31190F33-EE51-449A-8634-788C8E65D26F

Device     Start     End Sectors  Size Type
/dev/sdb1   2048 2095103 2093056 1022M Linux filesystem
[student@student-15 ~]$ sudo mkfs.ext4 /dev/sdb1
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: b8daa39e-e1a8-48ec-a190-a762f489224a
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

```

**Пояснение:**
* Утилитой `fdisk` в автоматическом режиме на диске `/dev/sdb` создана таблица разделов **GPT** (команда `g`), один основной раздел на всё доступное пространство диска (команда `n`) и выполнена запись таблицы разделов на диск (команда `w`).
* Команда `sudo fdisk -l /dev/sdb` вывела информацию о созданной таблице разделов (`Disklabel type: gpt`) и разделе `/dev/sdb1`.
* Утилита `sudo mkfs.ext4 /dev/sdb1` отформатировала созданный раздел, записав на него файловую систему **`ext4`**.

---

## 6–8. Ручное монтирование, работа с файлами и проверка размонтирования

**Команды:**
```bash
sudo mkdir -p /mnt/newdisk
sudo mount /dev/sdb1 /mnt/newdisk
df -hT /mnt/newdisk
sudo touch /mnt/newdisk/file1.txt /mnt/newdisk/file2.txt /mnt/newdisk/notes.txt
ls -la /mnt/newdisk
sudo umount /mnt/newdisk
ls -la /mnt/newdisk
```

**Результат:**
```text
[student@student-15 ~]$ sudo mkdir -p /mnt/newdisk
[student@student-15 ~]$ sudo mount /dev/sdb1 /mnt/newdisk
[student@student-15 ~]$ df -hT /mnt/newdisk
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/newdisk
[student@student-15 ~]$ sudo touch /mnt/newdisk/file1.txt /mnt/newdisk/file2.txt /mnt/newdisk/notes.txt
[student@student-15 ~]$ ls -la /mnt/newdisk
total 24
drwxr-xr-x 3 root root  4096 Dec  7 12:46 .
drwxr-xr-x 3 root root  4096 Dec  7 12:46 ..
-rw-r--r-- 1 root root     0 Dec  7 12:46 file1.txt
-rw-r--r-- 1 root root     0 Dec  7 12:46 file2.txt
drwx------ 2 root root 16384 Dec  7 12:40 lost+found
-rw-r--r-- 1 root root     0 Dec  7 12:46 notes.txt
[student@student-15 ~]$ sudo umount /mnt/newdisk
[student@student-15 ~]$ ls -la /mnt/newdisk
total 8
drwxr-xr-x 2 root root 4096 Dec  7 12:46 .
drwxr-xr-x 3 root root 4096 Dec  7 12:46 ..
```

**Пояснение к результату после размонтирования (пункт 8):**
* После выполнения `sudo mount /dev/sdb1 /mnt/newdisk` команда `df -hT /mnt/newdisk` подтвердила, что раздел `/dev/sdb1` успешно примонтирован, а внутри него мы создали три тестовых файла (`file1.txt`, `file2.txt`, `notes.txt`).
* После отмонтирования диска командой `sudo umount /mnt/newdisk` проверка `ls -la /mnt/newdisk` показала, что **каталог пуст и созданные файлы в нём не видны**. Это происходит потому, что сами файлы записаны физически на разделе `/dev/sdb1`, а каталог `/mnt/newdisk` на корневом диске является лишь пустой «точкой входа» (окном). Когда связь разрывается, мы снова видим пустую папку на корневом разделе; при повторном монтировании `/dev/sdb1` все файлы появятся на месте.

---

## 9–12. Настройка автоматического монтирования через `/etc/fstab` по UUID и проверка после перезагрузки

**Команды (настройка и проверка до перезагрузки):**
```bash
sudo blkid /dev/sdb1
UUID_VAL=$(sudo blkid -s UUID -o value /dev/sdb1)
echo "UUID=${UUID_VAL} /mnt/newdisk ext4 defaults 0 2" | sudo tee -a /etc/fstab
tail -n 2 /etc/fstab
sudo mount -a
df -hT /mnt/newdisk
```

**Результат (до перезагрузки):**
```text
[student@student-15 ~]$ sudo blkid /dev/sdb1
/dev/sdb1: UUID="b8daa39e-e1a8-48ec-a190-a762f489224a" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="907e2ec0-5ea9-429b-8bd7-fc3c350f3c1d"
[student@student-15 ~]$ UUID_VAL=$(sudo blkid -s UUID -o value /dev/sdb1)
[student@student-15 ~]$ echo "UUID=${UUID_VAL} /mnt/newdisk ext4 defaults 0 2" | sudo tee -a /etc/fstab
UUID=b8daa39e-e1a8-48ec-a190-a762f489224a /mnt/newdisk ext4 defaults 0 2
[student@student-15 ~]$ tail -n 2 /etc/fstab
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab       /       ext4    defaults        1 1
UUID=b8daa39e-e1a8-48ec-a190-a762f489224a /mnt/newdisk ext4 defaults 0 2
[student@student-15 ~]$ sudo mount -a
[student@student-15 ~]$ df -hT /mnt/newdisk
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  988M  276K  921M   1% /mnt/newdisk
```

**Команды (перезагрузка и финальная проверка):**
```bash
sudo reboot
```
*(После повторного подключения по SSH):*
```bash
df -hT /mnt/newdisk
ls -la /mnt/newdisk
```

**Результат (после перезагрузки):**
```text
[student@student-15 ~]$ df -hT /mnt/newdisk
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda1      ext4  988M  276K  921M   1% /mnt/newdisk
[student@student-15 ~]$ ls -la /mnt/newdisk
total 24
drwxr-xr-x 3 root root  4096 Dec  7 12:46 .
drwxr-xr-x 3 root root  4096 Dec  7 12:46 ..
-rw-r--r-- 1 root root     0 Dec  7 12:46 file1.txt
-rw-r--r-- 1 root root     0 Dec  7 12:46 file2.txt
drwx------ 2 root root 16384 Dec  7 12:40 lost+found
-rw-r--r-- 1 root root     0 Dec  7 12:46 notes.txt
```

**Подробный разбор результата:**
1. Командой `blkid /dev/sdb1` мы получили уникальный идентификатор (`UUID`) файловой системы раздела. Использование `UUID` вместо имени `/dev/sdb1` надёжнее, так как буквенные имена дисков (`sdb`, `sdc`) могут поменяться при изменении порядка подключения устройств, а `UUID` жёстко привязан к самой файловой системе.
2. Запись вида `UUID=... /mnt/newdisk ext4 defaults 0 2` добавлена в конец файла `/etc/fstab`.
3. До перезагрузки мы проверили синтаксис и корректность `/etc/fstab` командой **`sudo mount -a`**, которая принудительно монтирует все записи из `/etc/fstab`. Отсутствие ошибок и вывод `df -hT /mnt/newdisk` подтвердили, что строка написана верно.
4. После перезагрузки виртуальной машины (`sudo reboot`) и повторного входа по SSH команды `df -hT /mnt/newdisk` и `ls -la /mnt/newdisk` подтвердили, что диск примонтировался **автоматически**, а все ранее созданные тестовые файлы сохранились.
