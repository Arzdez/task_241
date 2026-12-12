# Рассохацкий Вадим 241 группа
# Файловые системы

1) Какие файловые системы вы знаете?
2) Как можно классифицировать файловые системы? В чём основные отличия?
3) Какие файловые системы обычно используются в Linux?
4) Как создать файловую систему на блочном устройстве?
5) Что такое монтирование и как подключить файловую систему в систему?
6) Рассмотрите `procfs`, `sysfs`, `tmpfs` и `cifs`.
   6.1) В чём особенности каждой из них?
   6.2) Найдите в своей системе каталоги, куда примонтированы эти файловые системы, если они используются.
7) Как получить информацию о системе, используя содержимое виртуальных файловых систем?
   7.1) выведите информацию о процессоре;
   7.2) выведите информацию о состоянии памяти.
8) Выведите список всех текущих точек монтирования минимум двумя разными способами.

## Критерий приёмки

В отчёте должны быть:
- перечень рассмотренных типов файловых систем;
- вывод, показывающий точки монтирования `procfs`, `sysfs`, `tmpfs` и `cifs`, если она используется;
- вывод информации о CPU через `/proc`;
- вывод информации о памяти через `/proc`;
- два разных способа вывести текущие точки монтирования;
- пример определения типа файловой системы для выбранной точки монтирования;
- краткое пояснение различий между обычной дисковой файловой системой и виртуальными файловыми системами `/proc` и `/sys`.

# Отчёт по практической работе: Файловые системы
---

## 1. Известные файловые системы

**Дисковые (локальные):**
- `ext2`, `ext3`, `ext4`: основное семейство файловых систем Linux;
- `XFS`, `JFS`, `ReiserFS`: журналируемые системы;
- `Btrfs`, `ZFS`: используют copy-on-write, поддерживают снимки и контрольные суммы;
- `F2FS`: рассчитана на флеш-накопители;
- `FAT16/FAT32`, `exFAT`, `NTFS`: системы Windows и сменных носителей;
- `APFS`, `HFS+`: системы macOS;
- `ISO 9660`, `UDF`: оптические диски.

**Сетевые:**
- `NFS`, `CIFS/SMB`: доступ к каталогам на удалённых серверах;
- `SSHFS` (на основе FUSE), `Ceph`, `GlusterFS`: сетевые и распределённые хранилища.

**Виртуальные (псевдофайловые):**
- `procfs` (`/proc`), `sysfs` (`/sys`), `tmpfs`, `devtmpfs` (`/dev`), `devpts`, `cgroup2`, `debugfs`, `securityfs`.

**Наслаиваемые и сжатые:**
- `overlayfs` (контейнеры), `squashfs` (образы Live-систем и пакетов snap).

---

## 2. Классификация файловых систем

| Признак | Классы | Основные отличия |
|---|---|---|
| Где лежат данные | дисковые, сетевые, виртуальные | дисковые хранят данные на блочном устройстве, сетевые обращаются к удалённому серверу, виртуальные живут в оперативной памяти или отражают внутренние структуры ядра |
| Устойчивость к сбоям | без журнала (`ext2`, `FAT`) и журналируемые (`ext4`, `XFS`, `NTFS`) | журнал помогает быстро вернуть файловую систему в согласованное состояние после аварийного отключения |
| Способ записи | обычные и copy-on-write (`Btrfs`, `ZFS`) | CoW не перезаписывает блоки на месте, поэтому возможны снимки и защита от повреждений |
| Назначение | универсальные, для флеш-памяти, только для чтения | `F2FS` учитывает износ ячеек, `squashfs` и `ISO 9660` доступны только на чтение |
| Доступ | локальные и кластерные | кластерные и сетевые рассчитаны на одновременную работу нескольких узлов |
| Права доступа | с правами POSIX (`ext4`, `XFS`) и без них (`FAT32`, `exFAT`) | на `FAT` нет владельцев и режимов доступа, права задаются опциями монтирования |

---

## 3. Файловые системы, используемые в Linux

