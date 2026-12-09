## 1. Список сетевых интерфейсов

### Способ 1: `ip addr show`

```bash
ip addr show
```

```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether bc:24:11:4a:e5:4d brd ff:ff:ff:ff:ff:ff
    inet 192.168.6.110/24 brd 192.168.6.255 scope global eth0
       valid_lft forever preferred_lft forever
    inet6 fe80::be24:11ff:fe4a:e54d/64 scope link proto kernel_ll
       valid_lft forever preferred_lft forever
```

### Способ 2: `networkctl list`

```bash
networkctl list
```

```text
IDX LINK TYPE     OPERATIONAL SETUP
  1 lo   loopback carrier     unmanaged
  2 eth0 ether    routable    configured

2 links listed.
```

## 2. Текущий IPv4-адрес, маска и MAC-адрес рабочего интерфейса

Для рабочего интерфейса **`eth0`**:

 **IPv4-адрес:** `192.168.6.110`

**Маска подсети:** `/24` (`255.255.255.0`)

**MAC-адрес:** `bc:24:11:4a:e5:4d`

## 3. Временное добавление и удаление второго IPv4-адреса

Использованные команды:

```bash
sudo ip addr add 192.168.6.210/24 dev eth0
ip -4 addr show dev eth0
sudo ip addr del 192.168.6.210/24 dev eth0
```

Полученный результат после добавления:

```text
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    inet 192.168.6.110/24 brd 192.168.6.255 scope global eth0
       valid_lft forever preferred_lft forever
    inet 192.168.6.210/24 scope global secondary eth0
       valid_lft forever preferred_lft forever
```

Затем дополнительный адрес удалён командой `sudo ip addr del 192.168.6.210/24 dev eth0`.

## 4. Таблица маршрутизации

Использованная команда:

```bash
ip route show
```

Полученный результат:

```text
default via 192.168.6.1 dev eth0 proto static
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.110
```

## 5. Определение маршрута до заданного IP-адреса

Использованная команда:

```bash
ip route get 8.8.8.8
```

Полученный результат:

```text
8.8.8.8 via 192.168.6.1 dev eth0 src 192.168.6.110 uid 1000
    cache
```

Трафик до `8.8.8.8` направляется через шлюз `192.168.6.1` с интерфейса `eth0` от источника `192.168.6.110`.

## 6 и 7. Таблица соседей ARP/neighbor и MAC-адрес шлюза

Использованная команда:

```bash
ip neigh show
```

Полученный результат:

```text
192.168.6.83 dev eth0 lladdr bc:24:11:38:ef:2a REACHABLE
192.168.6.1 dev eth0 lladdr 6e:63:f8:83:fb:47 STALE
```

MAC-адрес шлюза (`192.168.6.1`): **`6e:63:f8:83:fb:47`**.

## 8. Что такое IP-адрес?

**IP-адрес** - уникальный числовой сетевой идентификатор узла (интерфейса) в IP-сети, используемый для адресации и доставки пакетов на сетевом уровне.

## 9. Для чего нужны маршруты?

**Маршруты** определяют правила пересылки пакетов: через какой сетевой интерфейс и через какой следующий узел отправлять пакеты в ту или иную целевую сеть или ко всем внешним сетям.

## 10. Что такое ARP?

**ARP** (*Address Resolution Protocol*) - протокол определения канального (MAC) адреса устройства в локальной сети по его известному IPv4-адресу.

## 11. Что такое DHCP?

**DHCP** (*Dynamic Host Configuration Protocol*) - протокол автоматического назначения сетевых параметров узлу (IP-адреса, маски подсети, шлюза по умолчанию, DNS-серверов и т.д) при подключении к сети.

## 12. Что такое DNS?

**DNS** (*Domain Name System*) - распределённая система доменных имён, преобразующая понятные человеку имена хостов в IP-адреса и обратно.

## 13. Протокол синхронизации времени

Один из основных протоколов синхронизации времени в сети - **NTP** (*Network Time Protocol*, обычно порт `123/udp`).

## 14 и 15. Широковещательный адрес и расчёт для текущей подсети

**Широковещательный адрес (broadcast)** - последний адрес подсети (все биты хостовой части равны `1`), используемый для отправки пакета сразу всем узлам данной локальной подсети.

Для сети `192.168.6.110/24` (маска `255.255.255.0`, первые 3 октета - адрес сети `192.168.6`, последний октет - хостовая часть):

адрес сети: `192.168.6.0`

**широковещательный адрес:** **`192.168.6.255`**.

