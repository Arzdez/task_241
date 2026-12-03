# Рассохацкий Вадим 241 группа
# RAID-массивы

1) Что такое RAID и какие основные уровни RAID вы знаете?
2) Добавьте в виртуальную машину два дополнительных диска.
3) На двух дисках создайте RAID0-массив средствами Linux software RAID.
4) Проверьте состояние массива.
5) Создайте файловую систему ext4 уже на RAID-устройстве и примонтируйте её.
6) Запишите на массив тестовые файлы.
7) Удалите RAID0 и создайте RAID1.
8) Создайте файловую систему на RAID1 и снова проверьте чтение/запись.
9) В чём практическая разница между RAID0 и RAID1?
10) Имитируйте отказ одного диска RAID1:
    10.1) пометьте диск как неисправный;
    10.2) удалите его из массива;
    10.3) убедитесь, что данные остаются доступны.
11) Верните диск в массив или добавьте новый и наблюдайте процесс восстановления.
12) Какие файловые системы могут самостоятельно обеспечивать функции, похожие на RAID?
13) Можно ли создать RAID во время установки Linux?

## Критерий приёмки

В отчёте должны быть:
- вывод списка дисков, используемых для RAID;
- команды создания RAID0;
- вывод состояния RAID0;
- команда создания ext4 на RAID-устройстве;
- подтверждение монтирования и записи тестовых файлов;
- команды удаления RAID0 и создания RAID1;
- вывод состояния RAID1;
- команды имитации отказа одного диска;
- подтверждение доступности данных после отказа;
- вывод процесса восстановления массива после возврата или замены диска;
- краткое сравнение RAID0 и RAID1 по производительности, ёмкости и отказоустойчивости.

# Отчёт по практической работе: RAID-массивы
---

## 1. Что такое RAID и основные уровни

**RAID** (Redundant Array of Independent Disks, избыточный массив независимых дисков) это технология, которая объединяет несколько физических дисков в один логический том. Её применяют, чтобы ускорить работу с данными, увеличить доступный объём и (или) защитить данные от выхода диска из строя.

Реализации RAID бывают:
- **аппаратные** (отдельный RAID-контроллер);
- **программные** (средствами ОС; в Linux это подсистема `md` и утилита `mdadm`);
- **«фейковые»** (поддержка в BIOS/чипсете плюс драйвер).

В работе используется программный RAID Linux.

| Уровень | Принцип | Мин. дисков | Полезная ёмкость | Отказоустойчивость |
|---------|---------|-------------|------------------|--------------------|
| RAID0 | чередование данных по дискам (striping) | 2 | сумма всех дисков | нет: отказ любого диска приводит к потере всех данных |
| RAID1 | зеркалирование (mirroring), на всех дисках одинаковые данные | 2 | размер одного (наименьшего) диска | массив работает, пока жив хотя бы один диск |
| RAID5 | чередование и распределённая чётность | 3 | (N − 1) дисков | 1 диск |
| RAID6 | чередование и двойная чётность | 4 | (N − 2) дисков | 2 диска |
| RAID10 (1+0) | чередование поверх зеркал | 4 | N / 2 | не менее 1 диска (по одному в каждом зеркале) |

Есть также комбинации (RAID50, RAID60) и режим linear/JBOD (диски объединяются последовательно без избыточности).

> RAID защищает от отказа диска, но **не заменяет резервное копирование**: случайное удаление файла, вирус или сбой файловой системы одинаково отразятся на всех дисках массива.

---

## 2. Диски для RAID

### 2.1. Исходное состояние и установка `mdadm`

**Команды:**

```bash
lsblk
cat /proc/mdstat
ls -l /sbin/mdadm /usr/sbin/mdadm
```

**Результат:**

```text
[student@student-25 ~]$ lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk 
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk 
└─sdb1   8:17   0 1022M  0 part /mnt/newdisk
sdc      8:32   0    1G  0 disk 
sr0     11:0    1 1024M  0 rom  
[student@student-25 ~]$ cat /proc/mdstat
Personalities : 
unused devices: <none>
[student@student-25 ~]$ ls -l /sbin/mdadm /usr/sbin/mdadm
ls: невозможно получить доступ к '/sbin/mdadm': Нет такого файла или каталога
ls: невозможно получить доступ к '/usr/sbin/mdadm': Нет такого файла или каталога
```

**Пояснение:** массивов в системе пока нет (`/proc/mdstat` пуст), а `mdadm` не установлен, поэтому его нужно поставить. Диск `sdb` занят предыдущей работой (смонтирован в `/mnt/newdisk`), а свободен только `sdc`, то есть двух свободных дисков для RAID нет. Добавить новые виртуальные диски на учебном сервере нельзя (нет доступа к гипервизору), поэтому массив собирается из двух loop-устройств, созданных из файлов. Для ядра и `mdadm` они выглядят как обычные блочные устройства.

**Проверка наличия модулей ядра и пакета:**

