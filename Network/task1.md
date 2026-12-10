# Сети

1) Выведите список сетевых интерфейсов минимум двумя способами.
2) Определите текущий IPv4-адрес и маску интерфейса.
3) Временно добавьте на сетевой интерфейс второй IPv4-адрес, не удаляя основной.
4) Выведите таблицу маршрутизации.
5) Определите маршрут до указанного преподавателем IP-адреса.
6) Выведите таблицу соседей ARP/neighbor.
7) Определите MAC-адрес вашего шлюза.
8) Что такое IP-адрес?
9) Для чего нужны маршруты?
10) Что такое ARP?
11) Что такое DHCP?
12) Что такое DNS?
13) Как называется один из протоколов синхронизации времени?
14) Что такое широковещательный адрес и зачем он используется?
15) Определите широковещательный адрес вашей подсети.
16) Какие ещё параметры, кроме IP-адреса, обычно задаются сетевому интерфейсу?
17) Что такое маска подсети и зачем она нужна?
18) Определите default gateway и используемые DNS-серверы.
19) Выведите список TCP/UDP-портов, которые слушает ваша VM.
20) Проверьте доступность шлюза, DNS-разрешение имени и соединение с SSH-сервером как три отдельные проверки.

## Критерий приёмки

В отчёте должны быть:
- список сетевых интерфейсов;
- IPv4-адрес, маска и MAC-адрес рабочего интерфейса;
- команда добавления второго IPv4-адреса и вывод после добавления;
- команда удаления дополнительного адреса;
- таблица маршрутизации;
- результат определения маршрута до заданного IP;
- таблица ARP/neighbor;
- MAC-адрес шлюза;
- default gateway;
- используемые DNS-серверы;
- рассчитанный широковещательный адрес подсети;
- список слушающих TCP/UDP-портов;
- отдельные результаты проверки доступности шлюза, DNS-разрешения и SSH-соединения;
- краткий вывод, позволяющий отличить проблему IP-связности от проблемы DNS.

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Посмотрел параметры `eth0` и маршрут до шлюза `192.168.6.1`. Для проверки двух IPv4-адресов на одном интерфейсе создал `labnet21`.

```console
$ ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0             UP             02:36:48:08:e0:0e <BROADCAST,MULTICAST,UP,LOWER_UP> 
$ ls /sys/class/net
eth0  lo
$ ip -4 addr show
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    inet 192.168.6.121/24 brd 192.168.6.255 scope global eth0
       valid_lft forever preferred_lft forever
$ ip route
default via 192.168.6.1 dev eth0 proto static 
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.121 
$ ip route get 192.168.6.1
192.168.6.1 dev eth0 src 192.168.6.121 uid 1000 
    cache 
$ ping -c 3 -W 2 192.168.6.1
PING 192.168.6.1 (192.168.6.1) 56(84) bytes of data.
64 bytes from 192.168.6.1: icmp_seq=1 ttl=64 time=0.832 ms
64 bytes from 192.168.6.1: icmp_seq=2 ttl=64 time=0.601 ms
64 bytes from 192.168.6.1: icmp_seq=3 ttl=64 time=0.689 ms

--- 192.168.6.1 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2060ms
rtt min/avg/max/mdev = 0.601/0.707/0.832/0.095 ms
$ ip neigh
192.168.6.83 dev eth0 lladdr bc:24:11:38:ef:2a REACHABLE 
192.168.6.1 dev eth0 lladdr 6e:63:f8:83:fb:47 DELAY 
$ cat /etc/resolv.conf
# This is /run/systemd/resolve/resolv.conf managed by man:systemd-resolved(8).
# Do not edit.
#
# This file might be symlinked as /etc/resolv.conf. If you're looking at
# /etc/resolv.conf and seeing this text, you have followed the symlink.
#
# This is a dynamic resolv.conf file for connecting local clients directly to
# all known uplink DNS servers. This file lists all configured search domains.
#
# Third party programs should typically not access this file directly, but only
# through the symlink at /etc/resolv.conf. To manage man:resolv.conf(5) in a
# different way, replace this symlink by a static file or a different symlink.
#
# See man:systemd-resolved.service(8) for details about the supported modes of
# operation for /etc/resolv.conf.

nameserver 192.168.6.1
search .
$ dig +time=3 +tries=1 example.org A

; <<>> DiG 9.18.50 <<>> +time=3 +tries=1 example.org A
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 12488
;; flags: qr rd ra; QUERY: 1, ANSWER: 2, AUTHORITY: 0, ADDITIONAL: 1

;; OPT PSEUDOSECTION:
; EDNS: version: 0, flags:; udp: 1232
;; QUESTION SECTION:
;example.org.			IN	A

;; ANSWER SECTION:
example.org.		138	IN	A	8.47.69.0
example.org.		138	IN	A	8.6.112.0

;; Query time: 43 msec
;; SERVER: 192.168.6.1#53(192.168.6.1) (UDP)
;; WHEN: Thu Dec 10 15:01:56 UTC 2026
;; MSG SIZE  rcvd: 72

$ sudo ss -lntup
Netid   State    Recv-Q   Send-Q     Local Address:Port     Peer Address:Port   Process                                                                         
udp     UNCONN   0        0             127.0.0.54:53            0.0.0.0:*       users:(("systemd-resolve",pid=540,fd=21))                                      
udp     UNCONN   0        0          127.0.0.53%lo:53            0.0.0.0:*       users:(("systemd-resolve",pid=540,fd=19))                                      
udp     UNCONN   0        0                0.0.0.0:5355          0.0.0.0:*       users:(("systemd-resolve",pid=540,fd=11))                                      
udp     UNCONN   0        0                   [::]:5355             [::]:*       users:(("systemd-resolve",pid=540,fd=13))                                      
tcp     LISTEN   0        4096       127.0.0.53%lo:53            0.0.0.0:*       users:(("systemd-resolve",pid=540,fd=20))                                      
tcp     LISTEN   0        4096             0.0.0.0:5355          0.0.0.0:*       users:(("systemd-resolve",pid=540,fd=12))                                      
tcp     LISTEN   0        4096          127.0.0.54:53            0.0.0.0:*       users:(("systemd-resolve",pid=540,fd=22))                                      
tcp     LISTEN   0        128              0.0.0.0:22            0.0.0.0:*       users:(("sshd",pid=654,fd=3))                                                  
tcp     LISTEN   0        4096                [::]:5355             [::]:*       users:(("systemd-resolve",pid=540,fd=14))                                      
tcp     LISTEN   0        128                 [::]:22               [::]:*       users:(("sshd",pid=654,fd=4))                                                  
$ python3 -c 'import ipaddress as i; n=i.ip_interface("192.168.6.121/24").network; print(n,n.netmask,n.broadcast_address)'
192.168.6.0/24 255.255.255.0 192.168.6.255

Подключение с Mac и соответствующая запись в журнале sshd на ВМ
$ ssh -J student21@ternar.io:8053 student@192.168.6.121
дек 10 15:01:28 student-21 sshd[39670]: Accepted password for student from 192.168.6.83 port 33970 ssh2
```

