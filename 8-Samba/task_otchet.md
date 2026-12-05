# Рассохацкий Вадим 241 группа
# Шарим

1) Установите пакет Samba.
2) Что такое общий сетевой ресурс и зачем он может быть нужен?
3) Создайте общую папку без пароля с доступом только на чтение.
4) Создайте общую папку с аутентификацией и правами на чтение и запись.
5) Создайте общую папку с доступом для отдельной группы с полными правами.
6) Создайте общий ресурс, для которого:
   - группа `teachers` имеет чтение и запись;
   - группа `students` имеет только чтение;
   - пользователи, не входящие в эти группы, не имеют доступа.
7) Проверьте доступ к ресурсу минимум от имени трёх разных пользователей.
8) Проверьте конфигурацию Samba штатной командой до перезапуска службы.
9) Покажите, какие TCP/UDP-порты слушает Samba после запуска.

## Критерий приёмки

В отчёте должны быть:
- команда установки Samba;
- фрагменты `smb.conf` для всех созданных ресурсов;
- пути к каталогам, опубликованным по SMB;
- команды создания пользователей и групп, использованных в задании;
- результаты проверки доступа от пользователя с полными правами;
- результаты проверки доступа от пользователя только с чтением;
- результат отказа в доступе для пользователя без разрешений;
- вывод встроенной проверки конфигурации Samba;
- список слушающих портов Samba.

---

# Отчёт по практической работе: шарим

## 1. Установка пакета Samba

Сначала проверяем, не установлена ли Samba, и узнаём версию системы:

```bash
rpm -q samba samba-client cifs-utils
head -3 /etc/os-release
```

```text
[student@student-25 ~]$ rpm -q samba samba-client cifs-utils
пакет samba не установлен
пакет samba-client не установлен
пакет cifs-utils не установлен
[student@student-25 ~]$ head -3 /etc/os-release
NAME="ALT Linux"
VERSION="20250612"
ID=altlinux
```

Устанавливаем сервер и клиент. Клиент `smbclient` понадобится для проверки доступа. Утилиты `testparm` и `pdbedit` входят в отдельный пакет `samba-common-tools`, поэтому он ставится тоже:

```bash
sudo apt-get install -y samba samba-client samba-common-tools
```

