# открываем firewalld

[Исходное задание](https://github.com/Arzdez/task_241/blob/9d02aac2e919b0cca29119f5476b075ad5e7b1d4/9-Firewall/task2.md)

## 1. как установить и запустить firewalld?

Установил `firewalld`, затем включил и запустил службу.

```bash
apt-get install firewalld
```

```text
[фрагмент вывода]
firewalld is already the newest version (2.3.1-1+deb13u1).
```

```bash
systemctl enable --now firewalld
```

```text
Created symlink '/etc/systemd/system/dbus-org.fedoraproject.FirewallD1.service' -> '/usr/lib/systemd/system/firewalld.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/firewalld.service' -> '/usr/lib/systemd/system/firewalld.service'.
```

```bash
firewall-cmd --state
```

```text
running
```

## 2. какая зона активна и какой интерфейс к ней привязан?

Зона firewalld объединяет правила для выбранных интерфейсов или источников трафика. В опыте зона `aos-lab` привязана к `enp0s6`, поэтому её правила применялись к трафику лабораторной сети на этом интерфейсе.

```bash
firewall-cmd --get-active-zones
```

```text
aos-lab
  interfaces: enp0s6
public (default)
```

```bash
firewall-cmd --get-zone-of-interface=enp0s6
```

```text
aos-lab
```

## 3. проходит ли SSH до добавления сервиса?

С отдельного клиента SSH до добавления сервиса не прошёл.

```bash
ssh -i ~/.ssh/aos_lab_net -o UserKnownHostsFile=~/.ssh/aos_lab_known lab@192.168.76.10 'hostname; whoami'
```

```text
ssh: connect to host 192.168.76.10 port 22: No route to host
exit=255
```

## 4. как разрешить SSH и проверить подключение?

Добавил сервис `ssh`. Повторный вход прошёл.

```bash
firewall-cmd --zone=aos-lab --add-service=ssh
```

```text
success
```

```bash
ssh -i ~/.ssh/aos_lab_net -o UserKnownHostsFile=~/.ssh/aos_lab_known lab@192.168.76.10 'hostname; whoami'
```

```text
aos-debian13
lab
```

## 5. как посмотреть разрешённые сервисы и порты?

В выводе видны разрешённые сервисы и порты.

```bash
firewall-cmd --zone=aos-lab --list-all
```

```text
[фрагмент вывода]
aos-lab (active)
  interfaces: enp0s6
  services: 
  ports: 
```

```bash
firewall-cmd --zone=aos-lab --list-services
```

```text
samba ssh
```

## 6. можно ли разрешить доступ по имени сервиса?

Да. Определение сервиса связывает его имя с одним или несколькими портами и протоколами. Например, сервис `ssh` разрешает стандартный TCP-порт 22. `--list-services` показывает разрешения по именам сервисов, а `--list-ports` — порты, добавленные явно.

## 7. что произошло при обращении к Samba из лабораторной сети?

До разрешения Samba клиент не смог открыть ресурс `public`.

```bash
smbclient -N -U aosguest //192.168.76.10/public -c 'get info.txt /tmp/aos-fw-client.txt'
```

```text
do_connect: Connection to 192.168.76.10 failed (Error NT_STATUS_HOST_UNREACHABLE)
exit=1
```

## 8. как разрешить Samba и убедиться, что ресурс читается?

После разрешения Samba клиент прочитал `info.txt`.

```bash
firewall-cmd --zone=aos-lab --add-service=samba
```

```text
success
```

```bash
smbclient -N -U aosguest //192.168.76.10/public -c 'get info.txt /tmp/aos-fw-client.txt'
```

```text
getting file \info.txt of size 16 as /tmp/aos-fw-client.txt (15.6 KiloBytes/sec) (average 15.6 KiloBytes/sec)
```

```bash
cat /tmp/aos-fw-client.txt
```

```text
public resource
```

## 9. как добавить и удалить тестовый TCP-порт?

Добавил TCP-порт 18081, затем удалил. Список снова пуст.

```bash
firewall-cmd --zone=aos-lab --add-port=18081/tcp
```

```text
success
```

```bash
firewall-cmd --zone=aos-lab --list-ports
```

```text
18081/tcp
```

```bash
firewall-cmd --zone=aos-lab --remove-port=18081/tcp
```

```text
success
```

```bash
firewall-cmd --zone=aos-lab --list-ports
```

## 10. как сохранить изменения постоянно?

`--permanent` меняет сохранённую конфигурацию. Команды без этого ключа сразу меняют активные правила. Поэтому разрешения, проверенные в текущей конфигурации, отдельно добавил в постоянную.

```bash
firewall-cmd --permanent --zone=aos-lab --add-service=ssh
```

```text
success
```

```bash
firewall-cmd --permanent --zone=aos-lab --add-service=samba
```

```text
success
```

```bash
firewall-cmd --permanent --zone=aos-lab --list-all
```

```text
[фрагмент вывода]
aos-lab
  interfaces: enp0s6
  services: samba ssh
  ports: 
```

## 11. что сохранилось после перечитывания конфигурации?

`--reload` загрузил сохранённую конфигурацию в активные правила. Вывод `--list-all` после перечитывания показал оба сервиса в зоне `aos-lab`.

```bash
firewall-cmd --reload
```

```text
success
```

```bash
firewall-cmd --zone=aos-lab --list-all
```

```text
[фрагмент вывода]
aos-lab (active)
  interfaces: enp0s6
  services: samba ssh
  ports: 
```

## 12. какой backend указан у firewalld?

В конфигурации указан `nftables`.

```bash
grep '^FirewallBackend=' /etc/firewalld/firewalld.conf
```

```text
FirewallBackend=nftables
```
