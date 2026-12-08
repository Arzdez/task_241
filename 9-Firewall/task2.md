# Открываем firewalld



## 1. Установка и запуск firewalld

Установлен пакет `firewalld` версии `2.5.2-alt1`.

Запуск и добавление в автозагрузку:

```bash
sudo systemctl enable --now firewalld.service
```

Проверка состояния:

```bash
sudo firewall-cmd --state
```

Результат: `running`.

Служба `iptables` отключена, чтобы управление правилами осуществлял firewalld:

```bash
sudo systemctl disable --now iptables.service
```

## 2. Определение активной зоны

Активная зона - `public`. Сетевой интерфейс - `eth0`.

Проверка:

```bash
sudo firewall-cmd --get-active-zones
```

Интерфейс `eth0` привязан к зоне `public`.

## 3. Настройка разрешённых служб

В конфигурации зоны `public` уже присутствовала служба SSH. Её наличие проверено:

```bash
sudo firewall-cmd --zone=public --query-service=ssh
```

Результат: `yes`.

Команда добавления SSH, если служба отсутствует:

```bash
sudo firewall-cmd --permanent --zone=public --add-service=ssh
```

Для разрешения Samba использована команда:

```bash
sudo firewall-offline-cmd --zone=public --add-service=samba
```

Результат: `success`.

Проверка Samba:

```bash
sudo firewall-cmd --zone=public --query-service=samba
```

Результат: `yes`.

Служба Samba разрешает порты TCP 139 и 445.

## 4. Проверка добавления TCP-порта

В качестве теста временно добавлен порт 8081:

```bash
sudo firewall-cmd --zone=public --add-port=8081/tcp
```

Результат: `success`.

Проверка:

```bash
sudo firewall-cmd --zone=public --list-ports
```

Вывод: `8081/tcp`.

После проверки порт удалён:

```bash
sudo firewall-cmd --zone=public --remove-port=8081/tcp
```

Результат: `success`.

В итоговой конфигурации список дополнительных портов пуст.

## 5. Проверка Samba

Локальное подключение к общей папке `public` проверено командой:

```bash
smbclient //localhost/public -N -c 'ls'
```

Команда успешно выполнилась и показала содержимое общей папки.

Проверка TCP-порта 445 с Windows командой `Test-NetConnection` не прошла. Клиент Windows имел адрес `192.168.31.45`, сервер - `192.168.6.119`. Прямое сетевое подключение из Windows не подтверждено; вероятно, требуется настройка маршрутизации между подсетями.

## 6. Проверка текущей и постоянной конфигурации

Текущая конфигурация:

```bash
sudo firewall-cmd --zone=public --list-all
```

Постоянная конфигурация:

```bash
sudo firewall-cmd --permanent --zone=public --list-all
```

В обеих конфигурациях указаны:

- зона `public`;
- интерфейс `eth0`;
- службы `dhcpv6-client`, `samba`, `ssh`;
- дополнительные порты отсутствуют.

Изменения сохранены:

```bash
sudo firewall-cmd --runtime-to-permanent
```

Результат: `success`.

## 7. Определение используемого backend

Проверка конфигурации:

```bash
sudo grep '^FirewallBackend=' /etc/firewalld/firewalld.conf
```

Результат:

```text
FirewallBackend=nftables
```

Используемый механизм фильтрации - **nftables**.

## 8. Проверка сохранения настроек

Выполнена перезагрузка конфигурации:

```bash
sudo firewall-cmd --reload
```

Результат: `success`.

Повторная проверка:

```bash
sudo firewall-cmd --zone=public --list-all
```

После перезагрузки конфигурации зона `public` осталась активной, интерфейс `eth0` сохранился, службы `ssh` и `samba` остались разрешёнными. Тестовый порт 8081 отсутствует.

