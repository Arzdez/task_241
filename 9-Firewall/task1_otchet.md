# Рассохацкий Вадим 241 группа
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

---
# Отчёт по практической работе: открываем iptables

## 1. Установка iptables

Сначала проверяем, что пакета в системе нет, и смотрим версию дистрибутива:

```bash
head -3 /etc/os-release
ls -l /sbin/iptables /usr/sbin/iptables
rpm -q iptables
systemctl list-unit-files | grep -iE 'iptables|nftables|firewalld'
```

```text
[student@student-25 ~]$ head -3 /etc/os-release
NAME="ALT Linux"
VERSION="20250612"
ID=altlinux
[student@student-25 ~]$ ls -l /sbin/iptables /usr/sbin/iptables
ls: невозможно получить доступ к '/sbin/iptables': Нет такого файла или каталога
ls: невозможно получить доступ к '/usr/sbin/iptables': Нет такого файла или каталога
[student@student-25 ~]$ rpm -q iptables
пакет iptables не установлен
[student@student-25 ~]$ systemctl list-unit-files | grep -iE 'iptables|nftables|firewalld'
```

Устанавливаем:

```bash
sudo apt-get update
sudo apt-get install -y iptables
```

```text
[student@student-25 ~]$ sudo apt-get update
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64 release [4225B]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64-i586 release [1680B]
Получено: 3 http://ftp.altlinux.org Sisyphus/noarch release [2846B]
Получено 8751B за 0s (33,2kB/s).
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic pkglist [31,6MB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic release [147B]                           
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64-i586/classic pkglist [19,6MB]                    
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64-i586/classic release [152B]                      
Получено: 5 http://ftp.altlinux.org Sisyphus/noarch/classic pkglist [9431kB]                         
Получено: 6 http://ftp.altlinux.org Sisyphus/noarch/classic release [147B]                           
Получено 60,6MB за 30s (1990kB/s).                                                                   
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
[student@student-25 ~]$ sudo apt-get install -y iptables
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
Следующие дополнительные пакеты будут установлены:
  libiptables  libnetfilter_conntrack  libnfnetlink  libpcap0.8
Следующие пакеты будут ОБНОВЛЕНЫ:
  libiptables
Следующие НОВЫЕ пакеты будут установлены:
  iptables  libnetfilter_conntrack  libnfnetlink  libpcap0.8
1 будет обновлено, 4 новых установлено, 0 пакетов будет удалено и 174 не будет обновлено.
Необходимо получить 550kB архивов.
После распаковки потребуется дополнительно 2491kB дискового пространства.
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic libiptables 1.8.13-alt1:sisyphus+426346.100.2.3@1784774339 [51,1kB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic libnfnetlink 1:1.0.2-alt1:sisyphus+408636.100.2.1@1773854928 [16,4kB]
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64/classic libnetfilter_conntrack 1:1.1.1-alt1:sisyphus+407745.100.1.1@1770665579 [42,8kB]
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64/classic libpcap0.8 2:1.10.5-alt1:sisyphus+373333.200.2.1@1738835147 [167kB]
Получено: 5 http://ftp.altlinux.org Sisyphus/x86_64/classic iptables 1.8.13-alt1:sisyphus+426346.100.2.3@1784774339 [272kB]
Получено 550kB за 0s (1812kB/s).
Совершаем изменения...
Подготовка...                           ####################################################### [100%]
Обновление / установка...
1: libnfnetlink-1:1.0.2-alt1            ####################################################### [ 17%]
2: libnetfilter_conntrack-1:1.1.1-alt1  ####################################################### [ 33%]
3: libpcap0.8-2:1.10.5-alt1             ####################################################### [ 50%]
4: libiptables-1.8.13-alt1              ####################################################### [ 67%]
5: iptables-1.8.13-alt1                 ####################################################### [ 83%]
Очистка / удаление... 
6: libiptables-1.8.10-alt1              ####################################################### [100%]
Завершено.
```

Проверяем результат:

```bash
rpm -q iptables
ls -l /sbin/iptables /usr/sbin/iptables
systemctl list-unit-files | grep -i iptables
```

```text
[student@student-25 ~]$ rpm -q iptables
iptables-1.8.13-alt1.x86_64
[student@student-25 ~]$ ls -l /sbin/iptables /usr/sbin/iptables
lrwxrwxrwx 1 root root 20 июл 22 05:00 /sbin/iptables -> xtables-legacy-multi
lrwxrwxrwx 1 root root 20 июл 22 05:00 /usr/sbin/iptables -> xtables-legacy-multi
[student@student-25 ~]$ systemctl list-unit-files | grep -i iptables
iptables.service                             disabled        disabled
```

