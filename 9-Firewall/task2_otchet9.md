# Брандт Егор, 241 группа

## Открываем firewalld

1. Установите и запустите firewalld.
2. Определите активную зону и интерфейсы, относящиеся к ней.
3. Проверьте возможность подключения по SSH.
4. Если SSH не разрешён — добавьте соответствующий сервис в нужную зону.
5. Выведите список разрешённых сервисов и портов с помощью firewall-cmd.
6. Можно ли добавлять доступ по названию сервиса, а не только номеру порта?
7. На вашей локальной виртуальной машине подключитесь к Samba-серверу из предыдущего задания.
8. Если firewall блокирует Samba — разрешите нужный сервис.
9. Добавьте один тестовый TCP-порт по номеру, покажите его в конфигурации и удалите.
10. Сделайте требуемые изменения постоянными.
11. Перезагрузите VM или firewalld и убедитесь, что постоянная конфигурация сохранилась.
12. Определите, какой backend использует firewalld в вашей системе.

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

## Выполнение

### 1. Подготовка и запуск firewalld

```bash
sudo iptables-save > ~/fw241-task1.rules
systemctl is-active iptables firewalld smb
rpm -q firewalld samba
ip -br addr
sudo ss -ltnp
```

**Вывод**

```text
active
inactive
active
firewalld-2.5.2-alt1.noarch
samba-4.23.13-alt1.x86_64
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             192.168.6.108/24 fe80::be24:11ff:fef6:78d1/64
State    Recv-Q   Send-Q     Local Address:Port       Peer Address:Port   Process
LISTEN   0        50               0.0.0.0:445             0.0.0.0:*       users:(("smbd",pid=2457,fd=29))
LISTEN   0        50               0.0.0.0:139             0.0.0.0:*       users:(("smbd",pid=2457,fd=30))
LISTEN   0        4096             0.0.0.0:5355            0.0.0.0:*       users:(("systemd-resolve",pid=539,fd=12))
LISTEN   0        4096          127.0.0.54:53              0.0.0.0:*       users:(("systemd-resolve",pid=539,fd=22))
LISTEN   0        128              0.0.0.0:22              0.0.0.0:*       users:(("sshd",pid=664,fd=3))
LISTEN   0        4096       127.0.0.53%lo:53              0.0.0.0:*       users:(("systemd-resolve",pid=539,fd=20))
LISTEN   0        50                  [::]:445                [::]:*       users:(("smbd",pid=2457,fd=27))
LISTEN   0        50                  [::]:139                [::]:*       users:(("smbd",pid=2457,fd=28))
LISTEN   0        4096                [::]:5355               [::]:*       users:(("systemd-resolve",pid=539,fd=14))
LISTEN   0        128                 [::]:22                 [::]:*       users:(("sshd",pid=664,fd=4))
```

Сохранил действующие правила iptables. На момент проверки пакеты firewalld и Samba уже были установлены. Службы iptables и smb работали, firewalld ещё не был запущен. Процесс smbd слушал TCP-порты 139 и 445.

```bash
sudo apt-get update
sudo apt-get install firewalld
systemctl is-active firewalld
sudo firewall-offline-cmd --get-default-zone
sudo firewall-offline-cmd --zone=public --list-all
```

**Вывод**

```text
Последняя версия firewalld уже установлена.
0 будет обновлено, 0 новых установлено, 0 пакетов будет удалено и 171 не будет обновлено.
inactive
public
public (default)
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

В выводе пропустил загрузку списков пакетов. До запуска службы проверил настройки через `firewall-offline-cmd`. В зоне по умолчанию public уже разрешены dhcpv6-client и ssh. Список отдельно добавленных портов пуст.

```bash
sudo firewall-offline-cmd --zone=public --add-service=ssh
sudo systemctl disable --now iptables
sudo systemctl enable --now firewalld
sudo firewall-cmd --state
```

**Вывод**

```text
Warning: ALREADY_ENABLED: ssh
success
Synchronizing state of iptables.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install disable iptables
Removed '/etc/systemd/system/basic.target.wants/iptables.service'.
Synchronizing state of firewalld.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable firewalld
Waiting on dbus connection...
running
```

Предупреждение `ALREADY_ENABLED` появилось при повторном добавлении SSH. Затем отключил службу iptables и запустил firewalld. Ответ `running` подтвердил запуск.

### 2. Активная зона и сетевой интерфейс

```bash
sudo firewall-cmd --get-active-zones
ip -br addr
sudo firewall-cmd --zone=public --list-all
sudo firewall-cmd --zone=public --list-services
sudo firewall-cmd --zone=public --list-ports
```

**Вывод**

```text
public (default)
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             192.168.6.108/24 fe80::be24:11ff:fef6:78d1/64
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
dhcpv6-client ssh
```

Зона `public` активна и используется по умолчанию. Адрес ВМ `192.168.6.108/24` назначен интерфейсу `eth0`. В выводе зоны поле `interfaces:` пустое, поэтому явная привязка eth0 к public здесь не подтверждена. Команда `--list-ports` не вывела отдельных портов.

### 3–6. Проверка SSH и разрешение сервисов по имени

```bash
sudo firewall-cmd --info-service=ssh
sudo firewall-cmd --zone=public --query-service=ssh
sudo firewall-cmd --zone=public --add-service=ssh
```

**Вывод**

```text
ssh
ports: 22/tcp
protocols:
source-ports:
modules:
destination:
includes:
helpers:
yes
Warning: ALREADY_ENABLED: 'ssh' already in 'public'
success
```

Для SSH в описании сервиса указан порт 22/tcp. Запрос вернул `yes`, поэтому повторное добавление ничего не изменило. Доступ можно разрешать по имени сервиса — firewalld использует порты и протоколы из его описания. Действующий SSH-сеанс сохранился.

### 7. Проверка общего ресурса Samba на сервере

```bash
smbclient -L //192.168.6.108 -U smbtest
smbclient //192.168.6.108/public -U smbtest -c "ls"
```

**Вывод**

```text
Sharename       Type      Comment
---------       ----      -------
print$          Disk      Printer Drivers
public          Disk
IPC$            IPC       IPC Service (Samba 4.23.13-alt1)
smbtest         Disk      Home Directories
SMB1 disabled -- no workgroup available
.                                   D        0  Tue Dec 22 21:51:11 2026
..                                  D        0  Tue Dec 22 21:51:11 2026

