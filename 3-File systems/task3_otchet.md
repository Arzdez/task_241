# Рассохацкий Вадим 241 группа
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

# Отчёт по практической работе: Продолжаем
---
## 1. Содержимое `/etc/fstab` (до изменений)

Использованная команда:

```bash
cat /etc/fstab
```

Полученный результат:

```text
[student@student-25 ~]$ cat /etc/fstab
proc		/proc			proc	nosuid,noexec,gid=proc				0 0
devpts		/dev/pts		devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666	0 0
tmpfs		/tmp			tmpfs	nosuid						0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab	/	ext4	defaults	1 1
```

**Что хранится в этом файле:** `/etc/fstab` — таблица статической информации о файловых системах. В ней описано, какие файловые системы монтировать при загрузке, в какой каталог, с каким типом ФС и какими параметрами. Здесь описаны виртуальные ФС `proc`, `devpts`, `tmpfs` (для `/tmp`) и корневая ФС, подключённая по UUID.

Формат строки (6 полей):

| Поле | Значение |
|------|----------|
| файловая система | устройство (UUID, метка, `/dev/...`) или тип виртуальной ФС |
| точка монтирования | каталог, куда монтируется ФС |
| тип | тип файловой системы (`ext4`, `tmpfs` и т. д.) |
| параметры | параметры монтирования (`defaults`, `nosuid`, ...) |
| dump | нужна ли резервная копия утилитой `dump` (0 — нет) |
| pass | порядок проверки `fsck` при загрузке (0 — не проверять, 1 — корень, 2 — остальные) |

## 2. Виртуальный диск

Добавить виртуальный диск на учебном сервере самостоятельно нельзя (нет доступа к гипервизору). Дополнительные диски `sdb` и `sdc` (по 1 ГБ) уже предоставлены средой; на них не было ни разделов, ни файловых систем (см. `lsblk -f` ниже). Для работы использован диск `/dev/sdb`, диск `/dev/sdc` не использовался.

Использованная команда:

```bash
lsblk -f
```

Полученный результат:

```text
[student@student-25 ~]$ lsblk -f
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda                                                                           
└─sda1 ext4   1.0         93c203a1-7a96-4cd1-a5f8-ed900f7b23ab   13,2G     6% /
sdb                                                                           
sdc                                                                           
sr0              
```

## 3. Как система видит новый диск

Использованные команды:

```bash
lsblk
sudo /sbin/fdisk -l /dev/sdb
sudo dmesg | grep -i sdb
```

Полученный результат:

```text
[student@student-25 ~]$ lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk 
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk 
sdc      8:32   0    1G  0 disk 
sr0     11:0    1 1024M  0 rom  
[student@student-25 ~]$ sudo /sbin/fdisk -l /dev/sdb
Диск /dev/sdb: 1 GiB, 1073741824 байт, 2097152 секторов
Disk model: QEMU HARDDISK   
Единицы: секторов по 1 * 512 = 512 байт
Размер сектора (логический/физический): 512 байт / 512 байт
Размер I/O (минимальный/оптимальный): 512 байт / 512 байт
[student@student-25 ~]$ sudo dmesg | grep -i sdb
[    2.206684] sd 3:0:0:1: [sdb] 2097152 512-byte logical blocks: (1.07 GB/1.00 GiB)
[    2.206757] sd 3:0:0:1: [sdb] Write Protect is off
[    2.206761] sd 3:0:0:1: [sdb] Mode Sense: 63 00 10 08
[    2.206854] sd 3:0:0:1: [sdb] Write cache: enabled, read cache: enabled, supports DPO and FUA
[    2.211945] sd 3:0:0:1: [sdb] Attached SCSI disk
```

Новый диск определился как `/dev/sdb` размером 1 GiB (модель QEMU HARDDISK). Таблицы разделов на нём нет: в `fdisk -l` нет строки `Disklabel type`, в `lsblk` нет разделов. Сообщения `dmesg` подтверждают, что ядро определило диск при загрузке.

## 4. Таблица разделов и один раздел

Использованная команда (таблица GPT, один раздел на весь диск):

```bash
sudo /sbin/fdisk /dev/sdb <<'EOF'
g
n
1


w
EOF
```

Полученный результат:

```text
[student@student-25 ~]$ sudo /sbin/fdisk /dev/sdb <<'EOF'
> g
> n
> 1
> 
> 
> w
> EOF

Добро пожаловать в fdisk (util-linux 2.39.2).
Изменения останутся только в памяти до тех пор, пока вы не решите записать их.
Будьте внимательны, используя команду write.

Устройство не содержит стандартной таблицы разделов.
Created a new DOS (MBR) disklabel with disk identifier 0xbeea013e.

Команда (m для справки): 

Команда (m для справки): 
Created a new GPT disklabel (GUID: 4677FD78-731B-427A-B260-718BAA4BB61C).

Команда (m для справки): Номер раздела (1-128, default 1): Первый сектор (2048-2097118, default 2048): Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-2097118, default 2095103): 
Создан новый раздел 1 с типом 'Linux filesystem' и размером 1022 MiB.

Команда (m для справки): Таблица разделов была изменена.
Вызывается ioctl() для перечитывания таблицы разделов.
Синхронизируются диски.
```
Проверка:

