# Рассохацкий Вадим 241 группа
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

## 1. Список сетевых интерфейсов (двумя способами)

```bash
ip link show
ls /sys/class/net
```

```text
[student@student-25 ~]$ ip link show
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
    link/ether bc:24:11:ad:54:71 brd ff:ff:ff:ff:ff:ff
[student@student-25 ~]$ ls /sys/class/net
eth0  lo
```

В системе два интерфейса: служебный `lo` (loopback) и рабочий `eth0` (состояние `UP`, MTU 1500, MAC-адрес `bc:24:11:ad:54:71` в строке `link/ether`). Оба способа показали одинаковый набор интерфейсов.

## 2. IPv4-адрес и маска интерфейса

```bash
ip -4 addr show dev eth0
ip -br addr
```

```text
[student@student-25 ~]$ ip -4 addr show dev eth0
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    inet 192.168.6.125/24 brd 192.168.6.255 scope global eth0
       valid_lft forever preferred_lft forever
[student@student-25 ~]$ ip -br addr
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0             UP             192.168.6.125/24 fe80::be24:11ff:fead:5471/64 
```

IPv4-адрес интерфейса `eth0` — `192.168.6.125`, префикс `/24`, то есть маска `255.255.255.0`. MAC-адрес рабочего интерфейса — `bc:24:11:ad:54:71` (из пункта 1).

## 3. Временный второй IPv4-адрес

Добавляем адрес, не удаляя основной, и проверяем результат:

```bash
sudo ip addr add 10.10.10.25/24 dev eth0
ip -4 addr show dev eth0
```

```text
[student@student-25 ~]$ sudo ip addr add 10.10.10.25/24 dev eth0
[student@student-25 ~]$ ip -4 addr show dev eth0
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    inet 192.168.6.125/24 brd 192.168.6.255 scope global eth0
       valid_lft forever preferred_lft forever
    inet 10.10.10.25/24 scope global eth0
       valid_lft forever preferred_lft forever
```

На `eth0` одновременно два адреса: основной `192.168.6.125/24` и временный `10.10.10.25/24`. Временный адрес существует только до перезагрузки или ручного удаления.

Удаляем его сразу после проверки, чтобы он не влиял на остальные пункты:

```bash
sudo ip addr del 10.10.10.25/24 dev eth0
ip -4 addr show dev eth0
ip route
```

```text
[student@student-25 ~]$ sudo ip addr del 10.10.10.25/24 dev eth0
[student@student-25 ~]$ ip -4 addr show dev eth0
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    inet 192.168.6.125/24 brd 192.168.6.255 scope global eth0
       valid_lft forever preferred_lft forever
[student@student-25 ~]$ ip route
default via 192.168.6.1 dev eth0 proto static 
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.125 
```

Дополнительный адрес удалён, на `eth0` остался только основной `192.168.6.125/24`. В таблице маршрутов остались только маршрут по умолчанию и маршрут основной подсети: маршрут на `10.10.10.0/24`, который ядро создаёт вместе с адресом, исчез вместе с ним.

## 4. Таблица маршрутизации

```bash
ip route
GW=$(ip route show default | awk '{print $3}'); echo "шлюз: $GW"
```

```text
[student@student-25 ~]$ ip route
default via 192.168.6.1 dev eth0 proto static 
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.125 
[student@student-25 ~]$ GW=$(ip route show default | awk '{print $3}'); echo "шлюз: $GW"
шлюз: 192.168.6.1
```

В таблице два маршрута:

- `default via 192.168.6.1 dev eth0` — маршрут по умолчанию через шлюз `192.168.6.1`;
- `192.168.6.0/24 dev eth0` — основная подсеть, доступна напрямую, адрес источника `192.168.6.125`.

Маршрута на `10.10.10.0/24` в таблице нет, потому что временный адрес к этому моменту уже удалён. В переменную `GW` сохранён адрес шлюза `192.168.6.1`, он используется в следующих пунктах.

## 5. Маршрут до указанного IP-адреса

Для демонстрации выбраны три адреса: внешний `8.8.8.8`, шлюз и `10.10.10.5` (адрес из подсети временного адреса):

```bash
ip route get 8.8.8.8
ip route get $GW
ip route get 10.10.10.5
```

```text
[student@student-25 ~]$ ip route get 8.8.8.8
8.8.8.8 via 192.168.6.1 dev eth0 src 192.168.6.125 uid 1000 
    cache 
[student@student-25 ~]$ ip route get $GW
192.168.6.1 dev eth0 src 192.168.6.125 uid 1000 
    cache 
[student@student-25 ~]$ ip route get 10.10.10.5
10.10.10.5 via 192.168.6.1 dev eth0 src 192.168.6.125 uid 1000 
    cache 
```

