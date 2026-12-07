# Практическая работа №7 (Часть 3): Аутентификация по SSH-ключам (`ed25519`)

**Выполнила:** Мукушева Анжела Михайловна, 241 группа  
**Логин:** student22  

---

## 1. Назначение SSH-ключей и генерация пары `ed25519`
* **Что такое SSH-ключи и зачем они нужны?**
  SSH-ключи — это пара криптографических ключей асимметричного шифрования (публичный и приватный), используемая для безопасной аутентификации на удалённом сервере без передачи пароля по сети. Они обеспечивают значительно более высокую криптостойкость по сравнению с обычными паролями, полностью защищают от перебора паролей (brute-force) и позволяют автоматизировать подключения.
* **Команда генерации пары ключей `ed25519`:**
  ```powershell
  ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\id_ed25519"
  ```
* **Где хранятся созданные файлы на клиентской машине:**
  * Приватный ключ: `C:\Users\PC\.ssh\id_ed25519` (`~/.ssh/id_ed25519`)
  * Публичный ключ: `C:\Users\PC\.ssh\id_ed25519.pub` (`~/.ssh/id_ed25519.pub`)

```text
PS C:\Users\PC> ssh-keygen -t ed25519 -f "\$env:USERPROFILE\.ssh\id_ed25519" -N '""'; Get-ChildItem "\$env:USERPROFILE\.ssh\id_ed25519*"
Generating public/private ed25519 key pair.
Your identification has been saved in C:\Users\PC\.ssh\id_ed25519
Your public key has been saved in C:\Users\PC\.ssh\id_ed25519.pub
The key fingerprint is:
SHA256:U3nyJ02Un0fCsyons9dvBo40QXpM5tsDVpooFI51mrQ pc@DESKTOP-NM91K95

    Каталог: C:\Users\PC\.ssh

Mode                 LastWriteTime         Length Name
----                 -------------         ------ ----
-a----        06.12.2026     15:14            411 id_ed25519
-a----        06.12.2026     15:14            101 id_ed25519.pub
```

---

## 2. Копирование публичного ключа на сервер, права доступа и проверка входа
* **Где хранится публичный ключ на сервере:** в файле **`/home/student/.ssh/authorized_keys`** (`~/.ssh/authorized_keys`).
* **Права доступа:** для корректной и безопасной работы OpenSSH строго требует, чтобы каталог `~/.ssh` был доступен только владельцу (`700` / `drwx------`), а файл `authorized_keys` не был доступен на запись посторонним (`600` / `-rw-------`).
* **Проверка входа по ключу:** при подключении командой `ssh lab-vm` пароль от целевой виртуальной машины (`student@192.168.6.122`) больше не запрашивается — аутентификация проходит автоматически по ключу.

```text
PS C:\Users\PC> Get-Content "\$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh lab-vm "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys && ls -ld ~/.ssh ~/.ssh/authorized_keys"
student22@ternar.io's password:
student@192.168.6.122's password:
drwx------ 2 student student 4096 Dec  6 11:05 /home/student/.ssh
-rw------- 1 student student  267 Dec  6 11:15 /home/student/.ssh/authorized_keys

PS C:\Users\PC> ssh lab-vm "whoami && hostname"
student22@ternar.io's password:
student
student-22
```

---

## 3. Отключение парольной аутентификации и проверка отказа без ключа
* В конфигурации SSH-сервера (`/etc/openssh/sshd_config` и `/etc/openssh/sshd_config.d/99-student-password.conf`) для параметра `PasswordAuthentication` установлено значение **`no`**, а также отключена интерактивная парольная аутентификация (`KbdInteractiveAuthentication no`, `UsePAM no`) при сохранении **`PubkeyAuthentication yes`**.
* После проверки синтаксиса (`sudo sshd -t`) и перезапуска службы (`sudo systemctl restart sshd`) попытка входа с отключённым ключом (`-o pubkeyauthentication=no`) была отклонена сервером с ошибкой **`Permission denied`**, тогда как вход по ключу в параллельной консоли продолжил работать штатно.

### Фрагмент конфигурации SSH-сервера:
```ini
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
UsePAM no
```

### Подтверждение действующих настроек и отказа при попытке входа без ключа:
```text
[student@student-22 ~]\$ sudo sed -i 's/PasswordAuthentication yes/PasswordAuthentication no/' /etc/openssh/sshd_config.d/99-student-password.conf && sudo sshd -t && sudo systemctl restart sshd && sleep 1 && sudo sshd -T | grep -E "^(passwordauthentication|pubkeyauthentication)" && ssh -o pubkeyauthentication=no -o batchmode=yes student@localhost 2>&1
pubkeyauthentication yes
passwordauthentication no
ssh: student@localhost: Permission denied (publickey,password,keyboard-interactive).
```

---

## 4. Почему приватный ключ нельзя передавать другим пользователям?
* **Приватный ключ (`id_ed25519`)** является прямым аналогом личного пароля или цифровой подписи владельца. Любой человек, получивший копию приватного ключа, сможет беспрепятственно входить от имени владельца на все серверы, где размещён соответствующий публичный ключ (`authorized_keys`).
* Передача приватного ключа нарушает персональную ответственность (аудит действий в логах теряет смысл, так как невозможно определить, кто именно подключился под одной учётной записью) и делает невозможным точечный отзыв доступа: при компрометации общего ключа придётся экстренно удалять его со всех серверов и заново перевыпускать ключи для всех легитимных пользователей.
