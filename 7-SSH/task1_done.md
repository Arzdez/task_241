# Каржавина Жанна 241 группа
# Настраиваем

1) Какой порт по умолчанию использует SSH?
2) Можно ли изменить его? Если да — как?
3) Какая служба отвечает за обработку входящих SSH-подключений?
4) Какой файл конфигурации отвечает за настройку SSH-сервера?
5) Подключитесь по SSH к предоставленному серверу.
6) Временно разрешите подключение к серверу пользователем `root`, продемонстрируйте работу, а после проверки верните безопасное значение. Объясните, почему постоянный root-login нежелателен.
7) Измените допустимое количество ошибок аутентификации до разрыва соединения и покажите действующую настройку.
8) Создайте пользователя `ssh-user` и подключитесь им к серверу.
9) Ограничьте `ssh-user` возможность подключения к серверу.
10) Покажите и объясните, как именно вы ограничили вход.
11) Что хранится в файле `known_hosts`?
12) Найдите ключ хоста вашего сервера в `known_hosts`.
13) Проверьте конфигурацию `sshd` на ошибки до перезапуска службы.

## Критерий приёмки

В отчёте должны быть:
- используемый порт SSH;
- путь к конфигурационному файлу SSH-сервера;
- команда подключения к серверу;
- фрагмент изменённой конфигурации root-login и подтверждение возврата безопасного значения;
- настройка ограничения количества ошибок аутентификации;
- команды создания `ssh-user`;
- настройка, ограничивающая вход `ssh-user`;
- результат проверки конфигурации `sshd` перед перезапуском;
- запись из `known_hosts`, относящаяся к используемому серверу;
- краткое пояснение назначения `known_hosts`.

# Отчёт по практической работе: Настройка SSH-сервера

## 1. Теоретические вопросы (пункты 1–5, 6, 11)

* **Порт SSH по умолчанию и как его изменить (пункты 1–2):**
  По умолчанию SSH использует TCP-порт **`22`** (подтверждается выводом `sudo sshd -T`: `port 22`). Его можно изменить на любой свободный порт (например, `2222` или `8054`), раскомментировав и изменив директиву **`Port <номер_порта>`** в файле конфигурации SSH-сервера (а также разрешив новый порт в межсетевом экране), после чего перезапустить службу `sshd`.
* **Служба, отвечающая за входящие SSH-подключения (пункт 3):**
  За приём и обработку входящих подключений отвечает системный демон OpenSSH — служба **`sshd.service`**.
* **Файл конфигурации SSH-сервера (пункт 4):**
  В используемом дистрибутиве ALT Linux основной файл конфигурации SSH-сервера расположен по пути **`/etc/openssh/sshd_config`** (в большинстве других дистрибутивов Linux — `/etc/ssh/sshd_config`).
* **Команда подключения к предоставленному серверу (пункт 5):**
  Подключение к учебной виртуальной машине через промежуточный шлюз (jump-хост) выполняется командой:
  `ssh -J student15@ternar.io:8054 student@192.168.6.115`
* **Почему постоянный вход под `root` (`PermitRootLogin yes`) нежелателен (пункт 6):**
  Учётная запись `root` существует в каждой системе Linux и обладает неограниченными правами. Если прямой вход под `root` по сети разрешён постоянно, злоумышленники и боты знают точный логин администратора и могут непрерывно подбирать пароль (brute-force), а в случае взлома сразу получают полный контроль над сервером. Кроме того, при работе нескольких администраторов под общим `root` невозможно отследить в журналах, кто именно выполнил действие. Безопасная практика — запрещать прямой вход `root` (`PermitRootLogin no`), входить под обычным пользователем и повышать права через `sudo`.
* **Что хранится в файле `known_hosts` (пункт 11):**
  Файл `~/.ssh/known_hosts` на стороне клиента хранит **публичные криптографические ключи (отпечатки)** удалённых серверов, к которым пользователь ранее подключался. При каждом последующем подключении SSH-клиент сверяет ключ сервера с записью в `known_hosts`. Если ключ внезапно изменился, клиент выводит предупреждение о возможной атаке «человек посередине» (MITM / подмене сервера) и блокирует соединение.

