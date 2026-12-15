# сети: интерфейсы, маршруты и диагностика

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/Network/task1.md)

## 1. как показать интерфейсы двумя способами?

`ip -br link` показывает короткую сводку по интерфейсам, включая имя, состояние и MAC-адрес. В `/sys/class/net` ядро предоставляет по записи на каждый интерфейс, поэтому `ls` вывел их имена.

```bash
ip -br link
```

```text
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
enp0s2           UP             52:54:00:12:34:56 <BROADCAST,MULTICAST,UP,LOWER_UP> 
enp0s6           UP             52:54:00:41:10:01 <BROADCAST,MULTICAST,UP,LOWER_UP>
```

```bash
ls -1 /sys/class/net
```

```text
enp0s2
enp0s6
lo
```

## 2. как определить IPv4, маску и MAC интерфейса?

`enp0s2`: адрес `10.0.2.15/24`, маска `255.255.255.0`, MAC `52:54:00:12:34:56`.

```bash
ip -4 addr show dev enp0s2
```

```text
2: enp0s2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    altname enx525400123456
    inet 10.0.2.15/24 metric 100 brd 10.0.2.255 scope global dynamic enp0s2
       valid_lft 86267sec preferred_lft 86267sec
```

```bash
ip link show dev enp0s2
```

```text
2: enp0s2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
    link/ether 52:54:00:12:34:56 brd ff:ff:ff:ff:ff:ff
    altname enx525400123456
```

## 3. как временно добавить и удалить второй IPv4?

Добавил второй адрес и затем удалил его. Основной адрес остался.

```bash
ip addr add 10.0.2.77/24 dev enp0s2
ip -4 addr show dev enp0s2
```

```text
2: enp0s2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    altname enx525400123456
    inet 10.0.2.15/24 metric 100 brd 10.0.2.255 scope global dynamic enp0s2
       valid_lft 86267sec preferred_lft 86267sec
    inet 10.0.2.77/24 scope global secondary enp0s2
       valid_lft forever preferred_lft forever
```

```bash
ip addr del 10.0.2.77/24 dev enp0s2
ip -4 addr show dev enp0s2
```

```text
2: enp0s2: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    altname enx525400123456
    inet 10.0.2.15/24 metric 100 brd 10.0.2.255 scope global dynamic enp0s2
       valid_lft 86267sec preferred_lft 86267sec
```

## 4. какие маршруты есть в системе?

Маршрут по умолчанию идёт через `10.0.2.2`. В таблице видны две подключённые подсети.

```bash
ip -4 route
```

```text
default via 10.0.2.2 dev enp0s2 proto dhcp src 10.0.2.15 metric 100 
10.0.2.0/24 dev enp0s2 proto kernel scope link src 10.0.2.15 metric 100 
10.0.2.2 dev enp0s2 proto dhcp scope link src 10.0.2.15 metric 100 
10.0.2.3 dev enp0s2 proto dhcp scope link src 10.0.2.15 metric 100 
192.168.76.0/24 dev enp0s6 proto kernel scope link src 192.168.76.10
```

## 5. как определить маршрут до указанного IP?

`ip route get` вычислил, какой маршрут ядро выбрало бы для указанного адреса. В результате можно увидеть выходной интерфейс (`dev`), следующий узел (`via`) и выбранный адрес источника (`src`). Адрес назначения скрыт.

```console
$ ip route get <учебный-IP>
```

```text
<учебный-IP> via 10.0.2.2 dev enp0s2 src 10.0.2.15 uid 1000 
    cache
```

## 6. как вывести таблицу соседей?

`ip neigh` вывел таблицу соседей для `enp0s2`. Для IPv4 она содержит соответствия между IP-адресом соседа и его MAC-адресом (`lladdr`), а также состояние записи.

```bash
ip neigh show dev enp0s2
```

```text
10.0.2.3 lladdr 52:55:0a:00:02:03 STALE 
10.0.2.2 lladdr 52:55:0a:00:02:02 DELAY 
fe80::2 lladdr 52:56:00:00:00:02 router STALE 
fec0::2 lladdr 52:56:00:00:00:02 router STALE
```

## 7. какой MAC-адрес у шлюза?

MAC шлюза — `52:55:0a:00:02:02`.

```bash
ip neigh show to 10.0.2.2
```

```text
10.0.2.2 dev enp0s2 lladdr 52:55:0a:00:02:02 DELAY
```

## 8. что такое IP-адрес?

IP-адрес идентифицирует интерфейс в IP-сети.

## 9. для чего нужны маршруты?

Маршрут определяет интерфейс и следующий узел для доставки пакета.

