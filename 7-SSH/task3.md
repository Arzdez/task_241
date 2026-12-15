# ключи SSH и отказ от паролей

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/7-SSH/task3.md)

## 1. что такое SSH-ключи и зачем они нужны?

При входе клиент подписывает данные сеанса приватным ключом. Сервер проверяет подпись открытым ключом из списка разрешённых для пользователя. Приватный ключ остаётся у клиента.

## 2. как создать пару ключей?

`ssh-keygen -t ed25519` создаёт пару Ed25519. Ключ `-f` задаёт путь к приватному файлу, к имени открытого файла автоматически добавляется `.pub`. Параметр `-N ''` в примере задаёт пустую парольную фразу для приватного ключа.

```bash
ssh-keygen -q -t ed25519 -N '' -f ~/.ssh/aos_keys_ed25519
```

## 3. где находится созданная пара Ed25519?

Файл с `.pub` — открытый ключ. Файл без суффикса — приватный, с режимом `600`.

```bash
stat -c '%a %U %n' /home/lab/.ssh/aos_keys_ed25519 /home/lab/.ssh/aos_keys_ed25519.pub
```

```text
600 lab /home/lab/.ssh/aos_keys_ed25519
644 lab /home/lab/.ssh/aos_keys_ed25519.pub
```

## 4. как скопировать открытый ключ на сервер?

`ssh-copy-id` добавил открытый ключ в `authorized_keys` пользователя на сервере.

```bash
ssh-copy-id -i /home/lab/.ssh/aos_keys_ed25519.pub -p 2220 aos-keyonly@127.0.0.1
```

```text
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/home/lab/.ssh/aos_keys_ed25519.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys

Number of key(s) added: 1

Now try logging into the machine, with: "ssh -i /home/lab/.ssh/aos_keys_ed25519 -p 2220 -o 'UserKnownHostsFile=/home/lab/.ssh/aos_known_hosts' -o 'StrictHostKeyChecking=yes' -o 'PreferredAuthentications=password' 'aos-keyonly@127.0.0.1'"
and check to make sure that only the key(s) you wanted were added.
```

## 5. запрашивается ли пароль учётной записи при входе по ключу?

Вход прошёл без пароля учётной записи.

```bash
ssh -i ~/.ssh/aos_keys_ed25519 -o UserKnownHostsFile=~/.ssh/aos_known_hosts -p 2220 aos-keyonly@127.0.0.1 id -un
```

```text
aos-keyonly
```

## 6. какие права у .ssh и authorized_keys?

Режим `700` даёт только владельцу право читать, изменять и открывать каталог `.ssh`. Режим `600` даёт только владельцу права чтения и записи файла `authorized_keys`. В выводе `stat` дополнительно проверил владельца.

```bash
stat -c '%a %U %n' /home/aos-keyonly/.ssh /home/aos-keyonly/.ssh/authorized_keys
```

```text
700 aos-keyonly /home/aos-keyonly/.ssh
600 aos-keyonly /home/aos-keyonly/.ssh/authorized_keys
```

## 7. как отключить вход по паролю и оставить ключи?

Оставил вход по ключам. Отключил и обычный пароль, и ввод пароля через keyboard-interactive.

```bash
/usr/sbin/sshd -t -f /etc/ssh/aos-target.conf
kill -HUP "$(cat /run/aos-ssh-target.pid)"
/usr/sbin/sshd -T -f /etc/ssh/aos-target.conf | grep -E "^(pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication) "
```

```text
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
```

## 8. можно ли открыть второй сеанс, пока первый работает?

Вошёл по ключу во второй сеанс. Первый всё ещё работал.

```bash
cat /tmp/tmp.KamVvNKBnq/first
```

```text
first session ready
```

```bash
ssh -i ~/.ssh/aos_keys_ed25519 -o UserKnownHostsFile=~/.ssh/aos_known_hosts -p 2220 aos-keyonly@127.0.0.1 'id -un; hostname'
```

```text
aos-keyonly
aos-debian13
```

```bash
cat /tmp/tmp.KamVvNKBnq/first
```

```text
first session ready
first session still alive
```

## 9. как убедиться, что сервер отвергает пароль?

Для проверки клиент попытался использовать метод `password`. Сервер предложил только `publickey`, поэтому до ввода пароля дело не дошло. Код выхода `255` показал, что SSH-сеанс не установился.

```bash
ssh -vv -o PubkeyAuthentication=no -o PreferredAuthentications=password -p 2220 aos-keyonly@127.0.0.1
```

```text
debug1: Authentications that can continue: publickey
aos-keyonly@127.0.0.1: Permission denied (publickey).
exit=255
```
