# Практическая работа №7 (Часть 2): Настройка клиентского конфигурационного файла SSH (`~/.ssh/config`)

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Расположение пользовательских и системных настроек SSH-клиента
Параметры клиента OpenSSH разделяются на два уровня конфигурации:
* **Пользовательский файл конфигурации:** **`~/.ssh/config`** (в Linux/macOS — `/home/<пользователь>/.ssh/config`, в Windows — `C:\Users\<пользователь>\.ssh\config`). Применяется только для текущего пользователя и имеет более высокий приоритет над системными настройками.
* **Системный (глобальный) файл конфигурации:** **`/etc/ssh/ssh_config`** (в некоторых дистрибутивах, например ALT Linux — `/etc/openssh/ssh_config`, а в Windows — `C:\ProgramData\ssh\ssh_config`). Действует для всех пользователей системы по умолчанию.

---

## 2. Создание и настройка файла `~/.ssh/config` с использованием `ProxyJump`
В пользовательский конфигурационный файл `~/.ssh/config` (`C:\Users\PC\.ssh\config`) добавлены два блока:
1. **`Host jump-ternar`** — описание промежуточного шлюза (jump-хоста) `ternar.io` с портом `8053` и учётной записью `student22`.
2. **`Host lab-vm`** — удобный короткий псевдоним для целевой виртуальной машины `192.168.6.122` (пользователь `student`, порт `22`), подключающейся транзитом через шлюз с помощью директивы **`ProxyJump jump-ternar`**.

### Итоговое содержимое `~/.ssh/config` (без паролей и приватных ключей):
```ini
Host jump-ternar
    HostName ternar.io
    User student22
    Port 8053

Host lab-vm
    HostName 192.168.6.122
    User student
    Port 22
    ProxyJump jump-ternar
```

### Использованные параметры конфигурации:
* **`Host`** — короткий псевдоним (алиас), по которому вызывается подключение в командной строке.
* **`HostName`** — реальный IP-адрес или доменное имя удалённого сервера.
* **`User`** — имя учётной записи для входа на соответствующий сервер.
* **`Port`** — номер TCP-порта, на котором работает служба SSH.
* **`ProxyJump`** — указание промежуточного SSH-сервера (jump-хоста), через который туннелируется соединение.

---

## 3. Проверка подключения по короткому псевдониму `ssh lab-vm`
Выполнение команды **`ssh lab-vm`** без ручного указания адресов, портов и параметров `-J` автоматически инициирует туннель через `jump-ternar` (`ternar.io:8053`) и подключает к целевой виртуальной машине `student@192.168.6.122` (`student-22`):

```text
PS C:\Users\PC> New-Item -ItemType Directory -Force -Path "\$env:USERPROFILE\.ssh" | Out-Null; @"
Host jump-ternar
    HostName ternar.io
    User student22
    Port 8053

Host lab-vm
    HostName 192.168.6.122
    User student
    Port 22
    ProxyJump jump-ternar
"@ | Set-Content -Encoding UTF8 "\(env:USERPROFILE\.ssh\config"; Get-Content "\)env:USERPROFILE\.ssh\config"
Host jump-ternar
    HostName ternar.io
    User student22
    Port 8053

Host lab-vm
    HostName 192.168.6.122
    User student
    Port 22
    ProxyJump jump-ternar

PS C:\Users\PC> ssh lab-vm
student22@ternar.io's password:
student@192.168.6.122's password:
Last login: Sun Dec  6 10:36:04 2026 from 192.168.6.83
[student@student-22 ~]\$ whoami && hostname && exit
student
student-22
logout
Connection to 192.168.6.122 closed.
PS C:\Users\PC>
```
