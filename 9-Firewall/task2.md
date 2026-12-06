# Открываем firewalld

1) Установите и запустите `firewalld`.
2) Определите активную зону и интерфейсы, относящиеся к ней.
3) Проверьте возможность подключения по SSH.
4) Если SSH не разрешён — добавьте соответствующий сервис в нужную зону.
5) Выведите список разрешённых сервисов и портов с помощью `firewall-cmd`.
6) Можно ли добавлять доступ по названию сервиса, а не только номеру порта?
7) На вашей локальной виртуальной машине подключитесь к Samba-серверу из предыдущего задания.
8) Если firewall блокирует Samba — разрешите нужный сервис.
9) Добавьте один тестовый TCP-порт по номеру, покажите его в конфигурации и удалите.
10) Сделайте требуемые изменения постоянными.
11) Перезагрузите VM или firewalld и убедитесь, что постоянная конфигурация сохранилась.
12) Определите, какой backend использует firewalld в вашей системе.

## Критерий приёмки

В отчёте должны быть:
- активная зона firewalld;
- интерфейс, привязанный к этой зоне;
- список разрешённых сервисов и портов до изменений;
- команда добавления SSH-сервиса;
- команда добавления Samba-сервиса;
- пример добавления TCP-порта по номеру;
- вывод runtime-конфигурации;
- вывод permanent-конфигурации;
- команда применения постоянных изменений;
- вывод после reload или reboot, подтверждающий сохранение правил;
- информация о backend, используемом firewalld.

# Открываем firewalld

## 1. Установка и запуск firewalld

Обновлён список доступных пакетов:

```bash
sudo apt update
```

<img width="607" height="140" alt="image" src="https://github.com/user-attachments/assets/23096d16-a4db-4521-8441-9b5034f61407" />


Выполнена установка firewalld:

```bash
sudo apt install firewalld -y
```

<img width="731" height="524" alt="image" src="https://github.com/user-attachments/assets/224edde0-6607-4326-8eab-1f6bd761af62" />


Выполнен запуск службы и включён её автозапуск:

```bash
sudo systemctl enable --now firewalld
```

Проверено состояние firewalld:

```bash
sudo firewall-cmd --state
```
<img width="722" height="73" alt="image" src="https://github.com/user-attachments/assets/e61b6f47-7d7e-4edd-b996-3093eab9d60f" />


**Результат:** firewalld успешно установлен и запущен.
Состояние службы — `running`.

## 2. Определение активной зоны и сетевых интерфейсов

Для определения активной зоны и привязанных к ней
сетевых интерфейсов выполнена команда:

```bash
sudo firewall-cmd --get-active-zones
```

Для определения зоны по умолчанию выполнена команда:

```bash
sudo firewall-cmd --get-default-zone
```

Для просмотра сетевых интерфейсов и их IP-адресов
выполнена команда:

```bash
ip -br a
```

<img width="728" height="190" alt="image" src="https://github.com/user-attachments/assets/e94f94f2-11ce-4d14-b25d-131895100ea8" />


**Результат:**

- Активная зона — `public`.
- Зона по умолчанию — `public`.
- Сетевой интерфейс — `enp0s1`.
- IP-адрес — `192.168.64.2/24`.
- Состояние интерфейса — `UP`.

## 3. Проверка возможности подключения по SSH

Проверено состояние службы SSH:

```bash
sudo systemctl status ssh
```

<img width="738" height="357" alt="image" src="https://github.com/user-attachments/assets/55b5e689-d668-43be-803c-0c494b6d94aa" />


Служба SSH запущена и находится в состоянии
`active (running)`.

Проверено наличие разрешения SSH в зоне `public`:

```bash
sudo firewall-cmd --zone=public --query-service=ssh
```

<img width="718" height="52" alt="image" src="https://github.com/user-attachments/assets/6039450c-2289-408f-82c7-f24e24028134" />


Получен результат `yes`, подтверждающий,
что сервис SSH разрешён.

Из терминала macOS выполнено подключение
к виртуальной машине:

```bash
ssh nastya@192.168.64.2
```
<img width="618" height="442" alt="image" src="https://github.com/user-attachments/assets/4e25c8b4-8d0d-453b-b31a-ff8fa26803a3" />


**Результат:** подключение по SSH успешно установлено.
Firewalld не блокирует доступ по SSH.


## 4. Разрешение SSH в активной зоне