В выводе `ip route get` слово `via` означает, что пакет уходит через шлюз, а поле `src` показывает адрес системы, который будет источником пакета:

- до `8.8.8.8` пакет идёт через шлюз (`via 192.168.6.1`), источник — `192.168.6.125`;
- до `192.168.6.1` слова `via` нет: шлюз доступен напрямую в локальной подсети;
- до `10.10.10.5` пакет тоже идёт через шлюз, потому что временный адрес уже удалён и маршрута на `10.10.10.0/24` нет, поэтому применяется маршрут по умолчанию.

## 6. Таблица ARP/neighbor

```bash
ip neigh show
```

```text
[student@student-25 ~]$ ip neigh show
192.168.6.113 dev eth0 lladdr 02:21:d4:25:c4:46 STALE 
192.168.6.104 dev eth0 lladdr 02:cc:7d:64:a7:ea STALE 
192.168.6.1 dev eth0 lladdr 6e:63:f8:83:fb:47 STALE 
192.168.6.83 dev eth0 lladdr bc:24:11:38:ef:2a REACHABLE 
```

Таблица содержит соответствия IP-адресов и MAC-адресов соседей по сети: `192.168.6.1` (шлюз), `192.168.6.83`, `192.168.6.104` и `192.168.6.113`. Состояние `REACHABLE` (у `192.168.6.83`) означает, что запись недавно подтверждена, `STALE` — что запись есть, но давно не подтверждалась и будет перепроверена при следующем обмене.

## 7. MAC-адрес шлюза

Чтобы запись о шлюзе точно оказалась в таблице, сначала отправляем ему один пакет:

```bash
ping -c 1 $GW > /dev/null
ip neigh show $GW
```

```text
[student@student-25 ~]$ ping -c 1 $GW > /dev/null
[student@student-25 ~]$ ip neigh show $GW
192.168.6.1 dev eth0 lladdr 6e:63:f8:83:fb:47 DELAY 
```

MAC-адрес шлюза `192.168.6.1`: **`6e:63:f8:83:fb:47`** (он указан после `lladdr` и совпадает с записью в пункте 6). Состояние `DELAY` переходное: запись только что использована, и система ждёт подтверждения от шлюза.

## 8. Что такое IP-адрес?

IP-адрес — это логический адрес узла в сети, по которому пакеты находят получателя. В IPv4 он занимает 32 бита (например, `192.168.6.125`), а маска подсети делит его на часть сети и часть узла.

## 9. Для чего нужны маршруты?

Маршрут подсказывает системе, через какой интерфейс и какой шлюз отправлять пакеты в нужную сеть. Если сеть подключена напрямую, пакет уходит получателю в этой же подсети. Иначе используется маршрут через шлюз, а если подходящего нет, то маршрут по умолчанию (`default`).

## 10. Что такое ARP?

ARP (Address Resolution Protocol) определяет MAC-адрес узла по его IPv4-адресу в локальной сети. Узел рассылает широковещательный запрос «у кого этот IP-адрес?», владелец отвечает своим MAC-адресом, и результат запоминается в таблице соседей (пункт 6).

## 11. Что такое DHCP?

DHCP (Dynamic Host Configuration Protocol) автоматически выдаёт узлам сетевые параметры: IP-адрес, маску, шлюз по умолчанию, DNS-серверы и срок аренды адреса. Благодаря ему не нужно настраивать каждую машину вручную.

## 12. Что такое DNS?

DNS (Domain Name System) — распределённая система, которая преобразует доменные имена (например, `ya.ru`) в IP-адреса и обратно.

## 13. Один из протоколов синхронизации времени

NTP (Network Time Protocol). Его упрощённый вариант — SNTP.

## 14. Что такое широковещательный адрес и зачем он используется?

Широковещательный (broadcast) адрес — особый адрес подсети: пакет, отправленный на него, получают все узлы этой подсети. В нём все биты узловой части равны 1. Он нужен, когда отправитель не знает конкретного получателя, например при ARP-запросах и поиске DHCP-сервера.

## 15. Широковещательный адрес подсети

Расчёт для адреса `192.168.6.125/24`:

- маска `/24` = `255.255.255.0`;
- адрес сети: `192.168.6.125 AND 255.255.255.0 = 192.168.6.0`;
- в узловой части (последний октет) все биты ставим в 1: `11111111` = `255`.

Широковещательный адрес: **`192.168.6.255`**. Проверяем по выводу системы:

```bash
ip -4 addr show dev eth0 | grep brd
```

```text
[student@student-25 ~]$ ip -4 addr show dev eth0 | grep brd
    inet 192.168.6.125/24 brd 192.168.6.255 scope global eth0
```

Значение после `brd` (`192.168.6.255`) совпадает с расчётом.

## 16. Какие ещё параметры, кроме IP-адреса, задаются сетевому интерфейсу?

- маска подсети (префикс);
- шлюз по умолчанию (default gateway);
- DNS-серверы и домены поиска;
- MTU;
- способ получения настроек: вручную (статически) или по DHCP;
- дополнительные маршруты и их метрики.

## 17. Что такое маска подсети и зачем она нужна?

Маска подсети показывает, какая часть IP-адреса относится к сети, а какая к конкретному узлу. По ней система решает, находится ли получатель в локальной подсети (пакет отправляется напрямую) или за её пределами (пакет уходит через шлюз). Например, для маски `/24` (`255.255.255.0`) и адреса `192.168.6.125`: сеть `192.168.6.0`, адреса узлов `.1`–`.254`, broadcast `192.168.6.255`.

## 18. Default gateway и используемые DNS-серверы

```bash
ip route show default
cat /etc/resolv.conf
```

```text
[student@student-25 ~]$ ip route show default
default via 192.168.6.1 dev eth0 proto static 
[student@student-25 ~]$ cat /etc/resolv.conf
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
```

- Default gateway: **`192.168.6.1`** (через `eth0`).
- DNS-сервер: **`192.168.6.1`** (строка `nameserver`). Файл `resolv.conf` управляется службой `systemd-resolved`, доменов поиска нет (`search .`).

## 19. Слушающие TCP/UDP-порты

```bash
sudo ss -tulpn
```

```text
[student@student-25 ~]$ sudo ss -tulpn
Netid     State       Recv-Q      Send-Q           Local Address:Port           Peer Address:Port     Process                                                                                               
udp       UNCONN      0           0                      0.0.0.0:5355                0.0.0.0:*         users:(("systemd-resolve",pid=550,fd=11))                                                            
udp       UNCONN      0           0                    127.0.0.1:53                  0.0.0.0:*         users:(("named",pid=699,fd=19))                                                                      
udp       UNCONN      0           0                   127.0.0.54:53                  0.0.0.0:*         users:(("systemd-resolve",pid=550,fd=20))                                                            
udp       UNCONN      0           0                127.0.0.53%lo:53                  0.0.0.0:*         users:(("systemd-resolve",pid=550,fd=18))                                                            
udp       UNCONN      0           0                192.168.6.255:137                 0.0.0.0:*         users:(("nmbd",pid=655,fd=15))                                                                       
udp       UNCONN      0           0                192.168.6.125:137                 0.0.0.0:*         users:(("nmbd",pid=655,fd=14))                                                                       
udp       UNCONN      0           0                      0.0.0.0:137                 0.0.0.0:*         users:(("nmbd",pid=655,fd=12))                                                                       
udp       UNCONN      0           0                192.168.6.255:138                 0.0.0.0:*         users:(("nmbd",pid=655,fd=17))                                                                       
udp       UNCONN      0           0                192.168.6.125:138                 0.0.0.0:*         users:(("nmbd",pid=655,fd=16))                                                                       
udp       UNCONN      0           0                      0.0.0.0:138                 0.0.0.0:*         users:(("nmbd",pid=655,fd=13))                                                                       
udp       UNCONN      0           0                         [::]:5355                   [::]:*         users:(("systemd-resolve",pid=550,fd=13))                                                            
udp       UNCONN      0           0                        [::1]:53                     [::]:*         users:(("named",pid=699,fd=21))                                                                      
tcp       LISTEN      0           5                    127.0.0.1:953                 0.0.0.0:*         users:(("named",pid=699,fd=23))                                                                      
tcp       LISTEN      0           50                     0.0.0.0:139                 0.0.0.0:*         users:(("smbd",pid=707,fd=30))                                                                       
tcp       LISTEN      0           4096                   0.0.0.0:5355                0.0.0.0:*         users:(("systemd-resolve",pid=550,fd=12))                                                            
tcp       LISTEN      0           4096                127.0.0.54:53                  0.0.0.0:*         users:(("systemd-resolve",pid=550,fd=21))                                                            
tcp       LISTEN      0           128                    0.0.0.0:22                  0.0.0.0:*         users:(("sshd",pid=695,fd=3))                                                                        
tcp       LISTEN      0           50                     0.0.0.0:445                 0.0.0.0:*         users:(("smbd",pid=707,fd=29))                                                                       
tcp       LISTEN      0           4096             127.0.0.53%lo:53                  0.0.0.0:*         users:(("systemd-resolve",pid=550,fd=19))                                                            
tcp       LISTEN      0           10                   127.0.0.1:53                  0.0.0.0:*         users:(("named",pid=699,fd=20))                                                                      
tcp       LISTEN      0           50                        [::]:139                    [::]:*         users:(("smbd",pid=707,fd=28))                                                                       
tcp       LISTEN      0           4096                      [::]:5355                   [::]:*         users:(("systemd-resolve",pid=550,fd=14))                                                            
tcp       LISTEN      0           128                       [::]:22                     [::]:*         users:(("sshd",pid=695,fd=4))                                                                        
tcp       LISTEN      0           50                        [::]:445                    [::]:*         users:(("smbd",pid=707,fd=27))                                                                        
tcp       LISTEN      0           10                       [::1]:53                     [::]:*         users:(("named",pid=699,fd=22))   
```