```text
[student@student-25 ~]$ sudo apt-get install -y samba samba-client samba-common-tools
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
Следующие дополнительные пакеты будут установлены:
  libarchive13  libjansson4  libsasl2-3    libtevent    openldap-common      samba-dcerpc
  libavahi      libldap2     libsmbclient  libwbclient  samba-common         samba-libs
  libcups       libldb       libtalloc     libxml2_16   samba-common-client  tdb-utils
  libicu78      libncurses6  libtdb        logrotate    samba-common-libs
Следующие НОВЫЕ пакеты будут установлены:
  libarchive13  libldap2      libtalloc    logrotate        samba-common-client  tdb-utils
  libavahi      libldb        libtdb       openldap-common  samba-common-libs
  libcups       libncurses6   libtevent    samba            samba-common-tools
  libicu78      libsasl2-3    libwbclient  samba-client     samba-dcerpc
  libjansson4   libsmbclient  libxml2_16   samba-common     samba-libs
0 будет обновлено, 26 новых установлено, 0 пакетов будет удалено и 178 не будет обновлено.
Необходимо получить 22,2MB архивов.
После распаковки потребуется дополнительно 82,5MB дискового пространства.
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic libxml2_16 1:2.15.4-alt1:sisyphus+438154.110.4.1@1792758217 [591kB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic libarchive13 3.8.5-alt1:sisyphus+407363.200.3.1@1770618024 [366kB]
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64/classic libavahi 0.8-alt6:sisyphus+443061.100.1.1@1796118368 [265kB]
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64/classic libcups 2.4.20-alt2:sisyphus+435884.100.1.1@1791398120 [279kB]
Получено: 5 http://ftp.altlinux.org Sisyphus/x86_64/classic libicu78 1:7.8.3-alt1:sisyphus+427160.100.1.1@1785153798 [10,0MB]
Получено: 6 http://ftp.altlinux.org Sisyphus/x86_64/classic libjansson4 2.15.1-alt1:sisyphus+423684.100.1.1@1782991828 [57,4kB]
Получено: 7 http://ftp.altlinux.org Sisyphus/x86_64/classic libsasl2-3 2.1.28-alt6:sisyphus+433745.100.1.1@1789985808 [199kB]
Получено: 8 http://ftp.altlinux.org Sisyphus/noarch/classic openldap-common 2.6.13-alt1:sisyphus+411252.300.5.1@1773745238 [60,7kB]
Получено: 9 http://ftp.altlinux.org Sisyphus/x86_64/classic libldap2 2.6.13-alt1:sisyphus+411252.300.5.1@1773745238 [208kB]
Получено: 10 http://ftp.altlinux.org Sisyphus/x86_64/classic libtdb 1.4.14-alt1:sisyphus+408845.60.18.2@1794596123 [51,6kB]
Получено: 11 http://ftp.altlinux.org Sisyphus/x86_64/classic libtalloc 1:2.4.3-alt1.1:sisyphus+426462.600.10.2@1785772955 [25,5kB]
Получено: 12 http://ftp.altlinux.org Sisyphus/x86_64/classic libtevent 0.17.1-alt1:sisyphus+408845.160.18.2@1794596170 [42,7kB]
Получено: 13 http://ftp.altlinux.org Sisyphus/x86_64/classic libldb 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [231kB]
Получено: 14 http://ftp.altlinux.org Sisyphus/x86_64/classic libncurses6 6.5.20250705-alt1:sisyphus+389752.100.1.1@1752343158 [395kB]
Получено: 15 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-libs 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [1282kB]
Получено: 16 http://ftp.altlinux.org Sisyphus/x86_64/classic libwbclient 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [129kB]
Получено: 17 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-common-libs 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [4518kB]
Получено: 18 http://ftp.altlinux.org Sisyphus/x86_64/classic libsmbclient 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [156kB]
Получено: 19 http://ftp.altlinux.org Sisyphus/noarch/classic samba-common-client 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [213kB]
Получено: 20 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-client 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [760kB]
Получено: 21 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-common-tools 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [576kB]
Получено: 22 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-dcerpc 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [755kB]
Получено: 23 http://ftp.altlinux.org Sisyphus/x86_64/classic tdb-utils 1.4.14-alt1:sisyphus+408845.60.18.2@1794596123 [27,7kB]
Получено: 24 http://ftp.altlinux.org Sisyphus/x86_64/classic logrotate 3.20.1-alt2:sisyphus+321776.100.2.1@1684960309 [61,9kB]
Получено: 25 http://ftp.altlinux.org Sisyphus/noarch/classic samba-common 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [198kB]
Получено: 26 http://ftp.altlinux.org Sisyphus/x86_64/classic samba 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [713kB]
Получено 22,2MB за 1m18s (282kB/s).                                                                
Совершаем изменения...
Подготовка...                           ##################################################### [100%]
Обновление / установка...
 1: libtalloc-1:2.4.3-alt1.1            ##################################################### [  4%]
 2: libtdb-1.4.14-alt1                  ##################################################### [  8%]
 3: libtevent-0.17.1-alt1               ##################################################### [ 12%]
 4: libwbclient-4.23.13-alt1            ##################################################### [ 15%]
 5: samba-common-client-4.23.13-alt1    ##################################################### [ 19%]
 6: libjansson4-2.15.1-alt1             ##################################################### [ 23%]
 7: libldb-4.23.13-alt1                 ##################################################### [ 27%]
 8: libavahi-0.8-alt6                   ##################################################### [ 31%]
 9: libcups-2.4.20-alt2                 ##################################################### [ 35%]
10: tdb-utils-1.4.14-alt1               ##################################################### [ 38%]
11: logrotate-3.20.1-alt2               ##################################################### [ 42%]
12: samba-common-4.23.13-alt1           ##################################################### [ 46%]
13: libncurses6-6.5.20250705-alt1       ##################################################### [ 50%]
14: openldap-common-2.6.13-alt1         ##################################################### [ 54%]
15: libsasl2-3-2.1.28-alt6              ##################################################### [ 58%]
16: libldap2-2.6.13-alt1                ##################################################### [ 62%]
17: libicu78-1:7.8.3-alt1               ##################################################### [ 65%]
18: samba-common-libs-4.23.13-alt1      ##################################################### [ 69%]
19: samba-libs-4.23.13-alt1             ##################################################### [ 73%]
20: samba-dcerpc-4.23.13-alt1           ##################################################### [ 77%]
21: libsmbclient-4.23.13-alt1           ##################################################### [ 81%]
22: libxml2_16-1:2.15.4-alt1            ##################################################### [ 85%]
23: libarchive13-3.8.5-alt1             ##################################################### [ 88%]
24: samba-client-4.23.13-alt1           ##################################################### [ 92%]
25: samba-4.23.13-alt1                  ##################################################### [ 96%]
26: samba-common-tools-4.23.13-alt1     ##################################################### [100%]
Завершено.
```

