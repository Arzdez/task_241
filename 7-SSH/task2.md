### 1. Где хранятся пользовательские и системные настройки SSH-клиента?

Пользовательский конфигурационный файл SSH-клиента в Windows:

```text
C:\Users\Mask_DefendeR\.ssh\config
```

Системный конфигурационный файл OpenSSH в Windows:

```text
C:\ProgramData\ssh\ssh_config
```

### 2. Создание пользовательского файла `~/.ssh/config`

Пользовательский файл был создан по пути:

```text
C:\Users\Mask_DefendeR\.ssh\config
```

### 3–4. Настройка подключения с псевдонимом

В файл `config` добавлены два блока:

```text
Host ternar
    HostName ternar.io
    User student04
    Port 8053

Host student04
    HostName 192.168.6.104
    User student
    Port 22
    ProxyJump ternar
```

Псевдоним подключения к серверу - `student04`.

Используемые параметры:

- `Host` - псевдоним подключения;
- `HostName` - реальное имя или IP-адрес сервера;
- `User` - пользователь SSH;
- `Port` - порт SSH;
- `ProxyJump` - подключение к серверу через jump host.

### 5. Проверка подключения по псевдониму

Вместо полной команды:

```bash
ssh -J student04@ternar.io:8053 student@192.168.6.104
```

теперь достаточно выполнить:

```powershell
ssh student04
```

Подключение прошло успешно. После входа была выполнена команда:

```bash
hostname
```

Результат:

```text
student-04
```

Это подтверждает успешное подключение к нужному серверу по настроенному псевдониму.

### 6. Настройка Jump Host

Поскольку подключение к серверу выполняется через jump host, для него был создан отдельный блок:

```text
Host ternar
    HostName ternar.io
    User student04
    Port 8053
```

Для основного сервера используется:

```text
ProxyJump ternar
```

Таким образом, при выполнении `ssh student04` SSH сначала подключается к `ternar.io` через порт `8053`, а затем через него устанавливает соединение с `192.168.6.104` на порту `22`.

### 7. Итоговая конфигурация

Итоговый пользовательский SSH-конфиг:

```text
Host ternar
    HostName ternar.io
    User student04
    Port 8053

Host student04
    HostName 192.168.6.104
    User student
    Port 22
    ProxyJump ternar
```