В Linux чаще всего встречаются:
- `ext4`: самая распространённая дисковая файловая система;
- `XFS`, `Btrfs`: для больших томов и расширенных возможностей (снимки, CoW);
- `vfat`: системный раздел EFI;
- `tmpfs`, `proc`, `sysfs`, `devtmpfs`, `cgroup2`: служебные виртуальные системы;
- `squashfs`: сжатые образы только для чтения;
- `nfs`, `cifs`: подключение сетевых ресурсов.

Типы, которые поддерживает ядро вашего сервера:

**Команды:**

```bash
cat /proc/filesystems
```

**Результат:**

```text
[student@student-25 ~]$ cat /proc/filesystems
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

**Пояснение:** пометка `nodev` означает, что файловой системе не нужно блочное устройство, то есть она виртуальная (`sysfs`, `tmpfs`, `proc`, `cgroup2`, `devtmpfs`, `devpts` и другие). Без `nodev` в списке только дисковые типы: `ext3`, `ext4`, `squashfs` и `fuseblk` (FUSE поверх блочного устройства). Сетевой `cifs` ядро сервера не поддерживает, его в списке нет.

---

## 4. Создание файловой системы на блочном устройстве

Общий вид команды: `mkfs.<тип> <устройство>` или `mkfs -t <тип> <устройство>`, например `mkfs.ext4 /dev/sdb1`. Эта команда стирает данные на устройстве, поэтому перед запуском нужно убедиться, что выбрано правильное устройство.

Сначала посмотрим на блочные устройства сервера:

**Команды:**

```bash
lsblk -f
```

**Результат:**

```text
[student@student-25 ~]$ lsblk -f
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda                                                                           
└─sda1 ext4   1.0         93c203a1-7a96-4cd1-a5f8-ed900f7b23ab   13,2G     6% /
sdb                                                                           
sdc                                                                           
sr0 
```

Чтобы не трогать настоящие диски, создаём файловую систему на файле-образе, который ядро подключает как loop-устройство. Утилиты `mkfs.ext4` и `blkid` лежат в `/sbin`, а этого каталога нет в `PATH` обычного пользователя, поэтому вызываем их по полному пути через `sudo`.

**Команды:**

```bash
truncate -s 64M /tmp/lab_disk.img
ls -lh /tmp/lab_disk.img
sudo /sbin/mkfs.ext4 -F /tmp/lab_disk.img
sudo /sbin/blkid /tmp/lab_disk.img
```

**Результат:**

```text
[student@student-25 ~]$ truncate -s 64M /tmp/lab_disk.img
[student@student-25 ~]$ ls -lh /tmp/lab_disk.img
-rw-r--r-- 1 student student 64M ноя 29 19:23 /tmp/lab_disk.img
[student@student-25 ~]$ sudo /sbin/mkfs.ext4 -F /tmp/lab_disk.img
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done                            
Creating filesystem with 65536 1k blocks and 16384 inodes
Filesystem UUID: a730ee76-f271-4f43-a937-bc3276e9f3bc
Superblock backups stored on blocks: 
	8193, 24577, 40961, 57345

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