## 10. что такое ARP?

ARP сопоставляет IPv4 соседнего узла с его MAC. Для удалённой сети кадр идёт на MAC шлюза.

## 11. что такое DHCP?

DHCP выдаёт интерфейсу IP-адрес в аренду и передаёт сетевые параметры, например маску, шлюз по умолчанию и адреса DNS-серверов.

## 12. что такое DNS?

DNS разрешает имена в адреса и выдаёт другие записи о доменах.

## 13. как называется протокол синхронизации времени?

NTP.

## 14. что такое широковещательный адрес?

Широковещательный адрес IPv4 адресует все узлы подсети.

## 15. какой широковещательный адрес у подсети?

Для `10.0.2.15/24` это `10.0.2.255`, указан в поле `brd`.

## 16. какие ещё параметры задают для сетевого интерфейса?

Например, MAC, MTU и состояние канала.

## 17. зачем нужна маска подсети?

Маска отделяет биты номера сети от битов номера узла.

## 18. как узнать шлюз по умолчанию и серверы DNS?

Шлюз указан в строке `default via`. `resolvectl dns` показывает DNS-серверы по интерфейсам.

```bash
resolvectl dns
```

```text
Global:
Link 2 (enp0s2): 10.0.2.3
Link 3 (enp0s6):
```

## 19. какие TCP- и UDP-порты слушает система?

`ss -lntu` показал сокеты TCP и UDP.

```bash
ss -lntu
```

```text
Netid State  Recv-Q Send-Q    Local Address:Port Peer Address:Port
udp   UNCONN 0      0            127.0.0.54:53        0.0.0.0:*   
udp   UNCONN 0      0         127.0.0.53%lo:53        0.0.0.0:*   
udp   UNCONN 0      0      10.0.2.15%enp0s2:68        0.0.0.0:*   
udp   UNCONN 0      0               0.0.0.0:5355      0.0.0.0:*   
udp   UNCONN 0      0                  [::]:5355         [::]:*   
tcp   LISTEN 0      4096      127.0.0.53%lo:53        0.0.0.0:*   
tcp   LISTEN 0      128             0.0.0.0:22        0.0.0.0:*   
tcp   LISTEN 0      128           127.0.0.1:2200      0.0.0.0:*   
tcp   LISTEN 0      128           127.0.0.1:2220      0.0.0.0:*   
tcp   LISTEN 0      50            127.0.0.1:445       0.0.0.0:*   
tcp   LISTEN 0      4096         127.0.0.54:53        0.0.0.0:*   
tcp   LISTEN 0      4096            0.0.0.0:5355      0.0.0.0:*   
tcp   LISTEN 0      50        192.168.76.10:445       0.0.0.0:*   
tcp   LISTEN 0      128                [::]:22           [::]:*   
tcp   LISTEN 0      4096               [::]:5355         [::]:*   
tcp   LISTEN 0      50                [::1]:445          [::]:*
```

## 20. как отдельно проверить шлюз, DNS и SSH?

Проверил шлюз, разрешение имени и SSH отдельно.

### шлюз

Шлюз ответил на оба запроса.

```bash
ping -c 2 -W 2 10.0.2.2
```

```text
PING 10.0.2.2 (10.0.2.2) 56(84) bytes of data.
64 bytes from 10.0.2.2: icmp_seq=1 ttl=255 time=0.034 ms
64 bytes from 10.0.2.2: icmp_seq=2 ttl=255 time=0.090 ms

--- 10.0.2.2 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1029ms
rtt min/avg/max/mdev = 0.034/0.062/0.090/0.028 ms
```

### DNS

`getent ahostsv4` запросил IPv4-адреса имени через системный механизм разрешения имён. Успешный вывод показал, что система смогла разрешить имя для приложений.

```bash
getent ahostsv4 deb.debian.org
```

```text
151.101.130.132 STREAM debian.map.fastlydns.net
151.101.130.132 DGRAM  
151.101.130.132 RAW    
151.101.66.132  STREAM 
151.101.66.132  DGRAM  
151.101.66.132  RAW    
151.101.2.132   STREAM 
151.101.2.132   DGRAM  
151.101.2.132   RAW    
151.101.194.132 STREAM 
151.101.194.132 DGRAM  
151.101.194.132 RAW
```

### SSH

SSH-аутентификация прошла. Сервер вернул своё имя.

```bash
ssh -i ~/.ssh/aos_lab_net -o UserKnownHostsFile=~/.ssh/aos_lab_known lab@192.168.76.10 hostname
```

```text
aos-debian13
```
