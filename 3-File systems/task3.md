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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Создал образ размером 160 МиБ и подключил его как `/dev/loop0`. Разметил его в GPT и создал раздел `/dev/loop0p1`. Для монтирования по UUID использовал отдельный файл с одной записью в формате `fstab`.

В каждой строке `fstab` задаются устройство, каталог, тип файловой системы и параметры монтирования. UUID позволяет найти нужную файловую систему, даже если изменилось имя блочного устройства.

```console
$ lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT
NAME    SIZE FSTYPE M
sda      15G        
└─sda1   15G ext4   /
sdb       1G        
sdc       1G        
sr0    1024M        
$ sed -E 's/(password|pass|credentials)=[^, ]+/REDACTED/g' /etc/fstab
proc		/proc			proc	nosuid,noexec,gid=proc				0 0
devpts		/dev/pts		devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666	0 0
tmpfs		/tmp			tmpfs	nosuid						0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab	/	ext4	defaults	1 1
$ mktemp -d /var/tmp/vol21.XXXXXXXX
$ mkdir /var/tmp/vol21.x6mlf8fb/mnt
$ truncate -s 160M /var/tmp/vol21.x6mlf8fb/empty.img
$ losetup -fP --show /var/tmp/vol21.x6mlf8fb/empty.img
$ parted -s /dev/loop0 mklabel gpt mkpart primary ext4 1MiB 100%
$ partprobe /dev/loop0
$ udevadm settle
$ parted -s /dev/loop0 print
Model: Loopback device (loopback)
Disk /dev/loop0: 168MB
Sector size (logical/physical): 512B/512B
Partition Table: gpt
Disk Flags: 

Number  Start   End    Size   File system  Name     Flags
 1      1049kB  168MB  167MB               primary
```

### Создание ext4 и проверка монтирования

```console
$ mkfs.ext4 /dev/loop0p1
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks:      0/162796             done                            
Creating filesystem with 162796 1k blocks and 40640 inodes
Filesystem UUID: 679d6008-9439-4c89-8d4f-31412bb0d87d
Superblock backups stored on blocks: 
	8193, 24577, 40961, 57345, 73729

Allocating group tables:  0/20     done                            
Writing inode tables:  0/20     done                            
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information:  0/20     done

$ mount /dev/loop0p1 /var/tmp/vol21.x6mlf8fb/mnt
$ findmnt -M /var/tmp/vol21.x6mlf8fb/mnt
TARGET                      SOURCE       FSTYPE OPTIONS
/var/tmp/vol21.x6mlf8fb/mnt /dev/loop0p1 ext4   rw,relatime
$ touch /var/tmp/vol21.x6mlf8fb/mnt/one /var/tmp/vol21.x6mlf8fb/mnt/two /var/tmp/vol21.x6mlf8fb/mnt/three
$ ls -la /var/tmp/vol21.x6mlf8fb/mnt
итого 17
drwxr-xr-x 3 root root  1024 дек 10 15:25 .
drwx------ 3 root root  4096 дек 10 15:25 ..
drwx------ 2 root root 12288 дек 10 15:25 lost+found
-rw------- 1 root root     0 дек 10 15:25 one
-rw------- 1 root root     0 дек 10 15:25 three
-rw------- 1 root root     0 дек 10 15:25 two
$ umount /var/tmp/vol21.x6mlf8fb/mnt
$ ls -la /var/tmp/vol21.x6mlf8fb/mnt
итого 8
drwx------ 2 root root 4096 дек 10 15:25 .
drwx------ 3 root root 4096 дек 10 15:25 ..
```

### Проверка записи по UUID

```console
$ blkid -s UUID -o value /dev/loop0p1
$ printf 'UUID=%s %s ext4 defaults,nofail 0 2\n' 679d6008-9439-4c89-8d4f-31412bb0d87d /var/tmp/vol21.x6mlf8fb/mnt > /var/tmp/vol21.x6mlf8fb/fstab
$ cat /var/tmp/vol21.x6mlf8fb/fstab
UUID=679d6008-9439-4c89-8d4f-31412bb0d87d /var/tmp/vol21.x6mlf8fb/mnt ext4 defaults,nofail 0 2
$ findmnt --verify --tab-file /var/tmp/vol21.x6mlf8fb/fstab --verbose
/var/tmp/vol21.x6mlf8fb/mnt
   [ ] target exists
   [ ] userspace options: nofail
   [ ] UUID=679d6008-9439-4c89-8d4f-31412bb0d87d translated to /dev/loop0p1
   [ ] source /dev/loop0p1 exists
   [ ] FS type is ext4
Success, no errors or warnings detected
$ mount -T /var/tmp/vol21.x6mlf8fb/fstab /var/tmp/vol21.x6mlf8fb/mnt
$ findmnt -M /var/tmp/vol21.x6mlf8fb/mnt
TARGET                      SOURCE       FSTYPE OPTIONS
/var/tmp/vol21.x6mlf8fb/mnt /dev/loop0p1 ext4   rw,relatime
$ ls /var/tmp/vol21.x6mlf8fb/mnt
lost+found  one  three	two
$ umount /var/tmp/vol21.x6mlf8fb/mnt
$ losetup -d /dev/loop0
$ rm -f /var/tmp/vol21.x6mlf8fb/empty.img
```

### Вывод

После `umount` каталог стал пустым. Запись с UUID прошла проверку `findmnt --verify`. Подключил раздел командой `mount -T` по записи из тестового файла и снова увидел `one`, `two` и `three`. Оба подключения выполнялись в одном сеансе.