```bash
sudo /sbin/modinfo raid0 raid1 | grep filename
sudo apt-get update
apt-cache policy mdadm
sudo apt-get install -s mdadm
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/modinfo raid0 raid1 | grep filename
filename:       /lib/modules/6.12.51-6.12-alt1/kernel/drivers/md/raid0.ko.zst
filename:       /lib/modules/6.12.51-6.12-alt1/kernel/drivers/md/raid1.ko.zst
[student@student-25 ~]$ sudo apt-get update
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64 release [4225B]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64-i586 release [1680B]
Получено: 3 http://ftp.altlinux.org Sisyphus/noarch release [2846B]
Получено 8751B за 0s (25,6kB/s).
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic pkglist [31,4MB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic release [147B]                           
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64-i586/classic pkglist [19,6MB]                    
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64-i586/classic release [152B]                      
Получено: 5 http://ftp.altlinux.org Sisyphus/noarch/classic pkglist [9317kB]                         
Получено: 6 http://ftp.altlinux.org Sisyphus/noarch/classic release [147B]                           
Получено 60,3MB за 5m33s (181kB/s).                                                                  
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
```

```text
[student@student-25 ~]$ apt-cache policy mdadm
mdadm:
  Установлен: (нет)
  Кандидат: 4.6-alt1:sisyphus+417031.100.1.1@1777751135
  Таблица версий:
     4.6-alt1:sisyphus+417031.100.1.1@1777751135 0
        500 http://ftp.altlinux.org Sisyphus/x86_64/classic pkglist
```

```text
[student@student-25 ~]$ sudo apt-get install -s mdadm
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
Следующие дополнительные пакеты будут установлены:
  glibc-core           glibc-locales  glibc-preinstall  glibc-utils  schedutils
  glibc-gconv-modules  glibc-nss      glibc-pthread     mdadm-tool
Следующие пакеты будут ОБНОВЛЕНЫ:
  glibc-core           glibc-locales  glibc-preinstall  glibc-utils
  glibc-gconv-modules  glibc-nss      glibc-pthread
Следующие НОВЫЕ пакеты будут установлены:
  mdadm  mdadm-tool  schedutils
7 будет обновлено, 3 новых установлено, 0 пакетов будет удалено и 178 не будет обновлено.
Inst glibc-preinstall [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Inst glibc-core [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus) [glibc-pthread on glibc-core] [glibc-pthread ]
Inst glibc-pthread [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus) [glibc-utils on glibc-pthread] [glibc-nss on glibc-pthread] [glibc-locales on glibc-pthread] [glibc-gconv-modules on glibc-pthread] [glibc-utils glibc-nss glibc-locales glibc-gconv-modules ]
Inst glibc-locales [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus) [glibc-utils on glibc-pthread] [glibc-nss on glibc-pthread] [glibc-gconv-modules on glibc-pthread] [glibc-utils glibc-nss glibc-gconv-modules ]
Inst glibc-nss [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus) [glibc-utils on glibc-pthread] [glibc-gconv-modules on glibc-pthread] [glibc-utils glibc-gconv-modules ]
Inst glibc-gconv-modules [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus) [glibc-utils on glibc-pthread] [glibc-utils ]
Inst glibc-utils [6:2.40.0.142.2eb180-alt1:sisyphus+391787.100.2.1@1755002977] (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Inst mdadm-tool (4.6-alt1:sisyphus+417031.100.1.1@1777751135 Sisyphus:1796168234/ALT Linux Sisyphus)
Inst schedutils (2.39.2-alt3:sisyphus+423624.117600.34.1@1784348947 Sisyphus:1796168234/ALT Linux Sisyphus)
Inst mdadm (4.6-alt1:sisyphus+417031.100.1.1@1777751135 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-preinstall (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-core (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-pthread (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-locales (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-nss (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-gconv-modules (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf glibc-utils (6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf mdadm-tool (4.6-alt1:sisyphus+417031.100.1.1@1777751135 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf schedutils (2.39.2-alt3:sisyphus+423624.117600.34.1@1784348947 Sisyphus:1796168234/ALT Linux Sisyphus)
Conf mdadm (4.6-alt1:sisyphus+417031.100.1.1@1777751135 Sisyphus:1796168234/ALT Linux Sisyphus)
```

**Пояснение:** модули `raid0` и `raid1` есть в ядре. Команда `apt-get install -s` только имитирует установку и показывает, какие пакеты будут установлены и обновлены (вместе с `mdadm` могут обновиться и другие пакеты).

> `apt-get update` выполнялся около 5,5 минут. Если ssh-сессия обрывается, установку лучше запускать в фоне, как ниже, чтобы обрыв не прервал её.

**Установка:**

```bash
nohup sudo apt-get install -y mdadm > ~/apt-mdadm.log 2>&1 &
tail -n 12 ~/apt-mdadm.log
rpm -q mdadm
sudo /sbin/mdadm --version
```

**Результат:**

