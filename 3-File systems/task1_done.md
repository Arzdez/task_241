# Каржавина Жанна 241 группа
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

## 1–3. Виды файловых систем, их классификация и применение в Linux

* **Известные файловые системы (пункт 1):**
  * Для Linux: `ext2`, `ext3`, `ext4`, `XFS`, `Btrfs`, `ZFS`.
  * Для Windows: `NTFS`, `FAT32`, `exFAT`.
  * Для macOS: `APFS`, `HFS+`.
  * Сетевые и виртуальные: `NFS`, `CIFS/SMB`, `procfs`, `sysfs`, `tmpfs`, `ISO 9660` (для CD/DVD).

* **Классификация файловых систем и их основные отличия (пункт 2):**
  1. **Дисковые (локальные):** хранят данные на физических накопителях (SSD, HDD, флешках). Бывают *журналируемыми* (ведут журнал изменений для быстрого восстановления после сбоев питания — например, `ext4`, `XFS`, `NTFS`) и *нежурналируемыми* (устаревшие, без защиты от сбоев — `ext2`, `FAT32`).
  2. **Сетевые (распределённые):** позволяют работать с файлами на удалённом сервере по сети как с локальными (`NFS` в Linux, `CIFS/SMB` в Windows/Linux).
  3. **Виртуальные (псевдофайловые):** не занимают места на диске; существуют только в оперативной памяти и создаются ядром на лету для обмена данными между ядром и пользователем (`procfs`, `sysfs`, `tmpfs`).
  4. **Файловые системы оптических дисков и образов:** предназначены для чтения неизменяемых носителей (`ISO 9660`, `UDF`).

* **Файловые системы, используемые в Linux (пункт 3):**
  Основными стандартными файловыми системами в современных дистрибутивах Linux являются **`ext4`** (универсальная, надёжная, используется по умолчанию в Ubuntu/Debian) и **`XFS`** (высокопроизводительная система для больших объёмов данных, используется по умолчанию в RHEL, CentOS, Rocky/AlmaLinux). Также активно применяется **`Btrfs`** (поддерживает снимки состояния и сжатие).

---

## 4–5. Создание файловой системы и монтирование

* **Создание файловой системы на блочном устройстве (пункт 4):**
  Используется утилита **`mkfs`** (*make filesystem* — форматирование раздела). Например:
  * `sudo mkfs.ext4 /dev/sdb1` — создаёт файловую систему `ext4` на разделе `/dev/sdb1`;
  * `sudo mkfs.xfs /dev/sdb1` — создаёт файловую систему `XFS`.

* **Что такое монтирование и как подключить файловую систему (пункт 5):**
  **Монтирование** — это процесс подключения файловой системы (раздела диска, флешки, сетевой папки) к определённому каталогу в едином дереве каталогов Linux (такой каталог называется *точкой монтирования*).
  * Для временного подключения используется команда **`mount`**: `sudo mount /dev/sdb1 /mnt/data` (отключение — `sudo umount /mnt/data`).
  * Для постоянного автоматического подключения при загрузке системы запись добавляется в конфигурационный файл **`/etc/fstab`**.

---

## 6. Особенности `procfs`, `sysfs`, `tmpfs`, `cifs` и поиск их точек монтирования

* **Особенности каждой файловой системы (пункт 6.1):**
  * **`procfs`** (`/proc`) — виртуальная файловая система, предоставляющая интерфейс к структурам данных ядра и информации о запущенных процессах (каждый процесс представлен папкой с его PID) и оборудовании.
  * **`sysfs`** (`/sys`) — виртуальная файловая система, отображающая иерархию подключённых к компьютеру устройств, драйверов и модулей ядра в виде каталогов и файлов настройки.
  * **`tmpfs`** — временная файловая система, размещающая файлы непосредственно в оперативной памяти (RAM) или разделе подкачки (swap). Обеспечивает очень высокую скорость работы, но все данные в ней очищаются при перезагрузке.
  * **`cifs`** (*Common Internet File System* / SMB) — сетевая файловая система, позволяющая подключать общие сетевые папки Windows или Samba-серверов в каталог Linux.

