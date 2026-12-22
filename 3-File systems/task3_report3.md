# Брандт Егор, 241 группа

# Продолжаем

1. Вывести исходное содержимое /etc/fstab и объяснить его назначение.
2. Добавить виртуальный диск.
3. Определить путь устройства и вывести список блочных устройств.
4. Создать таблицу разделов и один раздел.
5. Создать на разделе ext4.
6. Создать каталог в /mnt и примонтировать файловую систему.
7. Записать на диск несколько файлов.
8. Размонтировать диск и проверить видимость файлов.
9. Настроить автоматическое монтирование через /etc/fstab.
10. Сослаться на файловую систему по её UUID.
11. Проверить /etc/fstab до перезагрузки.
12. Перезагрузиться и проверить автоматическое монтирование.

## Критерии приёмки

- Содержимое /etc/fstab до изменений и список дисков.
- Подтверждение записи таблицы разделов и сведения о новом разделе.
- Команда создания ext4 и UUID файловой системы.
- Успешное ручное монтирование, список файлов и проверка после размонтирования.
- Добавленная строка fstab и результат проверки до перезагрузки.
- Подтверждение автомонтирования после перезагрузки.

# Отчёт по практической работе «Продолжаем»

**Статус.** Создание ext4, проверка fstab и автомонтирование подтверждены. В записи разметки сохранился выход без записи. Проверку записи на примонтированный диск и видимости файлов после размонтирования ещё нужно подтвердить.

## 1. Исходное содержимое fstab

**Команды**

```bash
cat /etc/fstab
```

**Результат**

```text
[student@student-08 ~]$ cat /etc/fstab
proc		/proc			proc	nosuid,noexec,gid=proc				0 0
devpts		/dev/pts		devpts  nosuid,noexec,gid=tty,mode=620,ptmxmode=0666	0 0
tmpfs		/tmp			tmpfs	nosuid						0 0
UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab	/	ext4	defaults	1 1
```

**Пояснение**

В этом файле описаны файловые системы, их точки монтирования, типы и параметры. Корневой раздел уже указан через UUID.

## 2. Выделенный виртуальный диск

В опыте использовался /dev/sdc. Момент подключения диска в настройках ВМ в приложенном выводе не показан.

## 3. Список блочных устройств

**Команды**

```bash
lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

**Результат**

```text
[student@student-08 ~]$ lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,MOUNTPOINTS
NAME   PATH       SIZE TYPE FSTYPE MOUNTPOINTS
sda    /dev/sda    15G disk
└─sda1 /dev/sda1   15G part ext4   /
sdb    /dev/sdb     1G disk
sdc    /dev/sdc     1G disk
sr0    /dev/sr0  1024M rom
```

**Пояснение**

На момент этой проверки система видела /dev/sdc как отдельный диск на 1 ГиБ. Корневая файловая система находится на /dev/sda1.

## 4. Создание таблицы разделов и раздела

**Команды**

```bash
disk=/dev/sdc 
sudo wipefs --no-act "$disk"
sudo /sbin/fdisk "$disk"
sudo /sbin/fdisk -l "$disk"
lsblk -o PATH,TYPE,SIZE,FSTYPE,MOUNTPOINTS "$disk"
```

**Результат**

```text
[student@student-08 ~]$ disk=/dev/sdc 
sudo wipefs --no-act "$disk"
sudo /sbin/fdisk "$disk"
sudo /sbin/fdisk -l "$disk"
lsblk -o PATH,TYPE,SIZE,FSTYPE,MOUNTPOINTS "$disk"

Добро пожаловать в fdisk (util-linux 2.39.2).
Изменения останутся только в памяти до тех пор, пока вы не решите записать их.
Будьте внимательны, используя команду write.

Устройство не содержит стандартной таблицы разделов.
Created a new DOS (MBR) disklabel with disk identifier 0x133de757.

Команда (m для справки): g

Created a new GPT disklabel (GUID: B3AE7294-F91D-4C95-AA33-58D7BEE04E8D).

Команда (m для справки): n
Номер раздела (1-128, default 1):
Первый сектор (2048-2097118, default 2048):
Last sector, +/-sectors or +/-size{K,M,G,T,P} (2048-2097118, default 2095103):

Создан новый раздел 1 с типом 'Linux filesystem' и размером 1022 MiB.

Команда (m для справки): q

