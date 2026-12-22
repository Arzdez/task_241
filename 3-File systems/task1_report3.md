# Брандт Егор, 241 группа

# Файловые системы

1. Перечислить известные файловые системы.
2. Объяснить классификацию файловых систем и их основные отличия.
3. Назвать файловые системы, которые обычно используют в Linux.
4. Показать, как создать файловую систему на блочном устройстве.
5. Объяснить монтирование и показать подключение файловой системы.
6. Описать procfs, sysfs, tmpfs и CIFS. Найти их точки монтирования, если они используются.
7. Получить сведения о процессоре и памяти из виртуальной файловой системы.
8. Двумя способами вывести текущие точки монтирования.

## Критерии приёмки

- Перечень рассмотренных файловых систем.
- Точки монтирования procfs, sysfs, tmpfs и CIFS, если он используется.
- Вывод о процессоре и памяти из /proc.
- Два способа получения списка точек монтирования.
- Пример определения типа файловой системы для выбранной точки монтирования.
- Пояснение различий между дисковой файловой системой, /proc и /sys.

# Отчёт по практической работе «Файловые системы»

## 1. Какие файловые системы бывают

**Пояснение**

К знакомым мне файловым системам относятся ext4, XFS, Btrfs, FAT32, exFAT, NTFS, ISO 9660, NFS, CIFS, procfs, sysfs и tmpfs.

## 2. Чем отличаются файловые системы

**Пояснение**

- **Дисковые** хранят файлы и служебные данные на носителе. Примеры: ext4, XFS, Btrfs, FAT32, exFAT и NTFS. У ext4 есть журнал, Btrfs поддерживает снимки.
- **Для оптических носителей** применяют ISO 9660. Этот тип часто встречается в образах дисков.
- **Сетевые** дают доступ к файлам другого компьютера. Примеры: NFS и CIFS.
- **Виртуальные и временные** дают доступ к данным ядра или к временным файлам. К ним относятся procfs, sysfs и tmpfs.

## 3. Какие файловые системы доступны в Linux

**Команды**

```bash
cat /proc/filesystems
```

**Результат**

```text
[student@student-08 ~]$ cat /proc/filesystems
nodev	sysfs
nodev	tmpfs
nodev	bdev
nodev	proc
nodev	cgroup
nodev	cgroup2
nodev	devtmpfs
nodev	configfs
nodev	debugfs
nodev	tracefs
nodev	securityfs
nodev	sockfs
nodev	bpf
nodev	pipefs
nodev	ramfs
nodev	hugetlbfs
nodev	devpts
	ext3
	ext4
	squashfs
nodev	mqueue
nodev	pstore
nodev	autofs
	fuseblk
nodev	fuse
nodev	fusectl
```

**Пояснение**

Для локальных разделов в Linux часто используют ext4, XFS и Btrfs. На моём сервере в списке зарегистрированных типов есть ext3, ext4, squashfs и виртуальные файловые системы. Пометка nodev означает, что для монтирования этого типа не требуется блочное устройство.

## 4. Создание ext4

### Что уже есть на сервере

**Команды**

```bash
lsblk -f
```

**Результат**

```text
[student@student-08 ~]$ lsblk -f
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda
└─sda1 ext4   1.0         93c203a1-7a96-4cd1-a5f8-ed900f7b23ab   13,2G     7% /
sdb
sdc
sr0
```

**Пояснение**

Корневой раздел /dev/sda1 использует ext4. Для опыта я выбрал отдельный файл образа.

### Как был создан образ

**Команды**

```bash
truncate -s 64M /tmp/lab_disk_fs08.img
ls -lh /tmp/lab_disk_fs08.img
sudo /sbin/mkfs.ext4 -F /tmp/lab_disk_fs08.img
sudo /sbin/blkid /tmp/lab_disk_fs08.img
```

**Результат**

```text
[student@student-08 ~]$ truncate -s 64M /tmp/lab_disk_fs08.img
[student@student-08 ~]$ ls -lh /tmp/lab_disk_fs08.img
-rw-r--r-- 1 student student 64M дек 10 14:45 /tmp/lab_disk_fs08.img
[student@student-08 ~]$ sudo /sbin/mkfs.ext4 -F /tmp/lab_disk_fs08.img
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 65536 1k blocks and 16384 inodes
Filesystem UUID: 72325d29-33bc-4aa7-9978-ebe04db9d85c
Superblock backups stored on blocks:
	8193, 24577, 40961, 57345

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

[student@student-08 ~]$ sudo /sbin/blkid /tmp/lab_disk_fs08.img
/tmp/lab_disk_fs08.img: UUID="72325d29-33bc-4aa7-9978-ebe04db9d85c" BLOCK_SIZE="1024" TYPE="ext4"
```

**Пояснение**

