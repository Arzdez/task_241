# Открываем firewalld

## 1) Установите и запустите `firewalld`.

Устанавливаем `firewalld`:

```bash
sudo apt-get install firewalld
```

Начало установки:

![alt text](image-16.png)

Конец установки:

![alt text](image-17.png)

Запускаем и добавляем в автозагрузку:

```bash
sudo systemctl start firewalld
sudo systemctl enable firewalld
```

![alt text](image-18.png)

Проверка:

```bash
sudo firewall-cmd --state
```

![alt text](image-19.png)

`firewall-cmd` - утилита для управления firewalld.

`--state` - флаг показа состояния.

## 2) Определите активную зону и интерфейсы, относящиеся к ней.

Просматриваем зоны:

```bash
sudo firewall-cmd --get-default-zone
sudo firewall-cmd --get-active-zones
```

![alt text](image-20.png)

`--get-default-zone` - просмотр зоны по умолчанию.

`--get-active-zones` - просмотр активных зон.

Добавляем интерфейс:

```bash
sudo firewall-cmd --zone=public --add-interface=eth0
```

![alt text](image-21.png)

`--zone=название зоны` - указывает зону (в данном случае `public`).

`--add-interface=имя интерфейса` - добавляет указанный интерфейс в зону (в нашем случае `eth0`).

## 3) Проверьте возможность подключения по SSH.

Проверяем возможность входа:

```bash
ssh damirvm
```

![alt text](image-22.png)

Проверяем разрешённые сервисы:

```bash
sudo firewall-cmd --list-services
```

![alt text](image-23.png)

`--list-services` - выводит список разрешённых сервисов.

Разрешены входящие соединения для SSH и DHCPv6-клиента.

## 4) Если SSH не разрешён — добавьте соответствующий сервис в нужную зону.

Вход по SSH разрешён.

В случае, если нет, нужно написать:

```bash
sudo firewall-cmd --permanent --zone=public --add-service=ssh
```

`--permanent` - флаг записи в постоянную конфигурацию.

`--add-service=имя службы` - добавляет выбранную службу (в нашем случае `ssh`).

## 5) Выведите список разрешённых сервисов и портов с помощью `firewall-cmd`.

```bash
sudo firewall-cmd --list-services
sudo firewall-cmd --list-ports
```

![alt text](image-24.png)

`--list-services` - выводит список разрешённых сервисов.

`--list-ports` - выводит список разрешённых портов. Не показывает порты, открытые через сервисы, например `ssh`.

## 6) Можно ли добавлять доступ по названию сервиса, а не только номеру порта?

Да, `firewalld` позволяет открывать доступ по имени сервиса через параметр `--add-service`. Для встроенных сервисов (например, `ssh`, `samba`) уже заданы нужные порты и протоколы, поэтому указывать номера портов вручную не требуется.

Пример:

```bash
sudo firewall-cmd --zone=public --add-service=http
```

`--add-service=имя сервиса` - добавляет сервис в список разрешённых.

## 7) На вашей локальной виртуальной машине подключитесь к Samba-серверу из предыдущего задания.

```bash
smbclient //localhost/MixedAccess -U student1
Slain5Revolt*fuzzy
exit
```

![alt text](image-25.png)

`firewalld` не блокирует подключение к Samba-серверу, так как оно осуществляется через `localhost`.

## 8) Если firewall блокирует Samba — разрешите нужный сервис.

Разрешаем подключение к Samba-серверу:

```bash
sudo firewall-cmd --zone=public --add-service=samba
```

![alt text](image-26.png)

`--add-service=имя сервиса` - добавляет сервис в список разрешённых (в нашем случае `samba`).

Проверяем его появление в списке сервисов:

```bash
sudo firewall-cmd --list-services
```

![alt text](image-27.png)

## 9) Добавьте один тестовый TCP-порт по номеру, покажите его в конфигурации и удалите.

```bash
sudo firewall-cmd --zone=public --add-port=999/tcp
sudo firewall-cmd --list-ports
sudo firewall-cmd --zone=public --remove-port=999/tcp
sudo firewall-cmd --list-ports
```

![alt text](image-28.png)

`--add-port=порт/протокол` - добавляет порт по протоколу (в нашем случае порт `999`, а протокол `tcp`).

`--remove-port=999/tcp` - удаляет порт по протоколу (в данном случае порт `999`, а протокол `tcp`).

`--list-ports` - выводит список разрешённых портов. Не показывает порты, открытые через сервисы, например `ssh`.

## 10) Сделайте требуемые изменения постоянными.

Создаём постоянную привязку интерфейса `eth0` к зоне `public` и делаем постоянное разрешение сервиса Samba:

```bash
sudo firewall-cmd --permanent --zone=public --add-interface=eth0
sudo firewall-cmd --permanent --zone=public --add-service=samba
```

![alt text](image-29.png)

`--permanent` - сохраняет изменения в конфигурации.

Просматриваем сохранённую конфигурацию:

```bash
sudo firewall-cmd --permanent --zone=public --list-all
sudo firewall-cmd --zone=public --list-all
```

![alt text](image-30.png)

![alt text](image-31.png)

`--list-all` - выводит всю конфигурацию.

## 11) Перезагрузите VM или firewalld и убедитесь, что постоянная конфигурация сохранилась.

Перезагружаем конфигурацию `firewalld` и проверяем:

```bash
sudo firewall-cmd --reload
sudo firewall-cmd --list-services
sudo firewall-cmd --get-active-zones
```

![alt text](image-32.png)

`--reload` - перечитывает постоянную конфигурацию и применяет её в `runtime`. Изменения, сделанные без `--permanent`, при этом теряются.

## 12) Определите, какой backend использует firewalld в вашей системе.

```bash
sudo grep FirewallBackend /etc/firewalld/firewalld.conf
```

![alt text](image-33.png)

`/etc/firewalld/firewalld.conf` - главный конфигурационный файл `firewalld`.

Используется `FirewallBackend=nftables`.