* **Различия между дисковой ФС и виртуальными `/proc`, `/sys` (критерий приёмки):**
  Обычная дисковая ФС (`ext4`, `XFS`) хранит реальные пользовательские и системные файлы на физическом носителе, и данные сохраняются после выключения питания. Виртуальные ФС (`/proc` и `/sys`) не хранятся на диске вообще — некоторые их файлы имеют нулевой размер и генерируются ядром Linux в момент обращения к ним, показывая текущее состояние системы в реальном времени.

**Команды (пункт 6.2 — поиск точек монтирования `proc`, `sysfs`, `tmpfs`, `cifs`):**
```bash
findmnt -t proc,sysfs,tmpfs,cifs
```

**Результат:**
```text
[student@student-15 ~]$ findmnt -t proc,sysfs,tmpfs,cifs
TARGET                            SOURCE FSTYPE OPTIONS
/proc                             proc   proc   rw,nosuid,noexec,relatime,gid=19
/dev/shm                          tmpfs  tmpfs  rw,nosuid,nodev,inode64
/run                              runfs  tmpfs  rw,relatime,mode=755,inode64
├─/run/user/1000                  tmpfs  tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,
├─/run/credentials/systemd-journald.service
│                                 tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mo
├─/run/credentials/systemd-resolved.service
│                                 tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mo
├─/run/credentials/systemd-networkd.service
│                                 tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mo
└─/run/credentials/getty@tty1.service
                                  tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mo
/sys                              sysfs  sysfs  rw,nosuid,nodev,noexec,relatime
/tmp                              tmpfs  tmpfs  rw,nosuid,relatime,inode64
```

**Пояснение:** Утилита `findmnt` с флагом `-t` фильтрует дерево монтирования по указанным типам файловых систем. Вывод показывает, что `proc` примонтирована в `/proc`, `sysfs` — в `/sys`, а `tmpfs` используется для временных системных каталогов (`/dev/shm`, `/run` и др.). Сетевая ФС `cifs` в данный момент в системе не подключена (строки с `cifs` отсутствуют).

---

## 7. Получение информации об оборудовании через `/proc`

**Команды (пункты 7.1 и 7.2):**
```bash
head -n 15 /proc/cpuinfo
head -n 10 /proc/meminfo
```

**Результат:**
```text
[student@student-15 ~]$ head -n 15 /proc/cpuinfo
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
[student@student-15 ~]$ head -n 10 /proc/meminfo
MemTotal:        1502576 kB
MemFree:         1281632 kB
MemAvailable:    1288448 kB
Buffers:           28952 kB
Cached:           102740 kB
SwapCached:            0 kB
Active:            77128 kB
Inactive:          77844 kB
Active(anon):        440 kB
Inactive(anon):    23408 kB
```

**Пояснение:**
* Файл **`/proc/cpuinfo`** содержит подробные характеристики процессора (модель, архитектуру, тактовую частоту, объём кэша). Команда `head -n 15` выводит первые 15 строк с основными параметрами ядра CPU.
* Файл **`/proc/meminfo`** отображает текущее состояние оперативной памяти и области подкачки (`MemTotal` — всего памяти, `MemFree` — свободно, `MemAvailable` — доступно для запуска программ). Команда `head -n 10` выводит верхние 10 ключевых показателей.

---

## 8. Список всех точек монтирования двумя способами и определение типа ФС

**Команды:**
```bash
# Способ 1: вывод полного дерева монтирования через findmnt
findmnt

# Способ 2: вывод списка подключённых ФС через утилиту mount
mount | head -n 20

# Определение типа файловой системы для корневого каталога / и каталога /proc
df -T /
findmnt -n -o FSTYPE /proc
```

