# Открываем iptables

**Выполнил:** Глушков Ярослав Алексеевич.

## Задание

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

### Сохраняем

8) Сохраняются ли созданные вами правила после перезагрузки автоматически?
9) Настройте сохранение правил способом, подходящим для вашей системы.
10) Перезагрузите VM и убедитесь, что нужные правила сохранились.

## Критерии приёмки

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

## Выполнение задания

### 1. Установка iptables

На ALT Regular установил пакет `iptables` через `apt-get`. До установки проверка версии возвращала `sudo: iptables: command not found`. Ниже фрагмент успешной установки и проверка версии.

~~~text
[student@student-12 ~]$ sudo apt-get install iptables
Do you want to continue? [Y/n] y
5: iptables-1.8.13-alt1                 ######################################################################### [ 83%]
Done.
[student@student-12 ~]$ sudo iptables --version
iptables v1.8.13 (legacy)
~~~

### 2. Исходные правила и политики цепочек

Проверил таблицу IPv4 `filter` командами `sudo iptables -S` и `sudo iptables -L -n -v --line-numbers`. Политика всех трёх цепочек была `ACCEPT`. Добавленных правил не было.

~~~text
[student@student-12 ~]$ sudo iptables -L -n -v --line-numbers
Chain INPUT (policy ACCEPT 18 packets, 1072 bytes)
num   pkts bytes target     prot opt in     out     source               destination

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination

Chain OUTPUT (policy ACCEPT 8 packets, 852 bytes)
num   pkts bytes target     prot opt in     out     source               destination
~~~

### 3. Проверка доступа перед настройкой

Проверил, что текущее подключение использует порт `22` на VM. Оставил первый сеанс открытым и подключился из второго окна PowerShell. Команда `who` показала оба сеанса.

~~~text
[student@student-12 ~]$ printf 'Порт SSH на сервере: %s\n' "${SSH_CONNECTION##* }"
Порт SSH на сервере: 22
[student@student-12 ~]$ who
student  pts/0        2026-12-06 16:14 (192.168.6.83)
student  pts/1        2026-12-06 16:14 (192.168.6.83)
~~~

Доступ к отдельной консоли VM не проверялся. Перед изменением политики `INPUT` предусмотрел таймер автоматического возврата к `ACCEPT`.

### 4. Настройка правил входящего трафика

Добавил правила для интерфейса `lo`, установленных и связанных соединений, новых подключений к SSH на `22/tcp` и входящего ICMP echo-request (тип `8`).

~~~text
[student@student-12 ~]$ sudo iptables -A INPUT -i lo -j ACCEPT &&
> sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT &&
> sudo iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT &&
> sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT &&
> sudo iptables -S INPUT
-P INPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
[student@student-12 ~]$ command -v systemd-run
/usr/bin/systemd-run
~~~

Для переключения политики `INPUT` на `DROP` использовал блок с таймером возврата к `ACCEPT` через 10 минут. Политика `DROP` отбрасывает пакеты, которые не попали ни под одно разрешающее правило. Результат перехода на `DROP` виден в пункте 5.

~~~bash
iptables_path=$(sudo sh -c 'command -v iptables') &&
sudo systemd-run --unit=firewall-task1-rollback --on-active=10min "$iptables_path" -P INPUT ACCEPT &&
systemctl is-active firewall-task1-rollback.timer &&
sudo iptables -P INPUT DROP &&
sudo iptables -S INPUT
~~~

### 5. Проверка нового SSH-подключения

После включения `DROP` открыл новое окно PowerShell и подключился по SSH. Строка `pts/2` показывает новый сеанс. Счётчик правила для новых подключений на порт `22` показал один пакет.

~~~powershell
ssh -i "$env:userprofile\.ssh\id_ed25519_task3" -o identitiesonly=yes student-12
~~~

