# Открываем iptables
### 1. Установите iptables.

<img width="797" height="396" alt="image" src="https://github.com/user-attachments/assets/94828c99-5c6b-46ec-ba7e-b992c99a9d7c" />

### 2. Посмотрите текущие правила и политики цепочек.

<img width="818" height="227" alt="image" src="https://github.com/user-attachments/assets/28989455-3596-4a35-894d-9c7b5dfdad93" />

* Chain INPUT/FORWARD/OUTPUT - три стандартные цепочки
* policy ACCEPT - политика по умолчанию (что делать, если правило не подошло)
* pkts/bytes - статистика по каждому правилу
* target - что делать с пакетом (ACCEPT, DROP, REJECT)

### 3. Перед изменением firewall убедитесь, что у вас есть текущая рабочая SSH-сессия и дополнительный способ доступа к консоли VM.
<img width="1159" height="127" alt="image" src="https://github.com/user-attachments/assets/ebb0cd37-59ac-4fe4-ae68-c480cc0ea96c" />

Держу открытым второй терминал внутри VM, чтобы в случае ошибки мгновенно выполнить аварийный сброс

### 4. Настройте правила так, чтобы:
### loopback-трафик был разрешён;
### уже установленные соединения продолжали работать;
### входящий SSH был разрешён;
### ICMP echo-request был разрешён;
### остальные новые входящие соединения были запрещены.

1) Разрешаем loopback-трафик
2) Разрешаем установленные соединения (ESTABLISHED/RELATED), позволяет продолжать уже начатые соединения
3) Разрешаем входящий SSH (TCP порт 22)
4) Разрешаем ICMP echo-request (ping)
5) Запрещаем всё остальное

<img width="1141" height="464" alt="image" src="https://github.com/user-attachments/assets/848e6085-5efb-4282-bee2-6d3834dcbfda" />


### 5. Проверьте SSH из второй консоли.

<img width="530" height="46" alt="image" src="https://github.com/user-attachments/assets/94d01b18-a3b7-419d-88bf-3bff90a81b2b" />

Проверка SSH из второй консоли при активной политике INPUT DROP. Подключение к реальному IP машины (10.0.2.15) 
успешно — правило -p tcp --dport 22 -j ACCEPT пропускает входящий SSH. Существующая сессия при этом не разрывается, так как трафик попадает под правило ESTABLISHED,RELATED.

<img width="510" height="73" alt="image" src="https://github.com/user-attachments/assets/0784cafd-48de-4cd9-bf71-419c93fdffc9" />

Доказательство блокировки новых входящих соединений. После временного удаления правила loopback (iptables -D INPUT -i lo -j ACCEPT) 
запрос к порту 8080, на котором работает сервер, завершается таймаутом — пакет отброшен политикой INPUT DROP. После возврата правила loopback подключение восстанавливается.

### 6. Какой транспортный протокол использует SSH — TCP или UDP?

TCP обеспечивает надёжность — подтверждение получения, порядок пакетов, повторную передачу. UDP такой гарантии не даёт, поэтому для интерактивного терминала не подходит.

### 7. Временно разрешите дополнительный TCP-порт, проверьте правило и затем удалите его.

<img width="1211" height="275" alt="image" src="https://github.com/user-attachments/assets/b6c1e998-0aec-4f8c-a5c5-401da291a7b8" />

<img width="574" height="184" alt="image" src="https://github.com/user-attachments/assets/5be223a8-a159-459b-b85a-9683ed950ccf" />

Правило пропускает трафик.

<img width="621" height="146" alt="image" src="https://github.com/user-attachments/assets/d46a8aab-f71d-4dc6-a9e6-22be9ae8dfc5" />

Для подтверждения возврата блокировки временно удалено правило loopback: после этого curl к порту 8080 завершается таймаутом, 
так как пакет упирается в политику INPUT DROP. После возврата правила loopback тестовая сессия восстановлена. 

# Сохраняем
### 8. Сохраняются ли созданные вами правила после перезагрузки автоматически?

Нет.
Правила iptables хранятся только в оперативной памяти ядра Linux. 
После перезагрузки ядро перезапускается, и все правила исчезают - firewall 
возвращается к политике по умолчанию (обычно ACCEPT, то есть всё разрешено).

### 9. Настройте сохранение правил способом, подходящим для вашей системы.

<img width="640" height="278" alt="image" src="https://github.com/user-attachments/assets/b5c1a9cd-3da1-41bf-819b-a794b76b50aa" />

Правила сохранены на диск.

<img width="1205" height="420" alt="image" src="https://github.com/user-attachments/assets/13f06c01-5eae-4ece-97e5-6d64c4e79129" />

Автоматическая загрузка при старте - systemd-юнит.

<img width="833" height="292" alt="image" src="https://github.com/user-attachments/assets/e97c4237-ddb9-4541-b511-6812a16580db" />

* Before=network-pre.target - правила загрузятся до того, как поднимется сеть
* Type=oneshot - сервис выполняется один раз и завершается
* RemainAfterExit=yes - systemd считает сервис активным даже после завершения

### 10. Перезагрузите VM и убедитесь, что нужные правила сохранились.

<img width="1101" height="580" alt="image" src="https://github.com/user-attachments/assets/b38f18a5-9b32-46b6-afcd-3c0691c33400" />

Команда iptables -L INPUT -n -v --line-numbers показывает, что все правила (loopback, ESTABLISHED/RELATED, SSH, ICMP) 
и политика INPUT DROP восстановлены автоматически. SSH-подключение работает, статус сервиса iptables-restore.service — active (exited)