## 16. Какие ещё параметры обычно задаются сетевому интерфейсу?

Помимо IP-адреса, сетевому интерфейсу обычно задаются: маска подсети (или префикс `/24`), шлюз по умолчанию (*default gateway*), адреса DNS-серверов, MTU (максимальный размер кадра/пакета), поисковый домен, режим получения настроек (static / DHCP).

## 17. Что такое маска подсети и зачем она нужна?

**Маска подсети** - это 32-битная битовая маска, которая разделяет IPv4-адрес на **адрес сети** (единичные биты маски) и **адрес узла** (нулевые биты). Она нужна, чтобы узел мог определить, находится ли получатель в той же локальной подсети или в другой сети.

## 18. Default gateway и используемые DNS-серверы

**Default gateway** (из `ip route show`): **`192.168.6.1`**.

**Используемые DNS-серверы** (из `cat /etc/resolv.conf` и `resolvectl dns`):

```bash
cat /etc/resolv.conf
resolvectl dns
```

```text
nameserver 192.168.6.1
search .
```

```text
Global:
Link 2 (eth0): 192.168.6.1
```

DNS-сервер - **`192.168.6.1`**.

## 19. Список TCP/UDP-портов, которые слушает VM

Использованная команда:

```bash
sudo ss -tulnp
```

Полученный результат:

```text
Netid  State   Recv-Q  Send-Q   Local Address:Port    Peer Address:Port  Process
udp    UNCONN  0       0           127.0.0.54:53           0.0.0.0:*      users:(("systemd-resolve",pid=524,fd=20))
udp    UNCONN  0       0        127.0.0.53%lo:53           0.0.0.0:*      users:(("systemd-resolve",pid=524,fd=18))
udp    UNCONN  0       0              0.0.0.0:5355         0.0.0.0:*      users:(("systemd-resolve",pid=524,fd=11))
udp    UNCONN  0       0                 [::]:5355            [::]:*      users:(("systemd-resolve",pid=524,fd=13))
tcp    LISTEN  0       4096        127.0.0.54:53           0.0.0.0:*      users:(("systemd-resolve",pid=524,fd=21))
tcp    LISTEN  0       50             0.0.0.0:445          0.0.0.0:*      users:(("smbd",pid=2295,fd=29))
tcp    LISTEN  0       4096           0.0.0.0:5355         0.0.0.0:*      users:(("systemd-resolve",pid=524,fd=12))
tcp    LISTEN  0       4096     127.0.0.53%lo:53           0.0.0.0:*      users:(("systemd-resolve",pid=524,fd=19))
tcp    LISTEN  0       50             0.0.0.0:139          0.0.0.0:*      users:(("smbd",pid=2295,fd=30))
tcp    LISTEN  0       128            0.0.0.0:22           0.0.0.0:*      users:(("sshd",pid=629,fd=3))
tcp    LISTEN  0       50                [::]:445             [::]:*      users:(("smbd",pid=2295,fd=27))
tcp    LISTEN  0       4096              [::]:5355            [::]:*      users:(("systemd-resolve",pid=524,fd=14))
tcp    LISTEN  0       50                [::]:139             [::]:*      users:(("smbd",pid=2295,fd=28))
tcp    LISTEN  0       128               [::]:22              [::]:*      users:(("sshd",pid=629,fd=4))
```

## 20. Три отдельные проверки: шлюз, DNS-разрешение и SSH-соединение

1. **Доступность шлюза:**

```bash
ping -c 3 192.168.6.1
```

```text
3 packets transmitted, 3 received, 0% packet loss, time 2077ms
rtt min/avg/max/mdev = 0.486/0.598/0.741/0.106 ms
```

2. **DNS-разрешение имени:**

```bash
getent hosts altlinux.org
```

```text
194.107.17.137  altlinux.org
```

3. **Соединение с SSH-сервером (получение баннера на порту 22/tcp):**

```bash
timeout 3 bash -c 'exec 3<>/dev/tcp/192.168.6.110/22; head -n 1 <&3'
```

```text
SSH-2.0-OpenSSH_9.6
```

### Как отличить проблему IP-связности от проблемы DNS

- Если `ping` по доменному имени не проходит с ошибкой разрешения имени (`Name or service not known`), а `ping` по IP-адресу работает - это **проблема DNS**.
- Если не проходит даже `ping` по IP-адресу шлюза или внешнего узла (`Network is unreachable`, `100% packet loss`), это **проблема IP-связности** (интерфейс, кабель, маска или маршрутизация).