Проверяем результат:

```bash
rpm -q samba samba-client samba-common-tools
which testparm pdbedit
```

```text
[student@student-25 ~]$ rpm -q samba samba-client samba-common-tools
samba-4.23.13-alt1.x86_64
samba-client-4.23.13-alt1.x86_64
samba-common-tools-4.23.13-alt1.x86_64
[student@student-25 ~]$ which testparm pdbedit
/usr/bin/testparm
/usr/bin/pdbedit
```

## 2. Что такое общий сетевой ресурс и зачем он нужен

**Общий сетевой ресурс (шара)** — это каталог или принтер на сервере, опубликованный по сети. Другие компьютеры подключаются к нему и работают с файлами так, будто они лежат локально. Samba предоставляет такие ресурсы по протоколу SMB/CIFS, который понимают в том числе клиенты Windows.

Он может быть нужен, чтобы:

- держать общие документы в одном месте, а не копировать их на каждый компьютер;
- работать с одними и теми же файлами нескольким людям;
- разграничивать права: кому-то только читать, кому-то читать и писать, остальным не давать доступа;
- упростить резервное копирование и раздачу данных (например, материалов преподавателей студентам).

## Подготовка: состояние системы до настройки

Смотрим, что есть в каталоге настроек, выключены ли службы и существуют ли нужные группы:

```bash
ls -l /etc/samba/
systemctl list-unit-files | grep -E '^(smb|nmb|winbind)'
getent group teachers students
```

```text
[student@student-25 ~]$ ls -l /etc/samba/
итого 24
-rw-r--r-- 1 root root    20 ноя 11 02:56 lmhosts
-rw-r--r-- 1 root root   940 ноя 11 02:56 smb.conf
-rw-r--r-- 1 root root 11319 ноя 11 02:56 smb.conf.example
-rw-r--r-- 1 root root    97 ноя 11 02:56 smbusers
[student@student-25 ~]$ systemctl list-unit-files | grep -E '^(smb|nmb|winbind)'
nmb.service                                  disabled        disabled
smb.service                                  disabled        disabled
[student@student-25 ~]$ getent group teachers students

```

Перед правкой конфигурации делаем резервную копию:

```bash
sudo cp -a /etc/samba/smb.conf /etc/samba/smb.conf.bak
```

```text
[student@student-25 ~]$ sudo cp -a /etc/samba/smb.conf /etc/samba/smb.conf.bak

```

## Создание групп и пользователей

Для проверки нужны четыре пользователя: `teacher1` (группа `teachers`), `student1` (группа `students`), `smbuser` (группа `smbteam`) и `outsider1`, который не состоит ни в одной из групп и нужен для проверки отказа. Домашние каталоги не создаются, вход в систему отключён, потому что пользователи нужны только для Samba.

```bash
sudo groupadd teachers
sudo groupadd students
sudo groupadd smbteam
sudo useradd -M -s /sbin/nologin -G teachers teacher1
sudo useradd -M -s /sbin/nologin -G students student1
sudo useradd -M -s /sbin/nologin -G smbteam smbuser
sudo useradd -M -s /sbin/nologin outsider1
```

