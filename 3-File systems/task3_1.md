# Практическая работа №3 (Часть 1): Файловые системы

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Виды, классификация и особенности файловых систем
**Файловая система (ФС)** — это способ организации, хранения, именования и доступа к данным на носителях информации или в оперативной памяти.

### Классификация файловых систем и их основные отличия
1. **Локальные (дисковые) файловые системы:** хранят данные на физических или виртуальных блочных устройствах (HDD, SSD, NVMe).
   * *Нежурналируемые (ext2, FAT32):* не ведут журнал изменений; при внезапном сбое питания требуют долгой полной проверки диска (`fsck`).
   * *Журналируемые (ext4, XFS, NTFS):* перед записью данных фиксируют планируемые изменения в специальном журнале, что обеспечивает быстрое восстановление целостности после сбоев.
   * *ФС с копированием при записи (Copy-on-Write — Btrfs, ZFS):* не перезаписывают существующие блоки на месте, поддерживают мгновенные снимки (snapshots), встроенное сжатие и проверку контрольных сумм.
2. **Сетевые (распределённые) файловые системы (NFS, CIFS/SMB, GlusterFS):** обеспечивают доступ к файлам, расположенным на удалённых серверах по сети, как к локальным каталогам.
3. **Виртуальные (псевдо-) файловые системы (procfs, sysfs, devtmpfs, cgroupfs):** не хранят файлы на диске — их содержимое динамически формируется ядром Linux в оперативной памяти для отображения состояния процессов, оборудования и параметров ядра.
4. **Файловые системы в оперативной памяти (tmpfs, ramfs):** хранят временные файлы напрямую в ОЗУ (и swap-разделе), обеспечивая максимальную скорость работы и полную очистку при перезагрузке.

### Файловые системы, используемые в Linux
* **ext4** — стандартная журналируемая ФС в большинстве дистрибутивов Linux (надёжная, универсальная).
* **XFS** — высокопроизводительная журналируемая ФС (используется по умолчанию в RHEL/CentOS/Rocky Linux, отлично работает с большими файлами).
* **Btrfs** — современная CoW-система с поддержкой снимков и программных RAID-массивов.
* **vfat (FAT32) / exFAT** — применяются для загрузочных разделов EFI (ESP) и съёмных USB-накопителей.
* **tmpfs, procfs, sysfs, devtmpfs** — системные виртуальные ФС.

---

## 2. Создание файловой системы и монтирование

### Как создать файловую систему на блочном устройстве?
Для форматирования раздела или диска используется утилита **`mkfs`** (или её специализированные варианты: `mkfs.ext4`, `mkfs.xfs`, `mkfs.vfat`).
* Пример создания файловой системы `ext4` на разделе `/dev/sdb1`:
  ```bash
  sudo mkfs.ext4 /dev/sdb1
  ```

### Что такое монтирование и как подключить файловую систему?
**Монтирование** — это процесс присоединения файловой системы, расположенной на устройстве или в сети, к единому дереву каталогов Linux в определённую директорию (**точку монтирования**).
* Разовое подключение выполняется командой **`mount`**:
  ```bash
  sudo mount /dev/sdb1 /mnt/data
  ```
* Для автоматического монтирования при каждой загрузке системы запись добавляется в конфигурационный файл **`/etc/fstab`** (с указанием UUID устройства, точки монтирования, типа ФС и опций).
* Отключение выполняется командой **`umount /mnt/data`**.

---

## 3. Анализ `procfs`, `sysfs`, `tmpfs` и `cifs`

### 6.1) Особенности каждой из файловых систем
* **`procfs` (тип `proc`):** виртуальная ФС, предоставляющая интерфейс к структурам данных ядра и запущенным процессам. Каждому процессу соответствует каталог `/proc/<PID>`, а в корне `/proc` находятся файлы со сводкой о железе и ядре (`/proc/cpuinfo`, `/proc/meminfo`, `/proc/uptime`).
* **`sysfs` (тип `sysfs`):** виртуальная ФС, экспортирующая в пространство пользователя структурированную иерархию устройств, шин, драйверов и модулей ядра (`/sys/class`, `/sys/block`, `/sys/devices`).
* **`tmpfs` (тип `tmpfs`):** временная ФС, размещаемая в оперативной памяти (и при нехватке ОЗУ — в пространстве подкачки swap). Содержимое полностью исчезает при перезагрузке.
* **`cifs` (Common Internet File System / SMB):** сетевая файловая система, позволяющая монтировать общие папки Windows и Samba-серверов в дерево каталогов Linux.

### 6.2) Точки монтирования в текущей системе
В текущей системе:
* **`procfs`** примонтирована в каталог **`/proc`**.
* **`sysfs`** примонтирована в каталог **`/sys`**.
* **`tmpfs`** примонтирована в каталоги **`/run`**, **`/dev/shm`**, **`/tmp`**, **`/run/user/1000`** и служебные каталоги `systemd` (`/run/credentials/...`).
* **`cifs`** в данный момент в системе не используется (сетевые папки SMB не примонтированы).

```text
[student@student-22 ~]$ mount | grep -E "type (proc|sysfs|tmpfs|cifs)\b"
runfs on /run type tmpfs (rw,relatime,mode=755,inode64)
proc on /proc type proc (rw,nosuid,noexec,relatime,gid=19)
sysfs on /sys type sysfs (rw,nosuid,nodev,noexec,relatime)
tmpfs on /dev/shm type tmpfs (rw,nosuid,nodev,inode64)
tmpfs on /run/credentials/systemd-journald.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /run/credentials/systemd-resolved.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /tmp type tmpfs (rw,nosuid,relatime,inode64)
tmpfs on /run/credentials/systemd-networkd.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /run/credentials/getty@tty1.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /run/user/1000 type tmpfs (rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,inode64)
```

