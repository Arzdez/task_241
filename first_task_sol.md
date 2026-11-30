# Первое самостоятельное задание с пары

## 1) Установить пакеты `samba`, `bind`, `bind-utils` и любой Python-модуль.

В ALT Linux менеджер пакетов - `apt-get` (APT-RPM), а база установленных пакетов - `rpm`.

```bash
sudo apt-get update
```

![alt text](image.png)

`apt-get update` - обновляет списки пакетов.

```bash
sudo apt-get install -y samba bind bind-utils python3-module-requests
```

Начало установки:

![alt text](image-1.png)

Конец установки:

![alt text](image-2.png)

`apt-get install` - устанавливает пакеты.

`-y` - флаг автоматического подтверждения (yes).


## 2) Для каждого установленного пакета вывести:

### 2.1) версию;

```bash
rpm -q samba bind bind-utils python3-module-requests
```

![alt text](image-3.png)

`rpm -q` - показывает информацию об установленных пакетах (имя, версию и релиз).

| № | Пакет | Назначение |
|---|-------|-----------|
| 1 | `samba` | файловый сервер SMB/CIFS (службы `smb`, `nmb`) |
| 2 | `bind` | DNS-сервер (служба `bind`, процесс `named`) |
| 3 | `bind-utils` | утилиты `dig`, `nslookup`, `host` |
| 4 | `python3-module-requests` | Python-модуль HTTP-запросов |



### 2.2) список файлов, принадлежащих пакету;

```bash
rpm -ql samba | head -n 3
rpm -ql bind | head -n 3
rpm -ql bind-utils | head -n 3
rpm -ql python3-module-requests | head -n 3
```

![alt text](image-4.png)

`rpm -ql` - выводит файлы, которые входят в пакет (выводим 3 файла, так как экран не бесконечный).

### 2.3) зависимости пакета.

```bash
rpm -qR samba | head -n 3
rpm -qR bind | head -n 3
rpm -qR bind-utils | head -n 3
rpm -qR python3-module-requests | head -n 3
```

![alt text](image-5.png)

`rpm -qR` - выводит зависимости пакета (выводим 3 зависимости, так как экран не бесконечный).

## 3) Проверить службы, относящиеся к установленным пакетам. Если нужная служба не запущена — запустить её и добавить в автозагрузку.

У `bind-utils` и Python-модуля служб нет. Службы есть у `samba` и `bind`.

Найдём юниты:

```bash
systemctl list-unit-files | grep -Ei 'smb|nmb|bind|named'
```

![alt text](image-6.png)

`systemctl list-unit-files | grep -Ei 'smb|nmb|bind|named'` - показывает все unit-файлы systemd и отфильтровывает те, в имени которых встречается smb, nmb, bind или named.

В ALT Linux это обычно `smb.service`, `nmb.service`, `bind.service`.

Проверка статуса до запуска:

```bash
systemctl status smb --no-pager
systemctl status nmb --no-pager
systemctl status bind --no-pager
```

![alt text](image-7.png)

`systemctl status название юнита` - выводит состояние службы (юнита).

`--no-pager` - отключить постраничный просмотр.

Все 3 службы inactive (dead) (служба отключена) и enabled: disabled (автозагрузка отключена).

Классический способ запуска и включения автозапуска (две команды):

```bash
sudo systemctl start bind
sudo systemctl enable bind
systemctl status bind --no-pager
```

![alt text](image-8.png)

`systemctl start` - включает службу.

`systemctl enable` - включает автозапуск службы.

### 3.1) Можно ли включить службу и добавить её в автозагрузку одной командой?

Да, можно, ключ `--now` запускает службу и включает автозагрузку одновременно:

```bash
sudo systemctl enable --now smb
sudo systemctl enable --now nmb
systemctl status smb --no-pager
systemctl status nmb --no-pager
```

![alt text](image-9.png)

![alt text](image-10.png)

`systemctl enable --now` - запускает сервис и включает автозагрузку одновременно.

## 4) Найти и вывести конфигурационные файлы пакетов, у которых они есть.

```bash
rpm -qc samba
rpm -qc bind
rpm -qc bind-utils
rpm -qc python3-module-requests
```

![alt text](image-11.png)

`rpm -qc` - выводит конфигурационные файлы пакетов.

Таких файлов нет у `bind-utils` и `python3-module-requests`.

### Посмотрим фрагмент конфигурации `rndc.conf` (первые 20 строк):

```bash
sudo head -n 20 /etc/rndc.conf
```

![alt text](image-12.png)

Путь конфигурационного файла `/etc/rndc.conf`.

## 5) Для одной из служб:

### 5.1) показать её текущий статус;

```bash
systemctl status bind --no-pager
```

![alt text](image-13.png)

Команда показывает статус службы `bind`.

### 5.2) показать последние записи из журнала;

```bash
journalctl -u bind -n 20 --no-pager
```

![alt text](image-14.png)

![alt text](image-15.png)

`journalctl -u имя инита` - показывает логи службы.

`-u` - флаг имени юнита.

`-n` - флаг количества последних строк журнала.

### 5.3) определить, под каким пользователем она работает.

Способ 1 — по процессу (процесс службы `bind` называется `named`):

```bash
ps -o user,pid,cmd -C named
```

![alt text](image-16.png)

`ps` - команда просмотра процессов.

`-o` - флаг задания своего формата вывода (в данном случае - `-o user,pid,cmd`).

`-C` - фильтр по точному имени процесса.

Способ 2 — через systemd:

```bash
systemctl show bind -p MainPID -p User -p ExecStart --no-pager
```

![alt text](image-17.png)

`systemctl show имя юнита` - для указанного процесса выводит то, что будет прописано через `-p`, например, `-p MainPID` - `PID` главного процесса службы, `-p User` - пользователь, под которым работает служба, `-p ExecStart` - команда запуска.

## Вывод

* Установка пакета (`apt-get install`) — размещает файлы в системе (программы, конфиги, юнит-файлы) и регистрирует пакет в базе RPM. Сама по себе установка службу не запускает.

* Запуск службы (`systemctl start`) — создаёт работающий процесс прямо сейчас; после перезагрузки службу придётся запускать снова.

* Автозапуск (`systemctl enable`) — создаёт ссылку в `*.target.wants`, благодаря которой служба стартует при загрузке системы; текущее состояние (запущена или нет) при этом не меняется.

* Это три независимые операции: пакет может быть установлен, но служба остановлена и без автозагрузки, и наоборот. Команда `systemctl enable --now` объединяет запуск и автозапуск, но установку пакета не заменяет.