```bash
sudo /sbin/fdisk -l /dev/sdb
lsblk /dev/sdb
```


```text
[student@student-25 ~]$ sudo /sbin/fdisk -l /dev/sdb
Диск /dev/sdb: 1 GiB, 1073741824 байт, 2097152 секторов
Disk model: QEMU HARDDISK   
Единицы: секторов по 1 * 512 = 512 байт
Размер сектора (логический/физический): 512 байт / 512 байт
Размер I/O (минимальный/оптимальный): 512 байт / 512 байт
Тип метки диска: gpt
Идентификатор диска: 4677FD78-731B-427A-B260-718BAA4BB61C

Устр-во    начало   Конец Секторы Размер Тип
/dev/sdb1    2048 2095103 2093056  1022M Файловая система Linux
[student@student-25 ~]$ lsblk /dev/sdb
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0    1G  0 disk 
└─sdb1   8:17   0 1022M  0 part 
```

На диске создана таблица разделов GPT и один раздел `/dev/sdb1` на весь диск (1022M, тип Linux filesystem).

## 5. Файловая система ext4

Использованные команды:

```bash
sudo /sbin/mkfs.ext4 /dev/sdb1
sudo /sbin/blkid /dev/sdb1
lsblk -f /dev/sdb
```

Полученный результат:

```text
[student@student-25 ~]$ sudo /sbin/mkfs.ext4 /dev/sdb1
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done                            
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: 352ab07e-4781-491d-af86-02f14e180b78
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

[student@student-25 ~]$ sudo /sbin/blkid /dev/sdb1
/dev/sdb1: UUID="352ab07e-4781-491d-af86-02f14e180b78" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="74e977bf-a807-4ef6-89ba-845d10066f14"
[student@student-25 ~]$ lsblk -f /dev/sdb
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb                                                                           
└─sdb1 ext4   1.0         352ab07e-4781-491d-af86-02f14e180b78  
```

На разделе `/dev/sdb1` создана файловая система ext4. **UUID файловой системы: `352ab07e-4781-491d-af86-02f14e180b78`.**

## 6. Каталог в `/mnt` и ручное монтирование

Использованные команды:

```bash
sudo mkdir /mnt/newdisk
sudo mount /dev/sdb1 /mnt/newdisk
findmnt /mnt/newdisk
df -h /mnt/newdisk
```

Полученный результат:

```text
[student@student-25 ~]$ sudo mkdir /mnt/newdisk
[student@student-25 ~]$ sudo mount /dev/sdb1 /mnt/newdisk
[student@student-25 ~]$ findmnt /mnt/newdisk
TARGET       SOURCE    FSTYPE OPTIONS
/mnt/newdisk /dev/sdb1 ext4   rw,relatime
[student@student-25 ~]$ df -h /mnt/newdisk
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          988M         276K  921M            1% /mnt/newdisk
```

Раздел `/dev/sdb1` примонтирован в `/mnt/newdisk`.

## 7. Тестовые файлы на примонтированном диске

Использованные команды:

```bash
sudo touch /mnt/newdisk/file1.txt /mnt/newdisk/file2.txt
echo "test data" | sudo tee /mnt/newdisk/file3.txt
ls -l /mnt/newdisk
```

Полученный результат:

```text
[student@student-25 ~]$ sudo touch /mnt/newdisk/file1.txt /mnt/newdisk/file2.txt
[student@student-25 ~]$ echo "test data" | sudo tee /mnt/newdisk/file3.txt
test data
[student@student-25 ~]$ ls -l /mnt/newdisk
итого 20
-rw-r--r-- 1 root root     0 ноя 30 17:57 file1.txt
-rw-r--r-- 1 root root     0 ноя 30 17:57 file2.txt
-rw-r--r-- 1 root root    10 ноя 30 17:57 file3.txt
drwx------ 2 root root 16384 ноя 30 17:53 lost+found
```

Создано три файла. Каталог `lost+found` создаётся автоматически при создании ext4.

## 8. Размонтирование и проверка

Использованные команды:

```bash
sudo umount /mnt/newdisk
ls -l /mnt/newdisk
findmnt /mnt/newdisk; echo "код возврата findmnt: $?"
```

Полученный результат:

```text
[student@student-25 ~]$ sudo umount /mnt/newdisk
[student@student-25 ~]$ ls -l /mnt/newdisk
итого 0
[student@student-25 ~]$ findmnt /mnt/newdisk; echo "код возврата findmnt: $?"
код возврата findmnt: 1
```

