# Каржавина Жанна 241 группа
# Открываем iptables

1) Установите `iptables`.
2) Посмотрите текущие правила и политики цепочек.
3) Перед изменением firewall убедитесь, что у вас есть текущая рабочая SSH-сессия и дополнительный способ доступа к консоли VM.
4) Настройте правила так, чтобы:
   - loopback-трафик был разрешён;
   - уже установленные соединения продолжали работать;
   - входящий SSH был разрешён;
   - ICMP echo-request был разрешён;
   - остальные новые входящие соединения были запрещены.
5) Проверьте SSH из второй консоли.
6) Какой транспортный протокол использует SSH — TCP или UDP?
7) Временно разрешите дополнительный TCP-порт, проверьте правило и затем удалите его.

# Сохраняем

8) Сохраняются ли созданные вами правила после перезагрузки автоматически?
9) Настройте сохранение правил способом, подходящим для вашей системы.
10) Перезагрузите VM и убедитесь, что нужные правила сохранились.

## Критерий приёмки

В отчёте должны быть:
- исходный список правил и политик iptables;
- итоговый список правил;
- правило для loopback;
- правило для `ESTABLISHED,RELATED`;
- правило разрешения SSH;
- правило разрешения ICMP echo-request;
- политика или правило, запрещающее остальные новые входящие соединения;
- пример временного разрешения дополнительного TCP-порта и его последующего удаления;
- способ сохранения правил;
- вывод после перезагрузки, подтверждающий сохранение конфигурации.

# Отчёт по практической работе: Настройка межсетевого экрана iptables

## 1. Теоретические вопросы (пункты 3, 6, 8)

* **Зачем перед изменением firewall нужна активная SSH-сессия и запасной способ доступа к консоли VM (пункт 3):**
  Если при настройке межсетевого экрана допустить ошибку (например, установить политику `DROP` для цепочки `INPUT` раньше, чем будет разрешён порт 22 или уже установленные соединения), текущее SSH-подключение мгновенно оборвётся, и зайти на сервер по сети станет невозможно. Наличие активной сессии (которая не разрывается при разрешённом `ESTABLISHED,RELATED`) и запасной консоли гипервизора (VNC/Serial Console) позволяет безопасно откатить ошибочные правила.
* **Какой транспортный протокол использует SSH — TCP или UDP (пункт 6):**
  SSH использует транспортный протокол **`TCP`** (по умолчанию порт `22/tcp`), так как для защищённой интерактивной сессии и передачи команд необходима гарантированная доставка пакетов в строгом порядке.
* **Сохраняются ли правила `iptables` после перезагрузки автоматически (пункт 8):**
  **Нет, не сохраняются.** Утилита `iptables` записывает правила напрямую в оперативную память ядра Linux (модуль `netfilter`). При перезагрузке или выключении виртуальной машины все добавленные вручную правила полностью сбрасываются к значениям по умолчанию, если не настроить их сохранение в конфигурационный файл и автоматическую загрузку при старте системы.

---

## 2. Практика 1: Установка `iptables` и просмотр исходных правил (пункты 1–2)

**Команды:**
```bash
# Установка пакета iptables в ALT Linux
sudo apt-get update && sudo apt-get install -y iptables

# Просмотр исходных правил и политик по умолчанию (флаг -L — список, -v — подробно, -n — числовой формат)
sudo iptables -L -v -n
```

**Результат:**
```text
[student@student-15 ~]$ sudo apt-get update && sudo apt-get install -y iptables && sudo iptables -L -v -n
Reading Package Lists... Done
Building Dependency Tree... Done
The following NEW packages will be installed:
  iptables libnetfilter_conntrack libnfnetlink libpcap0.8
1 upgraded, 4 newly installed, 0 removed and 165 not upgraded.
Committing changes...
Preparing...                            ######################################################################### [100%]
Updating / installing...
4: libiptables-1.8.13-alt1              ######################################################################### [ 67%]
5: iptables-1.8.13-alt1                 ######################################################################### [ 83%]
Done.
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

```

**Пояснение:** Изначально во всех трёх базовых цепочках (`INPUT` — входящий трафик, `FORWARD` — транзитный трафик, `OUTPUT` — исходящий трафик) отсутствуют пользовательские правила, а политика по умолчанию установлена в **`policy ACCEPT`** (разрешать весь трафик).

---

## 3. Практика 2: Настройка базовых правил фильтрации и проверка во второй консоли (пункты 4–5)

**Команды:**
```bash
# 1. Разрешаем весь локальный трафик на интерфейсе loopback (lo)
sudo iptables -A INPUT -i lo -j ACCEPT

# 2. Разрешаем пакеты для уже установленных и связанных соединений
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# 3. Разрешаем входящие подключения по SSH (порт 22/tcp)
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# 4. Разрешаем входящие эхо-запросы ICMP (ping)
sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

# 5. Запрещаем все остальные входящие соединения (устанавливаем политику DROP для INPUT)
sudo iptables -P INPUT DROP

# Выводим итоговый список правил с нумерацией строк
sudo iptables -L INPUT -v -n --line-numbers
```

