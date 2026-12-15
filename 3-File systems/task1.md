# файловые системы

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/3-File%20systems/task1.md)

## 1. какие файловые системы бывают?

В Linux есть дисковые ФС (ext4, XFS, Btrfs), сетевые (например, CIFS для ресурсов SMB) и виртуальные (procfs, sysfs, tmpfs). Тип ФС определяет, откуда берутся данные и как система предоставляет к ним доступ.

## 2. как классифицировать файловые системы и в чём разница?

Дисковые ФС хранят данные на носителе, сетевые — предоставляют удалённые данные. `procfs` и `sysfs` отображают сведения ядра.

## 3. что обычно используют в Linux?

Для Linux распространены ext4 и XFS. Здесь корневая ФС — ext4.

```bash
findmnt -n -o TARGET,SOURCE,FSTYPE /
```

```text
/ /dev/vda1 ext4
```

## 4. как создать файловую систему на блочном устройстве?

`mkfs.ext4` создаёт ext4 на разделе. Команда и результат приведены в [задании по fstab](task3.md#5-как-создать-ext4-на-разделе).

## 5. что такое монтирование и как его выполнить?

`mount` подключает ФС к каталогу, который становится точкой монтирования. При обращении к путям внутри этого каталога система читает данные подключённой ФС. Пример приведён в [задании по fstab](task3.md#6-как-вручную-смонтировать-раздел-в-mnt).

## 6. где используются procfs, sysfs, tmpfs и cifs?

`procfs` показывает сведения о процессах, `sysfs` — об устройствах и драйверах, `tmpfs` хранит временные данные в памяти. CIFS подключает ресурсы SMB. Монтирования CIFS не найдено.

```bash
findmnt -t proc,sysfs,tmpfs,cifs
```

```text
TARGET                                        SOURCE FSTYPE OPTIONS
/sys                                          sysfs  sysfs  rw,nosuid,nodev,noexec,relatime
/proc                                         proc   proc   rw,nosuid,nodev,noexec,relatime
/dev/shm                                      tmpfs  tmpfs  rw,nosuid,nodev,inode64
/run                                          tmpfs  tmpfs  rw,nosuid,nodev,noexec,relatime,size=253396k,mode=755,inode64
├─/run/lock                                   tmpfs  tmpfs  rw,nosuid,nodev,noexec,relatime,size=5120k,inode64
├─/run/user/1000                              tmpfs  tmpfs  rw,nosuid,nodev,relatime,size=253392k,nr_inodes=63348,mode=700,uid=1000,gid=1000,inode64
├─/run/credentials/systemd-journald.service   tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
├─/run/credentials/systemd-resolved.service   tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
├─/run/credentials/systemd-networkd.service   tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
├─/run/credentials/getty@tty1.service         tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
└─/run/credentials/serial-getty@ttyS0.service tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap
/tmp                                          tmpfs  tmpfs  rw,nosuid,nodev,size=1266964k,nr_inodes=1048576,inode64
```

## 7. как посмотреть сведения о CPU и памяти через /proc?

Сведения о процессоре и памяти прочитал из `/proc`.

### 7.1. процессор

В `/proc/cpuinfo` показаны модель и логические CPU.

```bash
grep -E '^(processor|model name|cpu cores)[[:space:]]*:' /proc/cpuinfo
```

```text
processor	: 0
model name	: AMD Ryzen 7 PRO 5850U with Radeon Graphics
cpu cores	: 2
processor	: 1
model name	: AMD Ryzen 7 PRO 5850U with Radeon Graphics
cpu cores	: 2
```

### 7.2. память

`MemAvailable` оценивает, сколько памяти можно выделить новым приложениям без обращения к swap. В оценку входит часть освобождаемого кэша, а `MemFree` показывает только полностью свободную память.

```bash
cat /proc/meminfo
```

```text
[фрагмент вывода]
MemTotal:        2533924 kB
MemFree:         1936364 kB
MemAvailable:    2216276 kB
Buffers:           18612 kB
```

## 8. как вывести текущие монтирования двумя способами?

`findmnt` показывает монтирования деревом и выводит точку монтирования, источник, тип ФС и опции. `/proc/self/mounts` предоставляет текстовый список монтирований, видимых текущему процессу.

```bash
findmnt
```

```text
[фрагмент вывода]
TARGET                                          SOURCE      FSTYPE      OPTIONS
/                                               /dev/vda1   ext4        rw,relatime,discard,errors=remount-ro
├─/sys                                          sysfs       sysfs       rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/security                        securityfs  securityfs  rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/cgroup                              cgroup2     cgroup2     rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot
│ ├─/sys/fs/pstore                              pstore      pstore      rw,nosuid,nodev,noexec,relatime
│ ├─/sys/fs/bpf                                 bpf         bpf         rw,nosuid,nodev,noexec,relatime,mode=700
│ ├─/sys/kernel/debug                           debugfs     debugfs     rw,nosuid,nodev,noexec,relatime
│ ├─/sys/kernel/tracing                         tracefs     tracefs     rw,nosuid,nodev,noexec,relatime
```

```bash
cat /proc/self/mounts
```

```text
[фрагмент вывода]
sysfs /sys sysfs rw,nosuid,nodev,noexec,relatime 0 0
proc /proc proc rw,nosuid,nodev,noexec,relatime 0 0
udev /dev devtmpfs rw,nosuid,relatime,size=1244992k,nr_inodes=311248,mode=755,inode64 0 0
devpts /dev/pts devpts rw,nosuid,noexec,relatime,gid=5,mode=600,ptmxmode=000 0 0
tmpfs /run tmpfs rw,nosuid,nodev,noexec,relatime,size=253396k,mode=755,inode64 0 0
/dev/vda1 / ext4 rw,relatime,discard,errors=remount-ro 0 0
securityfs /sys/kernel/security securityfs rw,nosuid,nodev,noexec,relatime 0 0
tmpfs /dev/shm tmpfs rw,nosuid,nodev,inode64 0 0
cgroup2 /sys/fs/cgroup cgroup2 rw,nosuid,nodev,noexec,relatime,nsdelegate,memory_recursiveprot 0 0
```