---

## 4. Получение информации о процессоре и памяти через `/proc`
Чтение виртуальных файлов `/proc/cpuinfo` и `/proc/meminfo` позволяет получить сведения о характеристиках процессора (`Intel(R) Xeon(R) CPU X5675 @ 3.07GHz`, 1 ядро, кэш 16384 КБ) и состоянии оперативной памяти (`MemTotal: 1502576 kB`, `MemAvailable: 1279568 kB`):

```text
[student@student-22 ~]$ head -n 15 /proc/cpuinfo && head -n 10 /proc/meminfo
processor       : 0
vendor_id       : GenuineIntel
cpu family      : 6
model           : 44
model name      : Intel(R) Xeon(R) CPU           X5675  @ 3.07GHz
stepping        : 2
microcode       : 0x1f
cpu MHz         : 3066.774
cache size      : 16384 KB
physical id     : 0
siblings        : 1
core id         : 0
cpu cores       : 1
apicid          : 0
initial apicid  : 0
MemTotal:        1502576 kB
MemFree:         1274492 kB
MemAvailable:    1279568 kB
Buffers:           28192 kB
Cached:           101732 kB
SwapCached:            0 kB
Active:            80324 kB
Inactive:          72528 kB
Active(anon):        428 kB
Inactive(anon):    23064 kB
```

---

## 5. Текущие точки монтирования и определение типа ФС
Для вывода всех текущих точек монтирования использованы два способа:
1. Утилита **`findmnt`** (выводит наглядное дерево точек монтирования, источники и типы ФС).
2. Чтение файла **`/proc/mounts`** (показывает таблицу смонтированных ФС напрямую от ядра; аналогично работает команда `mount`).

Для определения типа файловой системы выбранной точки монтирования (`/`) использована команда **`df -T /`**, которая показала, что корневой каталог расположен на устройстве `/dev/sda1` и использует файловую систему **`ext4`**.

```text
[student@student-22 ~]$ findmnt && head -n 15 /proc/mounts && df -T /
TARGET                 SOURCE  FSTYPE OPTIONS
/                      /dev/sda1
                               ext4   rw,relatime
├─/proc                proc    proc   rw,nosuid,noexec,relatime,gid=19
│ └─/proc/sys/fs/binfmt_misc
│                      systemd-1
│                              autofs rw,relatime,fd=36,pgrp=1,timeout=0,min
├─/dev                 udevfs  devtmp rw,relatime,size=5120k,nr_inodes=18445
│ ├─/dev/shm           tmpfs   tmpfs  rw,nosuid,nodev,inode64
│ ├─/dev/pts           devpts  devpts rw,nosuid,noexec,relatime,gid=5,mode=6
│ ├─/dev/mqueue        mqueue  mqueue rw,nosuid,nodev,noexec,relatime
│ └─/dev/hugepages     hugetlbfs
│                              hugetl rw,nosuid,nodev,noexec,relatime,pagesize=2M
├─/run                 runfs   tmpfs  rw,relatime,mode=755,inode64
│ ├─/run/credentials/systemd-journald.service
│ │                    tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymf
│ ├─/run/user/1000     tmpfs   tmpfs  rw,nosuid,nodev,relatime,size=150256k,
│ ├─/run/credentials/systemd-resolved.service
│ │                    tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymf
│ ├─/run/credentials/systemd-networkd.service
│ │                    tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymf
│ └─/run/credentials/getty@tty1.service
│                      tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymf
├─/sys                 sysfs   sysfs  rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/security
│ │                    securityfs
│ │                            securi rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/cgroup     cgroup2 cgroup rw,nosuid,nodev,noexec,relatime,nsdele
│ ├─/sys/fs/pstore     pstore  pstore rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/bpf        bpf     bpf    rw,nosuid,nodev,noexec,relatime,mode=7
│ ├─/sys/kernel/tracing
│ │                    tracefs tracef rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/debug  debugfs debugf rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/config configfs
│ │                            config rw,nosuid,nodev,noexec,relatime
│ └─/sys/fs/fuse/connections
│                      fusectl fusect rw,nosuid,nodev,noexec,relatime
└─/tmp                 tmpfs   tmpfs  rw,nosuid,relatime,inode64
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
systemd-1 /proc/sys/fs/binfmt_misc autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2612 0 0
tmpfs /run/credentials/systemd-journald.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tracefs /sys/kernel/tracing tracefs rw,nosuid,nodev,noexec,relatime 0 0
debugfs /sys/kernel/debug debugfs rw,nosuid,nodev,noexec,relatime 0 0
Filesystem Type Size Used Avail Use% Mounted on
/dev/sda1 ext4 15G 974M 14G 7% /
```
## 6. Различия между обычной дисковой ФС и виртуальными ФС `/proc` и `/sys`
* **Хранение данных:** обычная дисковая ФС (например, `ext4`) хранит реальные файлы и метаданные на постоянном физическом носителе (диске), поэтому данные сохраняются после выключения питания. Файлы в `/proc` и `/sys` физически на диске не существуют — они генерируются ядром Linux «на лету» в оперативной памяти в момент обращения к ним.
* **Назначение:** дисковая ФС предназначена для долговременного хранения пользовательских файлов, программ и конфигураций, тогда как `/proc` и `/sys` служат программным интерфейсом между ядром и пользователем для мониторинга процессов/оборудования и изменения параметров работы ядра в реальном времени (например, через `/proc/sys` или `/sys/class`).