[student@student-25 ~]$ sudo /sbin/blkid /tmp/lab_disk.img
/tmp/lab_disk.img: UUID="a730ee76-f271-4f43-a937-bc3276e9f3bc" BLOCK_SIZE="1024" TYPE="ext4"
```

**Пояснение:** `truncate` создаёт пустой файл нужного размера, ключ `-F` у `mkfs` нужен потому, что цель обычный файл, а не блочное устройство. `blkid` подтверждает результат: `TYPE="ext4"`, UUID новой файловой системы `a730ee76-f271-4f43-a937-bc3276e9f3bc`.

---

## 5. Монтирование

**Монтирование** — это подключение файловой системы к общему дереву каталогов. Каталог, к которому она подключается, называется точкой монтирования. После монтирования содержимое файловой системы доступно по этому пути, а прежнее содержимое каталога на это время скрывается. Общий вид: `mount -t <тип> -o <опции> <устройство> <каталог>`, отключает `umount`.

**Подключение образа:**

```bash
sudo mkdir -p /mnt/lab_mount
sudo mount -o loop /tmp/lab_disk.img /mnt/lab_mount
findmnt /mnt/lab_mount
df -hT /mnt/lab_mount
```

**Результат:**

```text
[student@student-25 ~]$ sudo mkdir -p /mnt/lab_mount
[student@student-25 ~]$ sudo mount -o loop /tmp/lab_disk.img /mnt/lab_mount
[student@student-25 ~]$ findmnt /mnt/lab_mount
TARGET         SOURCE     FSTYPE OPTIONS
/mnt/lab_mount /dev/loop0 ext4   rw,relatime
[student@student-25 ~]$ df -hT /mnt/lab_mount
Файловая система Тип  Размер Использовано  Дост Использовано% Cмонтировано в
/dev/loop0       ext4    55M          46K   51M            1% /mnt/lab_mount
```

**Пояснение:** образ подключён через loop-устройство `/dev/loop0` и виден в `/mnt/lab_mount` как файловая система `ext4`.

**Запись тестового файла:**

```bash
echo "hello" | sudo tee /mnt/lab_mount/note.txt
ls -l /mnt/lab_mount
```

**Результат:**

```text
[student@student-25 ~]$ echo "hello" | sudo tee /mnt/lab_mount/note.txt
hello
[student@student-25 ~]$ ls -l /mnt/lab_mount
итого 13
drwx------ 2 root root 12288 ноя 29 19:23 lost+found
-rw-r--r-- 1 root root     6 ноя 29 19:24 note.txt
```

**Пояснение:** каталог `lost+found` ext4 создаёт автоматически при создании файловой системы.

**Отключение и повторное подключение:**

```bash
sudo umount /mnt/lab_mount
findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
ls -l /mnt/lab_mount
sudo mount -o loop /tmp/lab_disk.img /mnt/lab_mount
ls -l /mnt/lab_mount
sudo umount /mnt/lab_mount
```

**Результат:**

```text
[student@student-25 ~]$ sudo umount /mnt/lab_mount
[student@student-25 ~]$ findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
код возврата findmnt: 1
[student@student-25 ~]$ ls -l /mnt/lab_mount
итого 0
[student@student-25 ~]$ sudo mount -o loop /tmp/lab_disk.img /mnt/lab_mount
[student@student-25 ~]$ ls -l /mnt/lab_mount
итого 13
drwx------ 2 root root 12288 ноя 29 19:23 lost+found
-rw-r--r-- 1 root root     6 ноя 29 19:24 note.txt
[student@student-25 ~]$ sudo umount /mnt/lab_mount
```

**Пояснение:** после `umount` каталог `/mnt/lab_mount` пуст, потому что виден уже обычный каталог корневой файловой системы, а не содержимое образа. Код возврата `1` у `findmnt` означает, что точки монтирования нет. После повторного монтирования `note.txt` снова на месте: файл всё это время хранился внутри образа, а каталог служит только точкой подключения.

---

## 6. Файловые системы `procfs`, `sysfs`, `tmpfs`, `cifs`

### 6.1. Особенности

| ФС | Особенности |
|---|---|
| `procfs` | Монтируется в `/proc`. Даёт доступ к информации о процессах (`/proc/<PID>/`) и о состоянии ядра (`cpuinfo`, `meminfo`, `mounts`). Содержимое ядро формирует в момент чтения, на диске его нет. Часть параметров можно менять через `/proc/sys` (`sysctl`). |
| `sysfs` | Монтируется в `/sys`. Структурированно описывает устройства, шины, драйверы и модули ядра (`/sys/class`, `/sys/block`, `/sys/devices`). Принцип: один файл хранит одно значение. |
| `tmpfs` | Файловая система в оперативной памяти (при нехватке данные уходят в swap). Работает очень быстро, размер ограничивается опцией `size=`, содержимое пропадает при размонтировании и перезагрузке. Используется для `/run`, `/dev/shm`, `/tmp`. |
| `cifs` | Клиент сетевого протокола SMB/CIFS для работы с общими папками Windows и Samba. Требует пакета `cifs-utils`, адреса сервера, имени пользователя и пароля. Права определяет сервер и опции монтирования (`uid=`, `gid=`, `file_mode=`). |

### 6.2. Точки монтирования в системе

**Команды:**

```bash
findmnt -t proc,sysfs,tmpfs,cifs
```

**Результат:**

```text
[student@student-25 ~]$ findmnt -t proc,sysfs,tmpfs,cifs
TARGET                      SOURCE FSTYPE OPTIONS
/proc                       proc   proc   rw,nosuid,noexec,relatime,gid=19
/dev/shm                    tmpfs  tmpfs  rw,nosuid,nodev,inode64
/run                        runfs  tmpfs  rw,relatime,mode=755,inode64
├─/run/user/1000            tmpfs  tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=7
├─/run/credentials/systemd-journald.service
│                           tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_in
├─/run/credentials/systemd-resolved.service
│                           tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_in
├─/run/credentials/systemd-networkd.service
│                           tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_in
└─/run/credentials/getty@tty1.service
                            tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_in
