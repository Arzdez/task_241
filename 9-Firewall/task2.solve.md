# Открываем firewalld

**Выполнил:** Глушков Ярослав Алексеевич.

## Задание

1) Установите и запустите firewalld.
2) Определите активную зону и интерфейсы, относящиеся к ней.
3) Проверьте возможность подключения по SSH.
4) Если SSH не разрешён — добавьте соответствующий сервис в нужную зону.
5) Выведите список разрешённых сервисов и портов с помощью firewall-cmd.
6) Можно ли добавлять доступ по названию сервиса, а не только номеру порта?
7) На вашей локальной виртуальной машине подключитесь к Samba-серверу из предыдущего задания.
8) Если firewall блокирует Samba — разрешите нужный сервис.
9) Добавьте один тестовый TCP-порт по номеру, покажите его в конфигурации и удалите.
10) Сделайте требуемые изменения постоянными.
11) Перезагрузите VM или firewalld и убедитесь, что постоянная конфигурация сохранилась.
12) Определите, какой backend использует firewalld в вашей системе.

## Критерии приёмки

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

## Выполнение задания

### 1. Установка и запуск firewalld

Проверил состояние служб и установленный пакет. Firewalld запущен и включён в автозагрузку. Служба iptables из предыдущего задания остановлена. Ниже приведены фрагменты вывода о состоянии служб. Вывода установки пакета нет, установленная версия подтверждена запросом RPM в пункте 2.

