# Открываем iptables

## 1. Установка `iptables`

Использованная команда установки в ALT Linux:

```bash
sudo apt-get install -y iptables
```

## 2. Исходные правила и политики цепочек

Использованная команда (вывод до внесения изменений):

```bash
sudo iptables -L -v -n
```

Полученный результат:

```text
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
```

Краткое пояснение результата: изначально все три стандартные цепочки (`INPUT`, `FORWARD`, `OUTPUT`) не содержат правил, а их политика по умолчанию установлена в `ACCEPT` (весь трафик разрешён).

## 3–4. Настройка правил фильтрации трафика

Перед переводом политики `INPUT` в режим блокировки (`DROP`) обеспечена активная SSH-сессия и сначала добавлены разрешающие правила, чтобы не потерять доступ к серверу:

```bash
# 1. Разрешить весь локальный loopback-трафик (интерфейс lo)
sudo iptables -A INPUT -i lo -j ACCEPT

# 2. Разрешить пакеты уже установленных и связанных соединений
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# 3. Разрешить новые входящие SSH-подключения (TCP-порт 22)
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# 4. Разрешить входящие ICMP echo-request (ping)
sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

# 5. Запретить все остальные новые входящие соединения политикой по умолчанию
sudo iptables -P INPUT DROP
```

## 5. Проверка SSH из второй консоли

После применения правил выполнена проверка установления нового SSH-соединения:

```bash
ssh -o BatchMode=yes student@127.0.0.1 "whoami"
```

Полученный результат:

```text
student
```

## 6. Какой транспортный протокол использует SSH — TCP или UDP?

Протокол SSH использует транспортный протокол **`TCP`** (по умолчанию **TCP-порт `22`**), поскольку для интерактивного терминала и передачи данных требуется гарантированная доставка пакетов, сохранение их порядка и контроль целостности потока.

## 7. Временное разрешение дополнительного TCP-порта, проверка и удаление правила

Временное открытие входящего TCP-порта `8080`, проверка списка правил с номерами строк (`--line-numbers`) и удаление правила:

```bash
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
sudo iptables -L INPUT -n --line-numbers
sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT
```

Полученный результат проверки списка правил с временным портом `8080`:

```text
Chain INPUT (policy DROP)
num  target     prot opt source               destination
1    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0
2    ACCEPT     all  --  0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
4    ACCEPT     icmp --  0.0.0.0/0            0.0.0.0/0            icmptype 8
5    ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:8080
```

После выполнения `sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT` правило №5 удалено. Итоговый список правил перед сохранением:

```text
Chain INPUT (policy DROP 1 packets, 32 bytes)
 pkts bytes target     prot opt in     out     source               destination
   43 10382 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
   29  2048 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 173 packets, 23538 bytes)
 pkts bytes target     prot opt in     out     source               destination
```

# Сохраняем

## 8. Сохраняются ли созданные правила после перезагрузки автоматически?

**Нет, автоматически правила `iptables` не сохраняются.** Команды `iptables` изменяют таблицы фильтрации пакетов только в оперативной памяти ядра Linux; при перезагрузке или выключении системы все несохранённые правила сбрасываются к стандартным пустым цепочкам `ACCEPT`.

## 9. Настройка сохранения правил для ALT Linux

В ALT Linux правила `iptables` сохраняются в файл **`/etc/sysconfig/iptables`** с помощью утилиты `iptables-save` (или `service iptables save`), а за их автоматическую загрузку при старте системы отвечает сервис **`iptables.service`**:

```bash
sudo iptables-save | sudo tee /etc/sysconfig/iptables > /dev/null
sudo systemctl enable iptables
```

Вывод при включении автозапуска службы `iptables.service`:

```text
Synchronizing state of iptables.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable iptables
Created symlink '/etc/systemd/system/basic.target.wants/iptables.service' → '/etc/systemd/system/iptables.service'.
```

## 10. Перезагрузка VM и проверка сохранения конфигурации

После выполнения `sudo reboot` и повторного подключения по SSH (`ssh lab-vm`) выполнена проверка активных правил:

```bash
sudo iptables -L -v -n
```

Полученный результат:

```text
Chain INPUT (policy DROP 47 packets, 4608 bytes)
 pkts bytes target     prot opt in     out     source               destination
    0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
   75  7781 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
    1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 103 packets, 12261 bytes)
 pkts bytes target     prot opt in     out     source               destination
```

Краткое пояснение результата: после перезагрузки политика `INPUT (policy DROP)` и все настроенные разрешающие правила полностью восстановились автоматически.

## Критерий приёмки

- **Исходный список правил и политик `iptables`:** приведён в пункте 2.
- **Итоговый список правил:** приведён в пунктах 7 и 10.
- **Правило для loopback:** `sudo iptables -A INPUT -i lo -j ACCEPT` (пункт 3–4).
- **Правило для `ESTABLISHED,RELATED`:** `sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT` (пункт 3–4).
- **Правило разрешения SSH:** `sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT` (пункт 3–4).
- **Правило разрешения ICMP echo-request:** `sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT` (пункт 3–4).
- **Политика, запрещающая остальные новые входящие соединения:** `sudo iptables -P INPUT DROP` (пункт 3–4).
- **Пример временного разрешения дополнительного TCP-порта и его последующего удаления:** приведён для порта `8080/tcp` (`-A INPUT ... --dport 8080` и `-D INPUT ... --dport 8080`, пункт 7).
- **Способ сохранения правил:** сохранение через `iptables-save` в `/etc/sysconfig/iptables` и включение автозапуска службы `sudo systemctl enable iptables` (пункт 9).
- **Вывод после перезагрузки, подтверждающий сохранение конфигурации:** приведён вывод `sudo iptables -L -v -n` после `sudo reboot` (пункт 10).
