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

# Открываем iptables

## 1. Установка iptables

Выполним команды:

```bash
sudo apt update
sudo apt install iptables -y
```

Проверим версию:

```bash
iptables --version
```

Результат:

```text
iptables v1.8.11 (nf_tables)
```
<img width="644" height="193" alt="image" src="https://github.com/user-attachments/assets/4bf2c392-91a0-46d0-bf7f-63bb61dd1657" />

Пакет iptables уже установлен в системе и готов к использованию.

## 2. Просмотр текущих правил и политик цепочек

Выполним команды:

```bash
sudo iptables -L -n -v
sudo iptables -S
```

Результат:

```text
-P INPUT ACCEPT
-P FORWARD ACCEPT
-P OUTPUT ACCEPT
```
<img width="484" height="305" alt="image" src="https://github.com/user-attachments/assets/f5627f7b-5c88-4351-8a25-dc1f415a3c55" />

Основные цепочки:

- INPUT — входящий трафик.
- FORWARD — транзитный трафик.
- OUTPUT — исходящий трафик.

На момент проверки цепочки не содержат дополнительных правил.
Для всех цепочек установлена политика ACCEPT,
разрешающая трафик.


## 3. Проверка доступа перед настройкой firewall

Выполнено подключение по SSH:

    ssh -4 nastya@localhost

Наличие активной SSH-сессии проверено командами:

    whoami
    echo "$SSH_CONNECTION"
<img width="1364" height="922" alt="image" src="https://github.com/user-attachments/assets/089247f9-649f-40ac-a801-3530d25f6b5a" />


Подключение успешно установлено на TCP-порту 22.
В качестве резервного доступа используется локальная
консоль виртуальной машины.

## 4. Настройка правил iptables

Для ограничения входящего сетевого трафика были
настроены правила межсетевого экрана iptables.

### Разрешение loopback-трафика

```bash
sudo iptables -A INPUT -i lo -j ACCEPT
```
<img width="648" height="42" alt="image" src="https://github.com/user-attachments/assets/e67c6895-d00f-4d3b-a4bf-61e1e959442a" />

Правило разрешает обмен данными через локальный
интерфейс lo, необходимый для взаимодействия
приложений внутри системы.

### Разрешение установленных и связанных соединений

```bash
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
```
<img width="658" height="53" alt="image" src="https://github.com/user-attachments/assets/3d4322e1-f3fc-4e4b-8301-74275f73a60b" />

Правило позволяет продолжать работу уже установленных
соединений и разрешает связанные с ними соединения.

### Разрешение входящих SSH-подключений

```bash
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
```
<img width="686" height="57" alt="image" src="https://github.com/user-attachments/assets/38621d07-b5c7-4588-b18b-ca87b824a435" />

Правило разрешает входящие подключения по протоколу
TCP на порт 22, используемый SSH.

### Разрешение ICMP echo-request

```bash
sudo iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
```
<img width="653" height="55" alt="image" src="https://github.com/user-attachments/assets/c1afe6b6-a0e4-4819-a8c1-1b8d526ac746" />

Правило разрешает входящие ping-запросы,
которые используются для проверки доступности
устройства по сети.

### Запрет остальных входящих соединений

```bash
sudo iptables -P INPUT DROP
```
<img width="556" height="33" alt="image" src="https://github.com/user-attachments/assets/8119e8d1-2c64-4450-9b55-4327276b9157" />

Для цепочки INPUT установлена политика DROP.
Все входящие пакеты IPv4, не соответствующие
разрешающим правилам, отбрасываются.

### Проверка настроенных правил

```bash
sudo iptables -L -n -v
sudo iptables -S
```
<img width="648" height="264" alt="image" src="https://github.com/user-attachments/assets/078403ee-c35c-4b35-8cb9-25481504f944" />

<img width="649" height="441" alt="image" src="https://github.com/user-attachments/assets/589482a1-e2ba-4ad7-bd5b-3f3d74835121" />

Первая команда выводит список правил, политики
цепочек и счётчики пакетов и байтов.
Вторая команда отображает правила в формате
команд iptables.

### Результат

В результате настройки разрешены:

- локальный loopback-трафик;
- установленные и связанные соединения;
- входящие SSH-подключения на TCP-порт 22;
- входящие ICMP echo-request.

Остальной входящий IPv4-трафик блокируется.
Политики цепочек FORWARD и OUTPUT оставлены
без изменений — ACCEPT.

## 5. Проверка SSH из второй консоли

После настройки правил iptables во втором терминале
выполнено повторное подключение по SSH:

```bash
ssh -4 nastya@localhost
```

Для проверки подключения выполнены команды:

```bash
whoami
echo "$SSH_CONNECTION"
```

Получен результат:

```text
nastya
127.0.0.1 35996 127.0.0.1 22
```
<img width="576" height="422" alt="image" src="https://github.com/user-attachments/assets/9449e201-cc02-481c-a7eb-74cb16db2bbd" />

Подключение успешно установлено. Настройка
межсетевого экрана не препятствует локальному
SSH-подключению.

Проверка выполнена через интерфейс loopback.
Доступ по SSH с другого устройства отдельно
не проверялся.

## 6. Транспортный протокол SSH

SSH использует транспортный протокол TCP.
По умолчанию используется порт 22.

TCP обеспечивает надёжную передачу данных,
сохраняет порядок доставки и обеспечивает
повторную передачу потерянных пакетов.

Протокол UDP для стандартного SSH-подключения
не используется.

## 7. Временное разрешение дополнительного TCP-порта

Для временного разрешения входящих подключений
на TCP-порт 8080 выполнена команда:

```bash
sudo iptables -A INPUT -p tcp --dport 8080 -j ACCEPT
```
<img width="663" height="74" alt="image" src="https://github.com/user-attachments/assets/d15a07a9-b938-4ac6-8793-dbb705c76d33" />

Наличие добавленного правила проверено командой:

```bash
sudo iptables -L INPUT -n --line-numbers
```
<img width="655" height="173" alt="image" src="https://github.com/user-attachments/assets/db63c91d-ae64-479c-b12b-a0ce48df0dd7" />

В списке появилось правило ACCEPT для TCP-порта 8080
под номером 5.

После проверки временное правило удалено:

```bash
sudo iptables -D INPUT -p tcp --dport 8080 -j ACCEPT
```
<img width="665" height="43" alt="image" src="https://github.com/user-attachments/assets/ec697012-8b4b-419f-8b8c-05c0b8cd9e89" />

Повторно проверен список правил:

```bash
sudo iptables -L INPUT -n --line-numbers
```
<img width="641" height="162" alt="image" src="https://github.com/user-attachments/assets/4dc5ac53-c4e9-4f77-b4ea-e0d91f7b2301" />

Правило для порта 8080 отсутствует.
Остальные правила сохранены без изменений.
Политика цепочки INPUT осталась DROP.

Таким образом, продемонстрировано добавление
и последующее удаление временного правила firewall.


## 8. Сохранение правил после перезагрузки

По умолчанию правила iptables не сохраняются
после перезагрузки системы.

Для автоматического восстановления правил
необходимо настроить их сохранение.

В Ubuntu для этого используется пакет
iptables-persistent, который позволяет сохранять
правила и восстанавливать их при загрузке системы.

## 9. Настройка сохранения правил iptables

Для сохранения правил после перезагрузки
установлен пакет iptables-persistent:

```bash
sudo apt install iptables-persistent
```
<img width="657" height="297" alt="image" src="https://github.com/user-attachments/assets/a610e088-820e-4ab3-9f6a-0f6bd019f7c5" />

Для сохранения текущих правил выполнена команда:

```bash
sudo netfilter-persistent save
```
<img width="642" height="65" alt="image" src="https://github.com/user-attachments/assets/5286243c-6081-4649-9e9f-98573a9ed145" />

Содержимое файла с сохранёнными правилами IPv4
проверено командой:

```bash
sudo cat /etc/iptables/rules.v4
```
<img width="655" height="231" alt="image" src="https://github.com/user-attachments/assets/b9829203-7c7f-4ac9-af9d-ba1ea212fa1b" />

В файле присутствуют все настроенные правила
и политика INPUT DROP.

Для проверки автоматического восстановления
правил при загрузке системы выполнена команда:

```bash
systemctl is-enabled netfilter-persistent
```
<img width="647" height="62" alt="image" src="https://github.com/user-attachments/assets/5469fb42-7d20-439d-bb80-d8d9c4247499" />

Результат:

```text
enabled
```

Таким образом, правила iptables сохранены,
а их автоматическое восстановление при загрузке
системы настроено.

## 10. Проверка сохранения правил после перезагрузки

После перезагрузки виртуальной машины выполнена команда
`sudo iptables -S`.

Получен следующий результат:

- `INPUT DROP` — входящий трафик по умолчанию запрещён.
- `FORWARD ACCEPT` — транзитный трафик разрешён.
- `OUTPUT ACCEPT` — исходящий трафик разрешён.
- Loopback-трафик разрешён.
- Установленные и связанные соединения разрешены.
- SSH на TCP-порту 22 разрешён.
- ICMP echo-request разрешён.

Служба `netfilter-persistent` находится в состоянии
`active (exited)` и включена в автозагрузку (`enabled`).

Все настроенные правила успешно восстановились
после перезагрузки виртуальной машины.