/sys                        sysfs  sysfs  rw,nosuid,nodev,noexec,relatime
/tmp                        tmpfs  tmpfs  rw,nosuid,relatime,inode64
```

**Проверка `cifs`:**

```bash
findmnt -t cifs; echo "код возврата findmnt -t cifs: $?"
grep cifs /proc/mounts; echo "код возврата grep: $?"
```

**Результат:**

```text
[student@student-25 ~]$ findmnt -t cifs; echo "код возврата findmnt -t cifs: $?"
код возврата findmnt -t cifs: 0
[student@student-25 ~]$ grep cifs /proc/mounts; echo "код возврата grep: $?"
код возврата grep: 1
```

**Пояснение:** `procfs` смонтирована в `/proc`, `sysfs` в `/sys`, а `tmpfs` в нескольких каталогах: `/dev/shm`, `/run` (источник называется `runfs`, тип `tmpfs`), `/run/user/1000`, `/tmp` и `/run/credentials/...`. `cifs` в системе не используется: `findmnt -t cifs` ничего не вывела (при фильтре по типу пустой результат не считается ошибкой, поэтому код возврата `0`), а `grep cifs /proc/mounts` ничего не нашёл и вернул `1`. Значит, сетевые ресурсы SMB не подключены.

---

## 7. Информация о системе из виртуальных файловых систем

### 7.1. Информация о процессоре

**Команды:**

```bash
head -n 15 /proc/cpuinfo
grep -c '^processor' /proc/cpuinfo
```

**Результат:**

```text
[student@student-25 ~]$ head -n 15 /proc/cpuinfo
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
[student@student-25 ~]$ grep -c '^processor' /proc/cpuinfo
1

