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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Сравнил вывод `findmnt` и `mount`, затем отдельно вывел виртуальные файловые системы и посмотрел характеристики ВМ через `/proc`.

<details>
<summary>Все точки монтирования по данным findmnt и mount</summary>

```console
$ findmnt -o TARGET,SOURCE,FSTYPE
TARGET                                        SOURCE     FSTYPE
/                                             /dev/sda1  ext4
├─/proc                                       proc       proc
│ └─/proc/sys/fs/binfmt_misc                  systemd-1  autofs
├─/dev                                        udevfs     devtmpfs
│ ├─/dev/shm                                  tmpfs      tmpfs
│ ├─/dev/pts                                  devpts     devpts
│ ├─/dev/mqueue                               mqueue     mqueue
│ └─/dev/hugepages                            hugetlbfs  hugetlbfs
├─/run                                        runfs      tmpfs
│ ├─/run/user/1000                            tmpfs      tmpfs
│ ├─/run/credentials/systemd-journald.service tmpfs      tmpfs
│ ├─/run/credentials/systemd-resolved.service tmpfs      tmpfs
│ ├─/run/credentials/systemd-networkd.service tmpfs      tmpfs
│ └─/run/credentials/getty@tty1.service       tmpfs      tmpfs
├─/sys                                        sysfs      sysfs
│ ├─/sys/kernel/security                      securityfs securityfs
│ ├─/sys/fs/cgroup                            cgroup2    cgroup2
│ ├─/sys/fs/pstore                            pstore     pstore
│ ├─/sys/fs/bpf                               bpf        bpf
│ ├─/sys/kernel/debug                         debugfs    debugfs
│ ├─/sys/kernel/tracing                       tracefs    tracefs
│ ├─/sys/fs/fuse/connections                  fusectl    fusectl
│ └─/sys/kernel/config                        configfs   configfs
└─/tmp                                        tmpfs      tmpfs
$ mount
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
systemd-1 on /proc/sys/fs/binfmt_misc type autofs (rw,relatime,fd=36,pgrp=1,timeout=0,minproto=5,maxproto=5,direct,pipe_ino=2619)
debugfs on /sys/kernel/debug type debugfs (rw,nosuid,nodev,noexec,relatime)
mqueue on /dev/mqueue type mqueue (rw,nosuid,nodev,noexec,relatime)
hugetlbfs on /dev/hugepages type hugetlbfs (rw,nosuid,nodev,relatime,pagesize=2M)
tracefs on /sys/kernel/tracing type tracefs (rw,nosuid,nodev,noexec,relatime)
tmpfs on /run/credentials/systemd-journald.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
fusectl on /sys/fs/fuse/connections type fusectl (rw,nosuid,nodev,noexec,relatime)
configfs on /sys/kernel/config type configfs (rw,nosuid,nodev,noexec,relatime)
tmpfs on /run/credentials/systemd-resolved.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /tmp type tmpfs (rw,nosuid,relatime,inode64)
tmpfs on /run/credentials/systemd-networkd.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /run/credentials/getty@tty1.service type tmpfs (ro,nosuid,nodev,noexec,relatime,nosymfollow,size=1024k,nr_inodes=1024,mode=700,inode64,noswap)
tmpfs on /run/user/1000 type tmpfs (rw,nosuid,nodev,relatime,size=150256k,nr_inodes=37564,mode=700,uid=1000,gid=1001,inode64)
```

</details>

```console
$ findmnt -t proc,sysfs,tmpfs,cifs
TARGET                  SOURCE FSTYPE OPTIONS
/proc                   proc   proc   rw,nosuid,noexec,relatime,gid=19
/dev/shm                tmpfs  tmpfs  rw,nosuid,nodev,inode64
/run                    runfs  tmpfs  rw,relatime,mode=755,inode64
├─/run/user/1000        tmpfs  tmpfs  rw,nosuid,nodev,relatime,size=150256k,nr_i
├─/run/credentials/systemd-journald.service
│                       tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollo
├─/run/credentials/systemd-resolved.service
│                       tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollo
├─/run/credentials/systemd-networkd.service
│                       tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollo
└─/run/credentials/getty@tty1.service
                        tmpfs  tmpfs  ro,nosuid,nodev,noexec,relatime,nosymfollo
/sys                    sysfs  sysfs  rw,nosuid,nodev,noexec,relatime
/tmp                    tmpfs  tmpfs  rw,nosuid,relatime,inode64
$ findmnt -T / -o TARGET,SOURCE,FSTYPE
TARGET
  SOURCE    FSTYPE
/ /dev/sda1 ext4
$ head -25 /proc/cpuinfo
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
fpu		: yes
fpu_exception	: yes
cpuid level	: 11
wp		: yes
flags		: fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush mmx fxsr sse sse2 syscall nx pdpe1gb rdtscp lm constant_tsc arch_perfmon rep_good nopl xtopology cpuid tsc_known_freq pni pclmulqdq vmx ssse3 cx16 pdcm pcid sse4_1 sse4_2 x2apic popcnt tsc_deadline_timer aes hypervisor lahf_lm cpuid_fault pti ssbd ibrs ibpb stibp tpr_shadow flexpriority ept vpid tsc_adjust arat vnmi umip flush_l1d arch_capabilities
vmx flags	: vnmi preemption_timer invvpid ept_x_only ept_1gb flexpriority tsc_offset vtpr mtf vapic ept vpid unrestricted_guest shadow_vmcs
bugs		: cpu_meltdown spectre_v1 spectre_v2 spec_store_bypass l1tf mds swapgs mmio_unknown bhi ibpb_no_ret
bogomips	: 6133.54
clflush size	: 64
cache_alignment	: 64
$ head -15 /proc/meminfo
MemTotal:        1502576 kB
MemFree:          205492 kB
MemAvailable:    1257316 kB
Buffers:           40768 kB
Cached:          1115908 kB
SwapCached:            0 kB
Active:           520948 kB
Inactive:         662532 kB
Active(anon):        480 kB
Inactive(anon):    26888 kB
Active(file):     520468 kB
Inactive(file):   635644 kB
Unevictable:           0 kB
Mlocked:               0 kB
SwapTotal:             0 kB
```

### Пояснения

На дисках Linux часто используют ext4, XFS или Btrfs. NFS и CIFS дают доступ к папкам по сети. Через `procfs` видны процессы и данные ядра, а через `sysfs` — устройства и их свойства. `tmpfs` хранит временные данные в памяти и может использовать swap.

Чтобы подготовить пустой раздел под ext4, выполняют `mkfs.ext4`. Затем `mount` подключает файловую систему к каталогу, через который становятся доступны её файлы. Практический пример приведён в работе 3.3.

### Вывод

Корневая файловая система ext4 размещена на /dev/sda1. Процессор определился как Intel Xeon X5675. В списке монтирований присутствуют proc, sysfs и tmpfs. Подключённых томов CIFS нет.
