# Настраиваем

## 1. Порт по умолчанию для SSH

По умолчанию протокол SSH использует **TCP-порт `22`**.

## 2. Можно ли изменить порт SSH и как это сделать?

**Да, порт можно изменить.** Для этого в конфигурационном файле SSH-сервера (`/etc/openssh/sshd_config` в ALT Linux или `/etc/ssh/sshd_config` в других дистрибутивах) необходимо раскомментировать и изменить директиву `Port` (например, `Port 2222`), проверить синтаксис конфигурации (`sudo sshd -t`), разрешить новый порт в межсетевом экране (и SELinux, если используется) и перезапустить службу (`sudo systemctl restart sshd`).

## 3. Служба, отвечающая за обработку входящих SSH-подключений

За приём и обработку входящих SSH-подключений отвечает системный демон OpenSSH — служба **`sshd.service`** (`/usr/sbin/sshd`).

## 4. Файл конфигурации SSH-сервера

В используемой системе (ALT Linux) основным конфигурационным файлом SSH-сервера является **`/etc/openssh/sshd_config`** (дополнительные модульные файлы могут располагаться в `/etc/openssh/sshd_config.d/`).

## 5. Подключение по SSH к предоставленному серверу

Подключение к виртуальной машине выполнялось через jump-хост командой:

```bash
ssh -J student05@ternar.io:8053 student@192.168.6.105
```

## 6. Временное разрешение входа для `root`, проверка и возврат безопасного значения

### 6.1) Временное включение `PermitRootLogin yes` и проверка подключения

В `/etc/openssh/sshd_config` директива `PermitRootLogin` временно изменена на `yes`:

```bash
sudo sed -i -E 's/^#?PermitRootLogin.*/PermitRootLogin yes/' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep "^permitrootlogin "
```

Результат проверки действующей конфигурации и тестового SSH-входа под `root`:

```text
permitrootlogin yes
=== ROOT LOGIN ===
root
student-05
```

### 6.2) Возврат безопасного значения (`prohibit-password` / `without-password`)

После проверки возвращён запрет входа `root` по паролю:

```bash
sudo sed -i -E 's/^PermitRootLogin yes/PermitRootLogin prohibit-password/' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep "^permitrootlogin "
```

Полученный результат:

```text
permitrootlogin without-password
```

### 6.3) Почему постоянный `root-login` (особенно по паролю) нежелателен

1. **Единая известная цель для атак:** учётная запись `root` всегда существует в каждой Linux-системе, поэтому автоматизированные боты непрерывно перебирают пароли именно для имени `root`.
2. **Отсутствие персональной ответственности (аудита):** если несколько администраторов заходят напрямую под `root`, в журналах невозможно определить, кто именно выполнил конкретную команду или внёс ошибочное изменение.
3. **Максимальный ущерб при компрометации:** при взломе учётной записи злоумышленник сразу получает неограниченные права `UID 0` без необходимости повышать привилегии. Гораздо безопаснее входить под обычным пользователем по SSH-ключу и использовать `sudo`.

## 7. Изменение допустимого количества ошибок аутентификации (`MaxAuthTries`)

Значение `MaxAuthTries` уменьшено с `6` по умолчанию до **`3`** попыток до разрыва соединения:

```bash
sudo sed -i -E 's/^#?MaxAuthTries.*/MaxAuthTries 3/' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep "^maxauthtries "
```

Полученный результат:

```text
maxauthtries 3
```

## 8. Создание пользователя `ssh-user` и подключение к серверу

Использованные команды создания пользователя и проверки входа по SSH:

```bash
sudo useradd -m -s /bin/bash ssh-user
printf 'ssh-user:UserPass2026!\n' | sudo chpasswd
grep '^ssh-user:' /etc/passwd
ssh -i ~/.ssh/lab_key ssh-user@127.0.0.1 "whoami && hostname"
```

Полученный результат:

```text
ssh-user:x:1003:1003::/home/ssh-user:/bin/bash
=== SSH-USER LOGIN ===
ssh-user
student-05
```

## 9–10. Ограничение пользователю `ssh-user` возможности подключения к серверу

Для запрета подключения конкретному пользователю в глобальную секцию (в начало файла, до блоков `Match`) `/etc/openssh/sshd_config` добавлена директива **`DenyUsers ssh-user`**.

Использованные команды:

```bash
sudo sed -i '1i DenyUsers ssh-user' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep "^denyusers "
ssh -o BatchMode=yes ssh-user@127.0.0.1 "whoami"
```