```

**Пояснение:** в поле `model name` указана модель процессора, `cpu MHz` показывает частоту, `cache size` размер кэша, а `grep -c` считает число логических процессоров. Впишите свои данные: модель `Intel(R) Xeon(R) CPU X5675 @ 3.07GHz`, логических процессоров `1`.

### 7.2. Состояние памяти

**Команды:**

```bash
head -n 10 /proc/meminfo
grep -E 'MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree' /proc/meminfo
```

**Результат:**

```text
[student@student-25 ~]$ head -n 10 /proc/meminfo
MemTotal:        1502576 kB
MemFree:         1281504 kB
MemAvailable:    1286136 kB
Buffers:           25288 kB
Cached:           104428 kB
SwapCached:            0 kB
Active:            77136 kB
Inactive:          75552 kB
Active(anon):        792 kB
Inactive(anon):    23116 kB
[student@student-25 ~]$ grep -E 'MemTotal|MemFree|MemAvailable|SwapTotal|SwapFree' /proc/meminfo
MemTotal:        1502576 kB
MemFree:         1285740 kB
MemAvailable:    1290372 kB
SwapTotal:             0 kB
SwapFree:              0 kB
```

**Пояснение:**
- `MemTotal`: вся оперативная память;
- `MemFree`: память, которая совсем не используется;
- `MemAvailable`: память, реально доступная приложениям с учётом кэша;
- `SwapTotal` и `SwapFree`: размер и свободный объём подкачки.

Значения в двух запусках могут немного отличаться, потому что `/proc/meminfo` показывает состояние памяти на момент чтения. `MemTotal` равен 1502576 кБ (около 1,4 ГиБ). `SwapTotal` равен `0 kB`, значит, подкачки на сервере нет.

---

## 8. Список текущих точек монтирования

**Способ 1: `findmnt`** (дерево монтирования)

**Команды:**

```bash
findmnt
```

**Результат:**

```text
[student@student-25 ~]$ findmnt
TARGET                      SOURCE  FSTYPE OPTIONS
/                           /dev/sda1
                                    ext4   rw,relatime
├─/proc                     proc    proc   rw,nosuid,noexec,relatime,gid=19
│ └─/proc/sys/fs/binfmt_misc
│                           systemd-1
│                                   autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,di
├─/dev                      udevfs  devtmp rw,relatime,size=5120k,nr_inodes=184459,mode=755,inode64
│ ├─/dev/shm                tmpfs   tmpfs  rw,nosuid,nodev,inode64
│ ├─/dev/pts                devpts  devpts rw,nosuid,noexec,relatime,gid=5,mode=620,ptmxmode=666
│ ├─/dev/mqueue             mqueue  mqueue rw,nosuid,nodev,noexec,relatime
│ └─/dev/hugepages          hugetlbfs
│                                   hugetl rw,nosuid,nodev,relatime,pagesize=2M
├─/run                      runfs   tmpfs  rw,relatime,mode=755,inode64
│ ├─/run/user/1000          tmpfs   tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=
│ ├─/run/credentials/systemd-journald.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_i
│ ├─/run/credentials/systemd-resolved.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_i
│ ├─/run/credentials/systemd-networkd.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_i
│ └─/run/credentials/getty@tty1.service
│                           tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_i
├─/sys                      sysfs   sysfs  rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/security    securityfs
│ │                                 securi rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/cgroup          cgroup2 cgroup rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursive
│ ├─/sys/fs/pstore          pstore  pstore rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/bpf             bpf     bpf    rw,nosuid,nodev,noexec,relatime,mode=700
│ ├─/sys/kernel/debug       debugfs debugf rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/tracing     tracefs tracef rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/config      configfs
│ │                                 config rw,nosuid,nodev,noexec,relatime
│ └─/sys/fs/fuse/connections
│                           fusectl fusect rw,nosuid,nodev,noexec,relatime
└─/tmp                      tmpfs   tmpfs  rw,nosuid,relatime,inode64
```

**Способ 2: `/proc/mounts`** (таблица монтирования, которую ядро отдаёт напрямую)

**Команды:**

```bash
cat /proc/mounts
```

**Результат:**

```text
[student@student-25 ~]$ cat /proc/mounts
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
systemd-1 /proc/sys/fs/binfmt_misc autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2609 0 0
tmpfs /run/credentials/systemd-journald.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
debugfs /sys/kernel/debug debugfs rw,nosuid,nodev,noexec,relatime 0 0
tracefs /sys/kernel/tracing tracefs rw,nosuid,nodev,noexec,relatime 0 0
mqueue /dev/mqueue mqueue rw,nosuid,nodev,noexec,relatime 0 0
hugetlbfs /dev/hugepages hugetlbfs rw,nosuid,nodev,relatime,pagesize=2M 0 0
configfs /sys/kernel/config configfs rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /run/credentials/systemd-resolved.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /tmp tmpfs rw,nosuid,relatime,inode64 0 0
fusectl /sys/fs/fuse/connections fusectl rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /run/credentials/systemd-networkd.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/credentials/getty@tty1.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/user/1000 tmpfs rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,inode64 0 0