Диск /dev/sdc: 1 GiB, 1073741824 байт, 2097152 секторов
Disk model: QEMU HARDDISK
Единицы: секторов по 1 * 512 = 512 байт
Размер сектора (логический/физический): 512 байт / 512 байт
Размер I/O (минимальный/оптимальный): 512 байт / 512 байт
PATH     TYPE SIZE FSTYPE MOUNTPOINTS
/dev/sdc disk   1G
```

**Пояснение**

Команды g и n сформировали GPT и раздел в памяти fdisk. В показанном сеансе команда q закрыла fdisk без записи, поэтому итоговый lsblk раздела не показал. В следующем пункте mkfs.ext4 уже успешно работает с /dev/sdc1. Для пункта о разметке осталось приложить актуальный вывод fdisk -l /dev/sdc.

## 5. Создание ext4

**Команды**

```bash
part=/dev/sdc1
if [ "$(lsblk -dnro TYPE "$part")" = part ] &&
   [ "$(lsblk -dnro PKNAME "$part")" = "${disk##*/}" ]; then
  sudo /sbin/mkfs.ext4 "$part" &&
    sudo /sbin/blkid "$part"
fi
```

**Результат**

```text
[student@student-08 ~]$ part=/dev/sdc1
if [ "$(lsblk -dnro TYPE "$part")" = part ] &&
   [ "$(lsblk -dnro PKNAME "$part")" = "${disk##*/}" ]; then
  sudo /sbin/mkfs.ext4 "$part" &&
    sudo /sbin/blkid "$part"
fi

mke2fs 1.47.1 (20-May-2024)
Discarding device blocks: done
Creating filesystem with 261632 4k blocks and 65408 inodes
Filesystem UUID: 62b35652-b8f7-4c50-b25b-ead9ef63f176
Superblock backups stored on blocks:
	32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (4096 blocks): done
Writing superblocks and filesystem accounting information: done

/dev/sdc1: UUID="62b35652-b8f7-4c50-b25b-ead9ef63f176" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="a1d1e8a5-272e-4adb-8155-99c86492ed65"
```

**Пояснение**

mkfs.ext4 создала файловую систему на /dev/sdc1. blkid подтвердила тип ext4, размер блока 4096 байт и UUID 62b35652-b8f7-4c50-b25b-ead9ef63f176. PARTUUID обозначает сам раздел, а в fstab использован UUID файловой системы.

## 6. Ручное монтирование

**Команды**

```bash
mnt=/mnt/fs3_lab08
sudo mkdir "$mnt" &&
  sudo mount "$part" "$mnt" &&
  findmnt --mountpoint "$mnt"
```

**Результат**

```text
[student@student-08 ~]$ mnt=/mnt/fs3_lab08
sudo mkdir "$mnt" &&
  sudo mount "$part" "$mnt" &&
  findmnt --mountpoint "$mnt"

mkdir: невозможно создать каталог «/mnt/fs3_lab08»: Файл существует
```

**Пояснение**

Каталог уже существовал. Из-за ошибки mkdir команда mount после && не запустилась. Успешное ручное монтирование по записи fstab показано в пункте 11.

## 7. Запись тестовых файлов

**Команды**

```bash
printf '%s\n' 'Проверка нового диска' | sudo tee "$mnt/mount-check.txt"
sudo touch "$mnt/first.txt" "$mnt/second.txt"
ls -l "$mnt"
```

**Результат**

```text
[student@student-08 ~]$ printf '%s\n' 'Проверка нового диска' | sudo tee "$mnt/mount-check.txt"
sudo touch "$mnt/first.txt" "$mnt/second.txt"
ls -l "$mnt"

Проверка нового диска
итого 4
-rw-r--r-- 1 root root  0 дек 10 15:44 first.txt
-rw-r--r-- 1 root root 41 дек 10 15:44 mount-check.txt
-rw-r--r-- 1 root root  0 дек 10 15:44 second.txt
```

**Пояснение**

В каталоге появились три файла. В этой попытке каталог не был точкой монтирования, поэтому вывод не подтверждает, что файлы записаны на /dev/sdc1.

## 8. Проверка после размонтирования

**Команды**

```bash
sudo umount "$mnt" && ls -la "$mnt"
findmnt --mountpoint "$mnt"
```

**Результат**

```text
[student@student-08 ~]$ sudo umount "$mnt" && ls -la "$mnt"
findmnt --mountpoint "$mnt"

umount: /mnt/fs3_lab08: not mounted.
```

**Пояснение**

umount сообщила, что каталог не смонтирован. Команда ls после && не запустилась. Когда файловая система подключена, видны её файлы. После отключения снова видно содержимое каталога на родительской файловой системе.

## 9. Добавление записи в fstab

**Команды**

```bash
uuid=$(sudo /sbin/blkid -s UUID -o value "$part")
if [ -n "$uuid" ] &&
   ! findmnt --fstab --mountpoint "$mnt" >/dev/null; then
  backup=$(sudo mktemp /etc/fstab.fs3.XXXXXXXX)
  sudo cp -p /etc/fstab "$backup" &&
    printf 'Копия fstab: %s\n' "$backup" &&
    printf 'UUID=%s %s ext4 defaults,nofail 0 2\n' "$uuid" "$mnt" |
      sudo tee -a /etc/fstab