~~~text
[student@student-12 ~]$ who
student  pts/0        2026-12-06 16:14 (192.168.6.83)
student  pts/1        2026-12-06 16:14 (192.168.6.83)
student  pts/2        2026-12-06 16:17 (192.168.6.83)
[student@student-12 ~]$ sudo iptables -L INPUT -n -v --line-numbers
Chain INPUT (policy DROP 9 packets, 288 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0
2      103  9793 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22 ctstate NEW
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
~~~

После успешного входа остановил таймер и проверил, что действует политика `DROP`.

~~~text
[student@student-12 ~]$ sudo systemctl stop firewall-task1-rollback.timer
[student@student-12 ~]$ sudo iptables -S INPUT
-P INPUT DROP
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
~~~

### 6. Транспортный протокол SSH

SSH использует **TCP**. В выводе команды `sudo iptables -L INPUT -n -v --line-numbers` из пункта 5 правило для нового подключения содержит `tcp dpt:22 ctstate NEW`.

### 7. Временное разрешение дополнительного TCP-порта

Добавил правило для TCP-порта `8080`, вывел список, удалил правило и повторил проверку.

~~~bash
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT &&
{
  sudo iptables -S INPUT
  sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT
} &&
sudo iptables -S INPUT
~~~

В первом списке есть строка для `8080`. Во втором списке остались политика `DROP` и четыре основных правила.

~~~text
-P INPUT DROP
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
-A INPUT -p tcp -m tcp --dport 8080 -j ACCEPT
-P INPUT DROP
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
~~~

### 8. Сохранение правил при перезагрузке

Правила, добавленные командой `iptables`, хранятся в ядре до перезагрузки. Чтобы восстановить их после загрузки, нужно записать их в файл и настроить запуск службы, которая этот файл читает. В ALT Regular для этого предусмотрена `iptables.service`. До настройки её автозагрузка была выключена.

~~~text
[student@student-12 ~]$ systemctl is-enabled iptables.service
disabled
[student@student-12 ~]$ sudo ls -l /etc/sysconfig/iptables
-rw------- 1 root root 106 Jul 22 05:00 /etc/sysconfig/iptables
[student@student-12 ~]$ systemctl cat iptables.service
# /usr/lib/systemd/system/iptables.service
[Unit]
Description=IPv4 firewall with iptables
After=syslog.target
ConditionFileNotEmpty=/etc/sysconfig/iptables

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/etc/init.d/iptables start
ExecStop=/etc/init.d/iptables stop
Environment=BOOTUP=serial
Environment=CONSOLETYPE=serial
StandardOutput=syslog
StandardError=syslog

[Install]
WantedBy=basic.target
~~~

### 9. Сохранение правил и включение автозагрузки

Сделал резервную копию `/etc/sysconfig/iptables`, затем сохранил действующие правила командой `/etc/init.d/iptables save`.

~~~bash
sudo cp -a --backup=numbered /etc/sysconfig/iptables /etc/sysconfig/iptables.task1.bak &&
sudo /etc/init.d/iptables save &&
sudo cat /etc/sysconfig/iptables
~~~

Фрагмент сохранённого файла с правилами.

~~~text
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
COMMIT
~~~

Проверил сохранённый файл через `iptables-restore --test`. Служба включилась в автозагрузку после успешной проверки. Записал время текущей загрузки для сравнения после перезапуска.

~~~text
[student@student-12 ~]$ sudo iptables-restore --test /etc/sysconfig/iptables && sudo systemctl enable iptables.service && systemctl is-enabled iptables.service && uptime -s
Synchronizing state of iptables.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable iptables
Created symlink '/etc/systemd/system/basic.target.wants/iptables.service' → '/usr/lib/systemd/system/iptables.service'.
enabled
2026-12-06 11:03:05
~~~

### 10. Перезагрузка и проверка правил

Перезагрузил VM командой `sudo reboot`. Первая попытка SSH-подключения после отключения вернула `Connection refused`. Повторное подключение прошло. Время загрузки изменилось с `11:03:05` на `16:22:54`, служба активна. Политика `INPUT DROP` и четыре разрешающих правила восстановились после перезагрузки.

~~~text
[student@student-12 ~]$ uptime -s
2026-12-06 16:22:54
[student@student-12 ~]$ systemctl is-active iptables.service
active
[student@student-12 ~]$ sudo iptables -S
-P INPUT DROP
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
~~~