15454048 blocks of size 1024. 13025636 blocks available
```

Обе команды выполнены на `student-08` по собственному адресу сервера. В списке ресурсов есть `public`, а при входе под пользователем `smbtest` видны записи `.` и `..`. Сообщение об отключённом SMB1 не помешало открыть папку. Эта проверка подтверждает локальный доступ, но не показывает, проходит ли трафик с отдельной клиентской ВМ.

### 8. Разрешение Samba в зоне public

```bash
systemctl is-active smb
sudo firewall-cmd --info-service=samba
sudo firewall-cmd --zone=public --query-service=samba
sudo firewall-cmd --zone=public --add-service=samba
```

**Вывод**

```text
active
samba
ports: 139/tcp 445/tcp
protocols:
source-ports:
modules:
destination:
includes: samba-client
helpers:
no
success
```

Служба smb работала. Ответ `no` означал, что в настройках зоны сервис samba ещё не был разрешён. Добавил его в текущую конфигурацию.

```bash
smbclient -L //192.168.6.108 -U smbtest
smbclient //192.168.6.108/public -U smbtest -c "ls"
```

**Вывод**

```text
Sharename       Type      Comment
---------       ----      -------
print$          Disk      Printer Drivers
public          Disk
IPC$            IPC       IPC Service (Samba 4.23.13-alt1)
smbtest         Disk      Home Directories
SMB1 disabled -- no workgroup available
.                                   D        0  Tue Dec 22 21:51:11 2026
..                                  D        0  Tue Dec 22 21:51:11 2026

15454048 blocks of size 1024. 13025620 blocks available
```

При повторной проверке на сервере ресурс снова открылся. Локальный доступ работал и до добавления правила.

### 9. Временный TCP-порт

```bash
sudo firewall-cmd --zone=public --add-port=8080/tcp
sudo firewall-cmd --zone=public --query-port=8080/tcp
sudo firewall-cmd --zone=public --remove-port=8080/tcp
sudo firewall-cmd --zone=public --query-port=8080/tcp
```

**Вывод**

```text
success
yes
success
no
```

После добавления 8080/tcp запрос вернул `yes`, после удаления — `no`. В постоянную конфигурацию этот порт не попал.

### 10. Сравнение и сохранение настроек

```bash
sudo firewall-cmd --zone=public --list-all
sudo firewall-cmd --permanent --zone=public --list-all
```

**Вывод**

```text
public (default, active)
target: default
ingress-priority: 0
egress-priority: 0
icmp-block-inversion: no
interfaces:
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
public (default)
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

Первый список показывает действующие настройки (runtime), второй — сохранённые (permanent). В текущей конфигурации уже есть samba, а в постоянной пока только dhcpv6-client и ssh.

```bash
sudo firewall-cmd --runtime-to-permanent
sudo firewall-cmd --permanent --zone=public --list-all
sudo firewall-cmd --check-config
```

**Вывод**

```text
success
public (default)
target: default
ingress-priority: 0
egress-priority: 0
icmp-block-inversion: no
interfaces:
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
success
```

Перенёс действующие настройки в постоянную конфигурацию. Теперь в ней есть samba и ssh. Проверка `--check-config` завершилась успешно.

### 11. Проверка после reload

```bash
sudo firewall-cmd --reload
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --list-all
sudo firewall-cmd --permanent --zone=public --list-all
```

**Вывод**

