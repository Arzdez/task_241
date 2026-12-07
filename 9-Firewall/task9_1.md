# Практическая работа №9: Настройка межсетевого экрана `iptables` и сохранение правил

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Установка `iptables` и просмотр исходных правил и политик
После установки пакета `iptables` (`sudo apt-get install -y iptables`) выполнена проверка исходного состояния таблиц с помощью команды `sudo iptables -L -v -n`. Изначально все цепочки (`INPUT`, `FORWARD`, `OUTPUT`) не содержали правил и имели политику по умолчанию **`ACCEPT`** (разрешать весь трафик).

```text
[student@student-22 ~]$ sudo apt-get update && sudo apt-get install -y iptables && sudo iptables -L -v -n
...
1: libnfnetlink-1:1.0.2-alt1            ############################# [ 17%]
2: libnetfilter_conntrack-1:1.1.1-alt1  ############################# [ 33%]
3: libpcap0.8-2:1.10.5-alt1             ############################# [ 50%]
4: libiptables-1.8.13-alt1              ############################# [ 67%]
5: iptables-1.8.13-alt1                 ############################# [ 83%]
Cleaning up / removing...
6: libiptables-1.8.10-alt1              ############################# [100%]
Done.
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
```

---

## 2. Настройка базовых правил фильтрации и проверка SSH
Перед изменением политик по умолчанию были добавлены разрешающие правила (чтобы не разорвать активную SSH-сессию):
1. **Разрешение локального петлевого интерфейса (`loopback`):**
   `sudo iptables -A INPUT -i lo -j ACCEPT`
2. **Разрешение уже установленных и связанных соединений (`ESTABLISHED,RELATED`):**
   `sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT`
3. **Разрешение входящего SSH-трафика:**
   `sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT`
   *(Примечание: протокол SSH использует транспортный протокол **TCP**).*
4. **Разрешение входящих ICMP-запросов (`echo-request` / ping):**
   `sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT`
5. **Запрет всех остальных новых входящих и транзитных соединений (политики по умолчанию):**
   `sudo iptables -P INPUT DROP` и `sudo iptables -P FORWARD DROP` (при `sudo iptables -P OUTPUT ACCEPT`).

```text
[student@student-22 ~]$ sudo iptables -F && sudo iptables -A INPUT -i lo -j ACCEPT && sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT && sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT && sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT && sudo iptables -P INPUT DROP && sudo iptables -P FORWARD DROP && sudo iptables -P OUTPUT ACCEPT && sudo iptables -L -v -n --line-numbers
Chain INPUT (policy DROP 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2        2   176 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy DROP 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination
```

### Проверка подключения по SSH из второй консоли при включённом `INPUT DROP`:
```text
PS C:\Users\PC> ssh lab-vm "whoami && hostname"
student22@ternar.io's password:
student
student-22
```

---

## 3. Временное разрешение дополнительного TCP-порта (`8080`) и его удаление
Для демонстрации динамического управления правилами был временно открыт входящий TCP-порт `8080` (`-A INPUT -p tcp --dport 8080 -j ACCEPT`), проверено его появление под номером `5`, после чего правило удалено командой `sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT`:

```text
[student@student-22 ~]$ sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT && sudo iptables -L INPUT -n --line-numbers && sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT && sudo iptables -L INPUT -n --line-numbers
Chain INPUT (policy DROP)
num  target     prot opt source               destination
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0
2    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4    ACCEPT     icmp --  0.0.0.0/0            0.0.0.0/0            icmptype 8
5    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:8080
Chain INPUT (policy DROP)
num  target     prot opt source               destination
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0
2    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4    ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
```

---

## 4. Сохранение правил `iptables` и проверка после перезагрузки
* **Сохраняются ли правила автоматически после перезагрузки?**
  **Нет.** Утилита `iptables` записывает правила напрямую в оперативную память ядра Linux (подсистему `netfilter`), поэтому без явного сохранения в конфигурационный файл после перезагрузки или выключения питания все правила сбрасываются.
* **Способ сохранения в используемой системе (ALT Linux):**
  Текущий набор правил выгружается в файл **`/etc/sysconfig/iptables`** с помощью команды `sudo iptables-save | sudo tee /etc/sysconfig/iptables`, а за их автоматическую загрузку при старте ОС отвечает системный юнит **`iptables.service`** (`sudo systemctl enable iptables`).

```text
[student@student-22 ~]\$ sudo mkdir -p /etc/sysconfig && sudo iptables-save | sudo tee /etc/sysconfig/iptables && sudo systemctl enable iptables && sudo reboot
...
[student@student-22 ~]\$ sudo iptables -L -v -n
Chain INPUT (policy DROP 36 packets, 1152 bytes)
 pkts bytes target     prot opt in     out     source               destination
    0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
   24  1840 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy DROP 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 22 packets, 2192 bytes)
 pkts bytes target     prot opt in     out     source               destination
```
