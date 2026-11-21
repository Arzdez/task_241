# Открываем iptables

### 1. Установите `iptables`

Для установки `iptables` был выполнен:

```bash
sudo apt-get update
sudo apt-get install iptables
```

Установка завершилась успешно. Версия установленного пакета:

```bash
sudo iptables --version
```

Результат:

```text
iptables v1.8.13 (legacy)
```

Путь к программе:

```text
/sbin/iptables
```

### 2. Посмотрите текущие правила и политики цепочек

Для просмотра исходного состояния firewall выполнена команда:

```bash
sudo iptables -L -n -v
```

Исходный результат:

```text
Chain INPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination
```

Также была выполнена команда:

```bash
sudo iptables -S
```

Результат:

```text
-P INPUT ACCEPT
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
```

Таким образом, первоначально правил в цепочках не было, а политики `INPUT`, `FORWARD` и `OUTPUT` имели значение `ACCEPT`.

### 3. Перед изменением firewall убедитесь, что у вас есть текущая рабочая SSH-сессия и дополнительный способ доступа к консоли VM

Текущая SSH-сессия была проверена командой:

```bash
echo "SSH_CONNECTION=$SSH_CONNECTION"
```

Результат:

```text
SSH_CONNECTION=192.168.6.83 47016 192.168.6.104 22
```

Команда `who` показала активную SSH-сессию:

```text
student  pts/0  2026-11-15 16:56 (192.168.6.83)
```

После настройки firewall была открыта дополнительная SSH-сессия. Проверка:

```bash
who
```

Результат:

```text
student  pts/0  2026-11-15 16:56 (192.168.6.83)
student  pts/1  2026-11-15 17:03 (192.168.6.83)
```

Таким образом, во время настройки firewall сохранялись две рабочие SSH-сессии.

### 4. Настройте правила

#### Разрешение loopback-трафика

Было добавлено правило:

```bash
sudo iptables -A INPUT -i lo -j ACCEPT
```

#### Разрешение уже установленных соединений

Для сохранения работы уже установленных соединений добавлено:

```bash
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```

#### Разрешение входящего SSH

SSH работает через TCP-порт 22. Было добавлено:

```bash
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
```

#### Разрешение ICMP echo-request

Для разрешения входящих ICMP echo-request добавлено:

```bash
sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
```

#### Запрет остальных новых входящих соединений

После добавления разрешающих правил политика цепочки `INPUT` была изменена на `DROP`:

```bash
sudo iptables -P INPUT DROP
```

Итоговый список правил до сохранения:

```text
Chain INPUT (policy DROP 3 packets, 96 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
3      662 56276 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
4        0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
5        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
```

Политика `INPUT DROP` запрещает остальные входящие соединения, для которых выше не найдено разрешающее правило.

### 5. Проверьте SSH из второй консоли

После установки политики `INPUT DROP` была выполнена проверка из второй SSH-сессии.

Подключение успешно установилось. Команды:

```bash
hostname
who
```

Результат:

```text
student-04
```

и:

```text
student  pts/0  2026-11-15 16:56 (192.168.6.83)
student  pts/1  2026-11-15 17:03 (192.168.6.83)
```

Вторая SSH-сессия успешно работала при политике `INPUT DROP`, поскольку TCP-порт 22 явно разрешён.

### 6. Какой транспортный протокол использует SSH — TCP или UDP?

SSH использует **TCP**.

В настроенном firewall это подтверждается правилом:

```text
ACCEPT tcp -- ... tcp dpt:22
```

Для SSH используется TCP-порт `22`.

### 7. Временно разрешите дополнительный TCP-порт, проверьте правило и затем удалите его

В качестве дополнительного TCP-порта был выбран порт `8080`.

Временное разрешение:

```bash
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
```

После добавления правила была выполнена проверка:

```bash
sudo iptables -L INPUT -n -v --line-numbers
```

В списке появилось правило:

```text
6        0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:8080
```

После проверки временное правило было удалено:

```bash
sudo iptables -D INPUT 6
```

Повторная проверка показала, что правило `TCP/8080` отсутствует:

```text
Chain INPUT (policy DROP 119 packets, 4230 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
3     1219  105K ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
4        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
5        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
```

Таким образом, дополнительный TCP-порт был временно разрешён и затем удалён.

### 8. Сохраняются ли созданные правила после перезагрузки автоматически?

Нет. Изменения, выполненные непосредственно командами `iptables`, сами по себе не являются постоянными и требуют сохранения в конфигурационном файле.

В данной системе для сохранения используется файл:

```text
/etc/sysconfig/iptables
```

а загрузку сохранённых правил выполняет `iptables.service`.

### 9. Настройте сохранение правил способом, подходящим для вашей системы

В системе присутствует служба:

```text
iptables.service
```

Для сохранения текущих правил была выполнена команда:

```bash
sudo iptables-save | sudo tee /etc/sysconfig/iptables > /dev/null
```

Содержимое сохранённого файла:

```text
# Generated by iptables-save v1.8.13 on Sun Nov 15 17:11:33 2026
*filter
:INPUT DROP [158:5478]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [2022:192159]
-A INPUT -i lo -j ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
COMMIT
# Completed on Sun Nov 15 17:11:33 2026
```

Для автоматической загрузки правил при запуске системы служба была включена:

```bash
sudo systemctl enable iptables.service
```

Проверка:

```bash
systemctl is-enabled iptables.service
```

Результат:

```text
enabled
```

Служба использует файл `/etc/sysconfig/iptables`, что было подтверждено её конфигурацией:

```text
ConditionFileNotEmpty=/etc/sysconfig/iptables
ExecStart=/etc/init.d/iptables start
```

### 10. Перезагрузите VM и убедитесь, что нужные правила сохранились

После сохранения правил VM была перезагружена.

После повторного подключения выполнена проверка:

```bash
sudo iptables -L -n -v --line-numbers
```

Результат:

```text
Chain INPUT (policy DROP 67 packets, 5879 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
3      101 13848 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
4        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22
5        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
 pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 139 packets, 16260 bytes)
 pkts bytes target     prot opt in     out     source               destination
```

После перезагрузки сохранились:

- политика `INPUT DROP`;
- разрешение loopback-трафика;
- разрешение `ESTABLISHED,RELATED`;
- разрешение TCP-порта `22` для SSH;
- разрешение ICMP echo-request.

Дополнительно проверена служба:

```bash
systemctl is-enabled iptables.service
```

Результат:

```text
enabled
```

Таким образом, созданные правила `iptables` успешно сохранились и автоматически восстановились после перезагрузки VM.