```text
[student@student-25 ~]$ sudo groupadd teachers
[student@student-25 ~]$ sudo groupadd students
[student@student-25 ~]$ sudo groupadd smbteam
[student@student-25 ~]$ sudo useradd -M -s /sbin/nologin -G teachers teacher1
[student@student-25 ~]$ sudo useradd -M -s /sbin/nologin -G students student1
[student@student-25 ~]$ sudo useradd -M -s /sbin/nologin -G smbteam smbuser
[student@student-25 ~]$ sudo useradd -M -s /sbin/nologin outsider1
[student@student-25 ~]$ 

```

Проверяем принадлежность к группам:

```bash
id teacher1; id student1; id smbuser; id outsider1
```

```text
[student@student-25 ~]$ id teacher1; id student1; id smbuser; id outsider1
uid=1004(teacher1) gid=1009(teacher1) группы=1009(teacher1),1006(teachers)
uid=1005(student1) gid=1010(student1) группы=1010(student1),1007(students)
uid=1006(smbuser) gid=1011(smbuser) группы=1011(smbuser),1008(smbteam)
uid=1007(outsider1) gid=1012(outsider1) группы=1012(outsider1)
```

Samba хранит пароли отдельно от системных, поэтому пользователей нужно добавить в её базу (тестовый пароль `<скрыто>`):

```bash
for u in teacher1 student1 smbuser outsider1; do printf '<скрыто>\n<скрыто>\n' | sudo smbpasswd -a -s $u; done
sudo pdbedit -L
```

```text
[student@student-25 ~]$ for u in teacher1 student1 smbuser outsider1; do printf '<скрыто>\n<скрыто>\n' | sudo smbpasswd -a -s $u; done
Added user teacher1.
Added user student1.
Added user smbuser.
Added user outsider1.
[student@student-25 ~]$ sudo pdbedit -L
teacher1:1004:
smbuser:1006:
student1:1005:
outsider1:1007:
```

## Каталоги для общих ресурсов

```bash
sudo mkdir -p /srv/samba/{public,private,team,school}
sudo chown root:root /srv/samba/public && sudo chmod 755 /srv/samba/public
sudo chown smbuser:smbuser /srv/samba/private && sudo chmod 770 /srv/samba/private
sudo chown root:smbteam /srv/samba/team && sudo chmod 2770 /srv/samba/team
sudo chown root:teachers /srv/samba/school && sudo chmod 2775 /srv/samba/school
echo "public read-only file" | sudo tee /srv/samba/public/readme.txt
echo "school shared file" | sudo tee /srv/samba/school/lesson.txt
ls -ld /srv/samba/*
```

```text
[student@student-25 ~]$ sudo mkdir -p /srv/samba/{public,private,team,school}
[student@student-25 ~]$ sudo chown root:root /srv/samba/public && sudo chmod 755 /srv/samba/public
[student@student-25 ~]$ sudo chown smbuser:smbuser /srv/samba/private && sudo chmod 770 /srv/samba/private
[student@student-25 ~]$ sudo chown root:smbteam /srv/samba/team && sudo chmod 2770 /srv/samba/team
[student@student-25 ~]$ sudo chown root:teachers /srv/samba/school && sudo chmod 2775 /srv/samba/school
[student@student-25 ~]$ echo "public read-only file" | sudo tee /srv/samba/public/readme.txt
public read-only file
[student@student-25 ~]$ echo "school shared file" | sudo tee /srv/samba/school/lesson.txt
school shared file
[student@student-25 ~]$ ls -ld /srv/samba/*
drwxrwx--- 2 smbuser smbuser  4096 дек  3 14:30 /srv/samba/private
drwxr-xr-x 2 root    root     4096 дек  3 14:31 /srv/samba/public
drwxrwsr-x 2 root    teachers 4096 дек  3 14:31 /srv/samba/school
drwxrws--- 2 root    smbteam  4096 дек  3 14:30 /srv/samba/team
```