Бинарник `iptables` лежит в `/sbin` и для обычного пользователя может быть вне `PATH`, поэтому команды запускаются через `sudo`. В пакете также есть служба `iptables.service`, она понадобится для сохранения правил.

## 2. Текущие правила и политики (до изменений)

```bash
sudo iptables --version
sudo iptables -S
sudo iptables -L -n -v --line-numbers
```

```text
[student@student-25 ~]$ sudo iptables --version
iptables v1.8.13 (legacy)
[student@student-25 ~]$ sudo iptables -S
-P INPUT ACCEPT
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
[student@student-25 ~]$ sudo iptables -L -n -v --line-numbers
Chain INPUT (policy ACCEPT 86 packets, 7436 bytes)
num   pkts bytes target     prot opt in     out     source               destination         

Chain FORWARD (policy ACCEPT 0 packets, 0 bytes)
num   pkts bytes target     prot opt in     out     source               destination         

Chain OUTPUT (policy ACCEPT 86 packets, 7904 bytes)
num   pkts bytes target     prot opt in     out     source               destination  
```

Это исходное состояние firewall: по умолчанию в чистой системе политики цепочек `ACCEPT` и правил нет, то есть пропускается весь трафик.

## 3. Подготовка перед изменением firewall

Любая ошибка в правилах может закрыть доступ к серверу, поэтому сначала выясняем, на каком порту слушает SSH, и убеждаемся, что открыта запасная сессия.

```bash
sudo ss -tlnp | grep sshd
who
```

```text
[student@student-25 ~]$ sudo ss -tlnp | grep sshd
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=11774,fd=3))          
LISTEN 0      128             [::]:22           [::]:*    users:(("sshd",pid=11774,fd=4))          
[student@student-25 ~]$ who
student  pts/0        2026-12-05 10:20 (192.168.6.83)
```

Запасной способ доступа: вторая ssh-сессия в отдельном окне Terminal на Mac (подключение `ssh lab25`, псевдоним настроен в `~/.ssh/config` на моём компьютере; вместо него можно использовать полную команду `ssh -J student25@ternar.io:8053 student@192.168.6.125`). Консоль виртуальной машины у меня недоступна, так как гипервизор на учебном сервере мне не открыт. Уже установленные соединения продолжат работать, даже если новые правила отрежут новые подключения, а ошибку в правилах можно исправить из запасной сессии.

## 4. Настройка правил

Сначала добавляем разрешающие правила. Политика пока остаётся `ACCEPT`, поэтому доступ не пропадёт:

```bash
sudo iptables -A INPUT -i lo -j ACCEPT
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
sudo iptables -S
```

```text
[student@student-25 ~]$ sudo iptables -A INPUT -i lo -j ACCEPT
[student@student-25 ~]$ sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
[student@student-25 ~]$ sudo iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
[student@student-25 ~]$ sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
[student@student-25 ~]$ sudo iptables -S
-P INPUT ACCEPT
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
```

И только после этого запрещаем всё остальное входящее, переводя политику цепочки `INPUT` в `DROP`:

```bash
sudo iptables -P INPUT DROP
sudo iptables -S
```

```text
[student@student-25 ~]$ sudo iptables -P INPUT DROP
[student@student-25 ~]$ sudo iptables -S
-P INPUT DROP
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
```

Что делает каждое правило:

| Правило | Назначение |
|---------|------------|
| `-A INPUT -i lo -j ACCEPT` | разрешает loopback-трафик |
| `-m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT` | пропускает пакеты уже установленных и связанных с ними соединений, в том числе открытые SSH-сессии |
| `-p tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT` | разрешает новые входящие SSH-подключения |
| `-p icmp --icmp-type echo-request -j ACCEPT` | разрешает входящий ping (в выводе `iptables -S` это `icmp-type 8`) |
| `-P INPUT DROP` | политика по умолчанию: всё остальное входящее отбрасывается |

В выводе `iptables -S` условие записано как `RELATED,ESTABLISHED`: порядок состояний iptables выводит сам, смысл тот же, что у `ESTABLISHED,RELATED`. Эти правила действуют только для IPv4. Адреса IPv6 фильтрует отдельная команда `ip6tables`, в задании она не требуется, поэтому IPv6-трафик остаётся без фильтрации. Кроме того, после смены политики `INPUT` на `DROP` снаружи перестали быть доступны остальные службы сервера (Samba на портах 139 и 445, DNS-сервер `bind`), потому что их порты не разрешены.

## 5. Проверка SSH из второй консоли