truncate создала образ размером 64 МиБ. mkfs.ext4 записала в него файловую систему с журналом. blkid подтвердила тип ext4, размер блока 1024 байта и тот же UUID, который показала mkfs.ext4.

## 5. Монтирование и проверка записи

### Подключение образа

**Команды**

```bash
sudo mkdir -p /mnt/lab_mount
sudo mount -o loop /tmp/lab_disk_fs08.img /mnt/lab_mount
findmnt /mnt/lab_mount
df -hT /mnt/lab_mount
```

**Результат**

```text
[student@student-08 ~]$ sudo mkdir -p /mnt/lab_mount
[student@student-08 ~]$ sudo mount -o loop /tmp/lab_disk_fs08.img /mnt/lab_mount
[student@student-08 ~]$ findmnt /mnt/lab_mount
TARGET         SOURCE     FSTYPE OPTIONS
/mnt/lab_mount /dev/loop0 ext4   rw,relatime
[student@student-08 ~]$ df -hT /mnt/lab_mount
Файловая система Тип  Размер Использовано  Дост Использовано% Cмонтировано в
/dev/loop0       ext4    55M          46K   51M            1% /mnt/lab_mount
```

**Пояснение**

Монтирование подключает файловую систему к каталогу. Здесь образ подключился через /dev/loop0 к /mnt/lab_mount. findmnt показала ext4 в режиме чтения и записи, а df показала доступное место. Размер файловой системы в df и размер самого образа измеряют разные вещи.

### Запись файла

**Команды**

```bash
echo "hello" | sudo tee /mnt/lab_mount/note.txt
ls -l /mnt/lab_mount
```

**Результат**

```text
[student@student-08 ~]$ echo "hello" | sudo tee /mnt/lab_mount/note.txt
hello
[student@student-08 ~]$ ls -l /mnt/lab_mount
итого 13
drwx------ 2 root root 12288 дек 10 14:45 lost+found
-rw-r--r-- 1 root root     6 дек 10 14:46 note.txt
```

**Пояснение**

Команда tee записала строку hello в note.txt и показала её в терминале. В выводе ls размер файла равен 6 байтам с учётом перевода строки.

### Проверка после повторного подключения

**Команды**

```bash
sudo umount /mnt/lab_mount
findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
ls -l /mnt/lab_mount
sudo mount -o loop /tmp/lab_disk_fs08.img /mnt/lab_mount
ls -l /mnt/lab_mount
sudo umount /mnt/lab_mount
```

**Результат**

```text
[student@student-08 ~]$ sudo umount /mnt/lab_mount
[student@student-08 ~]$ findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
код возврата findmnt: 1
[student@student-08 ~]$ ls -l /mnt/lab_mount
итого 0
[student@student-08 ~]$ sudo mount -o loop /tmp/lab_disk_fs08.img /mnt/lab_mount
[student@student-08 ~]$ ls -l /mnt/lab_mount
итого 13
drwx------ 2 root root 12288 дек 10 14:45 lost+found
-rw-r--r-- 1 root root     6 дек 10 14:46 note.txt
[student@student-08 ~]$ sudo umount /mnt/lab_mount
```

**Пояснение**

После umount команда findmnt вернула 1, а каталог оказался пуст. После повторного mount файл note.txt снова появился. Он сохранился в образе. В конце я снова выполнил umount.

## 6. procfs, sysfs, tmpfs и CIFS

**Команды**

```bash
findmnt -t proc,sysfs,tmpfs,cifs
```

**Результат**

```text
[student@student-08 ~]$ findmnt -t proc,sysfs,tmpfs,cifs
TARGET                      SOURCE FSTYPE OPTIONS
/proc                       proc   proc   rw,nosuid,noexec,relatime,gid=19
/dev/shm                    tmpfs  tmpfs  rw,nosuid,nodev,inode64
/run                        runfs  tmpfs  rw,relatime,mode=755,inode64
├─/run/user/1000            tmpfs  tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,
├─/run/credentials/systemd-journald.service
│                           tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k
├─/run/credentials/systemd-resolved.service
│                           tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k
├─/run/credentials/systemd-networkd.service
│                           tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k
└─/run/credentials/getty@tty1.service
                            tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k
/sys                        sysfs  sysfs  rw,nosuid,nodev,noexec,relatime
/tmp                        tmpfs  tmpfs  rw,nosuid,relatime,inode64
```

**Пояснение**

- В /proc смонтирована procfs. Через неё можно получить сведения о процессах и ядре.
- В /sys смонтирована sysfs. Она показывает устройства, драйверы и другие объекты ядра.
- tmpfs используется, например, для /dev/shm, /run и /tmp. В ней хранятся временные файлы в памяти, а при наличии подкачки она может использовать и swap.
- CIFS используется для доступа к сетевым папкам по SMB. На этом сервере я отдельно проверил, есть ли такие монтирования.