```text
[student@student-25 ~]$ nohup sudo apt-get install -y mdadm > ~/apt-mdadm.log 2>&1 &
[1] 3652
[student@student-25 ~]$ tail -n 12 ~/apt-mdadm.log
  glibc-core           glibc-locales  glibc-preinstall  glibc-utils  schedutils
  glibc-gconv-modules  glibc-nss      glibc-pthread     mdadm-tool
Следующие пакеты будут ОБНОВЛЕНЫ:
  glibc-core           glibc-locales  glibc-preinstall  glibc-utils
  glibc-gconv-modules  glibc-nss      glibc-pthread
Следующие НОВЫЕ пакеты будут установлены:
  mdadm  mdadm-tool  schedutils
7 будет обновлено, 3 новых установлено, 0 пакетов будет удалено и 178 не будет обновлено.
Необходимо получить 19,1MB архивов.
После распаковки потребуется дополнительно 2820kB дискового пространства.
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-preinstall 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [287kB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-core 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [1776kB]
```

```text
[student@student-25 ~]$ tail -n 12 ~/apt-mdadm.log
 8: glibc-nss-6:2.43.0.35.fe0ccc-alt1   ################################# [ 47%]
 9: glibc-gconv-modules-6:2.43.0.35.fe0ccc-alt1 ################################# [ 53%]
10: glibc-utils-6:2.43.0.35.fe0ccc-alt1 ################################# [ 59%]
Очистка / удаление... 
11: glibc-utils-6:2.40.0.142.2eb180-alt1 ################################# [ 65%]
12: glibc-gconv-modules-6:2.40.0.142.2eb180-alt1 ################################# [ 71%]
13: glibc-nss-6:2.40.0.142.2eb180-alt1  ################################# [ 76%]
14: glibc-locales-6:2.40.0.142.2eb180-alt1 ################################# [ 82%]
15: glibc-pthread-6:2.40.0.142.2eb180-alt1 ################################# [ 88%]
16: glibc-core-6:2.40.0.142.2eb180-alt1 ################################# [ 94%]
17: glibc-preinstall-6:2.40.0.142.2eb180-alt1 ################################# [100%]
Завершено.
[student@student-25 ~]$ rpm -q mdadm
mdadm-4.6-alt1.x86_64
[student@student-25 ~]$ sudo /sbin/mdadm --version
mdadm - v4.6 - 2026-03-16
```

**Пояснение:** установка завершилась без ошибок, `mdadm` работает (впишите версию: `версия 4.6`). Команда `nohup ... &` запускает установку в фоне, а лог пишется в файл `~/apt-mdadm.log`.

### 2.2. Создание «дисков» для RAID

Два файла по 256 МБ в `/tmp` подключаем как loop-устройства.

**Команды:**

```bash
df -h /tmp
truncate -s 256M /tmp/rd_a.img /tmp/rd_b.img
ls -l /tmp/rd_a.img /tmp/rd_b.img
sudo /sbin/losetup -f --show /tmp/rd_a.img
sudo /sbin/losetup -f --show /tmp/rd_b.img
lsblk | grep -E 'NAME|loop'
```

**Результат:**

```text
[student@student-25 ~]$ df -h /tmp
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
tmpfs              734M            0  734M            0% /tmp
[student@student-25 ~]$ truncate -s 256M /tmp/rd_a.img /tmp/rd_b.img
[student@student-25 ~]$ ls -l /tmp/rd_a.img /tmp/rd_b.img
-rw-r--r-- 1 student student 268435456 дек  2 13:16 /tmp/rd_a.img
-rw-r--r-- 1 student student 268435456 дек  2 13:16 /tmp/rd_b.img
[student@student-25 ~]$ sudo /sbin/losetup -f --show /tmp/rd_a.img
/dev/loop0
[student@student-25 ~]$ sudo /sbin/losetup -f --show /tmp/rd_b.img
/dev/loop1
[student@student-25 ~]$ lsblk | grep -E 'NAME|loop'
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
loop0    7:0    0  256M  0 loop 
loop1    7:1    0  256M  0 loop 
```

**Пояснение:** для RAID используются два loop-устройства `/dev/loop0` и `/dev/loop1` по 256 МБ без разделов и файловых систем. Они заменяют два дополнительных диска из задания. Каталог `/tmp` находится в оперативной памяти (`tmpfs`), поэтому после перезагрузки образы исчезнут, для лабораторной работы это допустимо.

---

## 3. Создание RAID0

**Команды:**

```bash
sudo /sbin/mdadm --create /dev/md0 --level=0 --raid-devices=2 /dev/loop0 /dev/loop1
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mdadm --create /dev/md0 --level=0 --raid-devices=2 /dev/loop0 /dev/loop1
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
```

**Пояснение:** `--create /dev/md0` создаёт устройство массива, `--level=0` задаёт уровень RAID0, `--raid-devices=2` число дисков, затем перечислены сами устройства.

---

## 4. Состояние RAID0

**Команды:**

