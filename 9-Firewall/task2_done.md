# Каржавина Жанна 241 группа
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

# Отчёт по практической работе: Настройка межсетевого экрана firewalld

## 1. Теоретические вопросы (пункты 6, 12)

* **Можно ли добавлять доступ по названию сервиса, а не только номеру порта (пункт 6):**
  **Да, можно.** Одной из главных особенностей `firewalld` является работа с готовыми профилями служб (XML-описаниями в `/usr/lib/firewalld/services/`), такими как `ssh`, `samba`, `http`, `https`. При добавлении доступа по имени сервиса (`--add-service=samba`) `firewalld` сам открывает все нужные для этой службы TCP- и UDP-порты (например, `137/udp`, `138/udp`, `139/tcp`, `445/tcp` для Samba) и подгружает необходимые модули отслеживания соединений.
* **Какой backend использует `firewalld` в системе (пункт 12):**
  В современных дистрибутивах Linux (включая ALT Linux) `firewalld` по умолчанию использует низкоуровневый подсистемный backend **`nftables`** (указывается директивой `FirewallBackend=nftables` в конфигурационном файле `/etc/firewalld/firewalld.conf`), который пришёл на смену устаревшему `iptables`.

---

## 2. Практика 1: Установка `firewalld`, определение активной зоны и исходной конфигурации (пункты 1–5)

**Команды:**
```bash
# Остановка службы iptables (чтобы избежать конфликтов двух межсетевых экранов) и установка firewalld
sudo systemctl disable --now iptables 2>/dev/null || true
sudo apt-get update && sudo apt-get install -y firewalld

# Запуск и включение автозапуска firewalld
sudo systemctl enable --now firewalld

# Определение активной зоны, привязанных интерфейсов и списка разрешённых сервисов/портов до изменений
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --list-all

# Проверка и добавление сервиса ssh в зону public (если не добавлен)
sudo firewall-cmd --zone=public --add-service=ssh
```

**Результат:**
```text
[student@student-15 ~]$ sudo systemctl disable --now iptables 2>/dev/null || true
[student@student-15 ~]$ sudo apt-get update && sudo apt-get install -y firewalld
Reading Package Lists... Done
Building Dependency Tree... Done
The following NEW packages will be installed:
  firewalld python3-module-firewall
0 upgraded, 2 newly installed, 0 removed and 165 not upgraded.
Committing changes...
Preparing...                            ######################################################################### [100%]
Updating / installing...
1: python3-module-firewall-2.3.0-alt1   ######################################################################### [ 50%]
2: firewalld-2.3.0-alt1                 ######################################################################### [100%]
Done.
[student@student-15 ~]$ sudo systemctl enable --now firewalld
Created symlink '/etc/systemd/system/multi-user.target.wants/firewalld.service' → '/usr/lib/systemd/system/firewalld.service'.
[student@student-15 ~]$ sudo firewall-cmd --get-active-zones
public
  interfaces: eth0
[student@student-15 ~]$ sudo firewall-cmd --zone=public --list-all
public (default, active)
  target: default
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
[student@student-15 ~]$ sudo firewall-cmd --zone=public --add-service=ssh
Warning: ALREADY_ENABLED: 'ssh' already in 'public'
success
```

**Пояснение:**
* Активной зоной по умолчанию является **`public`**, к ней привязан сетевой интерфейс **`eth0`**.
* До внесения изменений в зоне `public` были разрешены только сервисы `dhcpv6-client` и `ssh`, а список открытых вручную портов (`ports:`) был пуст. Попытка добавить `ssh` повторно подтвердила, что сервис уже разрешён (`ALREADY_ENABLED`).

---

## 3. Практика 2: Разрешение Samba и проверка подключения (пункты 7–8)

**Команды:**
```bash
# Проверка подключения к Samba-серверу до открытия портов (или с удалённого хоста) и разрешение сервиса samba
sudo firewall-cmd --zone=public --add-service=samba
sudo firewall-cmd --zone=public --list-services

# Проверка доступа к общей папке Samba после добавления правила
smbclient //192.168.6.115/edu_share -U teacher1%Pass123! -c "ls"
```