Во втором окне Terminal на Mac выполняем новое подключение. Оно идёт через правило с `ctstate NEW`:

```bash
ssh lab25
```

Затем в основной сессии проверяем сессии и счётчики правил:

```bash
who
sudo iptables -L INPUT -n -v --line-numbers
```

```text
[student@student-25 ~]$ who
student  pts/0        2026-12-05 10:20 (192.168.6.83)
student  pts/1        2026-12-05 10:27 (192.168.6.83)
[student@student-25 ~]$ sudo iptables -L INPUT -n -v --line-numbers
Chain INPUT (policy DROP 141 packets, 15037 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0           
2     1289  115K ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22 ctstate NEW
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
```

Подключение из второй консоли прошло при политике `DROP`: у правила `tcp dpt:22 ctstate NEW` счётчик равен 1 пакету (60 байт, это SYN нового соединения), значит, пропустило его именно это правило. Счётчик правила для `lo` равен нулю, потому что локальных соединений не было, а счётчик правила `icmptype 8` равен нулю, потому что на сервер никто не отправлял ping (с самого сервера ping идёт через `lo`, а с компьютера до внутреннего адреса сервера напрямую не добраться).

## 6. Транспортный протокол SSH

SSH работает поверх **TCP** (по умолчанию порт 22). Это видно из `ss -tlnp`, где ключ `-t` показывает именно TCP-сокеты, а `sshd` слушает порт 22. Кроме того, подключение пропускает правило `-p tcp --dport 22`.

## 7. Временное разрешение дополнительного TCP-порта

Добавляем правило для порта 8080 и проверяем его:

```bash
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
sudo iptables -S
sudo iptables -L INPUT -n -v --line-numbers
```

```text
[student@student-25 ~]$ sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
[student@student-25 ~]$ sudo iptables -S
-P INPUT DROP
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
-A INPUT -p tcp -m tcp --dport 8080 -j ACCEPT
[student@student-25 ~]$ sudo iptables -L INPUT -n -v --line-numbers
Chain INPUT (policy DROP 165 packets, 15805 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0           
2     1767  157K ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22 ctstate NEW
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
5        0     0 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:8080
```

Правило встало последним, но перед срабатыванием политики `DROP`. Счётчик нулевой: к порту 8080 никто не обращался, правило нужно только для демонстрации

Удаляем это правило и проверяем, что осталось:

```bash
sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT
sudo iptables -S
```

```text
[student@student-25 ~]$ sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT
[student@student-25 ~]$ sudo iptables -S
-P INPUT DROP
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
```

После удаления должны остаться четыре основных правила и политика `INPUT DROP`.

# Сохраняем

## 8. Сохраняются ли правила после перезагрузки автоматически

**Нет.** Правила `iptables` хранятся только в памяти ядра, поэтому при перезагрузке они пропадают. В нашей системе это видно по службе и файлу правил:

```bash
systemctl cat iptables.service
systemctl is-enabled iptables.service
sudo cat /etc/sysconfig/iptables
```

```text
[student@student-25 ~]$ systemctl cat iptables.service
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
[student@student-25 ~]$ systemctl is-enabled iptables.service
disabled
[student@student-25 ~]$ sudo cat /etc/sysconfig/iptables
# iptables firewall config file in iptables-save format.
# DO NOT USE THE -t (table) OPTION IN THIS FILE!
```

Служба `iptables.service` при старте загружает правила из файла `/etc/sysconfig/iptables`. Если она отключена (`disabled`), а файл пуст или содержит только комментарии, то после перезагрузки никаких правил не будет.

У `iptables.service` есть условие `ConditionFileNotEmpty=/etc/sysconfig/iptables`: служба запускается только если файл с правилами не пуст. Сейчас в файле только комментарии, а служба выключена (`disabled`), поэтому правил после перезагрузки не будет.

## 9. Настройка сохранения правил

В скрипте службы есть команда `save`, она вызывает `iptables-save` и записывает результат в `/etc/sysconfig/iptables`:

```bash
sudo grep -n -i -E 'save|iptables-save' /etc/rc.d/init.d/iptables
```

```text
[student@student-25 ~]$ sudo grep -n -i -E 'save|iptables-save' /etc/rc.d/init.d/iptables
20:IPTABLES_SAVE="$IPTABLES-save"
21:IPTABLES_SAVE_ARGS=
23:IPTABLES_SAVE_ON_STOP=no
24:IPTABLES_SAVE_ON_RESTART=no
208:save()
215:		   $IPTABLES_SAVE $IPTABLES_SAVE_ARGS >"$tmp"; then
217:				ln -f "$IPTABLES_DATA" "$IPTABLES_DATA.save"
232:		passed "$IPTABLES save"
278:	save)
279:		save
288:		is_yes "$IPTABLES_SAVE_ON_STOP" && save
292:		is_yes "$IPTABLES_SAVE_ON_RESTART" && save
302:		msg_usage "${0##*/} {condrestart|condstop|panic|restart|save|start|status|stop}"
```

