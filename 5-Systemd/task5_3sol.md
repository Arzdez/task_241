# Практическая работа: Журналы systemd (journald)

## 1. Установка и запуск SSH-сервера

Изначально в системе был установлен только SSH-клиент. Для работы со службой SSH был установлен OpenSSH Server:

```bash
sudo apt update
sudo apt install openssh-server
```

Запуск службы и включение её в автозагрузку:

```bash
sudo systemctl enable --now ssh.service
```

Проверка состояния:

```bash
systemctl status ssh.service --no-pager
```

**Результат:** SSH-сервер успешно запущен. Состояние службы — `active (running)`, автозапуск включён.

<img width="843" height="381" alt="image" src="https://github.com/user-attachments/assets/428b5e32-1b30-4b8e-9d10-0546c79840ef" />


## 2. Просмотр журнала SSH

Команда:

```bash
sudo journalctl -u ssh.service -n 30 --no-pager
```

**Результат:** в журнале отображаются события запуска SSH-сервера и прослушивания порта 22.

<img width="900" height="353" alt="image" src="https://github.com/user-attachments/assets/5c2f95e3-e54b-48b8-b1a8-2a2bcddbc1a1" />



## 3. Просмотр системного журнала в реальном времени

Команда:

```bash
sudo journalctl -f
```

**Результат:** команда отображает новые системные сообщения по мере их поступления. Для завершения просмотра использовалась комбинация `Ctrl+C`.

<img width="896" height="499" alt="image" src="https://github.com/user-attachments/assets/b1fa374b-bfe5-4932-b596-6675a3cf1310" />


## 4. Просмотр журнала SSH в реальном времени

Команда:

```bash
sudo journalctl -u ssh.service -f
```

**Результат:** отображаются только новые события службы SSH.

<img width="775" height="92" alt="image" src="https://github.com/user-attachments/assets/4a488223-3858-4035-90d0-1910652140f8" />


## 5. Фильтрация журнала по текущей загрузке системы

Команда:

```bash
sudo journalctl -u ssh.service -b --no-pager
```

**Результат:** отображаются записи SSH с момента последней загрузки системы.

<img width="781" height="98" alt="image" src="https://github.com/user-attachments/assets/1f051049-403c-410a-b061-709a7e68214a" />


## 6. Фильтрация сообщений по уровню важности

Команда:

```bash
sudo journalctl -p warning -n 30 --no-pager
```

**Результат:** отображаются предупреждения и сообщения более высоких уровней серьёзности: `warning`, `err`, `crit`, `alert`, `emerg`.

В журнале обнаружены предупреждения служб `rtkit-daemon` и `chronyd`, а также сообщения графической оболочки.

<img width="998" height="487" alt="image" src="https://github.com/user-attachments/assets/cb50e8e8-7c3d-4339-a94c-bcc94804a789" />


## 7. Поиск собственного SSH-подключения

Для создания SSH-подключения к локальной машине использовалась команда:

```bash
ssh vboxuser@localhost
```

Для наблюдения за событиями SSH:

```bash
sudo journalctl -u ssh.service -f
```

Для повторного просмотра записей:

```bash
sudo journalctl -u ssh.service --since "15 minutes ago" --no-pager
```

**Результат:** в журнале найдена запись об успешной авторизации пользователя `vboxuser` с адреса `127.0.0.1`.

Также были зарегистрированы две неудачные попытки авторизации, после которых вход завершился успешно.

<img width="659" height="334" alt="image" src="https://github.com/user-attachments/assets/4e848cdc-4768-4925-92e9-9b0cc5eb12dd" />

<img width="996" height="72" alt="image" src="https://github.com/user-attachments/assets/40e2c39a-6ccf-49d4-9e02-fa2f51c13c7d" />


## 8. Где хранятся журналы systemd-journald?

Для проверки каталогов хранения использовалась команда:

```bash
ls -ld /var/log/journal /run/log/journal 2>/dev/null
```

**Результат:** в системе присутствуют оба каталога:

- `/run/log/journal/` — временное хранение журналов.
- `/var/log/journal/` — постоянное хранение журналов.

<img width="622" height="60" alt="image" src="https://github.com/user-attachments/assets/b4cd22de-fb20-4708-a57c-978775a722e3" />


## 9. Можно ли читать журналы без journalctl?

Да. `journalctl` — стандартная утилита для просмотра и фильтрации записей systemd-journald, но не единственный способ взаимодействия с журналом.

Для программного доступа можно использовать API библиотеки `libsystemd`, в частности интерфейс `sd-journal`. Также существуют специализированные инструменты для экспорта и обработки записей.

## 10. Почему journald использует бинарный формат?

Systemd-journald хранит записи в структурированном бинарном формате.

Каждая запись может содержать дополнительные метаданные:

- время события;
- уровень важности;
- имя службы;
- идентификатор процесса (PID);
- идентификатор пользователя (UID);
- идентификатор загрузки системы.

Такой формат позволяет эффективно индексировать, искать и фильтровать записи по различным параметрам.

В отличие от обычных текстовых файлов, бинарный журнал поддерживает структурированные поля и дополнительные механизмы проверки целостности данных.

Для чтения таких журналов используются `journalctl` и специальные программные интерфейсы, а не обычная команда `cat`.


## 11. Контрольный вопрос

Сколько будет 2 − 2?

**Ответ: 0. Даже systemd тут не нужен)**
