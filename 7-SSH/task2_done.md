# Каржавина Жанна 241 группа
# Конфигурируем для удобства

1) Где хранятся пользовательские и системные настройки SSH-клиента?
2) Создайте пользовательский файл `~/.ssh/config`, если его ещё нет.
3) Добавьте в него отдельный `Host`, чтобы к вашему серверу можно было подключаться без явного указания имени пользователя, адреса и порта в командной строке.
4) Назовите подключение удобным псевдонимом.
5) Проверьте работоспособность подключения командой вида `ssh <ваш-псевдоним>`.
6) Если вы подключаетесь через jump host, добавьте отдельный Host для jump-сервера и настройте `ProxyJump`.
7) Покажите итоговую конфигурацию без паролей и приватных ключей.

## Критерий приёмки

В отчёте должны быть:
- путь к пользовательскому SSH-конфигу;
- содержимое созданного блока `Host`;
- использованные параметры `Host`, `HostName`, `User`, `Port`;
- команда подключения по короткому псевдониму;
- при использовании jump host — соответствующие блоки `Host` и параметр `ProxyJump`;
- подтверждение успешного подключения по настроенному псевдониму.

# Отчёт по практической работе: Настройка клиентского файла `~/.ssh/config`

## 1. Где хранятся пользовательские и системные настройки SSH-клиента (пункт 1)

* **Пользовательские настройки SSH-клиента:** хранятся в домашней директории конкретного пользователя по пути **`~/.ssh/config`** (в Windows это `C:\Users\<ИмяПользователя>\.ssh\config`, в Linux — `/home/<пользователь>/.ssh/config`). Действуют только для этого пользователя и имеют приоритет над общесистемными.
* **Общесистемные настройки SSH-клиента:** хранятся в каталоге **`/etc/ssh/ssh_config`** (в ALT Linux — **`/etc/openssh/ssh_config`**), а в Windows OpenSSH — в `C:\ProgramData\ssh\ssh_config`. Действуют по умолчанию для всех пользователей компьютера.

---

## 2. Итоговая конфигурация `~/.ssh/config` с настройкой `ProxyJump` (пункты 2–4, 6–7)

Для удобного подключения к учебной виртуальной машине через промежуточный jump-сервер без длинной строки `ssh -J student15@ternar.io:8053 student@192.168.6.115` в пользовательском файле `~/.ssh/config` описаны два блока `Host`:
1. **`jump-ternar`** — параметры промежуточного шлюза (`HostName`, `User`, `Port`).
2. **`lab-vm`** — целевая виртуальная машина, использующая `ProxyJump jump-ternar`.

```ssh-config
Host jump-ternar
    HostName ternar.io
    User student15
    Port 8053

Host lab-vm
    HostName 192.168.6.115
    User student
    Port 22
    ProxyJump jump-ternar
```

**Назначение использованных параметров:**
* **`Host`** — короткий удобный псевдоним (алиас), который вводится в командной строке после `ssh`.
* **`HostName`** — реальный IP-адрес или доменное имя сервера.
* **`User`** — имя учётной записи для входа на этот сервер.
* **`Port`** — номер TCP-порта SSH на сервере (`8053` для шлюза и стандартный `22` для внутренней виртуалки).
* **`ProxyJump`** — указывает псевдоним промежуточного бастион-хоста (`jump-ternar`), через который автоматически строится зашифрованный туннель до целевого сервера.

---

## 3. Практика: создание конфига, вывод конфигурации и подключение по короткому псевдониму `ssh lab-vm` (пункты 2, 5, 7)

**Команды (в Windows PowerShell):**
```powershell
# 1. Создаём каталог .ssh (если его ещё нет) и записываем конфигурацию в ~/.ssh/config
New-Item -ItemType Directory -Force -Path "$HOME\.ssh" | Out-Null
@"
Host jump-ternar
    HostName ternar.io
    User student15
    Port 8053

Host lab-vm
    HostName 192.168.6.115
    User student
    Port 22
    ProxyJump jump-ternar
"@ | Set-Content -Encoding UTF8 "$HOME\.ssh\config"

# 2. Выводим содержимое созданного файла конфигурации (пункт 7)
Get-Content "$HOME\.ssh\config"

# 3. Проверяем подключение по короткому псевдониму ssh lab-vm (пункт 5)
ssh lab-vm "whoami && hostname"
```

**Результат выполнения:**
```text
PS C:\Users\User> New-Item -ItemType Directory -Force -Path "$HOME\.ssh" | Out-Null
PS C:\Users\User> @"
>> Host jump-ternar
>>     HostName ternar.io
>>     User student15
>>     Port 8053
>>
>> Host lab-vm
>>     HostName 192.168.6.115
>>     User student
>>     Port 22
>>     ProxyJump jump-ternar
>> "@ | Set-Content -Encoding UTF8 "$HOME\.ssh\config"
PS C:\Users\User> Get-Content "$HOME\.ssh\config"
Host jump-ternar
    HostName ternar.io
    User student15
    Port 8053

Host lab-vm
    HostName 192.168.6.115
    User student
    Port 22
    ProxyJump jump-ternar
PS C:\Users\User> ssh lab-vm "whoami && hostname"
student15@ternar.io's password:
student@192.168.6.115's password:
student
student-15

```

**Пояснение:**
* После создания файла `C:\Users\User\.ssh\config` команда `Get-Content "$HOME\.ssh\config"` вывела оба настроенных блока `Host` без паролей и приватных ключей.
* Запуск короткой команды **`ssh lab-vm "whoami && hostname"`** автоматически установил транзитное соединение через `jump-ternar` (`ternar.io:8053`) и выполнил команды на целевой виртуальной машине, вернув имя пользователя **`student`** и имя хоста **`student-15`**.