Параметры `IPTABLES_SAVE_ON_STOP=no` и `IPTABLES_SAVE_ON_RESTART=no` означают, что при остановке и перезапуске службы правила автоматически не сохраняются, поэтому сохранение выполняется командой save вручную после каждого изменения.

Перед перезаписью делаем копию исходного файла, затем сохраняем правила и включаем службу в автозагрузку:

```bash
sudo cp -a /etc/sysconfig/iptables /etc/sysconfig/iptables.orig
sudo /etc/init.d/iptables save
sudo cat /etc/sysconfig/iptables
sudo systemctl enable iptables.service
systemctl is-enabled iptables.service
```

```text
[student@student-25 ~]$ sudo cp -a /etc/sysconfig/iptables /etc/sysconfig/iptables.orig
[student@student-25 ~]$ sudo /etc/init.d/iptables save
Saving current rules to /etc/sysconfig/iptables:                                              [ DONE ]
[student@student-25 ~]$ sudo cat /etc/sysconfig/iptables
# Generated by iptables-save v1.8.13 on Sat Dec  5 10:32:45 2026
*filter
:INPUT DROP [236:21755]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [4225:390967]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
COMMIT
# Completed on Sat Dec  5 10:32:45 2026
[student@student-25 ~]$ sudo systemctl enable iptables.service
Synchronizing state of iptables.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable iptables
Created symlink '/etc/systemd/system/basic.target.wants/iptables.service' → '/usr/lib/systemd/system/iptables.service'.
[student@student-25 ~]$ systemctl is-enabled iptables.service
enabled
```

**Способ сохранения:** правила записываются командой `/etc/init.d/iptables save` в `/etc/sysconfig/iptables` (формат `iptables-save`), а включённая служба `iptables.service` восстанавливает их из этого файла при каждой загрузке системы.

## 10. Перезагрузка и проверка

```bash
sudo reboot
```

```text
[student@student-25 ~]$ sudo reboot

Broadcast message from root@student-25 on pts/1 (Sat 2026-12-05 10:33:13 UTC):

The system will reboot now!

[student@student-25 ~]$ Connection to 192.168.6.125 closed by remote host.
Connection to 192.168.6.125 closed.
```

Подождав, пока виртуальная машина загрузится, подключаемся заново и проверяем состояние:

```bash
ssh lab25
uptime
systemctl is-enabled iptables.service
systemctl is-active iptables.service
sudo iptables -S
sudo iptables -L INPUT -n -v --line-numbers
```

```text
[student@student-25 ~]$ uptime
 10:35:14 up 1 min,  1 user,  load average: 0,25, 0,11, 0,04
[student@student-25 ~]$ systemctl is-enabled iptables.service
enabled
[student@student-25 ~]$ systemctl is-active iptables.service
active
[student@student-25 ~]$ sudo iptables -S
-P INPUT DROP
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp -m tcp --dport 22 -m conntrack --ctstate NEW -j ACCEPT
-A INPUT -p icmp -m icmp --icmp-type 8 -j ACCEPT
[student@student-25 ~]$ sudo iptables -L INPUT -n -v --line-numbers
Chain INPUT (policy DROP 122 packets, 14322 bytes)
num   pkts bytes target     prot opt in     out     source               destination         
1        0     0 ACCEPT     all  --  lo     *       0.0.0.0/0            0.0.0.0/0           
2      727 67234 ACCEPT     all  --  *      *       0.0.0.0/0            0.0.0.0/0            ctstate RELATED,ESTABLISHED
3        1    60 ACCEPT     tcp  --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22 ctstate NEW
4        0     0 ACCEPT     icmp --  *      *       0.0.0.0/0            0.0.0.0/0            icmptype 8
```

После перезагрузки служба `iptables.service` включена и активна, политика `INPUT DROP` и все четыре правила восстановлены из файла `/etc/sysconfig/iptables`. Счётчики после загрузки обнулились: у правила `tcp dpt:22 ctstate NEW` один пакет (SYN моего нового подключения после перезагрузки), а у `ESTABLISHED,RELATED` их набралось уже несколько сотен. Это подтверждает, что новые SSH-подключения проходят через восстановленные правила. После `sudo reboot` в самом начале раздела укажите, что перезагрузка выполнена из второй консоли (в выводе `pts/1`).