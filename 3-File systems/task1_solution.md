## 1. Какие файловые системы вы знаете?

- **Дисковые ФС:** `ext4`, `ext3`, `ext2`, `XFS`, `Btrfs`, `ZFS`, `F2FS`, `NTFS`, `FAT32`, `exFAT`, `ISO 9660`.
- **Сетевые ФС:** `NFS`, `CIFS/SMB`, `SSHFS`, `GlusterFS`, `CephFS`.
- **ФС в оперативной памяти:** `tmpfs`, `ramfs`.
- **Виртуальные ФС ядра:** `procfs` (`proc`), `sysfs`, `devtmpfs`, `cgroup2`, `debugfs`, `tracefs`.

## 2. Классификация файловых систем и основные отличия

Файловые системы можно классифицировать по месту хранения данных и назначению:
1. **Локальные дисковые ФС** (`ext4`, `XFS`, `Btrfs`, `NTFS`, `FAT32`) - хранят данные на физических или виртуальных блочных устройствах (HDD, SSD, NVMe). Отличаются поддержкой журналирования (устойчивость к сбоям), прав доступа POSIX, снапшотов, сжатия, максимальным размером тома и файлов.
2. **Сетевые ФС** (`NFS`, `CIFS/SMB`) - предоставляют доступ к каталогам и файлам, расположенным на удалённом сервере по сети.
3. **ФС в оперативной памяти** (`tmpfs`, `ramfs`) - хранят файлы в RAM (и swap для `tmpfs`), обеспечивают высокую скорость работы, но не сохраняют данные после перезагрузки.
4. **Виртуальные ФС** (`procfs`, `sysfs`, `devtmpfs`) - не хранят данные на диске и не занимают дисковое пространство; они динамически формируются ядром Linux в виде файлов и каталогов для чтения состояния системы и управления параметрами ядра/устройств.

## 3. Какие файловые системы обычно используются в Linux?

- `ext4` - наиболее распространённая универсальная журналируемая ФС по умолчанию во многих дистрибутивах Linux.
- `XFS` - высокопроизводительная журналируемая ФС для серверов и больших томов.
- `Btrfs` - современная CoW-ФС с поддержкой снапшотов, подтомов и встроенного сжатия.
- `vfat` (`FAT32`) - используется для раздела загрузки EFI.
- `tmpfs`, `procfs`, `sysfs`, `devtmpfs` - системные и виртуальные ФС для работы ядра, устройств и временных файлов.

## 4. Как создать файловую систему на блочном устройстве?

Для создания (форматирования) файловой системы на блочном устройстве или разделе используется утилита `mkfs` (от *make filesystem*):

```bash
sudo mkfs.ext4 /dev/sdX1
# или
sudo mkfs -t xfs /dev/sdX1
```

## 5. Что такое монтирование и как подключить файловую систему в систему?

**Монтирование** - это процесс привязки файловой системы (раздела диска, образа или сетевого ресурса) к определённому каталогу в едином дереве каталогов Linux.

- Для временного подключения до перезагрузки используется команда `mount`:
  ```bash
  sudo mount /dev/sdX1 /mnt/data
  ```
- Для постоянного автоматического подключения при загрузке системы запись добавляется в файл `/etc/fstab`.

## 6. Рассмотрение `procfs`, `sysfs`, `tmpfs` и `cifs`

### 6.1. Особенности каждой из них

- **`procfs`** - виртуальная ФС, предоставляющая интерфейс к информации о запущенных процессах и о ресурсах/параметрах ядра.
- **`sysfs`** - виртуальная ФС, отображающая иерархию аппаратных устройств, драйверов, шин и параметров ядра.
- **`tmpfs`** - файловая система, размещаемая в оперативной памяти (и области подкачки при необходимости). Используется для временных и служебных файлов; содержимое теряется при перезагрузке.
- **`cifs`** - сетевая файловая система (протокол SMB/CIFS), позволяющая монтировать общие каталоги Windows и Samba-серверов по сети.

### 6.2. Точки монтирования в текущей системе

Использованная команда:

```bash
mount | grep -E 'type (proc|sysfs|tmpfs|cifs)\b'
```

Полученный результат:

```text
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

- `procfs` смонтирована в `/proc`.
- `sysfs` смонтирована в `/sys`.
- `tmpfs` смонтирована в `/run`, `/dev/shm`, `/tmp`, `/run/user/1000` и каталоги `/run/credentials/*`.
- `cifs` в данной системе не смонтирована.

## 7. Получение информации о системе через виртуальные файловые системы

### 7.1. Информация о процессоре

Использованная команда:

```bash
head -n 25 /proc/cpuinfo
```

Полученный результат:

```text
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
fpu             : yes
fpu_exception   : yes
cpuid level     : 11
wp              : yes
flags           : fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush mmx fxsr sse sse2 syscall nx pdpe1gb rdtscp lm constant_tsc arch_perfmon rep_good nopl xtopology cpuid tsc_known_freq pni pclmulqdq vmx ssse3 cx16 pdcm pcid sse4_1 sse4_2 x2apic popcnt tsc_deadline_timer aes hypervisor lahf_lm cpuid_fault pti ssbd ibrs ibpb stibp tpr_shadow flexpriority ept vpid tsc_adjust arat vnmi umip flush_l1d arch_capabilities
vmx flags       : vnmi preemption_timer invvpid ept_x_only ept_1gb flexpriority tsc_offset vtpr mtf vapic ept vpid unrestricted_guest shadow_vmcs
bugs            : cpu_meltdown spectre_v1 spectre_v2 spec_store_bypass l1tf mds swapgs mmio_unknown bhi ibpb_no_ret
bogomips        : 6133.54
clflush size    : 64
cache_alignment : 64
```

### 7.2. Информация о состоянии памяти

Использованная команда:

```bash
head -n 15 /proc/meminfo
```

Полученный результат:

```text
MemTotal:        1502576 kB
MemFree:         1285568 kB
MemAvailable:    1290044 kB
Buffers:           28164 kB
Cached:           101180 kB
SwapCached:            0 kB
Active:            80968 kB
Inactive:          71532 kB
Active(anon):        428 kB
Inactive(anon):    23296 kB
Active(file):      80540 kB
Inactive(file):    48236 kB
Unevictable:           0 kB
Mlocked:               0 kB
SwapTotal:             0 kB
```

## 8. Список всех текущих точек монтирования двумя разными способами

### Способ 1: `findmnt`

Использованная команда:

```bash
findmnt
```

Полученный результат:

```text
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
│ ├─/dev/hugepages          hugetlbfs
│ │                                 hugetl rw,nosuid,nodev,relatime,pagesize=2M
│ └─/dev/mqueue             mqueue  mqueue rw,nosuid,nodev,noexec,relatime
├─/run                      runfs   tmpfs  rw,relatime,mode=755,inode64
│ ├─/run/credentials/systemd-journald.service
│ │                         tmpfs   tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_i
│ ├─/run/user/1000          tmpfs   tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=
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
│ ├─/sys/kernel/tracing     tracefs tracef rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/debug       debugfs debugf rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/config      configfs
│ │                                 config rw,nosuid,nodev,noexec,relatime
│ └─/sys/fs/fuse/connections
│                           fusectl fusect rw,nosuid,nodev,noexec,relatime
└─/tmp                      tmpfs   tmpfs  rw,nosuid,relatime,inode64
```

### Способ 2: `cat /proc/mounts`

Использованная команда:

```bash
cat /proc/mounts
```

Полученный результат:

```text
udevfs /dev devtmpfs rw,relatime,size=5120k,nr_inodes=184459,mode=755,inode64 0 0
runfs /run tmpfs rw,relatime,mode=755,inode64 0 0
/dev/sda1 / ext4 rw,relatime 0 0
proc /proc proc rw,nosuid,noexec,relatime,gid=19 0 0
sysfs /sys sysfs rw,nosuid,nodev,noexec,relatime 0 0
securityfs /sys/kernel/security securityfs rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /dev/shm tmpfs rw,nosuid,nodev,inode64 0 0
devpts /dev/pts devpts rw,nosuid,noexec,relatime,gid=5,mode=620,ptmxmode=666 0 0
cgroup2 /sys/fs/cgroup cgroup2 rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot 0 0
pstore /sys/fs/pstore pstore rw,nosuid,noexec,relatime 0 0
bpf /sys/fs/bpf bpf rw,nosuid,nodev,noexec,relatime,mode=700 0 0
systemd-1 /proc/sys/fs/binfmt_misc autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2617 0 0
tmpfs /run/credentials/systemd-journald.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
hugetlbfs /dev/hugepages hugetlbfs rw,nosuid,nodev,relatime,pagesize=2M 0 0
mqueue /dev/mqueue mqueue rw,nosuid,nodev,noexec,relatime 0 0
tracefs /sys/kernel/tracing tracefs rw,nosuid,nodev,noexec,relatime 0 0
debugfs /sys/kernel/debug debugfs rw,nosuid,nodev,noexec,relatime 0 0
configfs /sys/kernel/config configfs rw,nosuid,nodev,noexec,relatime 0 0
fusectl /sys/fs/fuse/connections fusectl rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /run/credentials/systemd-resolved.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /tmp tmpfs rw,nosuid,relatime,inode64 0 0
tmpfs /run/credentials/systemd-networkd.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/credentials/getty@tty1.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/user/1000 tmpfs rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,inode64 0 0
```

## Определение типа файловой системы для выбранной точки монтирования

Для корневой точки монтирования `/` тип файловой системы определён с помощью `df -T /`:

```bash
df -T /
```

Полученный результат:

```text
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda1      ext4   15G  975M   14G   7% /
```

Точка монтирования `/` расположена на устройстве `/dev/sda1` с типом файловой системы **`ext4`**.

## Различия между обычной дисковой ФС и виртуальными ФС `/proc` и `/sys`

- **Обычная дисковая ФС** хранит постоянные пользовательские и системные файлы на физическом/виртуальном диске, занимает место на накопителе и сохраняет данные после перезагрузки.
- **Виртуальные ФС `/proc` и `/sys`** существуют только в оперативной памяти как интерфейс к ядру Linux. Их файлы генерируются ядром динамически при обращении и не занимают дискового пространства: `/proc` отражает процессы и состояние/настройки ядра, а `/sys` - структуру устройств, шин и драйверов.