# Продолжаем

## 1) Выведите содержимое `/etc/fstab`. Что хранится в этом файле?

```bash
cat /etc/fstab
```

![alt text](image-30.png)

### Что хранится в этом файле?

`/etc/fstab` (file systems table) - статическая таблица файловых систем. Это текстовый файл, в котором описано, какие файловые системы, куда и с какими параметрами нужно монтировать при загрузке системы (а также при выполнении `mount -a`). Каждая строка содержит 6 полей:

| Поле | Назначение |
|------|-----------|
| 1. Источник | устройство, `UUID=...`, `LABEL=...` или сетевой ресурс |
| 2. Точка монтирования | каталог, куда подключается ФС (`/`, `/home`, `/mnt/data`, `swap`) |
| 3. Тип ФС | `ext4`, `xfs`, `vfat`, `swap`, `nfs`, `cifs` и т. д. |
| 4. Опции | `defaults`, `noatime`, `ro`, `nofail` и т. п. |
| 5. dump | 0 или 1 - нужно ли делать резервную копию утилитой `dump` |
| 6. pass | порядок проверки `fsck` при загрузке: 1 - корень, 2 - остальные, 0 - не проверять |

## 2) Добавьте в виртуальную машину ещё один виртуальный диск.

Создаём файл-образ на 200 МБ, заполненный нулями, и подключаем его как блочное устройство через loop:

```bash
sudo dd if=/dev/zero of=/root/disk.img bs=1M count=200
ls -lh /root/disk.img
sudo losetup -fP --show /root/disk.img
```

![alt text](image-31.png)

`dd`  — это команда для копирования и преобразования файлов с низкоуровневым контролем над блоками данных.

`if` - input file, то есть откуда читать.

`/dev/zero` - специальное виртуальное устройство, которое при чтении выдаёт бесконечный поток нулевых байтов (0x00). Это стандартный способ создать файл нулями.

`of` - output file, то есть куда писать.

`bs` - block size (в данном случае 1 Мб).

`count` - количество блоков (в данном случае 200, то есть 200 Мб).

`-h` - размеры в удобных единицах (K, M, G, T) вместо байтов.

`losetup` - команда управления loop-устройствами, то есть виртуальными блочными устройствами, которые перенаправляют операции из /dev/loopN в обычный файл (у нас - disk.img). Благодаря этому файл-образ ведёт себя как настоящий диск: его можно размечать fdisk, форматировать mkfs, монтировать mount.

`-f` -  выбирает свободное loop-устройство.

`-P` - заставляет ядро искать на нём разделы.

`--show` - печатает имена выбранных loop-устройств.

## 3) Определите, как система видит новый диск, и выведите информацию о блочных устройствах.

```bash
sudo losetup -a
lsblk
sudo fdisk -l /dev/loop0
```

![alt text](image-32.png)

`-a` - флаг вывода всех подключённых loop-устройств.

`lsblk` - просмотр блочных устройств.

`fdisk` - команда для работы с таблицами разделов (MBR/DOS, GPT, BSD, SGI).

`-l` - флаг вывода таблицы разделов (partition table) на указанном блочном устройстве.

`/dev/loop0` - наше блочное устройство.

## 4) Создайте на новом диске таблицу разделов и один раздел.

Создадим таблицу разделов GPT, один раздел на весь диск:

```bash
sudo sfdisk /dev/loop0 <<EOF
label: gpt
2048, , L
EOF
sudo fdisk -l /dev/loop0
lsblk /dev/loop0
```

![alt text](image-33.png)

![alt text](image-34.png)

При помощи `sfdisk` создаём таблицу разделов с одним разделом.

`sfdisk` - неинтерактивный `fdisk`.

`label: gpt` — задание таблицы GPT.

`2048` — раздел начинается с отступом в 1 Мб (2048 секторов по 512 байт), размер не указан, поэтому раздел занимает всё оставшееся место, `L` - (сокращение `type=Linux filesystem`) - тип раздела.

## 5) Создайте на разделе файловую систему ext4.

```bash
sudo /sbin/mkfs.ext4 /dev/loop0p1
```

![alt text](image-35.png)

`mkfs` - создаёт выбранную файловую систему (у нас ext4).

## 6) Создайте отдельный каталог в `/mnt` и примонтируйте туда файловую систему.

Монтирование:

```bash
sudo mkdir /mnt/newdisk
sudo mount /dev/loop0p1 /mnt/newdisk
```

![alt text](image-36.png)

Подтверждение успешного монтирования:

```bash
findmnt /mnt/newdisk
df -h /mnt/newdisk
mount | grep newdisk
```

![alt text](image-37.png)

Ищем в `mount` только `newdisk` при помощи `grep newdisk`.

## 7) Создайте на примонтированном диске несколько файлов.

```bash
sudo touch /mnt/newdisk/file1.txt /mnt/newdisk/file2.txt
sudo bash -c 'echo "Да, очередное задание по ОС" > /mnt/newdisk/file3.txt'
ls -l /mnt/newdisk
cat /mnt/newdisk/file3.txt
```

![alt text](image-38.png)

`bash -c` нужен потому, что перенаправление будет выполняться от имени текущего пользователя, у которого недостаточно прав. А через оболочку `bash` всё сработает, так как она запущена от sudo.