fi
```

**Результат**

```text
[student@student-08 ~]$ uuid=$(sudo /sbin/blkid -s UUID -o value "$part")
if [ -n "$uuid" ] &&
   ! findmnt --fstab --mountpoint "$mnt" >/dev/null; then
  backup=$(sudo mktemp /etc/fstab.fs3.XXXXXXXX)
  sudo cp -p /etc/fstab "$backup" &&
    printf 'Копия fstab: %s\n' "$backup" &&
    printf 'UUID=%s %s ext4 defaults,nofail 0 2\n' "$uuid" "$mnt" |
      sudo tee -a /etc/fstab
fi

Копия fstab: /etc/fstab.fs3.ykI899qC
UUID=62b35652-b8f7-4c50-b25b-ead9ef63f176 /mnt/fs3_lab08 ext4 defaults,nofail 0 2
```

**Пояснение**

Перед изменением сделана резервная копия. Добавленная запись использует UUID файловой системы, тип ext4 и точку /mnt/fs3_lab08. Опция nofail позволяет продолжить загрузку при недоступности этого монтирования.

## 10. UUID файловой системы

В новой строке указан UUID 62b35652-b8f7-4c50-b25b-ead9ef63f176. Это значение совпадает с UUID, который вернула blkid в пункте 5.

## 11. Проверка перед перезагрузкой

**Команды**

```bash
sudo findmnt --verify --verbose &&
  sudo systemctl daemon-reload &&
  sudo mount "$mnt" &&
  findmnt -o TARGET,SOURCE,FSTYPE,UUID --mountpoint "$mnt" &&
  ls -l "$mnt"
```

**Результат**

```text
[student@student-08 ~]$ sudo findmnt --verify --verbose &&
  sudo systemctl daemon-reload &&
  sudo mount "$mnt" &&
  findmnt -o TARGET,SOURCE,FSTYPE,UUID --mountpoint "$mnt" &&
  ls -l "$mnt"

/proc
   [ ] target exists
   [ ] VFS options: nosuid,noexec
   [ ] FS options: gid=proc
   [ ] do not check proc source (pseudo/net)
   [ ] do not check proc FS type (pseudo/net)
/dev/pts
   [ ] target exists
   [ ] VFS options: nosuid,noexec
   [ ] FS options: gid=tty,mode=620,ptmxmode=0666
   [ ] do not check devpts source (pseudo/net)
   [ ] do not check devpts FS type (pseudo/net)
/tmp
   [ ] target exists
   [ ] VFS options: nosuid
   [ ] do not check tmpfs source (pseudo/net)
   [ ] do not check tmpfs FS type (pseudo/net)
/
   [ ] target exists
   [ ] UUID=93c203a1-7a96-4cd1-a5f8-ed900f7b23ab translated to /dev/sda1
   [ ] source /dev/sda1 exists
   [ ] FS type is ext4
/mnt/fs3_lab08
   [ ] target exists
   [ ] userspace options: nofail
   [ ] UUID=62b35652-b8f7-4c50-b25b-ead9ef63f176 translated to /dev/sdc1
   [ ] source /dev/sdc1 exists
   [ ] FS type is ext4
Success, no errors or warnings detected
TARGET         SOURCE    FSTYPE UUID
/mnt/fs3_lab08 /dev/sdc1 ext4   62b35652-b8f7-4c50-b25b-ead9ef63f176
итого 16
drwx------ 2 root root 16384 дек 10 15:44 lost+found
```

**Пояснение**

Проверка завершилась сообщением Success, no errors or warnings detected. По пути из fstab вручную примонтировался /dev/sdc1. В выводе ls виден только lost+found. Трёх тестовых файлов из пункта 7 на этом диске не видно.

## 12. Проверка автомонтирования после перезагрузки

### Перезагрузка

**Команды**

```bash
sudo reboot
```

**Результат**

```text
[student@student-08 ~]$ sudo reboot
Broadcast message from root@student-08 on pts/1 (Thu 2026-12-10 15:46:08 UTC):

The system will reboot now!
```

**Пояснение**

Сервер вывел сообщение о перезагрузке, затем SSH-соединение закрылось.

### Проверка после входа

**Команды**

```bash
uptime -s
findmnt -o TARGET,SOURCE,FSTYPE,UUID --mountpoint /mnt/fs3_lab08
ls -l /mnt/fs3_lab08
```

**Результат**

```text
[student@student-08 ~]$ uptime -s
findmnt -o TARGET,SOURCE,FSTYPE,UUID --mountpoint /mnt/fs3_lab08
ls -l /mnt/fs3_lab08

2026-12-10 15:46:19
TARGET         SOURCE    FSTYPE UUID
/mnt/fs3_lab08 /dev/sdc1 ext4   62b35652-b8f7-4c50-b25b-ead9ef63f176
итого 16
drwx------ 2 root root 16384 дек 10 15:44 lost+found
```

**Пояснение**

Время запуска изменилось. После входа findmnt показала /dev/sdc1 с тем же UUID в /mnt/fs3_lab08. Это подтверждает автомонтирование.
