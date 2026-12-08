# Файловые системы

## 1. Какие файловые системы вы знаете?

К наиболее распространённым файловым системам относятся:
- **Linux / Unix:** `ext2`, `ext3`, `ext4`, `XFS`, `Btrfs`, `ZFS`, `F2FS`.
- **Windows:** `NTFS`, `FAT32`, `exFAT`, `ReFS`.
- **macOS:** `APFS`, `HFS+`.
- **Сетевые и распределённые:** `NFS`, `CIFS / SMB`, `SSHFS`, `CephFS`, `GlusterFS`.
- **Оптические и архивные:** `ISO 9660`, `UDF`, `SquashFS`.
- **Псевдо- и виртуальные ФС ядра / ОЗУ:** `procfs` (`proc`), `sysfs`, `tmpfs`, `devtmpfs`, `cgroup2`.

## 2. Классификация файловых систем и их основные отличия

Файловые системы можно классифицировать по нескольким ключевым признакам:

1. **По месту хранения данных:**
   - **Дисковые (локальные):** хранят данные на физических блочных устройствах (HDD, SSD, NVMe, флеш-накопителях) — например, `ext4`, `XFS`, `NTFS`.
   - **Сетевые:** предоставляют доступ к файлам на удалённом сервере по сети — например, `NFS`, `CIFS/SMB`.
   - **Виртуальные (псевдофайловые системы):** не хранят файлы на диске, а работают в оперативной памяти или формируют интерфейс к структурам ядра Linux — например, `tmpfs`, `procfs`, `sysfs`.
2. **По наличию журналирования:**
   - **Нежурналируемые (`ext2`, `FAT32`):** при внезапном отключении питания требуют длительной полной проверки целостности (`fsck`) и подвержены потере данных.
   - **Журналируемые (`ext3`, `ext4`, `XFS`, `NTFS`):** записывают планируемые изменения метаданных (или данных) в специальный журнал до их фиксации, что обеспечивает быстрое восстановление после сбоев.
3. **По архитектуре работы с блоками:**
   - **Классические (перезапись на месте):** `ext4`, `XFS`.
   - **С поддержкой Copy-on-Write (CoW):** `Btrfs`, `ZFS` — при изменении данных записывают новый блок без затирания старого, поддерживая мгновенные снимки (snapshots) и контроль контрольных сумм.

## 3. Какие файловые системы обычно используются в Linux?

- **`ext4`** — стандартная журналируемая файловая система по умолчанию для большинства дистрибутивов Linux (надёжная, универсальная, простая в обслуживании).
- **`XFS`** — высокопроизводительная 64-битная журналируемая ФС, часто используется в корпоративных серверах (RHEL, Rocky, ALT Server) и при работе с большими файлами.
- **`Btrfs`** — современная ФС с механизмом Copy-on-Write, встроенными снимками (snapshots), сжатием и управлением томами.
- **`vfat` (`FAT32`)** — обязательно используется для системного раздела загрузки **EFI (ESP)** (`/boot/efi`).
- **`tmpfs`, `procfs`, `sysfs`, `devtmpfs`** — системные виртуальные ФС для работы ядра, устройств и временных файлов.

## 4. Как создать файловую систему на блочном устройстве?

Для создания (форматирования) файловой системы на разделе или блочном устройстве используется семейство утилит **`mkfs`** (`mkfs.<тип_ФС>` или `mkfs -t <тип_ФС>`). Например:
- создание `ext4` на разделе `/dev/sdb1`:
  ```bash
  sudo mkfs.ext4 /dev/sdb1
  ```
- создание `XFS` на разделе `/dev/sdb1`:
  ```bash
  sudo mkfs.xfs /dev/sdb1
  ```
- создание `FAT32` (например, для EFI-раздела):
  ```bash
  sudo mkfs.vfat -F 32 /dev/sdb1
  ```

## 5. Что такое монтирование и как подключить файловую систему в систему?

**Монтирование** — это процесс логического подключения файловой системы (расположенной на блочном устройстве, в образе или по сети) к определённому существующему каталогу (**точке монтирования**) в едином дереве каталогов Linux (начинающемся от `/`). После монтирования содержимое носителя становится доступным через этот каталог.

- **Временное подключение** выполняется командой `mount`:
  ```bash
  sudo mount /dev/sdb1 /mnt/data
  ```
  *(Отключение выполняется командой `sudo umount /mnt/data`).*
- **Постоянное подключение при загрузке ОС** настраивается добавлением записи (с указанием `UUID`, точки монтирования, типа ФС и опций) в конфигурационный файл **`/etc/fstab`**, после чего конфигурация применяется командой `sudo mount -a`.

## 6. Рассмотрение `procfs`, `sysfs`, `tmpfs` и `cifs`

### 6.1) Особенности каждой из них
- **`procfs` (`proc`):** виртуальная файловая система ядра, предоставляющая интерфейс к информации о запущенных процессах (каталоги с числовыми PID) и параметрах работы ядра и оборудования (`/proc/cpuinfo`, `/proc/meminfo`, `/proc/sys`). Файлы генерируются ядром динамически при чтении и занимают `0` байт на диске.
- **`sysfs`:** виртуальная файловая система ядра (монтируется в `/sys`), которая в строго структурированном иерархическом виде отражает модель устройств системы, шин, драйверов, модулей ядра и параметров энергопитания.
- **`tmpfs`:** временная файловая система, хранящая файлы и каталоги непосредственно в оперативной памяти (и при нехватке ОЗУ — в разделе подкачки `swap`). Обеспечивает очень высокую скорость чтения/записи; все данные в ней автоматически очищаются при перезагрузке системы.
- **`cifs` (Common Internet File System / SMB):** сетевая файловая система, позволяющая монтировать по сети общие папки и принтеры с серверов Windows, Samba или NAS-хранилищ в локальное дерево каталогов Linux.