Так же как и в `task1` появилась директория lost+found.

## 8) Отмонтируйте диск и проверьте, видны ли созданные файлы через каталог монтирования. Объясните результат.

```bash
sudo umount /mnt/newdisk
ls -l /mnt/newdisk
findmnt /mnt/newdisk
```

![alt text](image-39.png)

`/mnt/newdisk` - пустой каталог на корневой файловой системе, он служит лишь точкой монтирования. Пока ФС примонтирована, содержимое каталога отображает содержимое подключённой файловой системы, и мы видим файлы с неё. После `umount` файловая система отключается от дерева каталогов, и мы снова видим исходный каталог корневой ФС - он пуст.

Файлы не удалились, они лежат внутри образа `/root/disk.img` на разделе `loop0p1` и снова станут видны после повторного монтирования:

```bash
sudo mount /dev/loop0p1 /mnt/newdisk
ls /mnt/newdisk
sudo umount /mnt/newdisk
```

![alt text](image-40.png)

## 9) Настройте автоматическое монтирование файловой системы при загрузке через `/etc/fstab`.

Можно сделать так:

```bash
sudo bash -c "echo '/dev/loop0p1  /mnt/newdisk  ext4  defaults  0  2' >> /etc/fstab"
```

Но сделаем правильно сразу, поэтому скрина не будет.

Но тогда он может, например, сломать загрузку, если не будет `/dev/loop0p1` и тому подобные вещи. 

## 10) Для записи в `/etc/fstab` используйте UUID файловой системы, а не имя вида `/dev/sdX`.

Имена вида `/dev/loopN` назначаются ядром динамически и могут измениться, а `UUID` записан в самой файловой системе и остаётся постоянным. Поэтому в `fstab` используется `UUID`.

Узнаем `UUID`:

```bash
lsblk -no UUID /dev/loop0p1
```

![alt text](image-41.png)

`-n` - флаг, который убирает заголовки.

`-o столбец/столбцы` - флаг, который выводит указанные колонки (в нашем случае - `UUID`)

Наш `UUID` ФС - `91bb66a3-d09c-4e7e-923b-f8e81a981f5e`

Подключаем автомонтирование по `UUID`:

```bash
sudo bash -c "echo 'UUID=91bb66a3-d09c-4e7e-923b-f8e81a981f5e  /mnt/newdisk  ext4  defaults,nofail  0 2' >> /etc/fstab"
cat /etc/fstab
```

![alt text](image-42.png)

Передаём в `bash` по причине прав для `>>`.

`UUID=91bb66a3-d09c-4e7e-923b-f8e81a981f5e` - источник, то есть файловая система на разделе `loop0p1` (`UUID` записан в самой ФС).

`/mnt/newdisk` - куда монтировать.

`ext4` - файловая система.

`defaults` - стандартные опции.

`nofail` - не останавливать загрузку, если монтирование неудачное.

`dump 0` - не делать резервную копию.

`pass 2` - порядок проверки `fsck`.

Так как файл-образ после перезагрузки сам не подключается как блочное устройство, его подключает сервис `disk-img-loop.service` до монтирования `fstab`. После этого файловая система находится по UUID и монтируется записью из `/etc/fstab`.

Создание `disk-img-loop.service`:

```bash
sudo tee /etc/systemd/system/disk-img-loop.service > /dev/null << 'UNIT'
[Unit]
Description=Attach /root/disk.img as loop device
DefaultDependencies=no
After=systemd-remount-fs.service
Before=local-fs-pre.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/sbin/losetup -fP /root/disk.img

[Install]
WantedBy=local-fs.target
UNIT
```

![alt text](image-43.png)

`tee` — это команда, которая читает данные со стандартного ввода (stdin) и записывает их одновременно в стандартный вывод (stdout) и в один или несколько файлов.

Включаем сервис, чтобы он запускался при каждой загрузке:

```bash
sudo systemctl daemon-reload
sudo systemctl enable disk-img-loop.service
systemctl is-enabled disk-img-loop.service
```

![alt text](image-44.png)

## 11) Проверьте корректность `/etc/fstab` до перезагрузки.

```bash
sudo findmnt --verify
sudo umount /mnt/newdisk
sudo losetup -d /dev/loop0
sudo losetup -a
sudo systemctl restart disk-img-loop.service
sudo losetup -a
sudo mount -a
df -hT /mnt/newdisk
findmnt /mnt/newdisk
```

![alt text](image-45.png)

`restart` используется потому, что сервис типа `oneshot` с `RemainAfterExit=yes` остаётся в состоянии активен после первого запуска, и повторный `start` ничего не выполнил бы.

`sudo findmnt --verify` - проверка файла `/etc/fstab` на корректность и пригодность к использованию.

`losetup -d` - отсоединить loop-устройство `/dev/loop0` от файла-образа.

`losetup -a` - показать все активные loop-устройства.

`mount -a` - флаг монтирования всего из `/etc/fstab`.

## 12) Перезагрузите систему и убедитесь, что файловая система примонтирована автоматически.

Перезагрузимся:

```bash
sudo reboot
```

![alt text](image-46.png)

Проверка автоматического монтирования:

```bash
sudo losetup -a
findmnt /mnt/newdisk
df -h /mnt/newdisk
ls -l /mnt/newdisk
```

![alt text](image-47.png)