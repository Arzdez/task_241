## 1. Установка и запуск `firewalld`

Перед запуском `firewalld` отключена служба `iptables.service`, затем установлен и запущен `firewalld`:

```bash
sudo systemctl disable --now iptables.service
sudo apt-get install -y firewalld
sudo systemctl enable --now firewalld.service
```

## 2. Активная зона и привязанные интерфейсы

Изначально активная зона по умолчанию (`public`) не имела явно привязанного интерфейса, поэтому основной сетевой интерфейс `eth0` (`192.168.6.110/24`) был привязан к `public`:

```bash
sudo firewall-cmd --zone=public --add-interface=eth0 --permanent
sudo firewall-cmd --reload && sudo firewall-cmd --get-active-zones
```

Полученный результат:

```text
success
success
public (default)
  interfaces: eth0
```

Активная зона - **`public`**, привязанный интерфейс - **`eth0`**.

## 3 и 4. Проверка SSH и добавление сервиса `ssh`

В зоне `public` сервис `ssh` уже присутствовал по умолчанию:

```bash
sudo firewall-cmd --zone=public --add-service=ssh --permanent
```

Полученный результат:

```text
Warning: ALREADY_ENABLED: ssh
success
```

## 5. Список разрешённых сервисов и портов до изменений

Использованная команда:

```bash
sudo firewall-cmd --list-all
```

Полученный результат (до добавления `eth0`, `samba` и временного порта):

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

## 6. Можно ли добавлять доступ по названию сервиса, а не только номеру порта?

Да. В `firewalld` существуют предопределённые XML-описания сервисов, которые содержат нужные порты и протоколы. Добавление по имени сервиса удобнее и нагляднее, чем ручное указание всех портов.

## 7 и 8. Проверка подключения к Samba и разрешение сервиса `samba`

Установлена и запущена служба Samba, сервис `samba` добавлен в зону `public`, пользователь `student` добавлен в Samba, и выполнено подключение:

```bash
sudo firewall-cmd --zone=public --add-service=samba
sudo firewall-cmd --zone=public --add-service=samba --permanent
printf "123456\n123456\n" | sudo smbpasswd -a -s student && smbclient -L //192.168.6.110 -U student%123456
```

Полученный результат:

```text
success
success
Added user student.

        Sharename       Type      Comment
        ---------       ----      -------
        print$          Disk      Printer Drivers
        IPC$            IPC       IPC Service (Samba 4.23.13-alt1)
        student         Disk      Home Directories
SMB1 disabled -- no workgroup available
```

## 9. Временное добавление тестового TCP-порта и его удаление

Использованные команды:

```bash
sudo firewall-cmd --zone=public --add-port=8080/tcp
sudo firewall-cmd --zone=public --list-all
sudo firewall-cmd --zone=public --remove-port=8080/tcp
```

Полученный результат:

```text
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: eth0
  sources:
  services: dhcpv6-client samba ssh
  ports: 8080/tcp
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
```

После проверки порт `8080/tcp` удалён.

## 10 и 11. Применение постоянных изменений, перезапуск `firewalld` и проверка сохранения

Постоянные изменения (`--permanent`) применены командой `firewall-cmd --reload`, затем служба `firewalld.service` перезапущена:

```bash
sudo firewall-cmd --reload && sudo systemctl restart firewalld.service
sudo firewall-cmd --zone=public --list-all
sudo firewall-cmd --zone=public --list-all --permanent
```

Вывод runtime-конфигурации после перезапуска:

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

Вывод permanent-конфигурации после перезапуска:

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

Обе конфигурации совпадают, значит правила сохранены.

## 12. Backend, используемый `firewalld`

Использованная команда:

```bash
sudo grep '^FirewallBackend=' /etc/firewalld/firewalld.conf
```

Полученный результат:

```text
FirewallBackend=nftables
```

`firewalld` использует backend **`nftables`**.