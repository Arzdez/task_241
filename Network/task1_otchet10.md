# Брандт Егор, 241 группа

## Сети

1. Выведите список сетевых интерфейсов минимум двумя способами.
2. Определите текущий IPv4-адрес и маску интерфейса.
3. Временно добавьте на сетевой интерфейс второй IPv4-адрес, не удаляя основной.
4. Выведите таблицу маршрутизации.
5. Определите маршрут до указанного преподавателем IP-адреса.
6. Выведите таблицу соседей ARP/neighbor.
7. Определите MAC-адрес вашего шлюза.
8. Что такое IP-адрес?
9. Для чего нужны маршруты?
10. Что такое ARP?
11. Что такое DHCP?
12. Что такое DNS?
13. Как называется один из протоколов синхронизации времени?
14. Что такое широковещательный адрес и зачем он используется?
15. Определите широковещательный адрес вашей подсети.
16. Какие ещё параметры, кроме IP-адреса, обычно задаются сетевому интерфейсу?
17. Что такое маска подсети и зачем она нужна?
18. Определите default gateway и используемые DNS-серверы.
19. Выведите список TCP/UDP-портов, которые слушает ваша VM.
20. Проверьте доступность шлюза, DNS-разрешение имени и соединение с SSH-сервером как три отдельные проверки.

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

## Выполнение

### 1. Список сетевых интерфейсов

```bash
hostname
ip link show
ls /sys/class/net
```

**Вывод**

```text
student-08
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN mode DEFAULT group default qlen 1000
link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
link/ether bc:24:11:f6:78:d1 brd ff:ff:ff:ff:ff:ff
eth0  lo
```

На ВМ `student-08` обе команды показали два интерфейса. Через `lo` программы обращаются к самой машине. Для работы с сетью используется `eth0`. Команда `ip link show` дополнительно показывает состояние интерфейсов и их MAC-адреса.

### 2. Параметры рабочего интерфейса

```bash
ip -4 addr show dev eth0
ip link show dev eth0
ip -4 route
```

**Вывод**

```text
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
inet 192.168.6.108/24 brd 192.168.6.255 scope global eth0
valid_lft forever preferred_lft forever
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP mode DEFAULT group default qlen 1000
link/ether bc:24:11:f6:78:d1 brd ff:ff:ff:ff:ff:ff
default via 192.168.6.1 dev eth0 proto static
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.108
```

В строке `inet` указан адрес **192.168.6.108/24**. Префикс /24 соответствует маске **255.255.255.0**. Из строки `link/ether` определил MAC-адрес интерфейса eth0 — `bc:24:11:f6:78:d1`. Через этот интерфейс проходит маршрут по умолчанию.

### 3. Временный IPv4-адрес

```bash
sudo arping -D -I eth0 -c 3 10.10.10.8
echo $?
```

**Вывод**

```text
ARPING 10.10.10.8 from 0.0.0.0 eth0
Sent 3 probes (3 broadcast(s))
Received 0 response(s)
0
```

Сначала проверил, отвечает ли в локальной сети другой узел с адресом `10.10.10.8`. На три ARP-запроса ответов не поступило. Команда `echo $?` показала код 0. На момент проверки конфликт не обнаружен.

```bash
sudo ip addr add 10.10.10.8/24 dev eth0
ip -4 addr show dev eth0
```

**Вывод**

```text
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
inet 192.168.6.108/24 brd 192.168.6.255 scope global eth0
valid_lft forever preferred_lft forever
inet 10.10.10.8/24 scope global eth0
valid_lft forever preferred_lft forever
```

После добавления временного адреса у eth0 появились две строки `inet`. Основной адрес `192.168.6.108/24` сохранился. Чтобы сравнить маршруты, я оставил второй адрес до конца пункта 5.

### 4. Таблица маршрутизации

```bash
ip -4 route
```

**Вывод**

```text
default via 192.168.6.1 dev eth0 proto static
10.10.10.0/24 dev eth0 proto kernel scope link src 10.10.10.8
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.108
```

Для обеих подсетей есть прямые маршруты через eth0. Для остальных адресов, если нет более точного маршрута, используется шлюз `192.168.6.1`.

### 5. Выбор маршрута до IP-адреса

```bash
ip route get 8.8.8.8
ip route get 192.168.6.1
ip route get 10.10.10.5
```

**Вывод**

```text
8.8.8.8 via 192.168.6.1 dev eth0 src 192.168.6.108 uid 1000
cache
192.168.6.1 dev eth0 src 192.168.6.108 uid 1000
cache
10.10.10.5 dev eth0 src 10.10.10.8 uid 1000
cache
```

Проверил три направления. Команда `ip route get` показывает, какой маршрут выберет ядро. Доступность узла при этом не проверяется.

| Назначение | Следующий узел | Исходный адрес |
| --- | --- | --- |
| 8.8.8.8 | Шлюз 192.168.6.1 | 192.168.6.108 |
| 192.168.6.1 | Напрямую через eth0 | 192.168.6.108 |
| 10.10.10.5 | Напрямую через eth0 | 10.10.10.8 |

