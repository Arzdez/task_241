# Открываем firewalld

## 1. Установка и запуск `firewalld`

Предварительно остановлена и отключена служба `iptables.service` во избежание конфликтов правил, после чего установлен пакет `firewalld` и включена служба `firewalld.service`:

```bash
sudo systemctl disable --now iptables
sudo apt-get install -y firewalld
sudo systemctl enable --now firewalld
```

## 2. Определение активной зоны и привязанных интерфейсов

Проверка активных зон и привязка сетевого интерфейса `eth0` к зоне по умолчанию `public`:

```bash
sudo firewall-cmd --zone=public --add-interface=eth0 --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --get-active-zones
```

Полученный результат:

```text
public (default)
  interfaces: eth0
```

Краткое пояснение результата: активной зоной по умолчанию является **`public`**, к ней привязан сетевой интерфейс **`eth0`**.

## 3–5. Проверка SSH, добавление сервиса и вывод исходного списка разрешённых сервисов и портов

### Список разрешённых сервисов и портов до внесения изменений:

```bash
sudo firewall-cmd --list-all
```

Полученный результат:

```text
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces:
  sources:
  services: dhcpv6-client ssh
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
```

Краткое пояснение: сервис **`ssh`** в зоне `public` уже разрешён по умолчанию (при попытке повторного добавления выводится `Warning: ALREADY_ENABLED: ssh`), поэтому текущее SSH-подключение работает штатно. Команда явного добавления сервиса SSH:

```bash
sudo firewall-cmd --zone=public --add-service=ssh --permanent
```

## 6. Можно ли добавлять доступ по названию сервиса, а не только номеру порта?

**Да, это одно из главных преимуществ `firewalld`.** Вместо запоминания конкретных номеров портов и транспортных протоколов можно указывать символическое имя службы (`--add-service=ssh`, `--add-service=samba`, `--add-service=http`).

Описание каждого сервиса хранится в XML-файлах в `/usr/lib/firewalld/services/` (и пользовательских переопределениях в `/etc/firewalld/services/`) и автоматически открывает все необходимые для службы TCP/UDP-порты (например, для `samba` сразу открываются `137/udp`, `138/udp`, `139/tcp` и `445/tcp`) и при необходимости подгружает модули ядра (`conntrack helpers`).

## 7–8. Подключение к Samba-серверу и разрешение сервиса `samba`

Для пропуска трафика файлового сервера Samba через межсетевой экран в зону `public` добавлен сервис `samba`:

```bash
sudo firewall-cmd --zone=public --add-service=samba --permanent
sudo firewall-cmd --reload
```

Проверка подключения к ресурсу `[public]` Samba-сервера по сетевому IP-адресу виртуальной машины (`192.168.6.105`):

```bash
smbclient //192.168.6.105/public -N -c "ls"
```

Полученный результат:

```text
  .                                   D        0  Tue Dec  8 13:25:51 2026
  ..                                  D        0  Tue Dec  8 13:25:51 2026
  readme.txt                          N       17  Tue Dec  8 13:25:51 2026

                15454048 blocks of size 1024. 13009536 blocks available
```

## 9. Добавление тестового TCP-порта по номеру, проверка и удаление

Использованные команды:

```bash
sudo firewall-cmd --zone=public --add-port=8080/tcp
sudo firewall-cmd --list-ports
sudo firewall-cmd --zone=public --remove-port=8080/tcp
```

Полученный результат:

```text
success
8080/tcp
success
```

## 10–11. Сохранение постоянных изменений, применение (`--reload`) и проверка конфигурации

Постоянные изменения (с флагом `--permanent`) применены без разрыва активных соединений командой **`sudo firewall-cmd --reload`**, после чего сверены текущая (`runtime`) и постоянная (`permanent`) конфигурации:

### Вывод runtime-конфигурации после `--reload` (`sudo firewall-cmd --list-all`):

```text
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: eth0
  sources:
  services: dhcpv6-client samba ssh
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
```

### Вывод permanent-конфигурации (`sudo firewall-cmd --list-all --permanent`):

```text
public (default)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: eth0
  sources:
  services: dhcpv6-client samba ssh
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
```

Краткое пояснение результата: списки `interfaces: eth0` и `services: dhcpv6-client samba ssh` полностью совпадают в обеих конфигурациях, что гарантирует их сохранение после перезагрузки службы или всей виртуальной машины.

## 12. Определение backend, используемого `firewalld` в системе

Использованная команда:

```bash
sudo grep '^FirewallBackend=' /etc/firewalld/firewalld.conf
```

Полученный результат:

```text
FirewallBackend=nftables
```

Краткое пояснение результата: в данной системе (ALT Linux) демон `firewalld` использует современный подсистемный движок фильтрации пакетов ядра Linux — **`nftables`**.

## Критерий приёмки

- **Активная зона `firewalld`:** `public` (пункт 2).
- **Интерфейс, привязанный к этой зоне:** `eth0` (пункт 2).
- **Список разрешённых сервисов и портов до изменений:** `services: dhcpv6-client ssh`, `ports:` пусто (пункт 3–5).
- **Команда добавления SSH-сервиса:** `sudo firewall-cmd --zone=public --add-service=ssh --permanent` (пункт 3–5).
- **Команда добавления Samba-сервиса:** `sudo firewall-cmd --zone=public --add-service=samba --permanent` (пункт 7–8).
- **Пример добавления TCP-порта по номеру:** `sudo firewall-cmd --zone=public --add-port=8080/tcp` и последующее удаление `--remove-port=8080/tcp` (пункт 9).
- **Вывод runtime-конфигурации:** приведён (`sudo firewall-cmd --list-all`, пункт 10–11).
- **Вывод permanent-конфигурации:** приведён (`sudo firewall-cmd --list-all --permanent`, пункт 10–11).
- **Команда применения постоянных изменений:** `sudo firewall-cmd --reload` (пункт 10–11).
- **Вывод после reload, подтверждающий сохранение правил:** приведён в пункте 10–11.
- **Информация о backend, используемом `firewalld`:** `FirewallBackend=nftables` из `/etc/firewalld/firewalld.conf` (пункт 12).
