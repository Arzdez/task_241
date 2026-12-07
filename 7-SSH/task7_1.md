# Практическая работа №7 (Часть 1): Настройка и безопасность SSH-сервера

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Базовые параметры работы SSH-сервера и подключение
* **Порт по умолчанию:** протокол SSH использует TCP-порт **`22`** (в текущей лабораторной среде для проброса через промежуточный шлюз `ternar.io` используется порт `8053`, а на самой целевой ВМ `192.168.6.122` служба слушает стандартный порт `22`).
* **Можно ли изменить порт и как?** Да, порт можно изменить на любой свободный нестандартный порт (например, `2222`), указав директиву `Port 2222` в конфигурационном файле SSH-сервера, проверив синтаксис (`sudo sshd -t`), обновив правила межсетевого экрана (firewall) и перезапустив службу (`sudo systemctl restart sshd`).
* **Служба, обрабатывающая входящие SSH-подключения:** системный демон **`sshd`** (юнит `sshd.service`).
* **Файл конфигурации SSH-сервера:** в используемом дистрибутиве ALT Linux основной конфигурационный файл расположен по пути **`/etc/openssh/sshd_config`** (в ряде других дистрибутивов — `/etc/ssh/sshd_config`).
* **Команда подключения к предоставленному серверу:**
  ```bash
  ssh -o ProxyJump=student22@ternar.io:8053 student@192.168.6.122
  ```

---

## 2. Временное разрешение входа `root` и возврат безопасной настройки
1. В начале конфигурационного файла `/etc/openssh/sshd_config` была временно добавлена директива **`PermitRootLogin yes`**, выполнена проверка синтаксиса и перезапуск `sshd`.
2. Выполнено тестовое подключение от имени `root`, подтвердившее доступ с идентификатором `uid=0(root)`.
3. После проверки параметр возвращён в безопасное значение **`PermitRootLogin no`** (подтверждено выводом `sshd -T`).

### Почему постоянный `root-login` по SSH нежелателен?
* **Избыточные привилегии:** при компрометации сессии злоумышленник сразу получает неограниченный контроль над всей системой.
* **Сложность аудита (обезличенность):** если несколько администраторов входят напрямую под `root`, в журналах невозможно отследить, кто именно выполнил конкретное действие. При входе под личной учётной записью с последующим повышением прав через `sudo` каждое действие фиксируется в логах с привязкой к конкретному пользователю.
* **Риск перебора паролей (brute-force):** имя `root` заранее известно всем атакующим и является главной целью автоматизированных атак.

```text
[student@student-22 ~]$ sudo cp /etc/openssh/sshd_config.bak /etc/openssh/sshd_config && sudo sed -i '1i PermitRootLogin yes' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd && sudo sshd -T | grep "^permitrootlogin"
permitrootlogin yes

[student@student-22 ~]$ ssh -o StrictHostKeyChecking=no root@localhost "whoami && id"
root@localhost's password:
root
uid=0(root) gid=0(root) groups=0(root),1(bin),2(daemon),3(sys),4(adm),6(disk),10(wheel),19(proc)

[student@student-22 ~]$ sudo sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' /etc/openssh/sshd_config && sudo sshd -t && sudo systemctl restart sshd && sudo sshd -T | grep "^permitrootlogin"
permitrootlogin no
```

---

## 3. Ограничение количества ошибок аутентификации и создание пользователя `ssh-user`
* Для уменьшения допустимого числа неудачных попыток ввода пароля за одно соединение (по умолчанию `6`) в `/etc/openssh/sshd_config` установлена директива **`MaxAuthTries 3`**.
* Создан пользователь **`ssh-user`** (`sudo useradd -m -s /bin/bash ssh-user`), задан пароль и выполнена успешная проверка входа по SSH.

```text
[student@student-22 ~]$ sudo useradd -m -s /bin/bash ssh-user && echo "ssh-user:Student2026!" | sudo chpasswd && grep "^ssh-user:" /etc/passwd
ssh-user:x:1003:1003::/home/ssh-user:/bin/bash

[student@student-22 ~]$ ssh -o StrictHostKeyChecking=no ssh-user@localhost "whoami && hostname"
ssh-user@localhost's password:
ssh-user
student-22
```

---

## 4. Ограничение подключения для `ssh-user` и проверка конфигурации `sshd`
* **Как ограничен вход:** в `/etc/openssh/sshd_config` добавлена директива **`DenyUsers ssh-user`** (альтернативный вариант — использование белого списка `AllowUsers student` или группы `DenyGroups`). При наличии имени пользователя в списке `DenyUsers` демон `sshd` отклоняет его аутентификацию даже при вводе верного пароля или наличии ключа.
* **Проверка конфигурации на ошибки до перезапуска:** выполнена командой **`sudo sshd -t`** (ключ `-t` запускает режим тестирования синтаксиса; пустой вывод и код возврата `0` подтверждают отсутствие ошибок в конфигурационном файле).

```text
[student@student-22 ~]$ sudo sed -i '1i MaxAuthTries 3\nDenyUsers ssh-user' /etc/openssh/sshd_config && sudo sshd -t && echo "Syntax OK (exit code: $?)" && sudo systemctl restart sshd && sudo sshd -T | grep -E "^(port|permitrootlogin|maxauthtries|denyusers)"
Syntax OK (exit code: 0)
port 22
maxauthtries 3
permitrootlogin no
denyusers ssh-user
```

---

## 5. Назначение файла `known_hosts` и запись ключа хоста
* **Что хранится в файле `~/.ssh/known_hosts`?**
  В файле `known_hosts` хранятся открытые криптографические ключи (отпечатки) удалённых SSH-серверов, к которым ранее подключался пользователь. При каждом последующем подключении SSH-клиент сверяет ключ сервера с сохранённым значением в `known_hosts`, что защищает от атак типа **«человек посередине» (MITM)** и подмены сервера.

### Записи ключей хоста из `~/.ssh/known_hosts`:
```text
[student@student-22 ~]\$ cat ~/.ssh/known_hosts
localhost ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM00VLvi9fu/1huqFSK3hOCx5LLrfQsdO/75/xufQ+Xh
localhost ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCU1mzqACgFc3/8QtOmccQ8kXJOJ2YVcyKCKgg1RuUWfmiAgENCeuvJB4BRm3PAqjvykMWE5S69/wwRggyBUS3hqZPb+IqV1mnbIxEOZhpy7xPOpFOw/lru2mlnB7KI12LW/IMkNeY8MxTDSB7WXvgZzKCQ+EKm5DlCHNTiGv1EFsi/bIar8CLPAAG50RL7GF0cBhZ0iICy/4icEv8sRb8BOaO3x7KHGf6czYZGNapleQ+TBiNQtMyuRakvT2wV6hxZz4rJRWfwWER3IfO+1VozgQmu9JB2x9VjE+ZnjRoLdJuYLuMCoV74kIYcq55ScTB3jy23jaBLHumQn4v/9qzlpu3jEq2xeQz22D9lTtddqLSuHBHUZtqGEYnTEuJWjLrIaA2OXjsyT6mHJh6qAS2+LKUQkhbdqYq5gH0lQ4X5p/AMifinCdihaaoheAEt4NwjLGx0DIQGPQmjPShO9dlG0fZYQPhi087DS+Slhsp9CjXQmVUSSkOA0Q+iEcT3NzM=
localhost ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBIud5c+67gxYOA8Se0Lzx7jbmTKyC5Bf3o0VjTzIQ80AL0xhDxHeJNgkoDww7eft/+CXGkMLmWhSLr/D6uKBU/c=
```