**Результат:**
```text
[student@student-15 ~]$ findmnt
TARGET                           SOURCE  FSTYPE     OPTIONS
/                                /dev/sda1
                                         ext4       rw,relatime
├─/proc                          proc    proc       rw,nosuid,noexec,relatime,gid=19
│ └─/proc/sys/fs/binfmt_misc     systemd-1
│                                        autofs     rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe
├─/dev                           udevfs  devtmpfs   rw,relatime,size=5120k,nr_inodes=184459,mode=755,inode64
│ ├─/dev/shm                     tmpfs   tmpfs      rw,nosuid,nodev,inode64
│ ├─/dev/pts                     devpts  devpts     rw,nosuid,noexec,relatime,gid=5,mode=620,ptmxmode=666
│ ├─/dev/mqueue                  mqueue  mqueue     rw,nosuid,nodev,noexec,relatime
│ └─/dev/hugepages               hugetlbfs
│                                        hugetlbfs  rw,nosuid,nodev,relatime,pagesize=2M
├─/run                           runfs   tmpfs      rw,relatime,mode=755,inode64
│ ├─/run/user/1000               tmpfs   tmpfs      rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1
│ ├─/run/credentials/systemd-journald.service
│ │                              tmpfs   tmpfs      ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=102
│ ├─/run/credentials/systemd-resolved.service
│ │                              tmpfs   tmpfs      ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=102
│ ├─/run/credentials/systemd-networkd.service
│ │                              tmpfs   tmpfs      ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=102
│ └─/run/credentials/getty@tty1.service
│                                tmpfs   tmpfs      ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=102
├─/sys                           sysfs   sysfs      rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/security         securityfs
│ │                                      securityfs rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/cgroup               cgroup2 cgroup2    rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot
│ ├─/sys/fs/pstore               pstore  pstore     rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/bpf                  bpf     bpf        rw,nosuid,nodev,noexec,relatime,mode=700
│ ├─/sys/kernel/tracing          tracefs tracefs    rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/config           configfs
│ │                                      configfs   rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/debug            debugfs debugfs    rw,nosuid,nodev,noexec,relatime
│ └─/sys/fs/fuse/connections     fusectl fusectl    rw,nosuid,nodev,noexec,relatime
└─/tmp                           tmpfs   tmpfs      rw,nosuid,relatime,inode64

[student@student-15 ~]$ mount | head -n 20
udevfs on /dev type devtmpfs (rw,relatime,size=5120k,nr_inodes=184459,mode=755,inode64)
runfs on /run type tmpfs (rw,relatime,mode=755,inode64)
/dev/sda1 on / type ext4 (rw,relatime)
proc on /proc type proc (rw,nosuid,noexec,relatime,gid=19)
sysfs on /sys type sysfs (rw,nosuid,nodev,noexec,relatime)
securityfs on /sys/kernel/security type securityfs (rw,nosuid,nodev,noexec,relatime)
tmpfs on /dev/shm type tmpfs (rw,nosuid,nodev,inode64)
devpts on /dev/pts type devpts (rw,nosuid,noexec,relatime,gid=5,mode=620,ptmxmode=666)
cgroup2 on /sys/fs/cgroup type cgroup2 (rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot)
pstore on /sys/fs/pstore type pstore (rw,nosuid,nodev,noexec,relatime)
bpf on /sys/fs/bpf type bpf (rw,nosuid,nodev,noexec,relatime,mode=700)
systemd-1 on /proc/sys/fs/binfmt_misc type autofs (rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2616)
tmpfs on /run/credentials/systemd-journald.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
mqueue on /dev/mqueue type mqueue (rw,nosuid,nodev,noexec,relatime)
hugetlbfs on /dev/hugepages type hugetlbfs (rw,nosuid,nodev,relatime,pagesize=2M)
tracefs on /sys/kernel/tracing type tracefs (rw,nosuid,nodev,noexec,relatime)
configfs on /sys/kernel/config type configfs (rw,nosuid,nodev,noexec,relatime)
debugfs on /sys/kernel/debug type debugfs (rw,nosuid,nodev,noexec,relatime)
fusectl on /sys/fs/fuse/connections type fusectl (rw,nosuid,nodev,noexec,relatime)
tmpfs on /run/credentials/systemd-resolved.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)

[student@student-15 ~]$ df -T /
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sda1      ext4   15G  974M   14G   7% /

[student@student-15 ~]$ findmnt -n -o FSTYPE /proc
proc
```

**Пояснение:**
* **Способ 1 (`findmnt`)** выводит наглядную древовидную структуру всех точек монтирования (`TARGET`), источников (`SOURCE`), типов файловых систем (`FSTYPE`) и параметров подключения (`OPTIONS`).
* **Способ 2 (`mount`)** выводит классический построчный список всех смонтированных файловых систем в системе (с помощью `head -n 20` мы ограничили вывод первыми 20 строками для наглядности).
* **Определение типа ФС для выбранной точки монтирования:** Команда `df -T /` показывает тип файловой системы для корневого раздела `/` (столбец `Type`, например `xfs` или `ext4`), а команда `findmnt -n -o FSTYPE /proc` выводит точный тип файловой системы для точки `/proc` (`proc`).
