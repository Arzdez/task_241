# Шарим
### 1. Установите пакет Samba.

<img width="934" height="269" alt="image" src="https://github.com/user-attachments/assets/a9451a29-f6a2-4083-97c3-dbb158549f02" />

### 2. Что такое общий сетевой ресурс и зачем он может быть нужен?
Общий сетевой ресурс (shared folder/share) - это папка на сервере, которая доступна другим компьютерам в сети по протоколу SMB/CIFS. 
Пользователи могут работать с файлами в этой папке так, как будто они находятся на их собственном компьютере.
Зачем нужен:
1) Обмен файлами между компьютерами в локальной сети (например, между Windows и Linux).
2) Совместная работа - несколько пользователей редактируют одни и те же документы.
3) Централизованное хранение - файлы хранятся на сервере, а не разбросаны по компьютерам.
4) Разграничение прав - разным пользователям можно дать разные права (чтение, запись, запрет).
5) Резервное копирование - все важные файлы в одном месте.
   
Samba — это реализация протокола SMB/CIFS для Linux, которая позволяет Linux-машинам быть файловыми серверами для Windows-клиентов (и наоборот).

### 3. Создайте общую папку без пароля с доступом только на чтение.
### 4. Создайте общую папку с аутентификацией и правами на чтение и запись.
### 5. Создайте общую папку с доступом для отдельной группы с полными правами.

<img width="1014" height="254" alt="image" src="https://github.com/user-attachments/assets/eeec7a18-bcd7-4a0d-9e85-f110026d9285" />

Команда mkdir -p с фигурными скобками позволяет создать все пять папок одной командой: public (публичный доступ), 
readonly_share (только чтение), auth_share (с аутентификацией), teachers_share (для группы teachers), mixed_share (смешанный доступ).

<img width="486" height="554" alt="image" src="https://github.com/user-attachments/assets/fff4903d-11a5-4896-bdea-e93e575de418" />

Конфигурация общей папки public_readonly — доступ без пароля (guest ok = yes, public = yes), 
только чтение (read only = yes). Любой пользователь сети может просматривать содержимое, но не изменять его.

Конфигурация папки auth_share — доступ только для аутентифицированных пользователей 
(guest ok = no, valid users = valeria, scriptuser). Разрешены операции чтения и записи (read only = no).

Конфигурация папки teachers_share — доступ только для членов группы teachers (valid users = @teachers). 
Директива force group = teachers гарантирует, что все создаваемые файлы будут принадлежать этой группе. 
Маски прав create mask = 0660 и directory mask = 0770 обеспечивают полное управление для группы.


### 6. Создайте общий ресурс, для которого:
### группа teachers имеет чтение и запись;
### группа students имеет только чтение;
### пользователи, не входящие в эти группы, не имеют доступа.
<img width="505" height="244" alt="image" src="https://github.com/user-attachments/assets/cd39ae20-31a9-42ce-8463-8cd64d44cb56" />

Конфигурация папки mixed_share — разграниченный доступ: группа teachers имеет права на чтение и запись (write list = @teachers), 
группа students — только на чтение (read list = @students). 
Директива valid users = @teachers, @students запрещает доступ всем остальным пользователям.

Создание групп

<img width="544" height="298" alt="image" src="https://github.com/user-attachments/assets/f6aafe14-b0e9-4178-b399-8011514d9086" />

Задаем пароли

<img width="518" height="416" alt="image" src="https://github.com/user-attachments/assets/dddd8099-6932-4f12-ae75-70bdbf1eb2e2" />

Устанавливаем права доступа

<img width="643" height="353" alt="image" src="https://github.com/user-attachments/assets/724a2459-21b0-47c0-9380-981cc00d742d" />

### 7. Проверьте доступ к ресурсу минимум от имени трёх разных пользователей.

<img width="876" height="737" alt="image" src="https://github.com/user-attachments/assets/9b860582-8d9f-4bad-bee7-26fa5ccdda28" />

* valeria (teachers) - записан файл test_valeria.txt - полный доступ
* scriptuser (students) - видит файлы через ls, но получает NT_STATUS_ACCESS_DENIED при попытке записи - только чтение
* ssh-user - тоже может только читать

### 8. Проверьте конфигурацию Samba штатной командой до перезапуска службы.

Штатная команда Samba это testparm. Проверяет синтаксис конфига и показывает эффективные настройки, не перезапуская службу.

<img width="705" height="819" alt="image" src="https://github.com/user-attachments/assets/f6aa1360-0236-4b71-82e6-e2c23fe2309e" />

(частичный результат запуска этой команды)

<img width="585" height="372" alt="image" src="https://github.com/user-attachments/assets/974f531f-019b-471d-9f09-7615ccf63c37" />

Настройки сохраняются после перезапуска
В списке снова видны все 4, конфиг пережил перезагрузку.

### 9. Покажите, какие TCP/UDP-порты слушает Samba после запуска.
<img width="1020" height="497" alt="image" src="https://github.com/user-attachments/assets/dea49d95-305e-48bb-8f2d-2276dd3f1427" />

* TCP (ss -tlnp): демон smbd слушает порты 445 (основной SMB over TCP) и 139 (NetBIOS session), причём как на IPv4 (0.0.0.0), так и на IPv6 ([::]).
* UDP (ss -ulnp): демон nmbd слушает порты 137 (NetBIOS name service) и 138 (NetBIOS datagram service) на всех интерфейсах, включая broadcast-адрес 10.0.2.255 — это обеспечивает обнаружение сервера в локальной сети.