```bash
cat /proc/mdstat
sudo /sbin/mdadm --detail /dev/md0
```

**Результат:**

```text
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] 
md0 : active raid0 loop1[1] loop0[0]
      520192 blocks super 1.2 512k chunks
      
unused devices: <none>
[student@student-25 ~]$ sudo /sbin/mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec  2 13:17:39 2026
        Raid Level : raid0
        Array Size : 520192 (508.00 MiB 532.68 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

       Update Time : Wed Dec  2 13:17:39 2026
             State : clean 
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

            Layout : original
        Chunk Size : 512K

Consistency Policy : none

              Name : student-25:0  (local to host student-25)
              UUID : eb09301e:62060d9c:4f42fd65:675c6732
            Events : 0

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
```

**Пояснение:** массив `md0` активен, уровень `raid0`, состояние `clean`, оба диска в статусе `active sync`. Размер массива равен сумме двух дисков (`508 МиБ` МиБ), то есть ёмкость не теряется. Параметр `Chunk Size` показывает размер блока, которыми данные чередуются между дисками.

---

## 5. ext4 на RAID-устройстве и монтирование

Файловая система создаётся на самом устройстве массива `/dev/md0`, а не на отдельных loop-устройствах.

**Команды:**

```bash
sudo /sbin/mkfs.ext4 /dev/md0
sudo mkdir /mnt/raid_test
sudo mount /dev/md0 /mnt/raid_test
findmnt /mnt/raid_test
df -h /mnt/raid_test
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mkfs.ext4 /dev/md0
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done                            
Creating filesystem with 520192 1k blocks and 130048 inodes
Filesystem UUID: ecf9e8fc-2fb2-434c-ab90-75b8351e30ff
Superblock backups stored on blocks: 
	8193, 24577, 40961, 57345, 73729, 204801, 221185, 401409

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information: done 

[student@student-25 ~]$ sudo mkdir /mnt/raid_test
[student@student-25 ~]$ sudo mount /dev/md0 /mnt/raid_test
[student@student-25 ~]$ findmnt /mnt/raid_test
TARGET         SOURCE   FSTYPE OPTIONS
/mnt/raid_test /dev/md0 ext4   rw,relatime,stripe=1024
[student@student-25 ~]$ df -h /mnt/raid_test
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/md0           466M         141K  437M            1% /mnt/raid_test
```

**Пояснение:** файловая система смонтирована. В параметрах монтирования появился `stripe=1024`: ext4 сама подобрала его под геометрию массива (чередование 512 КБ на двух дисках при блоке 1 КБ).

---

## 6. Тестовые файлы на RAID0

**Команды:**

```bash
echo "RAID0 file one" | sudo tee /mnt/raid_test/r0_one.txt
echo "RAID0 file two" | sudo tee /mnt/raid_test/r0_two.txt
sudo dd if=/dev/urandom of=/mnt/raid_test/r0_data.bin bs=1M count=20
ls -l /mnt/raid_test
cat /mnt/raid_test/r0_one.txt
df -h /mnt/raid_test
```

**Результат:**

```text
[student@student-25 ~]$ echo "RAID0 file one" | sudo tee /mnt/raid_test/r0_one.txt
RAID0 file one
[student@student-25 ~]$ echo "RAID0 file two" | sudo tee /mnt/raid_test/r0_two.txt
RAID0 file two
[student@student-25 ~]$ sudo dd if=/dev/urandom of=/mnt/raid_test/r0_data.bin bs=1M count=20
20+0 records in
20+0 records out
20971520 bytes (21 MB, 20 MiB) copied, 0,134532 s, 156 MB/s
[student@student-25 ~]$ ls -l /mnt/raid_test
итого 20494
drwx------ 2 root root    12288 дек  2 13:18 lost+found
-rw-r--r-- 1 root root 20971520 дек  2 13:19 r0_data.bin
-rw-r--r-- 1 root root       15 дек  2 13:19 r0_one.txt
-rw-r--r-- 1 root root       15 дек  2 13:19 r0_two.txt
[student@student-25 ~]$ cat /mnt/raid_test/r0_one.txt
RAID0 file one
[student@student-25 ~]$ df -h /mnt/raid_test
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/md0           466M          21M  417M            5% /mnt/raid_test
```

**Пояснение:** запись и чтение на RAID0 работают. Каталог `lost+found` ext4 создаёт автоматически.

---

## 7. Удаление RAID0 и создание RAID1

Чтобы удалить RAID0, размонтируем файловую систему, останавливаем массив и стираем с дисков служебные метаданные `md` (суперблоки).

**Команды:**

```bash
sudo umount /mnt/raid_test
sudo /sbin/mdadm --stop /dev/md0
sudo /sbin/mdadm --zero-superblock /dev/loop0 /dev/loop1
cat /proc/mdstat
lsblk | grep -E 'NAME|loop|md'
```

**Результат:**

