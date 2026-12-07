# Практическая работа №9 (Часть 2): Настройка межсетевого экрана `firewalld`

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Установка `firewalld`, активная зона и сетевой интерфейс
* После отключения старых правил `iptables` установлен и запущен сервис **`firewalld`** (`sudo apt-get install -y firewalld && sudo systemctl enable --now firewalld`).
* **Активная зона по умолчанию:** **`public`** (`public (default, active)`).
* **Сетевой интерфейс системы:** **`eth0`** (`192.168.6.122/24`, автоматически обслуживается зоной по умолчанию `public`).
* **Исходный список разрешённых сервисов и портов (до изменений):**
  * Сервисы (`services`): `dhcpv6-client`, `ssh`
  * Порты (`ports`): отсутствуют (пусто).

```text
[student@student-22 ~]$ sudo systemctl disable --now iptables 2>/dev/null; sudo iptables -F && sudo iptables -P INPUT ACCEPT && sudo apt-get install -y firewalld && sudo systemctl enable --now firewalld && sudo firewall-cmd --get-active-zones && sudo firewall-cmd --list-all
Reading Package Lists... Done
Building Dependency Tree... Done
...
16 upgraded, 39 newly installed, 0 removed and 162 not upgraded.
Done.
Synchronizing state of firewalld.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable firewalld
Waiting on dbus connection...
public (default)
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

[student@student-22 ~]$ ip -br a
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             192.168.6.122/24 fe80::7f:4fff:fe6f:7e98/64
```

---

## 2. Управление доступом по имени сервиса (`ssh`, `samba`) и по номеру порта (`9090/tcp`)
* **Можно ли добавлять доступ по названию сервиса, а не только по номеру порта?**
  **Да.** В `firewalld` имеются встроенные XML-описания типовых сетевых служб (в `/usr/lib/firewalld/services/`), которые автоматически открывают все необходимые порты и протоколы при указании имени сервиса через флаг **`--add-service=<имя>`** (например, `samba` сразу открывает TCP-порты `139`, `445` и UDP-порты `137`, `138`).
* **Команда добавления SSH-сервиса:** `sudo firewall-cmd --add-service=ssh` (система сообщила `Warning: ALREADY_ENABLED: 'ssh' already in 'public'`, так как SSH включён в зоне `public` изначально).
* **Команда добавления Samba-сервиса:** `sudo firewall-cmd --add-service=samba`, после чего выполнена успешная проверка подключения к Samba-серверу (`smbclient -L localhost -U teacher1%Pass1234`).
* **Временное добавление и удаление TCP-порта по номеру (`9090/tcp`):** выполнено с помощью `--add-port=9090/tcp` и `--remove-port=9090/tcp`.

```text
[student@student-22 ~]$ sudo firewall-cmd --add-service=ssh && sudo firewall-cmd --add-service=samba && smbclient -L localhost -U teacher1%Pass1234 && sudo firewall-cmd --add-port=9090/tcp && sudo firewall-cmd --list-ports && sudo firewall-cmd --remove-port=9090/tcp && sudo firewall-cmd --list-ports
Warning: ALREADY_ENABLED: 'ssh' already in 'public'
success
success

        Sharename       Type      Comment
        ---------       ----      -------
        public_ro       Disk
        private_rw      Disk
        group_full      Disk
        edu_share       Disk
        IPC$            IPC       IPC Service (Samba 4.23.13-alt1)
SMB1 disabled -- no workgroup available
success
9090/tcp
success
```

---

## 3. Сравнение `runtime` и `permanent` конфигураций и сохранение изменений
В `firewalld` существуют два режима конфигурации:
1. **Runtime (текущая/оперативная):** применяется мгновенно, но сбрасывается после перезагрузки службы или ОС. В ней уже присутствовал сервис `samba`.
2. **Permanent (постоянная):** сохраняется в XML-файлах `/etc/firewalld/zones/public.xml` и загружается при старте системы. До сохранения в ней оставались только `dhcpv6-client ssh`.

Для переноса текущих правил в постоянную конфигурацию использовалась команда **`sudo firewall-cmd --runtime-to-permanent`** (альтернативно можно сразу указывать флаг `--permanent` при добавлении правил), после чего выполнена перезагрузка правил **`sudo firewall-cmd --reload`** и подтверждено, что сервис `samba` сохранился в активной конфигурации.

```text
[student@student-22 ~]$ sudo firewall-cmd --list-all && sudo firewall-cmd --permanent --list-all && sudo firewall-cmd --runtime-to-permanent && sudo firewall-cmd --reload && sudo firewall-cmd --list-all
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
success
success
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
```

---

## 4. Определение используемого `backend` у `firewalld`
Проверка главного конфигурационного файла `/etc/firewalld/firewalld.conf` показывает параметр **`FirewallBackend=nftables`** — в данной системе `firewalld` выступает в роли высокоуровневого менеджера поверх современной подсистемы фильтрации пакетов ядра Linux **`nftables`**:

```text
[student@student-22 ~]\$ sudo grep "^FirewallBackend" /etc/firewalld/firewalld.conf
FirewallBackend=nftables
```