### Проверка CIFS

**Команды**

```bash
findmnt -t cifs; echo "код возврата findmnt -t cifs: $?"
grep cifs /proc/mounts; echo "код возврата grep: $?"
```

**Результат**

```text
[student@student-08 ~]$ findmnt -t cifs; echo "код возврата findmnt -t cifs: $?"
код возврата findmnt -t cifs: 0
[student@student-08 ~]$ grep cifs /proc/mounts; echo "код возврата grep: $?"
код возврата grep: 1
```

**Пояснение**

findmnt не показала ни одной точки CIFS, хотя вернула код 0. grep тоже не вывела строк и вернула код 1. В этом сеансе CIFS не был смонтирован.

## 7. Информация о процессоре и памяти

### Процессор

**Команды**

```bash
head -n 15 /proc/cpuinfo
grep -c '^processor' /proc/cpuinfo
```

**Результат**

```text
[student@student-08 ~]$ head -n 15 /proc/cpuinfo
processor	: 0
vendor_id	: GenuineIntel
cpu family	: 6
model		: 44
model name	: Intel(R) Xeon(R) CPU           X5675  @ 3.07GHz
stepping	: 2
microcode	: 0x1f
cpu MHz		: 3066.774
cache size	: 16384 KB
physical id	: 0
siblings	: 1
core id		: 0
cpu cores	: 1
apicid		: 0
initial apicid	: 0
[student@student-08 ~]$ grep -c '^processor' /proc/cpuinfo
1
```

**Пояснение**

В /proc/cpuinfo указан Intel Xeon X5675. По числу строк processor видно, что в этом сеансе Linux видит один логический процессор.

### Память

**Команды**

```bash
head -n 10 /proc/meminfo
grep -E 'MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree' /proc/meminfo
```

**Результат**

```text
[student@student-08 ~]$ head -n 10 /proc/meminfo
MemTotal:        1502576 kB
MemFree:         1263912 kB
MemAvailable:    1283392 kB
Buffers:           31544 kB
Cached:           112776 kB
SwapCached:            0 kB
Active:            86964 kB
Inactive:          80480 kB
Active(anon):        792 kB
Inactive(anon):    23268 kB
[student@student-08 ~]$ grep -E 'MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree' /proc/meminfo
MemTotal:        1502576 kB
MemFree:         1263912 kB
MemAvailable:    1283392 kB
SwapTotal:             0 kB
SwapFree:              0 kB
```

**Пояснение**

MemTotal показывает 1 502 576 кБ, а MemAvailable показывает 1 283 392 кБ. SwapTotal и SwapFree равны нулю, подкачка в этом выводе отсутствует.

## 8. Точки монтирования и проверка типа

### Список через findmnt

**Команды**

```bash
findmnt
```

**Результат**

```text
[student@student-08 ~]$ findmnt
TARGET                      SOURCE  FSTYPE OPTIONS
/                           /dev/sda1
                                    ext4   rw,relatime
├─/proc                     proc    proc   rw,nosuid,noexec,relatime,gid=19
│ └─/proc/sys/fs/binfmt_misc
│                           systemd-1
│                                   autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxprot
├─/dev                      udevfs  devtmp rw,relatime,size=5120k,nr_inodes=184459,mode=755,inod
│ ├─/dev/shm                tmpfs   tmpfs  rw,nosuid,nodev,inode64
│ ├─/dev/pts                devpts  devpts rw,nosuid,noexec,relatime,gid=5,mode=620,ptmxmode=666
│ ├─/dev/mqueue             mqueue  mqueue rw,nosuid,nodev,noexec,relatime
│ └─/dev/hugepages          hugetlbfs
│                                   hugetl rw,nosuid,nodev,relatime,pagesize=2M
├─/run                      runfs   tmpfs  rw,relatime,mode=755,inode64
│ ├─/run/user/1000          tmpfs   tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564
│ ├─/run/credentials/systemd-journald.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024
│ ├─/run/credentials/systemd-resolved.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024
│ ├─/run/credentials/systemd-networkd.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024
│ └─/run/credentials/getty@tty1.service
│                           tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024
├─/sys                      sysfs   sysfs  rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/security    securityfs
│ │                                 securi rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/cgroup          cgroup2 cgroup rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_rec
│ ├─/sys/fs/pstore          pstore  pstore rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/bpf             bpf     bpf    rw,nosuid,nodev,noexec,relatime,mode=700
│ ├─/sys/fs/fuse/connections
│ │                         fusectl fusect rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/config      configfs
│ │                                 config rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/tracing     tracefs tracef rw,nosuid,nodev,noexec,relatime
│ └─/sys/kernel/debug       debugfs debugf rw,nosuid,nodev,noexec,relatime
└─/tmp                      tmpfs   tmpfs  rw,nosuid,relatime,inode64
```