```text
[student@student-25 ~]$ sudo umount /mnt/raid_test
[student@student-25 ~]$ sudo /sbin/mdadm --stop /dev/md0
mdadm: stopped /dev/md0
[student@student-25 ~]$ sudo /sbin/mdadm --zero-superblock /dev/loop0 /dev/loop1
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] 
unused devices: <none>
[student@student-25 ~]$ lsblk | grep -E 'NAME|loop|md'
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
loop0    7:0    0  256M  0 loop 
loop1    7:1    0  256M  0 loop 
```

**Пояснение:** массивов в системе больше нет, данные RAID0 уничтожены.

**Создание RAID1 на тех же устройствах:**

```bash
sudo /sbin/mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/loop0 /dev/loop1
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/loop0 /dev/loop1
To optimize recovery speed, it is recommended to enable write-intent bitmap, do you want to enable it now? [y/N]? y
mdadm: Note: this array has metadata at the start and
    may not be suitable as a boot device.  If you plan to
    store '/boot' on this device please ensure that
    your boot-loader understands md/v1.x metadata, or use
    --metadata=0.90
Continue creating array [y/N]? y
mdadm: Defaulting to version 1.2 metadata
mdadm: array /dev/md0 started.
```

**Пояснение:** `mdadm` может задать вопросы. Первый про write-intent bitmap: она ускоряет восстановление, потому что после сбоя синхронизируются только изменённые участки. Второй предупреждает, что массив с метаданными в начале диска не подходит для загрузочного устройства; для нашей работы это не важно, поэтому подтверждаем созданием (`y`).

### Состояние RAID1

**Команды:**

```bash
cat /proc/mdstat
sleep 10
cat /proc/mdstat
sudo /sbin/mdadm --detail /dev/md0
```

**Результат:**

```text
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md0 : active raid1 loop1[1] loop0[0]
      261120 blocks super 1.2 [2/2] [UU]
      bitmap: 0/1 pages [0KB], 65536KB chunk

unused devices: <none>
[student@student-25 ~]$ sleep 10
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md0 : active raid1 loop1[1] loop0[0]
      261120 blocks super 1.2 [2/2] [UU]
      bitmap: 0/1 pages [0KB], 65536KB chunk

unused devices: <none>
[student@student-25 ~]$ sudo /sbin/mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec  2 13:21:26 2026
        Raid Level : raid1
        Array Size : 261120 (255.00 MiB 267.39 MB)
     Used Dev Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Wed Dec  2 13:21:27 2026
             State : clean 
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-25:0  (local to host student-25)
              UUID : f96ac8f1:86e3291b:b3eda6ce:4408844b
            Events : 17

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
```

**Пояснение:** массив `raid1` в состоянии `clean`, запись `[UU]` значит, что работают оба диска. Полезный размер равен одному диску (`255` МиБ), тогда как у RAID0 из тех же дисков он был вдвое больше. Если сразу после создания в `/proc/mdstat` виден процесс `resync`, это начальная синхронизация, она быстро завершится.

---

## 8. Файловая система на RAID1 и проверка чтения/записи

**Команды:**

```bash
sudo /sbin/mkfs.ext4 /dev/md0
sudo mount /dev/md0 /mnt/raid_test
findmnt /mnt/raid_test
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mkfs.ext4 /dev/md0
mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done                            
Creating filesystem with 261120 1k blocks and 65280 inodes
Filesystem UUID: 8273da06-2328-4581-9a6e-73dde580aa36
Superblock backups stored on blocks: 
	8193, 24577, 40961, 57345, 73729, 204801, 221185

Allocating group tables: done                            
Writing inode tables: done                            
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done 

[student@student-25 ~]$ sudo mount /dev/md0 /mnt/raid_test
[student@student-25 ~]$ findmnt /mnt/raid_test
TARGET         SOURCE   FSTYPE OPTIONS
/mnt/raid_test /dev/md0 ext4   rw,relatime
```

**Запись и чтение тестовых файлов.** Контрольную сумму большого файла сохраняем в домашний каталог (то есть вне массива), чтобы потом проверить целостность данных после «отказа» диска.

**Команды:**

```bash
echo "RAID1 file one" | sudo tee /mnt/raid_test/r1_one.txt
echo "RAID1 file two" | sudo tee /mnt/raid_test/r1_two.txt
sudo dd if=/dev/urandom of=/mnt/raid_test/r1_data.bin bs=1M count=20
sha256sum /mnt/raid_test/r1_data.bin | tee ~/r1_data.sha256
ls -l /mnt/raid_test
cat /mnt/raid_test/r1_two.txt
```

**Результат:**

