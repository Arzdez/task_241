# Файловые системы: монтирование и fstab

## 1. Содержимое /etc/fstab
Файл `/etc/fstab` (File System Table) хранит статическую информацию о файловых системах, которые должны быть автоматически смонтированы при загрузке системы. Каждая строка описывает одно устройство: его идентификатор (UUID или имя), точку монтирования, тип ФС и опции [citation:1][citation:6].
```shell
cat /etc/fstab
```

<img width="623" height="182" alt="image" src="https://github.com/user-attachments/assets/422c0a27-1165-407d-94b4-480aa05003eb" />


## 2. Добавление виртуального диска
В настройках виртуальной машины был добавлен доп виртуальный жёсткий диск на 2 ГБ

## 3. Определение нового диска
После загрузки система увидит новый диск (`/dev/sdb`). Посмотрим список блочных устройств.
```shell
lsblk
sudo fdisk -l /dev/sdb
```

<img width="560" height="488" alt="image" src="https://github.com/user-attachments/assets/7a56baea-b5b6-434d-93ee-47ee1694295f" />


## 4. Создание таблицы разделов и раздела
Используем утилиту `fdisk` в интерактивном режиме. Внутри утилиты создаём новый раздел (результат на фото)
```shell
sudo fdisk /dev/sdb
```

<img width="713" height="453" alt="image" src="https://github.com/user-attachments/assets/a37f0ed8-c75e-4187-a3bf-1555e7bcd062" />


## 5. Создание файловой системы ext4
Создаем ФС ext4 на разделе с помощью `mkfs`.
```shell
sudo mkfs.ext4 /dev/sdb1
```

<img width="566" height="216" alt="image" src="https://github.com/user-attachments/assets/45ef5964-7d77-4e1a-a647-17209252b163" />


## 6. Ручное монтирование
Создаем точку монтирования в `/mnt` и монтируем туда раздел.
```shell
sudo mkdir -p /mnt/newdisk
sudo mount /dev/sdb1 /mnt/newdisk
df -h | grep newdisk
```

<img width="424" height="82" alt="image" src="https://github.com/user-attachments/assets/f752d890-2565-4134-b35b-badf2537e9f0" />


## 7. Создание тестовых файлов
Создадим несколько файлов на примонтированном диске.
```shell
sudo touch /mnt/newdisk/test1.txt /mnt/newdisk/test2.txt
ls -l /mnt/newdisk
```

<img width="469" height="118" alt="image" src="https://github.com/user-attachments/assets/27a0c9ff-2e42-4b00-8b20-04a10f9b41a1" />


## 8. Размонтирование и проверка
Отмонтируем диск и проверим, видны ли файлы через точку монтирования. После размонтирования каталог `/mnt/newdisk` снова становится пустым (файлы "исчезают", потому что они лежат на отключенном диске, а не в самой папке).
```shell
sudo umount /mnt/newdisk
ls -l /mnt/newdisk
```

<img width="198" height="62" alt="image" src="https://github.com/user-attachments/assets/e943da5a-d42c-43f7-b5bc-f8e582181d02" />


## 9. Получение UUID
Для настройки автоматического монтирования был получен уникальный идентификатор, его использовать предпочтительнее, чем имя `/dev/sdb1`, так как имена устройств могут меняться при перезагрузке.
```shell
sudo blkid /dev/sdb1
```

<img width="678" height="62" alt="image" src="https://github.com/user-attachments/assets/94562005-9dcb-4ab1-91aa-6850754847f4" />


## 10. Настройка /etc/fstab
Добавим строку для автоматического монтирования при загрузке в конец файла.
```shell
echo "UUID=(тот идентификатор который мы получили) /mnt/newdisk ext4 defaults 0 2" | sudo tee -a /etc/fstab
cat /etc/fstab
```

<img width="860" height="259" alt="image" src="https://github.com/user-attachments/assets/78522213-feb0-4063-aceb-e877e39d34c6" />


## 11. Проверка fstab до перезагрузки
Команда `mount -a` пытается смонтировать всё, что указано в fstab, так мы проверили корректность синтаксиса `/ect/fstab`.
```shell
sudo mount -a
df -h | grep newdisk
```

<img width="562" height="98" alt="image" src="https://github.com/user-attachments/assets/ed52bb9a-137b-4892-ba4e-3c5e69f5220e" />


## 12. Перезагрузка и проверка
Перезагружаем систему и проверяем, что диск примонтировался автоматически.
```shell
sudo reboot
```

*После перезагрузки:*
```shell
df -h | grep newdisk
ls /mnt/newdisk
```

<img width="421" height="78" alt="image" src="https://github.com/user-attachments/assets/d274e952-dbbb-49a3-abd2-7db4fea791f7" />
