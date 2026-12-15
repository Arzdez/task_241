# настраиваем SSH

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/7-SSH/task1.md)

## 1. какой порт SSH использует по умолчанию?

SSH по умолчанию использует TCP-порт 22. `sshd -T` выводит итоговые параметры сервера с учётом конфигурации и значений по умолчанию. Фильтр `grep "^port "` оставил строку с портом.

```bash
/usr/sbin/sshd -T | grep "^port "
```

```text
port 22
```

## 2. как изменить порт SSH?

Порт задаётся директивой `Port`. В отдельном экземпляре изменил его с 2201 на 2220. `ss -ltn` показывает слушающие TCP-сокеты. `kill -HUP` попросил этот процесс перечитать файл.

```bash
/usr/sbin/sshd -t -f /etc/ssh/aos-target.conf
ss -ltn '( sport = :2201 )'
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:Port
LISTEN 0      128        127.0.0.1:2201      0.0.0.0:*
```

```sshconfig
Port 2220
```

```bash
/usr/sbin/sshd -t -f /etc/ssh/aos-target.conf
kill -HUP "$(cat /run/aos-ssh-target.pid)"
ss -ltn '( sport = :2220 )'
```

```text
State  Recv-Q Send-Q Local Address:Port Peer Address:Port
LISTEN 0      128        127.0.0.1:2220      0.0.0.0:*
```

## 3. какая служба принимает входящие подключения?

Подключения принимает серверный процесс `sshd`. Для `ssh.service` свойство `MainPID` показывает его PID, а `FragmentPath` — путь к файлу unit, из которого systemd загрузил описание службы.

```bash
systemctl show ssh.service -p FragmentPath -p MainPID
```

```text
MainPID=626
FragmentPath=/usr/lib/systemd/system/ssh.service
```

## 4. где лежит конфигурация SSH-сервера?

Основной файл — `/etc/ssh/sshd_config`. В опыте отдельный файл передан ключом `-f`.

## 5. удалось ли подключиться к выданному серверу?

Через порт 8054 вход не прошёл. Через шлюз на 8053 вошёл на ALT Regular. Адреса и логины скрыты.

```console
$ ssh -J <пользователь>@<шлюз>:8054 <пользователь>@<учебный-сервер>
```

```text
kex_exchange_identification: read: Connection reset by peer
SSH exit=255
```

```console
$ ssh -F <конфиг> aos-university
```

```text
Система: ALT Regular
x86_64
Аутентификация на цели через ProxyJump подтверждена.
SSH exit=0
```

## 6. как временно разрешить root вход и вернуть безопасное значение?

`PermitRootLogin prohibit-password` разрешил вход root по ключу. После возврата `PermitRootLogin no` клиент получил отказ.

```bash
ssh -i ~/.ssh/aos_client -o UserKnownHostsFile=~/.ssh/aos_known_hosts -p 2220 root@127.0.0.1 id -un
```

```text
root
```

```bash
/usr/sbin/sshd -t -f /etc/ssh/aos-target.conf
kill -HUP "$(cat /run/aos-ssh-target.pid)"
ssh -i ~/.ssh/aos_client -o UserKnownHostsFile=~/.ssh/aos_known_hosts -p 2220 root@127.0.0.1 id -un
```

```text
root@127.0.0.1: Permission denied (publickey,password).
exit=255
```

## 7. как ограничить число попыток аутентификации?

`MaxAuthTries 3` ограничил число неудачных попыток в одном соединении.

```bash
/usr/sbin/sshd -T -f /etc/ssh/aos-target.conf | grep -E "^(port|maxauthtries|permitrootlogin) "
```

```text
port 2220
maxauthtries 3
permitrootlogin no
```

## 8. как создать ssh-user и проверить вход?

Создал `ssh-user` и проверил вход. `install -m 644` скопировал открытый ключ и задал режим файла.

```bash
useradd -m -s /bin/bash ssh-user
install -m 644 /home/lab/.ssh/aos_client.pub /etc/ssh/aos-keys/ssh-user
ssh -i ~/.ssh/aos_client -o UserKnownHostsFile=~/.ssh/aos_known_hosts -p 2220 ssh-user@127.0.0.1 id -un
```

```text
ssh-user
```

## 9. как ограничить вход ssh-user?

`DenyUsers ssh-user` запретил вход этой учётной записи.

```bash
/usr/sbin/sshd -t -f /etc/ssh/aos-target.conf
kill -HUP "$(cat /run/aos-ssh-target.pid)"
```

## 10. как доказать, что ограничение сработало?

Повторный вход завершился отказом. Параметр виден в `sshd -T`.

```bash
ssh -i ~/.ssh/aos_client -o UserKnownHostsFile=~/.ssh/aos_known_hosts -p 2220 ssh-user@127.0.0.1 id -un
```

```text
ssh-user@127.0.0.1: Permission denied (publickey,password).
exit=255
```

```bash
/usr/sbin/sshd -T -f /etc/ssh/aos-target.conf | grep "^denyusers "
```

```text
denyusers ssh-user
```

## 11. что хранится в known_hosts?

`known_hosts` хранит открытые ключи серверов. Клиент проверяет по ним подлинность узла.

## 12. как найти запись целевого сервера?

Для нестандартного порта запись ищется как `[адрес]:порт`. Команда `ssh-keygen -F` нашла её в указанном файле `known_hosts`, а `ssh-keygen -lf` вычислила отпечаток ключа. Такой же отпечаток получился у открытого ключа сервера.

```bash
ssh-keygen -F "[127.0.0.1]:2220" -f /home/lab/.ssh/aos_known_hosts | ssh-keygen -lf -
```

```text
256 SHA256:WHnhgmRsmb3mV2gS04f7MTyZHlBFMg3de0FOk8OzhTg [127.0.0.1]:2220 (ED25519)
```

```bash
ssh-keygen -lf /etc/ssh/aos_target_ed25519.pub
```

```text
256 SHA256:WHnhgmRsmb3mV2gS04f7MTyZHlBFMg3de0FOk8OzhTg root@aos-debian13 (ED25519)
```

## 13. как проверить конфигурацию перед применением?

`sshd -t` проверяет конфигурацию перед перечитыванием. При успехе сообщения нет.

```bash
/usr/sbin/sshd -t -f /etc/ssh/aos-target.conf
```