```text
[student@student-25 ~]$ echo "RAID1 file one" | sudo tee /mnt/raid_test/r1_one.txt
RAID1 file one
[student@student-25 ~]$ echo "RAID1 file two" | sudo tee /mnt/raid_test/r1_two.txt
RAID1 file two
[student@student-25 ~]$ sudo dd if=/dev/urandom of=/mnt/raid_test/r1_data.bin bs=1M count=20
20+0 records in
20+0 records out
20971520 bytes (21 MB, 20 MiB) copied, 0,110783 s, 189 MB/s
[student@student-25 ~]$ sha256sum /mnt/raid_test/r1_data.bin | tee ~/r1_data.sha256
515fd942062a3a98f6f6348a34a35db59199f74018546290620c8acc08feb94a  /mnt/raid_test/r1_data.bin
[student@student-25 ~]$ ls -l /mnt/raid_test
итого 20494
drwx------ 2 root root    12288 дек  2 13:22 lost+found
-rw-r--r-- 1 root root 20971520 дек  2 13:23 r1_data.bin
-rw-r--r-- 1 root root       15 дек  2 13:22 r1_one.txt
-rw-r--r-- 1 root root       15 дек  2 13:23 r1_two.txt
[student@student-25 ~]$ cat /mnt/raid_test/r1_two.txt
RAID1 file two
```

**Пояснение:** чтение и запись на RAID1 работают, контрольная сумма большого файла сохранена.

---

## 9. Практическая разница между RAID0 и RAID1

| Критерий | RAID0 (striping) | RAID1 (mirroring) |
|----------|------------------|-------------------|
| Производительность | Максимальная: данные чередуются по дискам, чтение и запись идут параллельно | Чтение может ускоряться (запросы распределяются между зеркалами), запись примерно как на одном диске, так как данные пишутся сразу на все диски |
| Ёмкость | Сумма дисков (в работе: 2 × 256 МБ дали `508` МиБ) | Размер одного диска (в работе: `255` МиБ), то есть для двух дисков эффективность 50 % |
| Отказоустойчивость | Нет: отказ любого диска означает потерю всех данных, риск выше, чем у одиночного диска | Высокая: данные сохраняются, пока жив хотя бы один диск (проверено в п. 10) |

На практике RAID0 подходит для временных данных, кэшей и задач, где важна скорость, а потеря данных не критична. RAID1 нужен там, где данные терять нельзя.

**Замечание.** Скорости `dd` из п. 6 и 8 для сравнения производительности не годятся: диски в этой работе это файлы в оперативной памяти, а скорость ограничена генератором `/dev/urandom` и колеблется от запуска к запуску. Поэтому сравнение по производительности теоретическое, а по ёмкости и отказоустойчивости оно подтверждено выводами выше.

---

## 10. Имитация отказа одного диска RAID1

### 10.1. Пометка диска как неисправного

**Команды:**

```bash
sudo /sbin/mdadm /dev/md0 --fail /dev/loop1
cat /proc/mdstat
sudo /sbin/mdadm --detail /dev/md0
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mdadm /dev/md0 --fail /dev/loop1
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md0 : active raid1 loop1[1](F) loop0[0]
      261120 blocks super 1.2 [2/1] [U_]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
[student@student-25 ~]$ sudo /sbin/mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec  2 13:21:26 2026
        Raid Level : raid1
        Array Size : 261120 (255.00 MiB 267.39 MB)
     Used Dev Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Wed Dec  2 13:23:49 2026
             State : clean, degraded 
    Active Devices : 1
   Working Devices : 1
    Failed Devices : 1
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-25:0  (local to host student-25)
              UUID : f96ac8f1:86e3291b:b3eda6ce:4408844b
            Events : 23

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       -       0        0        1      removed

       1       7        1        -      faulty   /dev/loop1
```

**Пояснение:** диск `/dev/loop1` помечен как `(F)` (faulty, неисправный), массив перешёл в состояние `clean, degraded`, запись `[U_]` означает, что работает один диск из двух.

### 10.2. Удаление диска из массива

**Команды:**

```bash
sudo /sbin/mdadm /dev/md0 --remove /dev/loop1
cat /proc/mdstat
sudo /sbin/mdadm --detail /dev/md0 | tail -n 5
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mdadm /dev/md0 --remove /dev/loop1
mdadm: hot removed /dev/loop1 from /dev/md0
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md0 : active raid1 loop0[0]
      261120 blocks super 1.2 [2/1] [U_]
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
[student@student-25 ~]$ sudo /sbin/mdadm --detail /dev/md0 | tail -n 5
            Events : 24

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       -       0        0        1      removed

```

**Пояснение:** диск удалён из массива (`removed`), а массив продолжает работать на одном диске.

### 10.3. Проверка доступности данных

**Команды:**

```bash
ls -l /mnt/raid_test
cat /mnt/raid_test/r1_one.txt
sha256sum -c ~/r1_data.sha256
echo "written while degraded" | sudo tee /mnt/raid_test/r1_degraded.txt
cat /mnt/raid_test/r1_degraded.txt
```

**Результат:**

