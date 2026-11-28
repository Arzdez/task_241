# RAID-массивы в Linux

## 1. Что такое RAID и основные уровни
**RAID** (Redundant Array of Independent Disks) — это технология объединения нескольких физических дисков в один логический массив для повышения производительности, надежности или того и другого.
Основные уровни:
*   **RAID 0 (чередование):** Данные разбиваются на блоки и записываются поочередно на разные диски. Дает максимальную скорость и полный объем, но **нет отказоустойчивости** (выход из строя одного диска уничтожает все данные) [citation:1].
*   **RAID 1 (зеркалирование):** Данные полностью дублируются на двух дисках. Скорость чтения выше, запись чуть медленнее, но есть **высокая отказоустойчивость** (при отказе одного диска данные сохраняются на втором) [citation:1].
*   **Другие уровни:** RAID 5 (четность, минимум 3 диска), RAID 6 (двойная четность), RAID 10 (комбинация зеркалирования и чередования).

## 2. Добавление дисков и подготовка
В настройках VirtualBox были добавлены два новых виртуальных диска (например, `/dev/sdc` и `/dev/sdd`). Проверим, что система их видит, и установим утилиту `mdadm`.
```shell
lsblk
sudo apt update
sudo apt install -y mdadm
```

<img width="652" height="521" alt="image" src="https://github.com/user-attachments/assets/854e02eb-be09-47b0-9dda-5daaefd4540a" />

<img width="715" height="155" alt="image" src="https://github.com/user-attachments/assets/1d8a1d49-0af7-4e3c-9e5b-997d35c7d05f" />


## 3. Создание RAID0
Создаем массив RAID0 из двух дисков. Устройство будет называться `/dev/md0`.
```shell
sudo mdadm --create --verbose /dev/md0 --level=0 --raid-devices=2 /dev/sdd /dev/sdc
```

<img width="666" height="82" alt="image" src="https://github.com/user-attachments/assets/83451114-769b-4e72-9410-40e23972927b" />


### Проверка состояния RAID0
Смотрим статус массива.
```shell
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

<img width="591" height="644" alt="image" src="https://github.com/user-attachments/assets/68f92d0a-bcfd-48a3-ac37-c6dd631fbac7" />


## 4. Файловая система и тестовые файлы на RAID0
Создаем ext4 на массиве и монтируем его.
```shell
sudo mkfs.ext4 /dev/md0
sudo mkdir -p /mnt/raid0
sudo mount /dev/md0 /mnt/raid0
sudo touch /mnt/raid0/file1.txt /mnt/raid0/file2.txt
ls -l /mnt/raid0
```

<img width="562" height="368" alt="image" src="https://github.com/user-attachments/assets/db3871bc-e0e5-4dac-b6b9-6c5622f68322" />


## 5. Удаление RAID0 и создание RAID1
Сначала размонтируем и остановим RAID0. Затем создадим RAID1 из тех же дисков [citation:6].
```shell
sudo umount /mnt/raid0
sudo mdadm --stop /dev/md0
sudo mdadm --zero-superblock /dev/sdd /dev/sdc
sudo mdadm --create --verbose /dev/md0 --level=1 --raid-devices=2 /dev/sdd /dev/sdc
```

<img width="473" height="165" alt="image" src="https://github.com/user-attachments/assets/8acc5c2f-306a-44fe-a431-cddf281f49f8" />


### Проверка состояния RAID1
```shell
cat /proc/mdstat
sudo mdadm --detail /dev/md0
```

<img width="555" height="657" alt="image" src="https://github.com/user-attachments/assets/99bc765d-41e5-43f4-bfc5-6452f87ceaf1" />


## 6. Файловая система на RAID1 и проверка чтения/записи
Создаем ext4, монтируем и записываем тестовые файлы (они автоматически продублируются на оба диска).
```shell
sudo mkfs.ext4 /dev/md0
sudo mount /dev/md0 /mnt/raid0
sudo touch /mnt/raid0/raid1_test1.txt /mnt/raid0/raid1_test2.txt
ls -l /mnt/raid0
```

<img width="533" height="348" alt="image" src="https://github.com/user-attachments/assets/49b186b1-5254-45c6-92d8-5b0ae98819de" />


## 7. Имитация отказа диска RAID1
Помечаем один диск (`/dev/sdd`) как неисправный и удаляем его из массива.
```shell
sudo mdadm /dev/md0 --fail /dev/sdd
sudo mdadm /dev/md0 --remove /dev/sdd
cat /proc/mdstat
```

<img width="375" height="178" alt="image" src="https://github.com/user-attachments/assets/d1197063-b6fe-4259-9ae1-a2871b34ccab" />


### Проверка доступности данных
Несмотря на «отказ» диска, данные на массиве остаются доступны, так как работает зеркало на `/dev/sdc`.

ls -l /mnt/raid0
cat /proc/mdstat

<img width="484" height="223" alt="image" src="https://github.com/user-attachments/assets/37521b95-cf75-4989-b6da-8a806a46fbcd" />


## 8. Восстановление массива
Возвращаем диск в массив (или добавляем новый). Начнется процесс ресинхронизации (восстановления).
```shell
sudo mdadm /dev/md0 --add /dev/sdd
cat /proc/mdstat
```

<img width="399" height="130" alt="image" src="https://github.com/user-attachments/assets/f7b2e115-ecd6-433e-9352-038467a22d0b" />



---

## Краткое сравнение RAID0 и RAID1
*   **Производительность:** RAID0 быстрее (чтение и запись идут параллельно на оба диска). RAID1 быстрее читает (можно читать с любого диска), но запись чуть медленнее (нужно записать на оба).
*   **Емкость:** RAID0 дает полный суммарный объем (например, 2 диска по 1 ГБ = 2 ГБ). RAID1 дает объем одного диска (2 диска по 1 ГБ = 1 ГБ), второй диск — это «зеркало».
*   **Отказоустойчивость:** RAID0 не переживает отказ ни одного диска. RAID1 переживает отказ одного диска без потери данных.

## Дополнительные вопросы
*   **Файловые системы с функциями RAID:** ZFS и Btrfs имеют встроенную поддержку RAID-подобных функций (например, зеркалирование и контрольные суммы) .
*   **RAID при установке:** многие установщики Linux позволяют создать программный RAID (или настроить LVM) на этапе разметки дисков.