**Объяснение результата:** после размонтирования каталог `/mnt/newdisk` пуст, `findmnt` ничего не выводит и возвращает код 1 (точка не примонтирована). Файлы не удалены: они хранятся в файловой системе на `/dev/sdb1`. Сам каталог `/mnt/newdisk` — лишь пустая точка монтирования на корневой ФС (`/dev/sda1`). Пока диск смонтирован, каталог показывает содержимое `sdb1`, после размонтирования — собственное (пустое) содержимое. После повторного монтирования файлы снова становятся видны.

## 9–10. Автомонтирование через `/etc/fstab` по UUID

В записи использован UUID файловой системы, а не имя `/dev/sdb1`, так как имя устройства может измениться при смене порядка дисков, а UUID остаётся постоянным. Перед правкой сделана резервная копия.

Использованные команды:

```bash
sudo cp /etc/fstab /etc/fstab.bak
echo "UUID=$(sudo /sbin/blkid -s UUID -o value /dev/sdb1)  /mnt/newdisk  ext4  defaults,nofail  0  2" | sudo tee -a /etc/fstab
cat /etc/fstab
```

Полученный результат:

```text
[student@student-25 ~]$ sudo cp /etc/fstab /etc/fstab.bak
[student@student-25 ~]$ echo "UUID=$(sudo /sbin/blkid -s UUID -o value /dev/sdb1)  /mnt/newdisk  ext4  defaults,nofail  0  2" | sudo tee -a /etc/fstab
UUID=352ab07e-4781-491d-af86-02f14e180b78  /mnt/newdisk  ext4  defaults,nofail  0  2
[student@student-25 ~]$ cat /etc/fstab
proc		/proc			proc	nosuid,noexec,gid=proc				0 0
devpts		/dev/pts		devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666	0 0
tmpfs		/tmp			tmpfs	nosuid						0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab	/	ext4	defaults	1 1
UUID=352ab07e-4781-491d-af86-02f14e180b78  /mnt/newdisk  ext4  defaults,nofail  0  2
```

**Пояснение:** в строке `fstab` шесть полей: UUID, точка монтирования `/mnt/newdisk`, тип `ext4`, параметры `defaults,nofail`, `0` (не нужен `dump`) и `2` (проверка `fsck` после корня). Параметр `defaults` включает стандартные опции монтирования. Параметр `nofail` означает, что при отсутствии диска система всё равно загрузится без ошибки, а не остановится в аварийном режиме. Для диска, который нужен не для самой загрузки, это безопаснее. Команда `tee -a` дописывает строку в конец файла, прежнее содержимое не затронуто.

## 11. Проверка корректности `/etc/fstab` до перезагрузки

Использованные команды:

```bash
sudo findmnt --verify
sudo mount -a
findmnt /mnt/newdisk
ls /mnt/newdisk
```

Полученный результат:

```text
[student@student-25 ~]$ sudo findmnt --verify
Success, no errors or warnings detected
[student@student-25 ~]$ sudo mount -a
[student@student-25 ~]$ findmnt /mnt/newdisk
TARGET       SOURCE    FSTYPE OPTIONS
/mnt/newdisk /dev/sdb1 ext4   rw,relatime
[student@student-25 ~]$ ls /mnt/newdisk
file1.txt  file2.txt  file3.txt  lost+found
```

`findmnt --verify` не нашла ошибок или предупреждений. До этого (пункт 8) диск был отмонтирован, поэтому `mount -a` подключил его именно по новой записи из `/etc/fstab`, и `findmnt` теперь показывает `/dev/sdb1` в `/mnt/newdisk`. Файлы на месте.

## 12. Перезагрузка и проверка автомонтирования

Использованная команда:

```bash
sudo reboot
```

Полученный результат:

```text
[student@student-25 ~]$ sudo reboot

Broadcast message from root@student-25 on pts/1 (Mon 2026-11-30 18:03:10 UTC):

The system will reboot now!

[student@student-25 ~]$ Connection to 192.168.6.125 closed by remote host.
Connection to 192.168.6.125 closed.
```

После повторного подключения:

```bash
uptime -p
findmnt /mnt/newdisk
lsblk -f /dev/sdb
ls /mnt/newdisk
```

```text
[student@student-25 ~]$ uptime -p
up 0 minute
[student@student-25 ~]$ findmnt /mnt/newdisk
TARGET       SOURCE    FSTYPE OPTIONS
/mnt/newdisk /dev/sdb1 ext4   rw,relatime
[student@student-25 ~]$ lsblk -f /dev/sdb
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sdb                                                                           
└─sdb1 ext4   1.0         352ab07e-4781-491d-af86-02f14e180b78  920,1M     0% /mnt/newdisk
[student@student-25 ~]$ ls /mnt/newdisk
file1.txt  file2.txt  file3.txt  lost+found
```

После перезагрузки `uptime -p` показывает `up 0 minute`, то есть система только что загрузилась. Файловая система на `/dev/sdb1` подключена к `/mnt/newdisk` автоматически, без ручного `mount`: `findmnt` показывает её сразу после входа. В `lsblk -f` у `sdb1` указан тот же UUID `352ab07e-4781-491d-af86-02f14e180b78`, что и в записи `fstab`, а тестовые файлы сохранились.