Каталоги, опубликованные по SMB:

| Ресурс | Путь |
|--------|------|
| `[public]` | `/srv/samba/public` |
| `[private]` | `/srv/samba/private` |
| `[team]` | `/srv/samba/team` |
| `[school]` | `/srv/samba/school` |

Бит `s` (setgid) в правах `2770` и `2775` заставляет новые файлы и папки наследовать группу каталога.

## 3. Общая папка без пароля, только чтение

Ресурс `[public]` открывается гостю параметром `guest ok = yes`. В секцию `[global]` дополнительно добавлен `map to guest = Bad User`: он превращает вход с неизвестным именем пользователя (так делают клиенты Windows) в гостевой, а не отклоняет его. Гость работает от имени системного пользователя `nobody`, поэтому каталог `/srv/samba/public` с правами 755 для него доступен только для чтения.

```bash
sudo sed -i '/^[[:space:]]*security = user/a\        map to guest = Bad User' /etc/samba/smb.conf
sudo grep -n 'map to guest' /etc/samba/smb.conf

sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'

[public]
        comment = Public read-only share
        path = /srv/samba/public
        guest ok = yes
        read only = yes
        browseable = yes
EOF
```

```text
[student@student-25 ~]$ sudo sed -i '/^[[:space:]]*security = user/a\        map to guest = Bad User' /etc/samba/smb.conf
[student@student-25 ~]$ sudo grep -n 'map to guest' /etc/samba/smb.conf
13:        map to guest = Bad User
[student@student-25 ~]$ sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'
> [public]
        comment = Public read-only share
        path = /srv/samba/public
        guest ok = yes
        read only = yes
        browseable = yes
EOF
```

Ресурс доступен без пароля (`guest ok = yes`), но записывать в него нельзя (`read only = yes`).

## 4. Общая папка с аутентификацией, чтение и запись

```bash
sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'

[private]
        comment = Private share with authentication
        path = /srv/samba/private
        valid users = smbuser
        guest ok = no
        read only = no
        browseable = yes
EOF
```

```text
[student@student-25 ~]$ sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'
> [private]
        comment = Private share with authentication
        path = /srv/samba/private
        valid users = smbuser
        guest ok = no
        read only = no
        browseable = yes
EOF

```

Вход возможен только по паролю, а `valid users = smbuser` оставляет доступ единственному пользователю. Он может и читать, и писать (`read only = no`).

## 5. Общая папка для отдельной группы с полными правами

```bash
sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'

[team]
        comment = Share for group smbteam
        path = /srv/samba/team
        valid users = @smbteam
        force group = smbteam
        read only = no
        create mask = 0660
        directory mask = 2770
        browseable = yes
EOF
```

```text
[student@student-25 ~]$ sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'

[team]
        comment = Share for group smbteam
        path = /srv/samba/team
        valid users = @smbteam
        force group = smbteam
        read only = no
        create mask = 0660
        directory mask = 2770
        browseable = yes
EOF
```

Ресурс открыт только группе `smbteam` (`@` означает группу) с чтением и записью. Параметр `force group` назначает новым файлам группу `smbteam`, чтобы все участники группы могли с ними работать.

## 6. Ресурс для `teachers` (чтение и запись) и `students` (только чтение)

```bash
sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'

[school]
        comment = Teachers (rw) and students (ro)
        path = /srv/samba/school
        valid users = @teachers @students
        write list = @teachers
        read only = yes
        create mask = 0664
        directory mask = 2775
        browseable = yes
EOF
```

```text
[student@student-25 ~]$ sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'

[school]
        comment = Teachers (rw) and students (ro)
        path = /srv/samba/school
        valid users = @teachers @students
        write list = @teachers
        read only = yes
        create mask = 0664
        directory mask = 2775
        browseable = yes
EOF
[student@student-25 ~]$ 
```

Как это работает:

- `valid users = @teachers @students` пускает на ресурс только эти две группы, остальным доступ закрыт;
- `read only = yes` делает ресурс доступным только для чтения для всех;
- `write list = @teachers` даёт право записи только группе `teachers`, поэтому `students` остаются с чтением.

