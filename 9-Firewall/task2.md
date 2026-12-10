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

---

## Выполнение работы

Моисеенко Максим Александрович, группа 241  
ALT Regular, `student-21`

Установил firewalld и запустил его в отдельном сетевом пространстве имён с собственной шиной D-Bus и копией конфигурации. Интерфейс `lab21` привязал к зоне `public`.

```console
$ sudo apt-get install firewalld
```

В firewalld можно разрешить сервис по имени, например `samba`. Его описание содержит нужные порты. Текущие изменения начинают действовать сразу. Настройки с `--permanent` сохраняются, а `--reload` переносит их в рабочую конфигурацию.

### Настройка зоны

```console
$ ip link set lo up
$ ip link add lab21 type dummy
$ ip link set lab21 up
$ firewalld --nofork --nopid </dev/null &
2026-12-10 15:26:33 Dropped Linux capabilities to NET_ADMIN, NET_RAW, SYS_MODULE.
$ firewall-cmd --state
running
$ firewall-cmd --zone=public --add-interface=lab21
success
$ firewall-cmd --permanent --zone=public --add-interface=lab21
success
$ firewall-cmd --get-active-zones
public (default)
  interfaces: lab21
$ firewall-cmd --zone=public --list-all
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: lab21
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
$ firewall-cmd --zone=public --add-service=ssh
Warning: ALREADY_ENABLED: 'ssh' already in 'public'
success
$ firewall-cmd --permanent --zone=public --add-service=ssh
Warning: ALREADY_ENABLED: ssh
success
$ firewall-cmd --zone=public --add-service=samba
success
$ firewall-cmd --permanent --zone=public --add-service=samba
success
$ firewall-cmd --zone=public --add-port=18081/tcp
success
$ firewall-cmd --zone=public --list-ports
18081/tcp
$ firewall-cmd --zone=public --remove-port=18081/tcp
success
$ firewall-cmd --permanent --zone=public --list-all
public (default)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: lab21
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

### Проверка после перезагрузки правил

```console
$ firewall-cmd --reload
success
$ firewall-cmd --zone=public --list-all
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: lab21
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
$ grep '^FirewallBackend=' /etc/firewalld/firewalld.conf
FirewallBackend=nftables
$ nft list tables
bash: строка 32: nft: команда не найдена
```

### Вывод

После `firewall-cmd --reload` в зоне `public` остались `dhcpv6-client`, `samba` и `ssh`. Тестового порта `18081/tcp` в списке уже не было. В файле `firewalld.conf` указан `FirewallBackend=nftables`. Команда `nft` на ВМ отсутствовала. Доступ к файлам Samba проверял локально через `smbclient` в работе 8.