**Пояснение**

Команда показывает точки монтирования деревом. Часть длинных значений в колонках обрезалась по ширине терминала.

### Список через /proc/mounts

**Команды**

```bash
cat /proc/mounts
```

**Результат**

```text
[student@student-08 ~]$ cat /proc/mounts
udevfs /dev devtmpfs rw,relatime,size=5120k,nr_inodes=184459,mode=755,inode64 0 0
runfs /run tmpfs rw,relatime,mode=755,inode64 0 0
/dev/sda1 / ext4 rw,relatime 0 0
proc /proc proc rw,nosuid,noexec,relatime,gid=19 0 0
sysfs /sys sysfs rw,nosuid,nodev,noexec,relatime 0 0
securityfs /sys/kernel/security securityfs rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /dev/shm tmpfs rw,nosuid,nodev,inode64 0 0
devpts /dev/pts devpts rw,nosuid,noexec,relatime,gid=5,mode=620,ptmxmode=666 0 0
cgroup2 /sys/fs/cgroup cgroup2 rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot 0 0
pstore /sys/fs/pstore pstore rw,nosuid,nodev,noexec,relatime 0 0
bpf /sys/fs/bpf bpf rw,nosuid,nodev,noexec,relatime,mode=700 0 0
systemd-1 /proc/sys/fs/binfmt_misc autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2618 0 0
mqueue /dev/mqueue mqueue rw,nosuid,nodev,noexec,relatime 0 0
tracefs /sys/kernel/tracing tracefs rw,nosuid,nodev,noexec,relatime 0 0
debugfs /sys/kernel/debug debugfs rw,nosuid,nodev,noexec,relatime 0 0
hugetlbfs /dev/hugepages hugetlbfs rw,nosuid,nodev,relatime,pagesize=2M 0 0
tmpfs /run/credentials/systemd-journald.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
fusectl /sys/fs/fuse/connections fusectl rw,nosuid,nodev,noexec,relatime 0 0
configfs /sys/kernel/config configfs rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /run/credentials/systemd-resolved.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/credentials/systemd-networkd.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /tmp tmpfs rw,nosuid,relatime,inode64 0 0
tmpfs /run/credentials/getty@tty1.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/user/1000 tmpfs rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,inode64 0 0
```

**Пояснение**

Файл /proc/mounts показывает тот же список строками. Я сравнил пути монтирования. В обоих выводах совпали все 24 точки.

### Типы файловых систем

**Команды**

```bash
findmnt -n -o SOURCE,FSTYPE /
findmnt -n -o SOURCE,FSTYPE /proc
findmnt -n -o SOURCE,FSTYPE /sys
```

**Результат**

```text
[student@student-08 ~]$ findmnt -n -o SOURCE,FSTYPE /
/dev/sda1 ext4
[student@student-08 ~]$ findmnt -n -o SOURCE,FSTYPE /proc
proc proc
[student@student-08 ~]$ findmnt -n -o SOURCE,FSTYPE /sys
sysfs sysfs
```

**Пояснение**

Корень расположен на /dev/sda1 с ext4. В /proc используется procfs, а в /sys используется sysfs. Ext4 хранит данные на диске, а /proc и /sys дают доступ к данным ядра.

### Чтение виртуального файла

**Команды**

```bash
ls -l /proc/cpuinfo
wc -c /proc/cpuinfo
```

**Результат**

```text
[student@student-08 ~]$ ls -l /proc/cpuinfo
-r--r--r-- 1 root root 0 ноя 15 23:01 /proc/cpuinfo
[student@student-08 ~]$ wc -c /proc/cpuinfo
1157 /proc/cpuinfo
```

**Пояснение**

ls показала размер /proc/cpuinfo равным нулю, но при чтении wc насчитала 1 157 байт. Ядро формирует содержимое этого файла в момент чтения.

### Очистка после опыта

**Команды**

```bash
findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
sudo rmdir /mnt/lab_mount
command rm /tmp/lab_disk_fs08.img
ls -ld /mnt/lab_mount; ls -l /tmp/lab_disk_fs08.img
```

**Результат**

```text
[student@student-08 ~]$ findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
код возврата findmnt: 1
[student@student-08 ~]$ sudo rmdir /mnt/lab_mount
[student@student-08 ~]$ command rm /tmp/lab_disk_fs08.img
[student@student-08 ~]$ ls -ld /mnt/lab_mount; ls -l /tmp/lab_disk_fs08.img
ls: невозможно получить доступ к '/mnt/lab_mount': Нет такого файла или каталога
ls: невозможно получить доступ к '/tmp/lab_disk_fs08.img': Нет такого файла или каталога
```

**Пояснение**

findmnt вернула 1, поскольку точка уже была размонтирована. После очистки обе проверки ls сообщили, что временный образ и каталог отсутствуют.