```text
[student@student-25 ~]$ ls -l /mnt/raid_test
итого 20494
drwx------ 2 root root    12288 дек  2 13:22 lost+found
-rw-r--r-- 1 root root 20971520 дек  2 13:23 r1_data.bin
-rw-r--r-- 1 root root       15 дек  2 13:22 r1_one.txt
-rw-r--r-- 1 root root       15 дек  2 13:23 r1_two.txt
[student@student-25 ~]$ cat /mnt/raid_test/r1_one.txt
RAID1 file one
[student@student-25 ~]$ sha256sum -c ~/r1_data.sha256
/mnt/raid_test/r1_data.bin: ЦЕЛ
[student@student-25 ~]$ echo "written while degraded" | sudo tee /mnt/raid_test/r1_degraded.txt
written while degraded
[student@student-25 ~]$ cat /mnt/raid_test/r1_degraded.txt
written while degraded

```

**Пояснение:** файловая система осталась смонтированной, файлы читаются, контрольная сумма большого файла совпадает (`ЦЕЛ`), запись новых данных тоже работает. Данные полностью доступны, несмотря на «отказ» одного диска: в этом и состоит смысл RAID1.

---

## 11. Возврат диска в массив и восстановление

Диск возвращаем в массив и сразу смотрим состояние, пока идёт восстановление.

**Команды:**

```bash
sudo /sbin/mdadm /dev/md0 --add /dev/loop1; cat /proc/mdstat; sudo /sbin/mdadm --detail /dev/md0 | tail -n 22
```

**Результат:**

```text
[student@student-25 ~]$ sudo /sbin/mdadm /dev/md0 --add /dev/loop1; cat /proc/mdstat; sudo /sbin/mdadm --detail /dev/md0 | tail -n 22
mdadm: re-added /dev/loop1
Personalities : [raid0] [raid1] 
md0 : active raid1 loop1[1] loop0[0]
      261120 blocks super 1.2 [2/1] [U_]
      [>....................]  recovery =  0.1% (512/261120) finish=8.2min speed=512K/sec
      bitmap: 1/1 pages [4KB], 65536KB chunk

unused devices: <none>
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Wed Dec  2 13:25:08 2026
             State : clean, degraded, recovering 
    Active Devices : 1
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 1

Consistency Policy : bitmap

    Rebuild Status : 6% complete

              Name : student-25:0  (local to host student-25)
              UUID : f96ac8f1:86e3291b:b3eda6ce:4408844b
            Events : 35

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      spare rebuilding   /dev/loop1
```

**Пояснение:** сообщение `re-added` означает, что диск вернулся со своими прежними метаданными, поэтому благодаря bitmap копируются только блоки, изменённые за время его отсутствия. В выводе виден процесс восстановления: строка `recovery` в `/proc/mdstat`, состояние `recovering`, статус диска `spare rebuilding`. Процесс восстановления виден: `recovery` в `/proc/mdstat`, состояние `recovering`, статус диска `spare rebuilding`. Копировались только изменённые блоки, поэтому восстановление завершилось за несколько секунд.

**После завершения восстановления:**

```bash
sleep 5
cat /proc/mdstat
sudo /sbin/mdadm --detail /dev/md0
ls /mnt/raid_test
sha256sum -c ~/r1_data.sha256
```

**Результат:**

```text
[student@student-25 ~]$ sleep 5
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
md0 : active raid1 loop1[1] loop0[0]
      261120 blocks super 1.2 [2/2] [UU]
      bitmap: 0/1 pages [0KB], 65536KB chunk

unused devices: <none>
[student@student-25 ~]$ sudo /sbin/mdadm --detail /dev/md0
/dev/md0:
           Version : 1.2
     Creation Time : Wed Dec  2 13:21:26 2026
        Raid Level : raid1
        Array Size : 261120 (255.00 MiB 267.39 MB)
     Used Dev Size : 261120 (255.00 MiB 267.39 MB)
      Raid Devices : 2
     Total Devices : 2
       Persistence : Superblock is persistent

     Intent Bitmap : Internal

       Update Time : Wed Dec  2 13:25:08 2026
             State : clean 
    Active Devices : 2
   Working Devices : 2
    Failed Devices : 0
     Spare Devices : 0

Consistency Policy : bitmap

              Name : student-25:0  (local to host student-25)
              UUID : f96ac8f1:86e3291b:b3eda6ce:4408844b
            Events : 47

    Number   Major   Minor   RaidDevice State
       0       7        0        0      active sync   /dev/loop0
       1       7        1        1      active sync   /dev/loop1
[student@student-25 ~]$ ls /mnt/raid_test
lost+found  r1_data.bin  r1_degraded.txt  r1_one.txt  r1_two.txt
[student@student-25 ~]$ sha256sum -c ~/r1_data.sha256
/mnt/raid_test/r1_data.bin: ЦЕЛ
```

**Пояснение:** массив снова в состоянии `clean`, `[UU]`, `Failed Devices : 0`, оба диска синхронизированы. Файл `r1_degraded.txt`, записанный в деградированном режиме, сохранился, контрольная сумма большого файла совпадает.

---

## 12. Файловые системы с RAID-подобными функциями