Итоговый фрагмент `smb.conf` с созданными ресурсами:

```bash
sudo sed -n '/^\[public\]/,$p' /etc/samba/smb.conf
```

```text
[student@student-25 ~]$ sudo sed -n '/^\[public\]/,$p' /etc/samba/smb.conf
[public]
        comment = Public read-only share
        path = /srv/samba/public
        guest ok = yes
        read only = yes
        browseable = yes

[private]
        comment = Private share with authentication
        path = /srv/samba/private
        valid users = smbuser
        guest ok = no
        read only = no
        browseable = yes

[team]
        comment = Share for group smbteam
        path = /srv/samba/team
        valid users = @smbteam
        force group = smbteam
        read only = no
        create mask = 0660
        directory mask = 2770
        browseable = yes

[school]
        comment = Teachers (rw) and students (ro)
        path = /srv/samba/school
        valid users = @teachers @students
        write list = @teachers
        read only = yes
        create mask = 0664
        directory mask = 2775
        browseable = yes
```

Права проверяются на двух уровнях: сначала действуют параметры ресурса в `smb.conf`, затем права файловой системы. У `/srv/samba/school` владелец-группа `teachers` и режим 2775, поэтому на уровне ФС студенты могут читать, а запись им запрещает именно `write list`.

## 8. Проверка конфигурации до запуска службы

Службы `smb` и `nmb` ещё не запущены, поэтому конфигурация проверяется до их первого запуска.

```bash
sudo testparm -s
```

```text
[student@student-25 ~]$ sudo testparm -s
Load smb config files from /etc/samba/smb.conf
Loaded services file OK.
Weak crypto is allowed by GnuTLS (e.g. NTLM as a compatibility fallback)

Server role: ROLE_STANDALONE

# Global parameters
[global]
	map to guest = Bad User
	printcap name = cups
	security = USER
	workgroup = SAMBA
	idmap config * : backend = tdb
	cups options = raw
	include = /etc/samba/usershares.conf


[homes]
	browseable = No
	comment = Home Directories
	inherit acls = Yes
	read only = No
	valid users = %S %D%w%S


[printers]
	browseable = No
	comment = All Printers
	create mask = 0600
	path = /var/tmp
	printable = Yes


[print$]
	comment = Printer Drivers
	create mask = 0664
	directory mask = 0775
	force group = @printadmin
	path = /var/lib/samba/drivers
	write list = @printadmin root


[public]
	comment = Public read-only share
	guest ok = Yes
	path = /srv/samba/public


[private]
	comment = Private share with authentication
	path = /srv/samba/private
	read only = No
	valid users = smbuser


[team]
	comment = Share for group smbteam
	create mask = 0660
	directory mask = 02770
	force group = smbteam
	path = /srv/samba/team
	read only = No
	valid users = @smbteam


[school]
	comment = Teachers (rw) and students (ro)
	create mask = 0664
	directory mask = 02775
	path = /srv/samba/school
	valid users = @teachers @students
	write list = @teachers
```

Сообщение `Loaded services file OK.` означает, что синтаксических ошибок нет. `testparm -s` показывает только параметры, отличающиеся от значений по умолчанию, поэтому `read only = yes` и `browseable = yes` в выводе могут отсутствовать. Разделы `[homes]`, `[printers]` и `[print$]` и параметры `printcap name`, `cups options`, `include` пришли из конфигурации Samba по умолчанию, созданные в задании ресурсы это `[public]`, `[private]`, `[team]` и `[school]`.

## 9. Запуск служб и слушающие порты

```bash
sudo systemctl enable --now smb nmb
systemctl is-active smb nmb
sudo ss -tulpn | grep -E 'smbd|nmbd'
```