Полученный результат:

```text
denyusers ssh-user
ssh: ssh-user@127.0.0.1: Permission denied (publickey,password).
```

**Объяснение механизма:** директива `DenyUsers` в конфигурации `sshd` явно запрещает SSH-аутентификацию перечисленным учётным записям (независимо от того, правильный ли у пользователя пароль или валидный SSH-ключ), поэтому сервер сразу отклоняет соединение с ответом `Permission denied`.

## 11–12. Назначение файла `known_hosts` и запись ключа нашего сервера

**Что хранится в файле `known_hosts` (`~/.ssh/known_hosts`):** в этом файле SSH-клиент сохраняет публичные ключи (отпечатки хостов) удалённых серверов, к которым пользователь уже подключался ранее. При каждом последующем соединении клиент сверяет предъявленный сервером ключ с сохранённым в `known_hosts`, что защищает от атак типа **«человек посередине» (MITM — *Man-in-the-Middle*)** и подмены сервера.

Записи ключей нашего сервера в `~/.ssh/known_hosts`:

```bash
cat ~/.ssh/known_hosts
```

Полученный результат:

```text
127.0.0.1 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAElVWsehniN98FxQnEk0Aty2dBLo1NGoPr7pDbrV9hg
127.0.0.1 ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDRzZ4RUHP+MwGB5I8aCjCx7cZdtRaKx6mRtknE+MudCv5t7wkIRkqtrIVEtgUy9jZqWGHKAHOdrXZTXAy7uYvst8rbTuvH/1tspm0M2EjZo66eFHUhc8yS/Sr+g8B9Gz59muAALHVaxwsCBLYmwuHJDPSFo8yzzD24CjlDbwkj+WdryXFCgYeIn17lBb9IVYz3IB1uayGNj433fUULJdP2eh7N3RtghHxcU66E2DHVAZ/YeKU/gw5Y8i5PvxNbn1fd16yK2gg5jyoZAfuO5IcBEqs8lnyK0MqRQH3+yfqE6i6V5ebGZiQN+kiqvA7+wy4GxDMOG5MU/ZU6nGRvcq28Y0Po+u2Cup74nkqIfhIVWzjRAl69bm3gT99gWTyPYb1nPJzoGRlM1bcnYOhJI2iTHCCOL5ONnrbCXahC2c8UoFSymy7jzpY+i3cRkuUpkfqBdwjJJl81RZoK2YzrP5ofsM3g+e772V0KtBHVD52e9FiDFVR0+htOJyt8jmi0NyM=
127.0.0.1 ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBLUBdj7+rS82WdaGOVBbCa2TtZ/7Jnckn6ncDY1Bklp7BfOMXJgKeaAdxSU32yMoiPHIkFRdpOJHOTSMhAiw6MU=
```

## 13. Проверка конфигурации `sshd` на ошибки до перезапуска службы

Для синтаксической проверки файла конфигурации без перезапуска работающей службы используется флаг **`-t`** (`sudo sshd -t`). Если ошибок нет, команда завершается тихо с кодом возврата `0`:

```bash
sudo sshd -t && echo "sshd -t: OK"
```

Полученный результат:

```text
sshd -t: OK
```

## Критерий приёмки

- **Используемый порт SSH:** TCP-порт `22` (пункты 1–2).
- **Путь к конфигурационному файлу SSH-сервера:** `/etc/openssh/sshd_config` (пункт 4).
- **Команда подключения к серверу:** `ssh -J student05@ternar.io:8053 student@192.168.6.105` (пункт 5).
- **Фрагмент изменённой конфигурации root-login и подтверждение возврата безопасного значения:** приведены (`PermitRootLogin yes` -> проверка входа `root` -> возврат `PermitRootLogin prohibit-password` / `without-password`, пункт 6).
- **Настройка ограничения количества ошибок аутентификации:** установлена директива `MaxAuthTries 3` (пункт 7).
- **Команды создания `ssh-user`:** приведены (`sudo useradd -m -s /bin/bash ssh-user` и `chpasswd`, пункт 8).
- **Настройка, ограничивающая вход `ssh-user`:** добавлена директива `DenyUsers ssh-user` с подтверждением отказа `Permission denied` (пункты 9–10).
- **Результат проверки конфигурации `sshd` перед перезапуском:** выполнена команда `sudo sshd -t` без ошибок (`sshd -t: OK`, пункт 13).
- **Запись из `known_hosts`, относящаяся к используемому серверу, и пояснение назначения:** приведены в пунктах 11–12.