**Удаление временного адреса и повторная проверка**

```bash
sudo ip addr del 10.10.10.8/24 dev eth0
ip -4 addr show dev eth0
ip -4 route
ip route get 10.10.10.5
```

**Вывод**

```text
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
inet 192.168.6.108/24 brd 192.168.6.255 scope global eth0
valid_lft forever preferred_lft forever
default via 192.168.6.1 dev eth0 proto static
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.108
10.10.10.5 via 192.168.6.1 dev eth0 src 192.168.6.108 uid 1000
cache
```

После удаления `10.10.10.8/24` исчез и прямой маршрут к `10.10.10.0/24`. Теперь для того же адреса `10.10.10.5` система выбирает шлюз `192.168.6.1` и исходный адрес `192.168.6.108`. Таблица маршрутов вернулась к исходному виду.

### 6–7. Таблица соседей и MAC-адрес шлюза

```bash
ping -c 1 192.168.6.1
ip neigh show
ip neigh show 192.168.6.1 dev eth0
```

**Вывод**

```text
PING 192.168.6.1 (192.168.6.1) 56(84) bytes of data.
64 bytes from 192.168.6.1: icmp_seq=1 ttl=64 time=0.837 ms

--- 192.168.6.1 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 0.837/0.837/0.837/0.000 ms
192.168.6.83 dev eth0 lladdr bc:24:11:38:ef:2a REACHABLE
192.168.6.1 dev eth0 lladdr 6e:63:f8:83:fb:47 DELAY
192.168.6.1 lladdr 6e:63:f8:83:fb:47 DELAY
```

Отправил один запрос шлюзу и вывел таблицу соседей. Затем выбрал запись для `192.168.6.1` на eth0. После `lladdr` указан MAC-адрес шлюза **6e:63:f8:83:fb:47**. Состояние `DELAY` означает, что проверка достижимости соседа отложена. Шлюз ответил на ping.

### 8. Что такое IP-адрес?

IP-адрес — числовой адрес сетевого интерфейса. По нему определяется источник или получатель IP-пакета. Один интерфейс может иметь несколько адресов, как в пункте 3.

### 9. Для чего нужны маршруты?

Маршрут указывает, через какой интерфейс отправить пакет и нужен ли промежуточный шлюз. Из подходящих маршрутов система предпочитает маршрут с наиболее длинным префиксом.

### 10. Что такое ARP?

ARP позволяет узнать MAC-адрес узла локальной сети по его IPv4-адресу. Например, для отправки пакета к 8.8.8.8 через Ethernet машине нужен MAC-адрес ближайшего шлюза.

### 11. Что такое DHCP?

DHCP автоматически выдаёт устройству сетевые параметры. Обычно это IP-адрес на определённый срок, маска, шлюз и адреса DNS-серверов.

### 12. Что такое DNS?

DNS — распределённая система доменных имён. Например, для имени ya.ru можно получить запись A с IPv4-адресом и запись AAAA с IPv6-адресом.

### 13. Как называется один из протоколов синхронизации времени?

NTP (Network Time Protocol) позволяет сверять системные часы с серверами времени.

### 14. Что такое широковещательный адрес и зачем он используется?

Широковещательный адрес IPv4 используют для отправки пакета всем узлам одной подсети. Например, такое обращение удобно, когда клиент DHCP ещё не знает адрес сервера.

### 15. Расчёт широковещательного адреса

У адреса `192.168.6.108/24` первые 24 бита задают сеть `192.168.6.0`. На номер узла остаётся 8 бит. Чтобы получить широковещательный адрес, выставил все 8 бит в единицу. Последний октет равен 2⁸ − 1 = 255. Получился адрес **192.168.6.255**.

```bash
ip -4 addr show dev eth0 | grep brd
```

**Вывод**

```text
inet 192.168.6.108/24 brd 192.168.6.255 scope global eth0
```

Значение поля `brd` совпало с расчётом.

### 16. Другие параметры интерфейса

Для интерфейса задают длину префикса, широковещательный адрес и MTU — максимальный размер пакета, который можно передать без фрагментации на этом канале. У eth0 MTU равен 1500 байтам. Для подключения также настраивают маршруты и DNS-серверы.

### 17. Маска подсети

Маска разделяет адрес на сетевую часть и номер узла. Если применить побитовое И к адресу 192.168.6.108 и маске 255.255.255.0, получится адрес сети 192.168.6.0. Шлюз 192.168.6.1 находится в этой же подсети.

### 18. Шлюз по умолчанию и DNS

```bash
ip route show default
cat /etc/resolv.conf
resolvectl dns
```

**Вывод**

```text
default via 192.168.6.1 dev eth0 proto static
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
Global:
Link 2 (eth0): 192.168.6.1
```

Адрес после `default via` — **192.168.6.1**. Этот же адрес указан в строке `nameserver` и в настройках DNS для eth0. В данной сети один адрес используется для двух разных задач — передачи пакетов за пределы подсети и разрешения имён.