---

## 2. Практика 1: Временное разрешение входа `root` и ограничение попыток входа (пункты 6, 7, 13)

**Команды:**
```bash
# 1. Создаём резервную копию исходного конфига и задаём пароль для root для проверки
sudo cp /etc/openssh/sshd_config /etc/openssh/sshd_config.bak
echo "root:RootPass2026!" | sudo chpasswd

# 2. Временно разрешаем вход root (PermitRootLogin yes) и ограничиваем ошибки входа (MaxAuthTries 2)
sudo sed -i '/^#*PermitRootLogin/d;/^#*MaxAuthTries/d' /etc/openssh/sshd_config
echo -e "\nPermitRootLogin yes\nMaxAuthTries 2" | sudo tee -a /etc/openssh/sshd_config

# 3. Проверяем конфигурацию на синтаксические ошибки ДО перезапуска (пункт 13) и перезапускаем sshd
sudo sshd -t && echo "Конфигурация sshd корректна"
sudo systemctl restart sshd

# 4. Проверяем действующие параметры через sshd -T и демонстрируем вход под root
sudo sshd -T | grep -E "^(permitrootlogin|maxauthtries) "
sshpass -p 'RootPass2026!' ssh -o StrictHostKeyChecking=no root@127.0.0.1 "whoami && hostname"

# 5. Возвращаем безопасное значение PermitRootLogin no, проверяем конфиг и перезапускаем sshd
sudo sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep "^permitrootlogin "
```

**Результат:**
```text
[student@student-15 ~]$ sudo cp /etc/openssh/sshd_config.bak /etc/openssh/sshd_config && sudo sed -i '1i PermitRootLogin yes\nMaxAuthTries 2' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd
[student@student-15 ~]$ sudo sshd -T | grep -E "^(permitrootlogin|maxauthtries) "
maxauthtries 2
permitrootlogin yes
[student@student-15 ~]$ sshpass -p 'RootPass2026!' ssh -o StrictHostKeyChecking=no root@127.0.0.1 "whoami && hostname"
root
student-15
[student@student-15 ~]$ sudo sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd && sudo sshd -T | grep "^permitrootlogin "
permitrootlogin no

```

**Пояснение:**
* Перед каждым перезапуском службы мы проверяли файл `/etc/openssh/sshd_config` командой **`sudo sshd -t`** (*test*). Отсутствие ошибок и код возврата `0` гарантируют, что в конфигурации нет синтаксических опечаток.
* Директива **`MaxAuthTries 2`** ограничила допустимое количество ошибок аутентификации до разрыва соединения значением `2` (вместо стандартного `6`).
* После демонстрации успешного подключения от имени `root` (`whoami` вернул `root`) мы вернули безопасное значение **`PermitRootLogin no`** и проверили активную конфигурацию через `sudo sshd -T`.

---

## 3. Практика 2: Создание `ssh-user`, подключение, ограничение входа и проверка `known_hosts` (пункты 8–10, 12)

**Команды:**
```bash
# 1. Создаём пользователя ssh-user, задаём пароль и проверяем вход по SSH
sudo useradd -m -s /bin/bash ssh-user
echo "ssh-user:UserPass2026!" | sudo chpasswd
sshpass -p 'UserPass2026!' ssh -o StrictHostKeyChecking=no ssh-user@127.0.0.1 "whoami"

# 2. Ограничиваем пользователю ssh-user вход по SSH с помощью директивы DenyUsers
echo "DenyUsers ssh-user" | sudo tee -a /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo sshd -T | grep "^denyusers "

# 3. Проверяем, что вход для ssh-user теперь заблокирован (ожидаем Permission denied)
sshpass -p 'UserPass2026!' ssh -o StrictHostKeyChecking=no ssh-user@127.0.0.1 "whoami" || echo "Вход заблокирован!"

# 4. Находим запись о хосте в файле ~/.ssh/known_hosts
grep "127.0.0.1" ~/.ssh/known_hosts

# 5. Возвращаем исходный конфиг sshd_config и удаляем тестового пользователя
sudo mv /etc/openssh/sshd_config.bak /etc/openssh/sshd_config
sudo sshd -t && sudo systemctl restart sshd
sudo userdel -r ssh-user
```