```text
[student@student-25 ~]$ sudo systemctl enable --now smb nmb
Synchronizing state of smb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable smb
Synchronizing state of nmb.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nmb
Created symlink '/etc/systemd/system/multi-user.target.wants/smb.service' → '/usr/lib/systemd/system/smb.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/nmb.service' → '/usr/lib/systemd/system/nmb.service'.
[student@student-25 ~]$ systemctl is-active smb nmb
active
active
[student@student-25 ~]$ sudo ss -tulpn | grep -E 'smbd|nmbd'
udp   UNCONN 0      0      192.168.6.255:137       0.0.0.0:*    users:(("nmbd",pid=8976,fd=15))          
udp   UNCONN 0      0      192.168.6.125:137       0.0.0.0:*    users:(("nmbd",pid=8976,fd=14))          
udp   UNCONN 0      0            0.0.0.0:137       0.0.0.0:*    users:(("nmbd",pid=8976,fd=12))          
udp   UNCONN 0      0      192.168.6.255:138       0.0.0.0:*    users:(("nmbd",pid=8976,fd=17))          
udp   UNCONN 0      0      192.168.6.125:138       0.0.0.0:*    users:(("nmbd",pid=8976,fd=16))          
udp   UNCONN 0      0            0.0.0.0:138       0.0.0.0:*    users:(("nmbd",pid=8976,fd=13))          
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=8978,fd=29))          
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=8978,fd=30))          
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=8978,fd=27))          
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=8978,fd=28))  
```

Samba слушает:

- **TCP 445** и **TCP 139** (`smbd`): файловый доступ по SMB;
- **UDP 137** и **UDP 138** (`nmbd`): служба имён и датаграмм NetBIOS.

## 7. Проверка доступа от разных пользователей
Проверка доступа выполнена после запуска служб (раздел 9), поэтому этот раздел расположен в конце.

Проверка выполняется на сервере клиентом `smbclient`. Сначала создаём тестовый файл:

```bash
echo "from teacher1" > /tmp/teacher.txt
```

```text
[student@student-25 ~]$ echo "from teacher1" > /tmp/teacher.txt

```

### Ресурс `[school]`: teacher1, student1, outsider1

```bash
echo "=== teacher1 ==="; smbclient //localhost/school -U teacher1%<скрыто> -c 'ls; put /tmp/teacher.txt teacher.txt; ls'
echo "=== student1 ==="; smbclient //localhost/school -U student1%<скрыто> -c 'ls; put /tmp/teacher.txt student.txt'
echo "=== outsider1 ==="; smbclient //localhost/school -U outsider1%<скрыто> -c 'ls'
```

```text
[student@student-25 ~]$ echo "=== teacher1 ==="; smbclient //localhost/school -U teacher1%<скрыто> -c 'ls; put /tmp/teacher.txt teacher.txt; ls'
=== teacher1 ===
  .                                   D        0  Thu Dec  3 14:31:22 2026
  ..                                  D        0  Thu Dec  3 14:31:22 2026
  lesson.txt                          N       19  Thu Dec  3 14:31:22 2026

		15454048 blocks of size 1024. 13099088 blocks available
putting file /tmp/teacher.txt as \teacher.txt (6,8 kB/s) (average 6,8 kB/s)
  .                                   D        0  Thu Dec  3 14:34:57 2026
  ..                                  D        0  Thu Dec  3 14:34:57 2026
  lesson.txt                          N       19  Thu Dec  3 14:31:22 2026
  teacher.txt                         A       14  Thu Dec  3 14:34:57 2026

		15454048 blocks of size 1024. 13099084 blocks available
[student@student-25 ~]$ echo "=== student1 ==="; smbclient //localhost/school -U student1%<скрыто> -c 'ls; put /tmp/teacher.txt student.txt'
=== student1 ===
  .                                   D        0  Thu Dec  3 14:34:57 2026
  ..                                  D        0  Thu Dec  3 14:34:57 2026
  lesson.txt                          N       19  Thu Dec  3 14:31:22 2026
  teacher.txt                         A       14  Thu Dec  3 14:34:57 2026

		15454048 blocks of size 1024. 13099068 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \student.txt
[student@student-25 ~]$ echo "=== outsider1 ==="; smbclient //localhost/school -U outsider1%<скрыто> -c 'ls'
=== outsider1 ===
tree connect failed: NT_STATUS_ACCESS_DENIED
```