### 19. TCP- и UDP-порты ВМ

```bash
sudo ss -tulpn
```

**Вывод**

```text
Netid  State   Recv-Q  Send-Q     Local Address:Port     Peer Address:Port  Process
udp    UNCONN  0       0             127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=21))
udp    UNCONN  0       0          127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=19))
udp    UNCONN  0       0                0.0.0.0:5355          0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=11))
udp    UNCONN  0       0                   [::]:5355             [::]:*      users:(("systemd-resolve",pid=539,fd=13))
tcp    LISTEN  0       50               0.0.0.0:445           0.0.0.0:*      users:(("smbd",pid=2457,fd=29))
tcp    LISTEN  0       50               0.0.0.0:139           0.0.0.0:*      users:(("smbd",pid=2457,fd=30))
tcp    LISTEN  0       4096             0.0.0.0:5355          0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=12))
tcp    LISTEN  0       4096          127.0.0.54:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=22))
tcp    LISTEN  0       128              0.0.0.0:22            0.0.0.0:*      users:(("sshd",pid=664,fd=3))
tcp    LISTEN  0       4096       127.0.0.53%lo:53            0.0.0.0:*      users:(("systemd-resolve",pid=539,fd=20))
tcp    LISTEN  0       50                  [::]:445              [::]:*      users:(("smbd",pid=2457,fd=27))
tcp    LISTEN  0       50                  [::]:139              [::]:*      users:(("smbd",pid=2457,fd=28))
tcp    LISTEN  0       4096                [::]:5355             [::]:*      users:(("systemd-resolve",pid=539,fd=14))
tcp    LISTEN  0       128                 [::]:22               [::]:*      users:(("sshd",pid=664,fd=4))
```

Для TCP в выводе указано состояние LISTEN, для UDP — UNCONN. Повторяющиеся номера относятся к разным адресам или семействам IP.

| Порт | Протокол | Назначение |
| --- | --- | --- |
| 22 | TCP | SSH |
| 53 | TCP и UDP | Локальный DNS на 127.0.0.53 и 127.0.0.54 |
| 139, 445 | TCP | Samba |
| 5355 | TCP и UDP | Разрешение имён в локальной сети (LLMNR) |

### 20.1. Доступность шлюза

```bash
ping -c 3 192.168.6.1
```

**Вывод**

```text
PING 192.168.6.1 (192.168.6.1) 56(84) bytes of data.
64 bytes from 192.168.6.1: icmp_seq=1 ttl=64 time=0.720 ms
64 bytes from 192.168.6.1: icmp_seq=2 ttl=64 time=0.646 ms
64 bytes from 192.168.6.1: icmp_seq=3 ttl=64 time=0.709 ms

--- 192.168.6.1 ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2062ms
rtt min/avg/max/mdev = 0.646/0.691/0.720/0.032 ms
```

Шлюз ответил на все три запроса. Потери составили 0 %, среднее время ответа — 0,691 мс.

### 20.2. Разрешение имени

```bash
getent hosts ya.ru
resolvectl query ya.ru
```

**Вывод**

```text
2a02:6b8::2:242 ya.ru
ya.ru: 5.255.255.242                           -- link: eth0
77.88.55.242                            -- link: eth0
77.88.44.242                            -- link: eth0
2a02:6b8::2:242                         -- link: eth0

-- Information acquired via protocol DNS in 58.3ms.
-- Data is authenticated: no; Data was acquired via local or encrypted transport: no
-- Data from: network
```

Для `ya.ru` команда `getent` вернула IPv6-адрес. Команда `resolvectl` показала ещё три IPv4-адреса и подтвердила получение ответа по протоколу DNS за 58,3 мс.

### 20.3. Соединение с SSH-сервером

В отдельной вкладке терминала на Mac открыл новое соединение через промежуточный узел. После входа выполнил `hostname` и `whoami` на ВМ.

```bash
ssh -J student08@ternar.io:8053 student@192.168.6.108
```

**Вывод**

```text
Last login: Tue Dec 22 22:02:40 2026 from 192.168.6.83
[student@student-08 ~]$ hostname
whoami
student-08
student
```

Получил имя машины `student-08` и имя пользователя `student`. Значит, удалось установить SSH-соединение и войти в систему.

## Вывод

Шлюз ответил по IP, DNS вернул адреса ya.ru, а новое SSH-подключение к ВМ прошло успешно. После удаления второго IPv4-адреса сохранились основной адрес и исходные маршруты.

Если нужный узел доступен по IP, но его имя не разрешается, стоит проверить DNS-сервер и настройки разрешения имён. Если связи нет и по IP, сначала нужно проверить адрес, маску, маршруты и фильтрацию трафика. Отсутствие ответа только на ping ещё не доказывает обрыв связи — ICMP может быть заблокирован. Если адрес доступен и имя разрешается, а вход по SSH не проходит, отдельно проверяют службу SSH, доступ к порту и аутентификацию.
