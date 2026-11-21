# Открываем firewalld

**1) Установите и запустите `firewalld`.**

Установлен пакет `firewalld`. Для включения автозапуска и запуска службы использована команда:

```bash
sudo systemctl enable --now firewalld
```

Проверка состояния:

```text
Active: active (running)
Loaded: loaded (...; enabled; preset: enabled)
```

Версия firewalld:

```text
2.5.2
```

**2) Определите активную зону и интерфейсы, относящиеся к ней.**

Команда:

```bash
sudo firewall-cmd --get-active-zones
```

Результат:

```text
public (default)
```

Зона по умолчанию:

```bash
sudo firewall-cmd --get-default-zone
```

Результат:

```text
public
```

Сетевые интерфейсы:

```bash
ip -br link
```

Результат:

```text
lo     UNKNOWN
eth0   UP
```

Интерфейс `eth0` имеет состояние `UP`. Команда `sudo firewall-cmd --get-zone-of-interface=eth0` вернула `no zone`, то есть явная привязка интерфейса к зоне не настроена. При этом используется зона по умолчанию `public`.

**3) Проверьте возможность подключения по SSH.**

Проверка наличия SSH-сервиса в зоне `public`:

```bash
sudo firewall-cmd --zone=public --query-service=ssh
```

Результат:

```text
yes
```

SSH уже был разрешён до внесения изменений. Подключение по SSH сохранялось.

**4) Если SSH не разрешён - добавьте соответствующий сервис в нужную зону.**

В данном случае добавление не потребовалось, поскольку SSH уже был разрешён.

Команда добавления SSH-сервиса, если бы он отсутствовал:

```bash
sudo firewall-cmd --permanent --zone=public --add-service=ssh
```

**5) Выведите список разрешённых сервисов и портов с помощью `firewall-cmd`.**

До внесения изменений:

```bash
sudo firewall-cmd --list-all
```

Результат:

```text
public (default, active)
  target: default
  interfaces:
  sources:
  services: dhcpv6-client ssh
  ports:
  protocols:
  forward: yes
  masquerade: no
```

Таким образом, до изменений были разрешены сервисы `dhcpv6-client` и `ssh`. Дополнительные порты отсутствовали.

**6) Можно ли добавлять доступ по названию сервиса, а не только номеру порта?**

Да. Firewalld позволяет разрешать доступ по названию заранее определённого сервиса с помощью параметра `--add-service`.

Например:

```bash
sudo firewall-cmd --zone=public --add-service=ssh
```

Для постоянного сохранения используется параметр `--permanent`.

**7) На вашей локальной виртуальной машине подключитесь к Samba-серверу из предыдущего задания.**

Сначала проверены доступные сетевые ресурсы:

```bash
smbclient -L //localhost -N
```

В списке обнаружены ресурсы:

```text
public
private
managers
classes
```

Проверено подключение к публичной папке локального сервера:

```bash
smbclient //localhost/public -N -c 'ls'
```

Подключение прошло успешно.

После получения сетевого адреса виртуальной машины `192.168.6.104` проверено подключение по этому адресу:

```bash
smbclient //192.168.6.104/public -N -c 'ls'
```

Подключение прошло успешно после разрешения Samba в firewall.

**8) Если firewall блокирует Samba - разрешите нужный сервис.**

До изменения конфигурации проверка показала:

```bash
sudo firewall-cmd --zone=public --query-service=samba
```

Результат:

```text
no
```

Также Samba отсутствовала в постоянной конфигурации.

Для разрешения Samba выполнена команда:

```bash
sudo firewall-cmd --permanent --zone=public --add-service=samba
```

Результат:

```text
success
```

Изменения применены:

```bash
sudo firewall-cmd --reload
```

Результат:

```text
success
```

Повторная проверка:

```bash
sudo firewall-cmd --zone=public --query-service=samba
```

Результат:

```text
yes
```

После этого подключение к Samba по адресу `192.168.6.104` прошло успешно.

**9) Добавьте один тестовый TCP-порт по номеру, покажите его в конфигурации и удалите.**

Для проверки использован TCP-порт `8080`.

Добавление порта:

```bash
sudo firewall-cmd --zone=public --add-port=8080/tcp
```

Результат:

```text
success
```

Проверка списка портов:

```bash
sudo firewall-cmd --zone=public --list-ports
```

Результат:

```text
8080/tcp
```

В полной runtime-конфигурации порт также отображался:

```text
services: dhcpv6-client samba ssh
ports: 8080/tcp
```

Удаление тестового порта:

```bash
sudo firewall-cmd --zone=public --remove-port=8080/tcp
```

Результат:

```text
success
```

Повторная проверка:

```bash
sudo firewall-cmd --zone=public --list-ports
```

Результат - список пустой. Тестовый порт удалён.

**10) Сделайте требуемые изменения постоянными.**

Для постоянного разрешения Samba использовалась команда:

```bash
sudo firewall-cmd --permanent --zone=public --add-service=samba
```

SSH уже присутствовал в конфигурации. Тестовый порт `8080/tcp` добавлялся только временно и был удалён.

Для применения постоянных изменений использовалась команда:

```bash
sudo firewall-cmd --reload
```

**11) Перезагрузите VM или firewalld и убедитесь, что постоянная конфигурация сохранилась.**

Вместо перезагрузки виртуальной машины выполнена перезагрузка службы firewalld:

```bash
sudo firewall-cmd --reload
```

Результат:

```text
success
```

Проверка runtime-конфигурации:

```bash
sudo firewall-cmd --zone=public --list-all
```

Результат:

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
```

Проверка постоянной конфигурации:

```bash
sudo firewall-cmd --permanent --zone=public --list-all
```

Результат:

```text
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

Проверка состояния службы:

```bash
sudo firewall-cmd --state
```

Результат:

```text
running
```

После перезагрузки firewalld постоянная конфигурация сохранилась. В runtime-конфигурации присутствуют сервисы `dhcpv6-client`, `samba` и `ssh`. Тестовый порт `8080/tcp` отсутствует.

**12) Определите, какой backend использует firewalld в вашей системе.**

Для определения backend проверен файл конфигурации:

```bash
sudo grep -E '^[[:space:]]*FirewallBackend' /etc/firewalld/firewalld.conf
```

Результат:

```text
FirewallBackend=nftables
```

Следовательно, firewalld использует backend `nftables`.