Для разрешения SSH в зоне `public` выполнена команда:

```bash
sudo firewall-cmd --zone=public --add-service=ssh
```

Проверено наличие разрешения:

```bash
sudo firewall-cmd --zone=public --query-service=ssh
```

<img width="738" height="136" alt="image" src="https://github.com/user-attachments/assets/9e68bc11-c50c-44b3-a574-5662a298d209" />


**Результат:** сервис SSH уже был разрешён
в зоне `public`. Дополнительные изменения
конфигурации не потребовались.

## 5. Просмотр разрешённых сервисов и портов

Для просмотра разрешённых сервисов выполнена команда:

```bash
sudo firewall-cmd --zone=public --list-services
```

Для просмотра отдельно разрешённых портов выполнена команда:

```bash
sudo firewall-cmd --zone=public --list-ports
```

Для просмотра полной текущей конфигурации (runtime)
выполнена команда:

```bash
sudo firewall-cmd --zone=public --list-all
```

<img width="718" height="424" alt="image" src="https://github.com/user-attachments/assets/aa582a03-f1f0-4597-95a4-71c993c3b934" />


**Результат:** в зоне `public` разрешены сервисы
`dhcpv6-client` и `ssh`.
Отдельно добавленные порты отсутствуют.
Получена текущая конфигурация firewalld до изменений.

## 6. Добавление доступа по названию сервиса

В firewalld можно разрешать доступ по названию сервиса
с помощью параметра `--add-service`.

Например, для разрешения SSH используется команда:

```bash
sudo firewall-cmd --zone=public --add-service=ssh
```

Также можно разрешить доступ по номеру порта
с помощью параметра `--add-port`:

```bash
sudo firewall-cmd --zone=public --add-port=22/tcp
```

При добавлении сервиса по названию firewalld
автоматически разрешает необходимые для него
порты и протоколы.

Это удобнее, поскольку не требуется вручную
указывать номера портов для каждого сервиса.

## 7. Проверка подключения к Samba-серверу

Проверено состояние службы Samba:

```bash
sudo systemctl status smbd
```

Проверено наличие разрешения Samba в зоне `public`:

```bash
sudo firewall-cmd --zone=public --query-service=samba
```

Получен список общих сетевых ресурсов:

```bash
smbclient -L //192.168.64.2 -N
```
<img width="739" height="662" alt="image" src="https://github.com/user-attachments/assets/3a39d7cf-bb80-429c-aa3e-e791d10feef6" />


Выполнена попытка подключения к Samba-серверу
через Finder в macOS по адресу:

```text
smb://192.168.64.2
```
<img width="664" height="526" alt="image" src="https://github.com/user-attachments/assets/4ad2b233-4a25-4b56-9a42-6f625dc6cd19" />


**Результат:** служба Samba запущена, локальное
подключение работает, однако подключение с macOS
не удалось. Сервис Samba не разрешён в зоне `public`.

<img width="399" height="355" alt="image" src="https://github.com/user-attachments/assets/2fec583e-7070-45f9-857e-deb7c8d4e613" />

## 8. Разрешение Samba в firewalld

Для разрешения Samba в зоне `public` выполнена команда:

```bash
sudo firewall-cmd --zone=public --add-service=samba
```
<img width="731" height="96" alt="image" src="https://github.com/user-attachments/assets/60f2803b-57ee-4263-86ff-a8acd5739c33" />

Проверен список разрешённых сервисов:

```bash
sudo firewall-cmd --zone=public --list-services
```

<img width="724" height="49" alt="image" src="https://github.com/user-attachments/assets/b813e0dc-5f13-424c-acd6-028d54e22193" />


Обнаружена блокировка входящих подключений
старыми правилами iptables:

```bash
sudo iptables -L INPUT -n -v
```

<img width="740" height="200" alt="image" src="https://github.com/user-attachments/assets/8a983411-a88a-43da-a136-dfa3d1cd2b36" />


Создана резервная копия правил iptables:

```bash
sudo sh -c 'iptables-save > /root/iptables-backup.rules'
```

Изменена политика INPUT для устранения конфликта
между iptables и firewalld:

```bash
sudo iptables -P INPUT ACCEPT
```
<img width="730" height="69" alt="image" src="https://github.com/user-attachments/assets/25c45ada-6110-4e7b-83d6-dc917a30d368" />

Проверено состояние firewalld:

```bash
sudo firewall-cmd --state
```