~~~console
[student@student-12 ~]$ systemctl status firewalld.service iptables.service --no-pager -l
● firewalld.service - firewalld - dynamic firewall daemon
     Loaded: loaded (/usr/lib/systemd/system/firewalld.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-06 16:35:33 UTC; 9min ago
~~~

~~~text
○ iptables.service - IPv4 firewall with iptables
     Loaded: loaded (/usr/lib/systemd/system/iptables.service; enabled; preset: disabled)
     Active: inactive (dead) since Sun 2026-12-06 16:35:33 UTC; 9min ago
~~~

### 2. Активная зона и интерфейс

Зона public была активной зоной по умолчанию. В runtime к ней был привязан eth0.

~~~console
[student@student-12 ~]$ rpm -q firewalld && sudo firewall-cmd --get-active-zones
firewalld-2.5.2-alt1.noarch
public (default)
  interfaces: eth0
~~~

Повторно указал привязку в runtime и проверил активную зону.

~~~console
[student@student-12 ~]$ sudo firewall-cmd --zone=public --add-interface=eth0 && sudo firewall-cmd --get-active-zones
success
public (default)
  interfaces: eth0
~~~

### 3. Проверка SSH

Из PowerShell открыл отдельное подключение через настроенный узел-посредник. При первом подключении сервер отклонил аутентификацию. Затем указал личный ключ SSH и вошёл под пользователем student. Ввод пароля и парольной фразы в выводе отсутствует.

~~~console
PS C:\Windows\system32> ssh student-12 "hostname; whoami"
student12@ternar.io's password:
student@192.168.6.112: Permission denied (publickey).
PS C:\Windows\system32> ssh -i "$env:USERPROFILE\.ssh\id_ed25519_task3" -o IdentitiesOnly=yes student-12
student12@ternar.io's password:
Enter passphrase for key 'C:\Users\user\.ssh\id_ed25519_task3':
Last login: Sun Dec  6 16:38:27 2026 from 192.168.6.83
[student@student-12 ~]$
~~~

### 4. Разрешение SSH

Сервис ssh уже был разрешён в обеих конфигурациях зоны public, что видно в пункте 5. Повторно его не добавлял. Если бы сервиса не было, для добавления в действующие правила зоны использовалась бы команда:

~~~bash
sudo firewall-cmd --zone=public --add-service=ssh
~~~

### 5. Разрешённые сервисы и порты до изменений

В начальной конфигурации зоны public были разрешены dhcpv6-client и ssh. Список отдельных портов был пуст. Привязка eth0 была видна в runtime, а в permanent поле interfaces было пустым.

~~~console
[student@student-12 ~]$ printf '\n--- Runtime ---\n' && sudo firewall-cmd --zone=public --list-all && printf '\n--- Permanent ---\n' && sudo firewall-cmd --permanent --zone=public --list-all

--- Runtime ---
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: eth0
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

--- Permanent ---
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
~~~

### 6. Добавление доступа по имени сервиса

Да. Параметр --add-service разрешает доступ по имени заранее определённого сервиса. В пункте 8 этот способ применён к samba. Параметр --add-port принимает номер порта и протокол, как в примере с 18080/tcp в пункте 9.

### 7. Проверка подключения к Samba

Сначала проверил конфигурацию Samba и запустил smb.service. В выводе ss появились слушающие сокеты TCP/445 по IPv4 и IPv6.

~~~console
[student@student-12 ~]$ sudo testparm -s >/dev/null &&
>   sudo systemctl start smb.service &&
>   sudo ss -ltnp 'sport = :445'
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

State     Recv-Q     Send-Q         Local Address:Port         Peer Address:Port    Process
LISTEN    0          50                   0.0.0.0:445               0.0.0.0:*        users:(("smbd",pid=1606,fd=29))
LISTEN    0          50                      [::]:445                  [::]:*        users:(("smbd",pid=1606,fd=27))
~~~

С самого сервера запросил список ресурсов по его IPv4-адресу. Samba вернула список общих папок.

~~~console
[student@student-12 ~]$ smbclient -L 192.168.6.112 -N -t 5

        Sharename       Type      Comment
        ---------       ----      -------
        print$          Disk      Printer Drivers
        lab-guest       Disk
        lab-auth        Disk
        lab-group       Disk
        lab-course      Disk
        IPC$            IPC       IPC Service (Samba 4.23.13-alt1)
        nobody          Disk      Home Directories
SMB1 disabled -- no workgroup available
~~~

Из Windows проверка TCP/445 через интерфейс tun_incy прошла. Вход в ресурс lab-auth через SMB завершился ошибкой 64. Успешный SMB-сеанс с отдельной VM не подтверждён.

~~~console
PS C:\Users\user> Test-NetConnection -ComputerName 192.168.6.112 -Port 445

ComputerName     : 192.168.6.112
RemoteAddress    : 192.168.6.112
RemotePort       : 445
InterfaceAlias   : tun_incy
SourceAddress    : 198.18.0.1
TcpTestSucceeded : True
~~~

~~~console
PS C:\Users\user> net.exe use '\\192.168.6.112\lab-auth' '*' '/user:smboutsider' '/persistent:no'
Type the password for \\192.168.6.112\lab-auth:
System error 64 has occurred.

The specified network name is no longer available.
~~~

### 8. Разрешение Samba в зоне public

Добавил сервис samba в runtime зоны public и проверил список разрешённых сервисов. На сервере порт TCP/445 по-прежнему слушал процесс smbd.

~~~bash
sudo firewall-cmd --zone=public --add-service=samba
~~~

~~~console
[student@student-12 ~]$ sudo firewall-cmd --zone=public --list-services && sudo ss -ltnp 'sport = :445'
dhcpv6-client samba ssh
State     Recv-Q     Send-Q         Local Address:Port         Peer Address:Port    Process
LISTEN    0          50                   0.0.0.0:445               0.0.0.0:*        users:(("smbd",pid=1606,fd=29))
LISTEN    0          50                      [::]:445                  [::]:*        users:(("smbd",pid=1606,fd=27))
~~~

Повторная попытка из Windows вернула ту же ошибку 64. Следом выполнил 60-секундный захват на eth0. Ни одного пакета по фильтру не зафиксировано. Совпадение захвата по времени с попыткой из Windows не подтверждено, поэтому причина ошибки остаётся неустановленной.

~~~console
[student@student-12 ~]$ sudo apt-get install tcpdump && sudo timeout 60s tcpdump -nni eth0 'tcp port 445 and host 192.168.6.112'
~~~

Фрагмент вывода после завершения захвата:

~~~text
listening on eth0, link-type EN10MB (Ethernet), snapshot length 262144 bytes

0 packets captured
0 packets received by filter
0 packets dropped by kernel
~~~

### 9. Тестовый TCP-порт

Добавил 18080/tcp на две минуты, вывел список портов, вручную удалил правило и снова вывел список. Первый список содержал 18080/tcp, второй был пуст.

~~~console
[student@student-12 ~]$ sudo firewall-cmd --zone=public --add-port=18080/tcp --timeout=2m && sudo firewall-cmd --zone=public --list-ports && sudo firewall-cmd --zone=public --remove-port=18080/tcp && sudo firewall-cmd --zone=public --list-ports
success
18080/tcp
success
[student@student-12 ~]$
~~~

### 10. Постоянная конфигурация

Проверил наличие ssh в permanent, добавил туда samba и применил сохранённые правила командой firewall-cmd --reload. Вывод после применения приведён в пункте 11.

~~~console
[student@student-12 ~]$ sudo firewall-cmd --permanent --zone=public --query-service=ssh && sudo firewall-cmd --permanent --zone=public --add-service=samba && sudo firewall-cmd --reload && sudo firewall-cmd --get-active-zones && sudo firewall-cmd --zone=public --list-all && sudo firewall-cmd --permanent --zone=public --list-all
yes
success
success
~~~

### 11. Проверка после reload

После первого reload сервисы ssh и samba присутствовали в обоих списках. Тестовый TCP-порт отсутствовал. Поле interfaces оказалось пустым, поэтому привязку eth0 отдельно сохранил в permanent.

~~~text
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
~~~

После сохранения привязки повторил reload. Интерфейс eth0 появился и в активной зоне public, и в постоянном списке интерфейсов этой зоны.

~~~console
[student@student-12 ~]$ sudo firewall-cmd --permanent --zone=public --add-interface=eth0 && sudo firewall-cmd --reload && sudo firewall-cmd --get-active-zones && sudo firewall-cmd --permanent --zone=public --list-interfaces
success
success
public (default)
  interfaces: eth0
eth0
~~~

### 12. Backend firewalld

В /etc/firewalld/firewalld.conf явно задан backend nftables. Дополнительная проверка таблицы ядра не выполнилась, поскольку команда nft отсутствует на сервере.

~~~console
[student@student-12 ~]$ sudo grep -nE '^[[:space:]#]*FirewallBackend[[:space:]]*=' /etc/firewalld/firewalld.conf; sudo nft list table inet firewalld | sed -n '1,30p'
65:FirewallBackend=nftables
sudo: nft: command not found
~~~