```text
success
public (default)
public (default, active)
target: default
ingress-priority: 0
egress-priority: 0
icmp-block-inversion: no
interfaces:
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
public (default)
target: default
ingress-priority: 0
egress-priority: 0
icmp-block-inversion: no
interfaces:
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

После перечитывания конфигурации списки сервисов совпадают. В обоих есть dhcpv6-client, samba и ssh. Поле ports осталось пустым, поэтому временное разрешение 8080/tcp не восстановилось.

#### Проверка SSH и привязка интерфейса

После перехода на firewalld открыл новый терминал на Mac и подключился к серверу через промежуточный узел.

```bash
ssh -J student08@ternar.io:8053 student@192.168.6.108
hostname
whoami
```

```text
Last login: Tue Dec 22 21:42:50 2026 from 192.168.6.83
student-08
student
```

Новое подключение прошло успешно. Затем проверил, к какой зоне явно привязан сетевой интерфейс.

```bash
sudo firewall-cmd --get-zone-of-interface=eth0
```

```text
no zone
```

Для трафика интерфейса действовала зона по умолчанию. Я явно указал public в текущих и постоянных настройках, затем перечитал конфигурацию.

```bash
sudo firewall-cmd --zone=public --change-interface=eth0
sudo firewall-cmd --permanent --zone=public --change-interface=eth0
sudo firewall-cmd --reload
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --get-zone-of-interface=eth0
sudo firewall-cmd --zone=public --list-all
```

```text
success
success
success
public (default)
  interfaces: eth0
public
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

После повторной загрузки правил запрос по eth0 вернул public. В списке интерфейсов зоны появился eth0, сервисы samba и ssh остались разрешены. Порт 8080/tcp в списке отсутствует.

#### Проверка Samba из отдельного сетевого пространства после reload

На Mac я работал через SSH. Для проверки создал на сервере отдельное сетевое пространство Linux (namespace) с собственным интерфейсом и адресом. Клиент и сервер работали на одной ВМ, а трафик между ними проходил через пару виртуальных интерфейсов.

Сначала проверил маршруты и список сетевых пространств.

```bash
ip -br addr
ip route
sudo ip netns list
sudo firewall-cmd --get-active-zones
```

```text
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             192.168.6.108/24 fe80::be24:11ff:fef6:78d1/64
default via 192.168.6.1 dev eth0 proto static
192.168.6.0/24 dev eth0 proto kernel scope link src 192.168.6.108
public (default)
  interfaces: eth0
```

Для теста выбрал подсеть `10.99.0.0/24`. Интерфейс `veth-h` оставил на стороне сервера, а второй конец пары `veth-c` перенёс в пространство `smbtest`.

```bash
sudo ip netns add smbtest
sudo ip link add veth-h type veth peer name veth-c
sudo ip link set veth-c netns smbtest
sudo ip addr add 10.99.0.1/24 dev veth-h
sudo ip link set veth-h up
sudo ip netns exec smbtest ip addr add 10.99.0.2/24 dev veth-c
sudo ip netns exec smbtest ip link set veth-c up
sudo ip netns exec smbtest ip link set lo up
```

Проверил состояние обоих интерфейсов и привязку к зоне.

```bash
sudo ip netns list
ip -br addr
sudo ip netns exec smbtest ip -br addr
sudo firewall-cmd --get-zone-of-interface=veth-h
```

```text
smbtest (id: 0)
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             192.168.6.108/24 fe80::be24:11ff:fef6:78d1/64
veth-h@if3       UP             10.99.0.1/24 fe80::f87b:41ff:fe25:c192/64
lo               UNKNOWN        127.0.0.1/8 ::1/128
veth-c@if4       UP             10.99.0.2/24 fe80::40be:4bff:fe6d:6e74/64
no zone
```

Оба интерфейса перешли в состояние `UP`. Ответ `no zone` относится к `veth-h`: явной привязки нет, поэтому применяется зона по умолчанию `public`. Основной интерфейс `eth0` остался привязан к этой зоне.

Из сетевого пространства клиента запросил список ресурсов сервера.

```bash
sudo ip netns exec smbtest smbclient -L //10.99.0.1 -U smbtest
```

```text
Sharename       Type      Comment
---------       ----      -------
print$          Disk      Printer Drivers
public          Disk
IPC$            IPC       IPC Service (Samba 4.23.13-alt1)
smbtest         Disk      Home Directories
SMB1 disabled -- no workgroup available
```

Затем открыл ресурс `public` под пользователем `smbtest` и запросил содержимое папки.

```bash
sudo ip netns exec smbtest smbclient //10.99.0.1/public -U smbtest -c "ls"
```

```text
.                                   D        0  Tue Dec 22 21:51:11 2026
..                                  D        0  Tue Dec 22 21:51:11 2026

15454048 blocks of size 1024. 13025540 blocks available
```

Клиент с адресом `10.99.0.2` получил список ресурсов и прочитал содержимое общей папки на `10.99.0.1`. В ней были только записи `.` и `..`. Сообщение об отключённом SMB1 не помешало подключению. Проверка подтверждает доступ через виртуальную сеть после применения правил. Вход с отдельной локальной ВМ через `eth0` я не проверял.

### 12. Backend firewalld

```bash
sudo grep -i "^FirewallBackend" /etc/firewalld/firewalld.conf
firewall-cmd --version
```

**Вывод**

```text
FirewallBackend=nftables
2.5.2
```

В файле настроек явно указано `FirewallBackend=nftables`. На этой ВМ firewalld версии 2.5.2 использует nftables.