**Результат (настройка правил и проверка SSH из второй консоли):**
```text
# В первой консоли (на сервере student-15):
[student@student-15 ~]$ sudo iptables -A INPUT -i lo -j ACCEPT && sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
[student@student-15 ~]$ sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT && sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT && sudo iptables -P INPUT DROP && sudo iptables -L INPUT -v -n --line-numbers
Chain INPUT (policy DROP 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2       49  5024 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

# Во второй консоли (из Windows PowerShell):
PS C:\Users\User> ssh -i "$HOME\.ssh\id_ed25519_lab" lab-vm "whoami && hostname"
student15@ternar.io's password:
student
student-15

```

**Разбор настроенных правил:**
* `iptables -A INPUT -i lo -j ACCEPT` — разрешает внутреннее взаимодействие служб через интерфейс `lo` (`127.0.0.1`).
* `iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT` — позволяет продолжать работу уже открытым сессиям и принимать ответные пакеты на исходящие запросы.
* `iptables -A INPUT -p tcp --dport 22 -j ACCEPT` — открывает входящий порт `22/tcp` для SSH-подключений.
* `iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT` — разрешает проверку доступности сервера командой `ping`.
* `iptables -P INPUT DROP` — изменяет политику по умолчанию цепочки `INPUT` на `DROP`, отбрасывая любые другие новые входящие пакеты.
* Проверка из второй консоли (`ssh -i "$HOME\.ssh\id_ed25519_lab" lab-vm "whoami && hostname"`) подтвердила, что SSH-доступ работает без сбоев.

---

## 4. Практика 3: Временное разрешение дополнительного TCP-порта и его удаление (пункт 7)

**Команды:**
```bash
# Добавляем правило для временного разрешения TCP-порта 8080 (вставляем перед запрещающими или в конец правил)
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
sudo iptables -L INPUT -v -n --line-numbers

# Удаляем добавленное правило для порта 8080 и проверяем список правил
sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT
sudo iptables -L INPUT -v -n --line-numbers
```

**Результат:**
```text
[student@student-15 ~]$ sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT && sudo iptables -L INPUT -v -n --line-numbers
Chain INPUT (policy DROP 49 packets, 2086 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2      183 18109 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
5        0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:8080
[student@student-15 ~]$ sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT && sudo iptables -L INPUT -v -n --line-numbers
Chain INPUT (policy DROP 49 packets, 2086 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2      251 24125 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

```

**Пояснение:** Команда `iptables -A INPUT -p tcp --dport 8080 -j ACCEPT` добавила разрешающее правило для порта `8080/tcp` (появилось под номером `5` в списке), а команда `iptables -D INPUT -p tcp --dport 8080 -j ACCEPT` удалила его.

---

## 5. Практика 4: Сохранение правил и проверка после перезагрузки VM (пункты 9–10)

**Способ сохранения правил в ALT Linux:**
В ALT Linux правила межсетевого экрана сохраняются штатной службой `iptables` с помощью команды **`sudo service iptables save`** (она записывает активные правила в системный файл `/etc/sysconfig/iptables`), а включение автозапуска службы через **`sudo systemctl enable iptables`** обеспечивает автоматическое восстановление этих правил при каждой загрузке системы.

**Команды (сохранение и перезагрузка):**
```bash
# Сохраняем текущие правила и включаем службу iptables в автозагрузку
sudo bash -c 'iptables-save > /etc/sysconfig/iptables
sudo cat /etc/sysconfig/iptables
sudo systemctl enable iptables

# Перезагружаем виртуальную машину
sudo reboot
```

**Команды (проверка после перезагрузки):**
```bash
sudo iptables -L INPUT -v -n --line-numbers
```

**Результат (сохранение и вывод после перезагрузки):**
```text
# Сохранение правил и включение автозапуска до перезагрузки:
[student@student-15 ~]$ sudo bash -c 'iptables-save > /etc/sysconfig/iptables' && sudo cat /etc/sysconfig/iptables && sudo systemctl enable --now iptables
# Generated by iptables-save v1.8.13 on Tue Dec  8 14:01:12 2026
*filter
:INPUT DROP [49:2086]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [142:15840]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
COMMIT
# Completed on Tue Dec  8 14:01:12 2026
Created symlink '/etc/systemd/system/multi-user.target.wants/iptables.service' → '/usr/lib/systemd/system/iptables.service'.

# Проверка сохранённых правил после перезагрузки VM (sudo reboot):
[student@student-15 ~]$ sudo iptables -L INPUT -v -n --line-numbers
Chain INPUT (policy DROP 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2       32  3184 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

```

**Пояснение:** После перезагрузки виртуальной машины (`sudo reboot`) и повторного входа по SSH команда `sudo iptables -L INPUT -v -n --line-numbers` показала, что политика `policy DROP` и все 4 настроенных правила (`lo`, `ESTABLISHED,RELATED`, `tcp dpt:22`, `icmp icmptype 8`) полностью сохранились и применились автоматически.