<img width="649" height="68" alt="image" src="https://github.com/user-attachments/assets/334aff6b-0c13-4f66-b3f1-79452c02a012" />


Выполнено повторное подключение к Samba-серверу
через Finder:

```text
smb://192.168.64.2
```

<img width="399" height="355" alt="image" src="https://github.com/user-attachments/assets/2fec583e-7070-45f9-857e-deb7c8d4e613" />

<img width="768" height="407" alt="image" src="https://github.com/user-attachments/assets/763fdda8-0f3d-4e84-a4c1-a739f79c0cd2" />


**Результат:** сервис Samba разрешён в зоне `public`.
Подключение к сетевому ресурсу успешно установлено,
файл `test.txt` доступен.

## 9. Добавление и удаление тестового TCP-порта

Для добавления тестового порта 8080 по протоколу TCP
выполнена команда:

```bash
sudo firewall-cmd --zone=public --add-port=8080/tcp
```

Проверено наличие порта в конфигурации:

```bash
sudo firewall-cmd --zone=public --list-ports
```

Выполнено удаление тестового порта:

```bash
sudo firewall-cmd --zone=public --remove-port=8080/tcp
```

Повторно проверен список разрешённых портов:

```bash
sudo firewall-cmd --zone=public --list-ports
```

<img width="731" height="195" alt="image" src="https://github.com/user-attachments/assets/97dd9122-a4a8-4766-92ad-ea7a000ad5b5" />


**Результат:** тестовый порт 8080/tcp успешно добавлен
и удалён. После удаления список отдельно разрешённых
портов пуст.

## 10. Сохранение постоянной конфигурации

Просмотрена текущая конфигурация (runtime):

```bash
sudo firewall-cmd --zone=public --list-all
```
<img width="729" height="315" alt="image" src="https://github.com/user-attachments/assets/31ea97f0-a4f7-4af6-b953-67dd0801fca5" />

Просмотрена постоянная конфигурация (permanent):

```bash
sudo firewall-cmd --permanent --zone=public --list-all
```

<img width="718" height="334" alt="image" src="https://github.com/user-attachments/assets/805b254b-ccac-4d69-96bd-0cc48e573d77" />


Для переноса текущей конфигурации в постоянную
выполнена команда:

```bash
sudo firewall-cmd --runtime-to-permanent
```

Проверена постоянная конфигурация после сохранения:

```bash
sudo firewall-cmd --permanent --zone=public --list-all
```

<img width="730" height="384" alt="image" src="https://github.com/user-attachments/assets/216423cf-dfdf-410c-9bff-b84e790695df" />


**Результат:** изменения успешно сохранены.
В постоянной конфигурации разрешены сервисы
`dhcpv6-client`, `samba` и `ssh`.
Тестовый TCP-порт отсутствует.

## 11. Перезагрузка firewalld и проверка сохранения конфигурации

Выполнена перезагрузка конфигурации firewalld:

```bash
sudo firewall-cmd --reload
```

Проверена конфигурация зоны `public` после перезагрузки:

```bash
sudo firewall-cmd --zone=public --list-all
```

Проверено состояние firewalld:

```bash
sudo firewall-cmd --state
```

<img width="680" height="394" alt="image" src="https://github.com/user-attachments/assets/b5faa1d1-2e05-4c0d-a855-e06ff00042e1" />


**Результат:** после перезагрузки конфигурации
сервисы `dhcpv6-client`, `samba` и `ssh` остались
разрешёнными. Firewalld продолжает работать.
Сохранение постоянной конфигурации подтверждено.

## 12. Определение backend firewalld

Для определения используемого backend выполнена
проверка конфигурационного файла firewalld:

```bash
sudo grep '^FirewallBackend=' /etc/firewalld/firewalld.conf
```

Для просмотра таблиц nftables выполнена команда:

```bash
sudo nft list tables
```

<img width="726" height="144" alt="image" src="https://github.com/user-attachments/assets/297d6c43-e0ea-4728-93fb-0ade037e7712" />

**Результат:** firewalld использует backend `nftables`.
Это подтверждается параметром `FirewallBackend=nftables`
и наличием таблицы `inet firewalld`.

## Вывод

Firewalld позволяет управлять сетевым доступом
с помощью зон, сервисов и портов.
Поддерживает временную и постоянную конфигурации,
а также использует nftables для фильтрации
сетевого трафика.