```

**Пояснение:** оба способа показывают один и тот же набор точек монтирования: `findmnt` выводит их деревом, `/proc/mounts` плоским списком. Каталога `/mnt/lab_mount` в обоих списках нет, потому что образ к этому моменту уже отмонтирован

---

## 9. Определение типа файловой системы для точки монтирования

**Команды:**

```bash
findmnt -n -o SOURCE,FSTYPE /
findmnt -n -o SOURCE,FSTYPE /proc
findmnt -n -o SOURCE,FSTYPE /sys
```

**Результат:**

```text
[student@student-25 ~]$ findmnt -n -o SOURCE,FSTYPE /
/dev/sda1 ext4
[student@student-25 ~]$ findmnt -n -o SOURCE,FSTYPE /proc
proc proc
[student@student-25 ~]$ findmnt -n -o SOURCE,FSTYPE /sys
sysfs sysfs

```

**Пояснение:** для корня `/` показано устройство и тип файловой системы (у дисковой это, например, `ext4`), а для `/proc` и `/sys` источником служит имя самой виртуальной файловой системы, блочного устройства у них нет.

---

## 10. Различия между дисковой и виртуальными файловыми системами

| Признак | Дисковая (`ext4`) | Виртуальные (`/proc`, `/sys`) |
|---|---|---|
| Где хранятся данные | на блочном устройстве | в памяти ядра, на диске их нет |
| Откуда берётся содержимое | его записывают пользователи и программы | ядро формирует его в момент чтения |
| Блочное устройство | требуется | не требуется (в `/proc/filesystems` помечены `nodev`) |
| После перезагрузки | данные сохраняются | содержимое создаётся заново при загрузке |
| Размер файлов | реальный | обычно показывается `0`, но при чтении файл выдаёт данные |
| Назначение | долговременное хранение файлов | интерфейс к ядру: состояние системы, процессов, устройств |
| Создание | командой `mkfs` | не создаются, ядро монтирует их само |

**Пример:** у `/proc/cpuinfo` нулевой размер, но при чтении он выдаёт данные о процессоре.

**Команды:**

```bash
ls -l /proc/cpuinfo
wc -c /proc/cpuinfo
```

**Результат:**

```text
[student@student-25 ~]$ ls -l /proc/cpuinfo
-r--r--r-- 1 root root 0 ноя 16 00:01 /proc/cpuinfo
[student@student-25 ~]$ wc -c /proc/cpuinfo
1157 /proc/cpuinfo
```

**Пояснение:** `ls` показывает размер `0`, а `wc -c` насчитывает `1157` байт, значит, содержимое появляется только при чтении. `/proc` в основном описывает процессы и общее состояние системы, `/sys` устройства, драйверы и их параметры.

---

## 11. Возврат системы в исходное состояние

**Команды:**

```bash
findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
sudo rmdir /mnt/lab_mount
command rm /tmp/lab_disk.img
ls -ld /mnt/lab_mount; ls -l /tmp/lab_disk.img
```

**Результат:**

```text
[student@student-25 ~]$ findmnt /mnt/lab_mount; echo "код возврата findmnt: $?"
код возврата findmnt: 1
[student@student-25 ~]$ sudo rmdir /mnt/lab_mount
[student@student-25 ~]$ command rm /tmp/lab_disk.img
[student@student-25 ~]$ ls -ld /mnt/lab_mount; ls -l /tmp/lab_disk.img
ls: невозможно получить доступ к '/mnt/lab_mount': Нет такого файла или каталога
ls: невозможно получить доступ к '/tmp/lab_disk.img': Нет такого файла или каталога
```

**Пояснение:** файловая система отмонтирована, каталог `/mnt/lab_mount` и образ `/tmp/lab_disk.img` удалены, обе команды `ls` сообщают, что таких объектов нет. Реальные диски в работе не использовались.

---