Классические файловые системы (ext4, XFS, NTFS, FAT) работают на одном блочном устройстве и RAID сами не обеспечивают: для этого нужен отдельный слой (`md`, LVM, аппаратный контроллер). Но есть файловые системы, которые сами управляют несколькими дисками:

- **Btrfs**: встроенные профили для данных и метаданных (`single`, `dup`, `raid0`, `raid1`, `raid1c3`, `raid1c4`, `raid10`, а также `raid5/raid6`; последние считаются проблемными из-за уязвимости write hole и для важных данных не рекомендуются). Есть контрольные суммы данных, снимки и самовосстановление при наличии избыточности.
- **ZFS**: объединяет файловую систему и менеджер томов. Пулы из `mirror` (аналог RAID1), `raidz1`, `raidz2`, `raidz3` (аналоги RAID5, RAID6 и тройной чётности), чередование нескольких vdev, контрольные суммы всех блоков и автоматическое лечение повреждённых данных.
- **Распределённые файловые системы** (Ceph, GlusterFS и др.): хранят копии данных (репликацию) или кодирование со стиранием (erasure coding) на разных серверах.
- **ReFS** со Storage Spaces в Windows: зеркалирование и чётность на уровне системы хранения.

Отдельно стоит упомянуть **LVM**: это не файловая система, а менеджер логических томов, но он тоже умеет зеркалирование и чередование (например, `lvcreate --type raid1`).

---

## 13. Можно ли создать RAID во время установки Linux

Да. Большинство установщиков Linux позволяют создать программный RAID на этапе разметки диска: в ручном режиме разметки выбираются диски или разделы, из них собирается устройство `md` нужного уровня, а затем на нём создаются файловые системы или LVM. Такая возможность есть, например, в установщике Debian (пункт «Настроить программный RAID») и в Anaconda (RHEL, Fedora). Автоматическая разметка «весь диск» RAID, как правило, не создаёт.

**Нюансы:** чтобы система могла загружаться с RAID, раздел `/boot` (и раздел EFI) обычно размещают на RAID1 с метаданными старого формата (`0.90` или `1.0`), которые лежат в конце диска и позволяют загрузчику видеть раздел как обычный (на это указывало и предупреждение `mdadm` в п. 7). Раздел EFI часто дублируют вручную на каждый диск. Этот пункт теоретический: установка Linux в работе не выполнялась.

---

## Завершение работы: удаление созданных объектов

Размонтируем массив, останавливаем его, стираем метаданные, отключаем loop-устройства и удаляем образы, тестовый каталог и вспомогательные файлы. Диски `sdb` и `sdc` в ходе работы не использовались.

**Команды:**

```bash
sudo umount /mnt/raid_test
sudo /sbin/mdadm --stop /dev/md0
sudo /sbin/mdadm --zero-superblock /dev/loop0 /dev/loop1
sudo /sbin/losetup -d /dev/loop0 /dev/loop1
command rm -f /tmp/rd_a.img /tmp/rd_b.img ~/r1_data.sha256 ~/apt-mdadm.log
sudo rmdir /mnt/raid_test
cat /proc/mdstat
lsblk
ls /tmp/rd_*.img ~/r1_data.sha256 /mnt/raid_test
```

**Результат:**

```text
[student@student-25 ~]$ sudo umount /mnt/raid_test
[student@student-25 ~]$ sudo /sbin/mdadm --stop /dev/md0
mdadm: stopped /dev/md0
[student@student-25 ~]$ sudo /sbin/mdadm --zero-superblock /dev/loop0 /dev/loop1
[student@student-25 ~]$ sudo /sbin/losetup -d /dev/loop0 /dev/loop1
[student@student-25 ~]$ command rm -f /tmp/rd_a.img /tmp/rd_b.img ~/r1_data.sha256 ~/apt-mdadm.log
[student@student-25 ~]$ sudo rmdir /mnt/raid_test
[student@student-25 ~]$ cat /proc/mdstat
Personalities : [raid0] [raid1] 
unused devices: <none>
[student@student-25 ~]$ lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   15G  0 disk 
└─sda1   8:1    0   15G  0 part /
sdb      8:16   0    1G  0 disk 
└─sdb1   8:17   0 1022M  0 part /mnt/newdisk
sdc      8:32   0    1G  0 disk 
sr0     11:0    1 1024M  0 rom  
[student@student-25 ~]$ ls /tmp/rd_*.img ~/r1_data.sha256 /mnt/raid_test
ls: невозможно получить доступ к '/tmp/rd_*.img': Нет такого файла или каталога
ls: невозможно получить доступ к '/home/student/r1_data.sha256': Нет такого файла или каталога
ls: невозможно получить доступ к '/mnt/raid_test': Нет такого файла или каталога
```

**Пояснение:** массивов в системе нет, loop-устройства отключены, образы и каталог `/mnt/raid_test` удалены (последняя команда сообщает, что таких объектов нет). Пакет `mdadm` остаётся установленным.

---