По столбцу `Process` видно, какая служба слушает каждый порт:

| Протокол | Порт | Служба |
|----------|------|--------|
| TCP | 22 | `sshd` (SSH) |
| TCP | 139, 445 | `smbd` (Samba/SMB) |
| UDP | 137, 138 | `nmbd` (NetBIOS) |
| TCP/UDP | 53 | `named` (DNS-сервер BIND, только на `127.0.0.1` и `::1`) |
| TCP | 953 | `named` (управление через `rndc`, только на `127.0.0.1`) |
| TCP/UDP | 53 | `systemd-resolved` (локальный DNS-кэш, адреса `127.0.0.53` и `127.0.0.54`) |
| TCP/UDP | 5355 | `systemd-resolved` (LLMNR) |

Временного адреса `10.10.10.25` в списке нет: к этому моменту он уже удалён.

## 20. Три отдельные проверки: шлюз, DNS, SSH

Каждая проверка отвечает на свой вопрос, поэтому выполняем их отдельно:

```bash
ping -c 3 $GW
getent hosts ya.ru
timeout 3 bash -c 'exec 3<>/dev/tcp/192.168.6.125/22; head -n1 <&3'
```

```text
[student@student-25 ~]$ ping -c 3 $GW
PING 192.168.6.1 (192.168.6.1) 56(84) bytes of data.
64 bytes from 192.168.6.1: icmp_seq=1 ttl=64 time=0.582 ms
64 bytes from 192.168.6.1: icmp_seq=2 ttl=64 time=0.582 ms
64 bytes from 192.168.6.1: icmp_seq=3 ttl=64 time=0.535 ms

--- 192.168.6.1 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2032ms
rtt min/avg/max/mdev = 0.535/0.566/0.582/0.022 ms
[student@student-25 ~]$ getent hosts ya.ru
2a02:6b8::2:242 ya.ru
[student@student-25 ~]$ timeout 3 bash -c 'exec 3<>/dev/tcp/192.168.6.125/22; head -n1 <&3'
SSH-2.0-OpenSSH_9.6
```

- **Доступность шлюза** (`ping`): получено 3 пакета из 3, потерь 0%, среднее время 0,566 мс, значит, IP-связность в локальной сети работает.
- **DNS-разрешение** (`getent hosts`): имя `ya.ru` превратилось в IPv6-адрес `2a02:6b8::2:242`, значит, DNS-сервер отвечает.
- **SSH-соединение**: TCP-порт 22 открыт, сервер вернул баннер `SSH-2.0-OpenSSH_9.6`, то есть `sshd` слушает порт и отвечает. Проверка выполнена на собственный адрес сервера, поэтому она подтверждает работу службы, но не путь до неё по сети.

## Вывод: как отличить проблему IP-связности от проблемы DNS

Проверки независимы, поэтому по ним можно локализовать неисправность:

- если не проходит `ping` по IP-адресу (шлюз или внешний адрес), проблема в IP-связности: адрес, маска, маршрут, шлюз или физическое соединение;
- если `ping` по IP проходит, а имя не разрешается (`getent hosts` ничего не возвращает), IP-связность в порядке, а проблема в DNS: неверный или недоступный DNS-сервер, неправильный `resolv.conf`;
- если IP-связность и DNS работают, но соединения с портом нет, проблема на уровне службы или фильтрации: служба не запущена или порт закрыт файрволом.

В нашем случае все три проверки успешны (шлюз отвечает, имя разрешается, SSH-порт открыт), значит, IP-связность, DNS и SSH работают.