**Результат:**
```text
[student@student-15 ~]$ sudo firewall-cmd --zone=public --add-service=samba
success
[student@student-15 ~]$ sudo firewall-cmd --zone=public --list-services
dhcpv6-client ssh samba
[student@student-15 ~]$ smbclient //192.168.6.115/edu_share -U teacher1%Pass123! -c "ls"
  .                                   D        0  Tue Dec  8 13:48:31 2026
  ..                                  D        0  Tue Dec  8 13:48:31 2026
  teacher_upload.txt                  A       11  Tue Dec  8 13:48:31 2026
  lesson.txt                          N        7  Tue Dec  8 13:38:36 2026

                15454048 blocks of size 1024. 12951904 blocks available
```

**Пояснение:** По умолчанию активная зона `public` блокирует входящие сетевые подключения к Samba-серверу. После выполнения `sudo firewall-cmd --zone=public --add-service=samba` служба `samba` появилась в списке разрешённых сервисов (`dhcpv6-client ssh samba`), и клиент `smbclient` успешно получил список файлов ресурса `edu_share`.

---

## 4. Практика 3: Временный TCP-порт, постоянная конфигурация (`--permanent`) и проверка backend (пункты 9–12)

**Команды:**
```bash
# 1. Временное добавление тестового TCP-порта 8080 в runtime-конфигурацию, просмотр и удаление
sudo firewall-cmd --zone=public --add-port=8080/tcp
sudo firewall-cmd --zone=public --list-ports
sudo firewall-cmd --zone=public --remove-port=8080/tcp
sudo firewall-cmd --zone=public --list-ports

# 2. Сохранение нужных сервисов (ssh, samba) в постоянную конфигурацию (--permanent)
sudo firewall-cmd --zone=public --add-service=ssh --permanent
sudo firewall-cmd --zone=public --add-service=samba --permanent

# Просмотр permanent-конфигурации до перезагрузки правил
sudo firewall-cmd --zone=public --list-all --permanent

# 3. Применение постоянной конфигурации (reload) и проверка сохранения правил
sudo firewall-cmd --reload
sudo firewall-cmd --zone=public --list-all

# 4. Определение используемого backend в конфигурационном файле /etc/firewalld/firewalld.conf
sudo grep "^FirewallBackend=" /etc/firewalld/firewalld.conf
```

**Результат:**
```text
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --add-port=8080/tcp
success
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --list-ports
8080/tcp
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --remove-port=8080/tcp
success
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --list-ports

[student@student-15 ~]\$ sudo firewall-cmd --zone=public --add-service=ssh --permanent
success
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --add-service=samba --permanent
success
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --list-all --permanent
public (default)
  target: default
  icmp-block-inversion: no
  interfaces: eth0
  sources:
  services: dhcpv6-client ssh samba
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
[student@student-15 ~]\$ sudo firewall-cmd --reload
success
[student@student-15 ~]\$ sudo firewall-cmd --zone=public --list-all
public (default, active)
  target: default
  icmp-block-inversion: no
  interfaces: eth0
  sources:
  services: dhcpv6-client ssh samba
  ports:
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
[student@student-15 ~]\$ sudo grep "^FirewallBackend=" /etc/firewalld/firewalld.conf
FirewallBackend=nftables
```

**Подробный разбор результата:**
1. Временное добавление порта `8080/tcp` без флага `--permanent` применилось только в текущей сессии (`runtime`), после чего порт был удалён командой `--remove-port=8080/tcp`.
2. Для сохранения правил между перезагрузками сервисы `ssh` и `samba` были добавлены с ключом **`--permanent`**, а команда **`sudo firewall-cmd --reload`** применила сохранённую конфигурацию к текущей рабочей сессии.
3. Проверка `sudo firewall-cmd --zone=public --list-all` после `--reload` подтвердила, что все настройки (`services: dhcpv6-client ssh samba`, интерфейс `eth0`) сохранились.
4. Строка `FirewallBackend=nftables` в файле `/etc/firewalld/firewalld.conf` подтвердила, что в качестве низкоуровневого движка фильтрации пакетов используется **`nftables`**.
