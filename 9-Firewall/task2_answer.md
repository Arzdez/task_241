# Открываем firewalld
### 1. Установите и запустите firewalld.

<img width="786" height="295" alt="image" src="https://github.com/user-attachments/assets/85d79d6c-f74e-4b8b-90ed-66ae1b4509e1" />
<img width="507" height="80" alt="image" src="https://github.com/user-attachments/assets/fab45cfa-e03a-42a8-aa0d-d264d81aa12b" />

### 2. Определите активную зону и интерфейсы, относящиеся к ней.
Активная зона

<img width="693" height="154" alt="image" src="https://github.com/user-attachments/assets/44076380-1267-4cfa-8d91-8c0fd6479ffc" />

 Все зоны и их интерфейсы
 
<img width="398" height="360" alt="image" src="https://github.com/user-attachments/assets/a7cf94a1-00b6-4c64-9539-7098633fdc81" />

Детали активной зоны

<img width="646" height="374" alt="image" src="https://github.com/user-attachments/assets/41e33bb7-b914-4863-b205-9b7ac2ecd47f" />

Активная зона firewalld — public, к ней привязан интерфейс enp0s3 (NAT VirtualBox, IP 10.0.2.15). 
Зона public является зоной по умолчанию для внешних сетей и разрешает только явно указанные сервисы.

### 3. Проверьте возможность подключения по SSH.

<img width="698" height="150" alt="image" src="https://github.com/user-attachments/assets/4a6d6174-b51e-4aeb-a6ef-078cd91e824b" />

Подключилось - SSH разрешён

### 4. Если SSH не разрешён — добавьте соответствующий сервис в нужную зону.
(Разрешен)
### 5. Выведите список разрешённых сервисов и портов с помощью firewall-cmd.

<img width="605" height="167" alt="image" src="https://github.com/user-attachments/assets/dbbce7c4-a85d-46bb-b86a-9a9c801fc9a4" />

### 6. Можно ли добавлять доступ по названию сервиса, а не только номеру порта?

Да, и это основной способ работы firewalld.

В firewalld есть предопределённый каталог сервисов - каждый сервис описан в XML-файле в /usr/lib/firewalld/services/ и знает свои порты и протоколы. Например:

* ssh → TCP 22
* http → TCP 80
* https → TCP 443
* samba → TCP 139, 445 + UDP 137, 138
* dns → UDP/TCP 53

### 7. На вашей локальной виртуальной машине подключитесь к Samba-серверу из предыдущего задания.

<img width="655" height="98" alt="image" src="https://github.com/user-attachments/assets/2d1872e0-cbb1-4334-b708-ae1227d185a2" />

### 8. Если firewall блокирует Samba — разрешите нужный сервис.
(Не блокирует)

### 9. Добавьте один тестовый TCP-порт по номеру, покажите его в конфигурации и удалите.

<img width="810" height="584" alt="image" src="https://github.com/user-attachments/assets/299e7eff-0959-42e5-b160-d3413ec77b6a" />

Добавили порт 9090, удалили

### 10. Сделайте требуемые изменения постоянными.
Эта команда копирует текущую runtime-конфигурацию в permanent.

<img width="635" height="52" alt="image" src="https://github.com/user-attachments/assets/781d8274-244c-4b13-9c17-b01ab32da7f6" />

### 11. Перезагрузите VM или firewalld и убедитесь, что постоянная конфигурация сохранилась.

<img width="514" height="389" alt="image" src="https://github.com/user-attachments/assets/f8e6b67d-db75-477d-8dbc-adca5237705a" />

Всё сохранилось

<img width="589" height="342" alt="image" src="https://github.com/user-attachments/assets/feeac7c3-2098-4e44-be0c-6d51c0cffa48" />

### 12. Определите, какой backend использует firewalld в вашей системе.

<img width="750" height="150" alt="image" src="https://github.com/user-attachments/assets/4550f4f7-fa8c-4922-8936-948e10d3c00e" />

Backend=nftables
