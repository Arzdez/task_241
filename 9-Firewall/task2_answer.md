
# Решение задач

## 1. Установить и запустить firewalld

Перед установкой firewalld было отключено автоматическое восстановление правил iptables:

```shell
sudo systemctl disable --now netfilter-persistent
```

Для сброса предыдущих правил использовались команды:

```shell
sudo iptables -P INPUT ACCEPT
sudo iptables -F INPUT
```

Для установки firewalld:

```shell
sudo apt-get install firewalld
```

Для запуска службы и включения автозагрузки:

```shell
sudo systemctl enable --now firewalld
```

Для проверки состояния:

```shell
sudo firewall-cmd --state
```

![Screenshot example](images2/image.png)

**Результат:** firewalld установлен и успешно запущен.

## 2. Определить активную зону и интерфейсы, относящиеся к ней

Для определения активной зоны использовалась команда:

```shell
sudo firewall-cmd --get-active-zones
```

Для просмотра текущей конфигурации зоны:

```shell
sudo firewall-cmd --list-all
```

![Screenshot example](images2/image1.png)

**Результат выполнения команд:**

- Активная зона — public.
- Сетевой интерфейс — enp0s1.
- Разрешённые сервисы — dhcpv6-client, ssh.
- Дополнительные разрешённые порты отсутствуют.

**Результат:** определена активная зона firewalld и получена её исходная конфигурация.

## 3. Проверить возможность подключения по SSH

Для подключения к виртуальной машине из терминала MacBook использовалась команда:

```shell
ssh maria@192.168.64.3
```

Для проверки текущего пользователя:

```shell
whoami
```

![Screenshot example](images2/image2.png)

**Результат:** подключение по SSH при работающем firewalld успешно выполнено.

## 4. Если SSH не разрешён — добавить соответствующий сервис в нужную зону

Для разрешения SSH в зоне public используется команда:

```shell
sudo firewall-cmd --zone=public --add-service=ssh
```

В текущей конфигурации сервис ssh уже разрешён, поэтому дополнительное изменение настроек не требуется.

**Результат:** сервис SSH разрешён в активной зоне public.

## 5. Вывести список разрешённых сервисов и портов с помощью firewall-cmd

Для просмотра разрешённых сервисов и портов использовались команды:

```shell
sudo firewall-cmd --zone=public --list-services
sudo firewall-cmd --zone=public --list-ports
```

![Screenshot example](images2/image3.png)

**Результат выполнения команд:**

```text
dhcpv6-client ssh
```

**Результат:** в зоне public разрешены сервисы dhcpv6-client и ssh. Дополнительные порты отсутствуют.

## 6. Можно ли добавлять доступ по названию сервиса, а не только номеру порта?

Да, firewalld позволяет разрешать доступ по названию сервиса с помощью параметра --add-service.

Например, для разрешения SSH используется команда:

```shell
sudo firewall-cmd --zone=public --add-service=ssh
```

Firewalld автоматически определяет необходимые для данного сервиса порты и протоколы.

## 7. На локальной виртуальной машине подключиться к Samba-серверу из предыдущего задания

Для установки клиента Samba использовалась команда:

```shell
sudo apt-get install smbclient
```

Первоначально была выполнена попытка прямого подключения:

```shell
smbclient //192.168.6.107/public -N -U guest -t 5
```

Поскольку учебный сервер находится во внутренней сети, для подключения был создан SSH-туннель в терминале MacBook:

```shell
ssh -N -L 192.168.64.1:1445:127.0.0.1:445 lab
```

На виртуальной машине Ubuntu была выполнена команда:

```shell
smbclient //192.168.64.1/public -p 1445 -N -U guest
```

Для просмотра содержимого общего ресурса:

```shell
ls
```

![Screenshot example](images2/image4.png)

В списке файлов отобразился файл test.txt, созданный в предыдущей лабораторной работе.

**Результат:** подключение к Samba-серверу с локальной виртуальной машины успешно выполнено через SSH-туннель.

## 8. Если firewall блокирует Samba — разрешить нужный сервис

Для разрешения сервиса Samba в зоне public использовалась команда:

```shell
sudo firewall-cmd --zone=public --add-service=samba
```

Для проверки списка разрешённых сервисов:

```shell
sudo firewall-cmd --zone=public --list-services
```

![Screenshot example](images2/image5.png)

Подключение к удалённому Samba-серверу через SSH-туннель работало и до добавления сервиса. Сервис samba был добавлен для разрешения входящего SMB-трафика на виртуальной машине.

**Результат:** сервис Samba успешно добавлен в активную зону public.

## 9. Добавить тестовый TCP-порт, показать его в конфигурации и удалить

Для добавления TCP-порта 8080 использовалась команда:

```shell
sudo firewall-cmd --zone=public --add-port=8080/tcp
```

Для проверки добавленного порта:

```shell
sudo firewall-cmd --zone=public --list-ports
```

Для удаления тестового порта использовалась команда:

```shell
sudo firewall-cmd --zone=public --remove-port=8080/tcp
```

После удаления была выполнена повторная проверка:

```shell
sudo firewall-cmd --zone=public --list-ports
```

![Screenshot example](images2/image6.png)

**Результат:** TCP-порт 8080 успешно добавлен, проверен и удалён. Список дополнительных разрешённых портов пуст.
```

## 10. Сделать требуемые изменения постоянными

Для просмотра текущей конфигурации использовалась команда:

```shell
sudo firewall-cmd --zone=public --list-all
```

Для сохранения текущих настроек в постоянную конфигурацию:

```shell
sudo firewall-cmd --runtime-to-permanent
```

Для просмотра постоянной конфигурации:

```shell
sudo firewall-cmd --permanent --zone=public --list-all
```

![Screenshot example](images2/image7.png)

В текущей и постоянной конфигурациях разрешены следующие сервисы:

```text
services: dhcpv6-client samba ssh
```

Дополнительные разрешённые порты отсутствуют.

**Результат:** текущие настройки firewalld успешно сохранены в постоянную конфигурацию.

## 11. Перезагрузить firewalld и убедиться, что постоянная конфигурация сохранилась

Для перезагрузки конфигурации firewalld использовалась команда:

```shell
sudo firewall-cmd --reload
```

Для проверки настроек после перезагрузки:

```shell
sudo firewall-cmd --zone=public --list-all
```

![Screenshot example](images2/image8.png)

После перезагрузки сохранились следующие параметры:

- Активная зона — public.
- Сетевой интерфейс — enp0s1.
- Разрешённые сервисы — dhcpv6-client, samba, ssh.
- Дополнительные порты отсутствуют.

**Результат:** постоянная конфигурация firewalld успешно восстановлена после перезагрузки настроек.

## 12. Определить, какой backend использует firewalld в системе

Для определения используемого backend была выполнена команда:

```shell
sudo grep FirewallBackend /etc/firewalld/firewalld.conf
```

Для просмотра существующих таблиц использовалась команда:

```shell
sudo nft list tables
```

![Screenshot example](images2/image9.png)

Backend nftables отвечает за обработку и фильтрацию сетевого трафика на уровне ядра Linux.

**Результат:** установлено, что firewalld использует backend nftables.