**Результат (`[school]`):**

- `teacher1` (группа `teachers`) увидел файлы и загрузил `teacher.txt`: полные права;
- `student1` (группа `students`) увидел файлы, в том числе `teacher.txt`, загруженный преподавателем, но попытка записи закончилась `NT_STATUS_ACCESS_DENIED`: только чтение;
- `outsider1` (нет в группах) получил отказ уже при подключении (`tree connect failed: NT_STATUS_ACCESS_DENIED`): доступа нет.

### Остальные ресурсы: `[public]`, `[private]`, `[team]`

```bash
echo "=== public, guest ==="; smbclient //localhost/public -N -c 'ls; put /tmp/teacher.txt guest.txt'
echo "=== private, smbuser ==="; smbclient //localhost/private -U smbuser%<скрыто> -c 'put /tmp/teacher.txt priv.txt; ls'
echo "=== private, teacher1 ==="; smbclient //localhost/private -U teacher1%<скрыто> -c 'ls'
echo "=== team, smbuser ==="; smbclient //localhost/team -U smbuser%<скрыто> -c 'put /tmp/teacher.txt team.txt; ls'
echo "=== team, teacher1 ==="; smbclient //localhost/team -U teacher1%<скрыто> -c 'ls'
```

```text
[student@student-25 ~]$ echo "=== public, guest ==="; smbclient //localhost/public -N -c 'ls; put /tmp/teacher.txt guest.txt'
=== public, guest ===
  .                                   D        0  Thu Dec  3 14:31:17 2026
  ..                                  D        0  Thu Dec  3 14:31:17 2026
  readme.txt                          N       22  Thu Dec  3 14:31:17 2026

		15454048 blocks of size 1024. 13099068 blocks available
NT_STATUS_ACCESS_DENIED opening remote file \guest.txt
[student@student-25 ~]$ echo "=== private, smbuser ==="; smbclient //localhost/private -U smbuser%<скрыто> -c 'put /tmp/teacher.txt priv.txt; ls'
=== private, smbuser ===
putting file /tmp/teacher.txt as \priv.txt (6,8 kB/s) (average 6,8 kB/s)
  .                                   D        0  Thu Dec  3 14:35:33 2026
  ..                                  D        0  Thu Dec  3 14:35:33 2026
  priv.txt                            A       14  Thu Dec  3 14:35:33 2026

		15454048 blocks of size 1024. 13099064 blocks available
[student@student-25 ~]$ echo "=== private, teacher1 ==="; smbclient //localhost/private -U teacher1%<скрыто> -c 'ls'
=== private, teacher1 ===
tree connect failed: NT_STATUS_ACCESS_DENIED
[student@student-25 ~]$ echo "=== team, smbuser ==="; smbclient //localhost/team -U smbuser%<скрыто> -c 'put /tmp/teacher.txt team.txt; ls'
=== team, smbuser ===
putting file /tmp/teacher.txt as \team.txt (4,6 kB/s) (average 4,6 kB/s)
  .                                   D        0  Thu Dec  3 14:35:40 2026
  ..                                  D        0  Thu Dec  3 14:35:40 2026
  team.txt                            A       14  Thu Dec  3 14:35:40 2026

		15454048 blocks of size 1024. 13099060 blocks available
[student@student-25 ~]$ echo "=== team, teacher1 ==="; smbclient //localhost/team -U teacher1%<скрыто> -c 'ls'
=== team, teacher1 ===
tree connect failed: NT_STATUS_ACCESS_DENIED
```

**Результат (остальные ресурсы):**

- `[public]`: гость без пароля (`-N`) видит `readme.txt`, но запись отклонена (`NT_STATUS_ACCESS_DENIED`): только чтение;
- `[private]`: `smbuser` с паролем загрузил `priv.txt`, `teacher1` отклонён при подключении;
- `[team]`: `smbuser` (группа `smbteam`) загрузил `team.txt`, `teacher1` (не в группе) отклонён при подключении.