**Результат:**
```text
[student@student-15 ~]$ sudo useradd -m -s /bin/bash ssh-user && echo "ssh-user:UserPass2026!" | sudo chpasswd && sshpass -p 'UserPass2026!' ssh -o StrictHostKeyChecking=no ssh-user@127.0.0.1 "whoami"
ssh-user
[student@student-15 ~]$ sudo sed -i '1i DenyUsers ssh-user' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd && sudo sshd -T | grep "^denyusers "
denyusers ssh-user
[student@student-15 ~]$ (sshpass -p 'UserPass2026!' ssh -o StrictHostKeyChecking=no ssh-user@127.0.0.1 "whoami" || echo "Вход заблокирован!") && grep "127.0.0.1" ~/.ssh/known_hosts
ssh: Permission denied, please try again.
Вход заблокирован!
127.0.0.1 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMPBGB2dqlVlE9L31NNACi+AzILFBX8OUkCWWMalsxCV
127.0.0.1 ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCtNr49FmMQUEobAGoR0GnbkaqqgQaWDLa4kjOxNrCGe5L9ppJl4+GTme9M+c9Neoh4NOTFmUSCG+4hssJ6NjH/XxLgNcx9DzoDc7g0+apwRDhClsQ6Zk5sY9EmpwWHzz0wNhWTNbnH4DKK3vpRKxZH1MlBh2sbRE81K/JUhJpQXrf34LmOWFUX18DxUnvzM6wt/srLU7HVaImwoyrv88quMq3x1aT+ZWAAuQsZWveTOiKEbp1q6m0DVBsIUg/hy8/wOAv5vSkhY7JF/FJqiGq1dpzS8c7aMS1EuDs8BKE7+HYKPAbpgJh6f5q4snGemFzfZFxjD3WrviYa0I5lpa4vOySleXZ5Sip3ivnrXoD2BYanoKOHrVppXtD3rTDPla8hMvWceafX2sGinmJfFPCYNdexv6zT/nvtC7lc+MwJNCH+/BxEKQfToVJ3HOA7VupUVK50aTRY1Y9oReGEOb+u4EVKGTs9eJ0pmw5iTUGl7G4JbYv/rNKdOdgwCttDi2s=
127.0.0.1 ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBIiAmB5GLMlBZ5qb7uGaOqSFZl4JktZDHakil/Dci8tz9gvSwGHUyzyr8aPbEj0+v3n6Abgv2kp3ieDn1vp6X2E=
[student@student-15 ~]$ sudo mv /etc/openssh/sshd_config.bak /etc/openssh/sshd_config && sudo rm -f /etc/openssh/sshd_config.d/00-lab.conf && sudo sshd -t && sudo systemctl restart sshd && sudo userdel -r ssh-user

```

**Пояснение, как именно ограничен вход (пункт 10) и работа с `known_hosts`:**
* **Способ ограничения входа:** В конфигурационный файл `/etc/openssh/sshd_config` добавлена директива **`DenyUsers ssh-user`**, которая явно запрещает демону `sshd` принимать любые SSH-подключения от указанного пользователя (независимо от правильности пароля или наличия SSH-ключей). После проверки синтаксиса (`sshd -t`) и перезапуска службы попытка входа завершилась отказом (`Permission denied`).
* **Запись в `known_hosts` (пункт 12):** При первом подключении к `127.0.0.1` клиент автоматически сохранил публичный ключ хоста в файл `~/.ssh/known_hosts`, что подтвердила команда `grep "127.0.0.1" ~/.ssh/known_hosts`.