### Пояснения

IPv4-адрес назначается сетевому интерфейсу. Маска разделяет адрес на часть сети и часть узла. Широковещательный адрес для подсети /24 получается, если поставить единицы во всех восьми битах узла. Пакет с таким адресом предназначен для всей подсети. Кроме адреса и маски настраивают, например, MTU, маршруты и DNS.

Маршруты подсказывают, через какой интерфейс или шлюз отправить пакет. Если точного правила нет, используется маршрут по умолчанию. ARP помогает узнать MAC по IPv4 в локальной сети. DHCP выдаёт сетевые настройки, DNS хранит записи для имён узлов, а NTP синхронизирует время.

Проверил три вещи отдельными способами. `ping` показал связь со шлюзом, `dig` — ответ DNS, а вход по SSH подтвердил работу TCP-порта и аутентификации. При работающей связи по IP и ошибке разрешения имени сначала проверил бы DNS.

### Добавление и удаление второго адреса

```console
$ ip -br -4 addr
lo               UNKNOWN        127.0.0.1/8 
eth0             UP             192.168.6.121/24 
$ ip route get 192.168.6.1
192.168.6.1 dev eth0 src 192.168.6.121 uid 0 
    cache 
$ ip neigh
192.168.6.83 dev eth0 lladdr bc:24:11:38:ef:2a REACHABLE 
192.168.6.1 dev eth0 lladdr 6e:63:f8:83:fb:47 STALE 
$ ip link add labnet21 type dummy
$ ip link set labnet21 up
$ ip addr add 192.0.2.21/24 dev labnet21 noprefixroute
$ ip -4 addr show dev labnet21
3: labnet21: <BROADCAST,NOARP,UP,LOWER_UP> mtu 1500 qdisc noqueue state UNKNOWN group default qlen 1000
    inet 192.0.2.21/24 scope global noprefixroute labnet21
       valid_lft forever preferred_lft forever
$ ip addr add 192.0.2.22/24 dev labnet21 noprefixroute
$ ip -4 addr show dev labnet21
3: labnet21: <BROADCAST,NOARP,UP,LOWER_UP> mtu 1500 qdisc noqueue state UNKNOWN group default qlen 1000
    inet 192.0.2.21/24 scope global noprefixroute labnet21
       valid_lft forever preferred_lft forever
    inet 192.0.2.22/24 scope global secondary noprefixroute labnet21
       valid_lft forever preferred_lft forever
$ ip addr del 192.0.2.22/24 dev labnet21
$ ip -4 addr show dev labnet21
3: labnet21: <BROADCAST,NOARP,UP,LOWER_UP> mtu 1500 qdisc noqueue state UNKNOWN group default qlen 1000
    inet 192.0.2.21/24 scope global noprefixroute labnet21
       valid_lft forever preferred_lft forever
$ ip link del labnet21
```

### Вывод

На eth0 настроен адрес 192.168.6.121/24, MAC 02:36:48:08:e0:0e. Маска 255.255.255.0, широковещательный адрес 192.168.6.255. Адрес шлюза и DNS-сервера 192.168.6.1, MAC шлюза 6e:63:f8:83:fb:47. Все три запроса ICMP получили ответ. DNS вернул две записи A для example.org. Вход по SSH подтверждён журналом sshd. На интерфейсе `labnet21` я добавил адрес `192.0.2.22/24` к `192.0.2.21/24`. После удаления второго адреса первый сохранился.