### 6.2) Точки монтирования этих файловых систем в текущей системе

Использованная команда:

```bash
findmnt -t proc,sysfs,tmpfs,cifs
```

Полученный результат:

```text
TARGET                                SOURCE FSTYPE OPTIONS
/proc                                 proc   proc   rw,nosuid,noexec,relatime,gid=19
/dev/shm                              tmpfs  tmpfs  rw,nosuid,nodev,inode64
/run                                  runfs  tmpfs  rw,relatime,mode=755,inode64
├─/run/user/1000                      tmpfs  tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,ino
├─/run/credentials/systemd-journald.service
│                                     tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode
├─/run/credentials/systemd-resolved.service
│                                     tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode
├─/run/credentials/systemd-networkd.service
│                                     tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode
└─/run/credentials/getty@tty1.service tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode
/sys                                  sysfs  sysfs  rw,nosuid,nodev,noexec,relatime
/tmp                                  tmpfs  tmpfs  rw,nosuid,relatime,inode64
```

Краткое пояснение результата: в системе примонтированы `procfs` (`/proc`), `sysfs` (`/sys`) и несколько экземпляров `tmpfs` (`/dev/shm`, `/run`, `/tmp`, `/run/user/1000`, `/run/credentials/...`). Сетевая файловая система `cifs` в данной конфигурации не используется.

## 7. Получение информации о системе через виртуальные файловые системы

### 7.1) Информация о процессоре

Использованная команда:

```bash
head -n 15 /proc/cpuinfo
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
```

### 7.2) Информация о состоянии памяти

Использованная команда:

```bash
head -n 10 /proc/meminfo
```

Полученный результат:

```text
MemTotal:        1502576 kB
MemFree:         1270896 kB
MemAvailable:    1279648 kB
Buffers:           29308 kB
Cached:           104216 kB
SwapCached:            0 kB
Active:            81720 kB
Inactive:          75024 kB
Active(anon):        436 kB
Inactive(anon):    23348 kB
```

## 8. Вывод списка всех текущих точек монтирования двумя разными способами

### Способ 1: утилита `df -hT` (с отображением типа ФС и занятого пространства)

Использованная команда:

```bash
df -hT
```

Полученный результат:

```text
Filesystem     Type      Size  Used Avail Use% Mounted on
udevfs         devtmpfs  5.0M     0  5.0M   0% /dev
runfs          tmpfs     734M  560K  734M   1% /run
/dev/sda1      ext4       15G  974M   14G   7% /
tmpfs          tmpfs     734M     0  734M   0% /dev/shm
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs          tmpfs     734M     0  734M   0% /tmp
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-resolved.service
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/systemd-networkd.service
tmpfs          tmpfs     1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs          tmpfs     147M  4.0K  147M   1% /run/user/1000
```

### Способ 2: чтение виртуального файла ядра `/proc/mounts`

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
pstore /sys/fs/pstore pstore rw,nosuid,nodev,noexec,relatime 0 0
bpf /sys/fs/bpf bpf rw,nosuid,nodev,noexec,relatime,mode=700 0 0
systemd-1 /proc/sys/fs/binfmt_misc autofs rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2609 0 0
hugetlbfs /dev/hugepages hugetlbfs rw,nosuid,nodev,relatime,pagesize=2M 0 0
mqueue /dev/mqueue mqueue rw,nosuid,nodev,noexec,relatime 0 0
debugfs /sys/kernel/debug debugfs rw,nosuid,nodev,noexec,relatime 0 0
tracefs /sys/kernel/tracing tracefs rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /run/credentials/systemd-journald.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
configfs /sys/kernel/config configfs rw,nosuid,nodev,noexec,relatime 0 0
fusectl /sys/fs/fuse/connections fusectl rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /tmp tmpfs rw,nosuid,relatime,inode64 0 0
tmpfs /run/credentials/systemd-resolved.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/credentials/systemd-networkd.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/credentials/getty@tty1.service tmpfs ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap 0 0
tmpfs /run/user/1000 tmpfs rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,inode64 0 0
```

Критерий приёмки

• Перечень рассмотренных типов файловых систем: приведён в пунктах 1–3 и 6.
• Вывод точек монтирования procfs, sysfs, tmpfs и cifs: приведён с помощью findmnt -t proc,sysfs,tmpfs,cifs (пункт 6.2).
• Вывод информации о CPU через /proc: приведён из /proc/cpuinfo (пункт 7.1).
• Вывод информации о памяти через /proc: приведён из /proc/meminfo (пункт 7.2).
• Два разных способа вывести текущие точки монтирования: выполнены (df -hT и cat /proc/mounts, пункт 8).
• Пример определения типа файловой системы для выбранной точки монтирования: по выводу df -hT (и /proc/mounts) для корневой точки монтирования / определён тип файловой системы ext4 (устройство /dev/sda1).
• Различия между обычной дисковой ФС и виртуальными ФС /proc и /sys:
	• Обычная дисковая ФС (например, ext4): управляет постоянным хранением пользовательских и системных файлов на физическом носителе (блочном устройстве); данные сохраняются после перезагрузки.
	• Виртуальные ФС /proc и /sys: не занимают места на диске и существуют исключительно в оперативной памяти; их файлы являются программным интерфейсом ядра Linux, позволяющим читать актуальное состояние процессов/оборудования и изменять параметры ядра на лету.
