# Конфигурируем для удобства

**Выполнил:** Глушков Ярослав Алексеевич

## Задание

1. Где хранятся пользовательские и системные настройки SSH-клиента?
2. Создайте пользовательский файл `~/.ssh/config`, если его ещё нет.
3. Добавьте в него отдельный `Host`, чтобы к вашему серверу можно было подключаться без явного указания имени пользователя, адреса и порта в командной строке.
4. Назовите подключение удобным псевдонимом.
5. Проверьте работоспособность подключения командой вида `ssh <ваш-псевдоним>`.
6. Если вы подключаетесь через jump host, добавьте отдельный `Host` для jump-сервера и настройте `ProxyJump`.
7. Покажите итоговую конфигурацию без паролей и приватных ключей.

## Критерии приёмки

В отчёте должны быть:

- путь к пользовательскому SSH-конфигу;
- содержимое созданного блока `Host`;
- использованные параметры `Host`, `HostName`, `User`, `Port`;
- команда подключения по короткому псевдониму;
- при использовании jump host — соответствующие блоки `Host` и параметр `ProxyJump`;
- подтверждение успешного подключения по настроенному псевдониму.

## Выполнение задания

### 1. Пути к настройкам SSH-клиента

На Windows пользовательские настройки OpenSSH находятся в `%USERPROFILE%\.ssh\config`, а системные — в `%ProgramData%\ssh\ssh_config`. В PowerShell определил полные пути и проверил, какой исполняемый файл используется.

```powershell
$sshDir = Join-Path $env:USERPROFILE '.ssh'
$sshConfig = Join-Path $sshDir 'config'
"Пользовательский конфиг: $sshConfig"
"Системный конфиг: $env:ProgramData\ssh\ssh_config"
(Get-Command ssh.exe).Source
```

```text
Пользовательский конфиг: C:\Users\user\.ssh\config
Системный конфиг: C:\ProgramData\ssh\ssh_config
C:\Windows\System32\OpenSSH\ssh.exe
```

### 2. Создание пользовательского файла config

Проверил наличие каталога `.ssh` и создал файл `config`, так как он отсутствовал.

```powershell
New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
if (Test-Path -LiteralPath $sshConfig -PathType Leaf) {
    'Конфиг уже существует'
} else {
    New-Item -ItemType File -Path $sshConfig -ErrorAction Stop | Out-Null
    'Конфиг создан'
}
```

```text
Конфиг создан
```

### 3. Блок Host для учебного сервера

В пустой файл записал блок для учебного сервера и блок для промежуточного узла. В блоке сервера указал `HostName 192.168.6.112`, `User student` и `Port 22`. Итоговое содержимое файла приведено в пункте 7.

```powershell
if ((Get-Item -LiteralPath $sshConfig).Length -eq 0) { Set-Content -LiteralPath $sshConfig -Encoding ascii -Value @('Host student-jump','    HostName ternar.io','    User student12','    Port 8053','','Host student-12','    HostName 192.168.6.112','    User student','    Port 22','    ProxyJump student-jump') } else { Write-Output 'Файл уже содержит настройки' }
ssh -G student-12 | Select-String '^(hostname|user|port|proxyjump) '
```

```text
user student
hostname 192.168.6.112
port 22
proxyjump student-jump
```

### 4. Псевдоним подключения

Выбрал псевдоним `student-12`, совпадающий с именем учебной машины. Его задаёт первая строка блока сервера.

```sshconfig
Host student-12
```

### 5. Проверка входа по псевдониму

Подключился из PowerShell командой `ssh student-12`. Клиент запросил пароли промежуточного узла и учебного сервера. После входа проверил имя пользователя и имя машины.

```text
PS C:\Windows\System32\WindowsPowerShell\v1.0> ssh student-12
student12@ternar.io's password:
student@192.168.6.112's password:
Last login: Sun Dec  6 13:35:40 2026 from 192.168.6.83
[student@student-12 ~]$ printf 'user=%s\nhost=%s\n' "$(whoami)" "$(hostname -s)"
user=student
host=student-12
```

### 6. Промежуточный узел и ProxyJump

Для промежуточного узла создал отдельный блок `Host student-jump` с адресом `ternar.io`, пользователем `student12` и портом `8053`. В блоке учебного сервера директива `ProxyJump` ссылается на этот псевдоним. Вывод `ssh -G student-12` в пункте 3 подтвердил, что директива применяется.

```sshconfig
Host student-jump
    HostName ternar.io
    User student12
    Port 8053
```

### 7. Итоговая конфигурация

Вывел содержимое файла командой `Get-Content`.

```text
PS C:\Windows\System32\WindowsPowerShell\v1.0> Get-Content -LiteralPath $sshConfig
Host student-jump
    HostName ternar.io
    User student12
    Port 8053

Host student-12
    HostName 192.168.6.112
    User student
    Port 22
    ProxyJump student-jump
```
