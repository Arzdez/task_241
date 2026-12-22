# Брандт Егор, группа 241

## 8. Samba

### Задание

1. Установите Samba.
2. Объясните, что такое общий сетевой ресурс и для чего он нужен.
3. Опубликуйте папку с гостевым доступом без пароля и правами только на чтение.
4. Опубликуйте папку, где пользователь после аутентификации может читать и записывать файлы.
5. Создайте общий ресурс с полными правами для отдельной группы.
6. Настройте общий ресурс с разными правами для двух групп.
   - Группа **teachers** может читать и записывать файлы.
   - Группа **students** может только читать файлы.
   - Пользователи вне обеих групп не имеют доступа.
7. Проверьте доступ к этому ресурсу под тремя разными учётными записями или более.
8. Проверьте конфигурацию штатной утилитой Samba перед перезапуском службы.
9. После запуска покажите TCP- и UDP-порты, которые слушает Samba.

### Критерии приёмки

- Команда установки Samba.
- Фрагменты файла **smb.conf** для каждого из созданных ресурсов.
- Пути к каталогам, доступным по SMB.
- Команды создания пользователей и групп.
- Вывод проверки доступа под пользователем с правами чтения и записи.
- Вывод проверки доступа под пользователем с правами только на чтение.
- Вывод проверки отказа для пользователя без доступа.
- Вывод проверки конфигурации Samba перед перезапуском.
- Список TCP- и UDP-портов, которые слушает Samba.

## Отчёт по практической работе «Samba»

### 1. Установка пакетов

~~~console
[student@student-08 ~]$ sudo apt-get update &&
  sudo apt-get install -y samba samba-client samba-common-tools
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64 release [4225B]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64-i586 release [1680B]
Получено: 3 http://ftp.altlinux.org Sisyphus/noarch release [2846B]
Получено 8751B за 0s (24,2kB/s).               
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic pkglist [31,7MB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic release [147B]
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64-i586/classic pkglist [19,6MB]
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64-i586/classic release [152B]
Получено: 5 http://ftp.altlinux.org Sisyphus/noarch/classic pkglist [9475kB]
Получено: 6 http://ftp.altlinux.org Sisyphus/noarch/classic release [147B]                                  
Получено 60,8MB за 13s (4501kB/s).                                                                          
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
Чтение списков пакетов... Завершено
Построение дерева зависимостей... Завершено
Следующие дополнительные пакеты будут установлены:
  glibc-core           glibc-pthread  libicu78     libsasl2-3    libwbclient      samba-common-client
  glibc-gconv-modules  glibc-utils    libjansson4  libsmbclient  libxml2_16       samba-common-libs
  glibc-locales        libarchive13   libldap2     libtalloc     logrotate        samba-dcerpc
  glibc-nss            libavahi       libldb       libtdb        openldap-common  samba-libs
  glibc-preinstall     libcups        libncurses6  libtevent     samba-common     tdb-utils
Следующие пакеты будут ОБНОВЛЕНЫ:
  glibc-core  glibc-gconv-modules  glibc-locales  glibc-nss  glibc-preinstall  glibc-pthread  glibc-utils
Следующие НОВЫЕ пакеты будут установлены:
  libarchive13  libjansson4  libsasl2-3    libtevent    openldap-common  samba-common-client  samba-libs
  libavahi      libldap2     libsmbclient  libwbclient  samba            samba-common-libs    tdb-utils
  libcups       libldb       libtalloc     libxml2_16   samba-client     samba-common-tools
  libicu78      libncurses6  libtdb        logrotate    samba-common     samba-dcerpc
7 будет обновлено, 26 новых установлено, 0 пакетов будет удалено и 182 не будет обновлено.
Необходимо получить 40,7MB архивов.
После распаковки потребуется дополнительно 84,1MB дискового пространства.
Получено: 1 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-preinstall 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [287kB]
Получено: 2 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-core 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [1776kB]
Получено: 3 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-pthread 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [63,7kB]
Получено: 4 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-locales 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [14,7MB]
Получено: 5 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-nss 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [74,3kB]
Получено: 6 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-gconv-modules 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [1155kB]
Получено: 7 http://ftp.altlinux.org Sisyphus/x86_64/classic glibc-utils 6:2.43.0.35.fe0ccc-alt1:sisyphus+433030.200.4.1@1789537105 [443kB]
Получено: 8 http://ftp.altlinux.org Sisyphus/x86_64/classic libxml2_16 1:2.15.4-alt1:sisyphus+438154.110.4.1@1792758217 [591kB]
Получено: 9 http://ftp.altlinux.org Sisyphus/x86_64/classic libarchive13 3.8.5-alt1:sisyphus+407363.200.3.1@1770618024 [366kB]
Получено: 10 http://ftp.altlinux.org Sisyphus/x86_64/classic libavahi 0.8-alt6:sisyphus+443061.100.1.1@1796118368 [265kB]
Получено: 11 http://ftp.altlinux.org Sisyphus/x86_64/classic libcups 2.4.21-alt1:sisyphus+443904.100.1.1@1796742089 [293kB]
Получено: 12 http://ftp.altlinux.org Sisyphus/x86_64/classic libicu78 1:7.8.3-alt1:sisyphus+427160.100.1.1@1785153798 [10,0MB]
Получено: 13 http://ftp.altlinux.org Sisyphus/x86_64/classic libjansson4 2.15.1-alt1:sisyphus+423684.100.1.1@1782991828 [57,4kB]
Получено: 14 http://ftp.altlinux.org Sisyphus/x86_64/classic libsasl2-3 2.1.28-alt6:sisyphus+433745.100.1.1@1789985808 [199kB]
Получено: 15 http://ftp.altlinux.org Sisyphus/noarch/classic openldap-common 2.6.13-alt1:sisyphus+411252.300.5.1@1773745238 [60,7kB]
Получено: 16 http://ftp.altlinux.org Sisyphus/x86_64/classic libldap2 2.6.13-alt1:sisyphus+411252.300.5.1@1773745238 [208kB]
Получено: 17 http://ftp.altlinux.org Sisyphus/x86_64/classic libtdb 1.4.14-alt1:sisyphus+408845.60.18.2@1794596123 [51,6kB]
Получено: 18 http://ftp.altlinux.org Sisyphus/x86_64/classic libtalloc 1:2.4.3-alt1.1:sisyphus+426462.600.10.2@1785772955 [25,5kB]
Получено: 19 http://ftp.altlinux.org Sisyphus/x86_64/classic libtevent 0.17.1-alt1:sisyphus+408845.160.18.2@1794596170 [42,7kB]
Получено: 20 http://ftp.altlinux.org Sisyphus/x86_64/classic libldb 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [231kB]
Получено: 21 http://ftp.altlinux.org Sisyphus/x86_64/classic libncurses6 6.5.20250705-alt1:sisyphus+389752.100.1.1@1752343158 [395kB]
Получено: 22 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-libs 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [1282kB]
Получено: 23 http://ftp.altlinux.org Sisyphus/x86_64/classic libwbclient 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [129kB]
Получено: 24 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-common-libs 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [4518kB]
Получено: 25 http://ftp.altlinux.org Sisyphus/x86_64/classic libsmbclient 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [156kB]
Получено: 26 http://ftp.altlinux.org Sisyphus/noarch/classic samba-common-client 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [213kB]
Получено: 27 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-client 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [760kB]
Получено: 28 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-common-tools 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [576kB]
Получено: 29 http://ftp.altlinux.org Sisyphus/x86_64/classic samba-dcerpc 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [755kB]
Получено: 30 http://ftp.altlinux.org Sisyphus/x86_64/classic tdb-utils 1.4.14-alt1:sisyphus+408845.60.18.2@1794596123 [27,7kB]
Получено: 31 http://ftp.altlinux.org Sisyphus/x86_64/classic logrotate 3.20.1-alt2:sisyphus+321776.100.2.1@1684960309 [61,9kB]
Получено: 32 http://ftp.altlinux.org Sisyphus/noarch/classic samba-common 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [198kB]
Получено: 33 http://ftp.altlinux.org Sisyphus/x86_64/classic samba 4.23.13-alt1:sisyphus+408845.164.18.2@1794596972 [713kB]
Получено 40,7MB за 7s (5404kB/s).                                                                           
Совершаем изменения...
Подготовка...                           ############################################################## [100%]
Обновление / установка...
 1: samba-common-client-4.23.13-alt1    ############################################################## [  3%]
 2: openldap-common-2.6.13-alt1         ############################################################## [  5%]
 3: glibc-preinstall-6:2.43.0.35.fe0ccc-############################################################## [  8%]
 4: glibc-core-6:2.43.0.35.fe0ccc-alt1  предупреждение: /etc/nsswitch.conf создан как /etc/nsswitch.conf.rpmnew
############################################################## [ 10%]
 5: libtdb-1.4.14-alt1                  ############################################################## [ 13%]
 6: libtalloc-1:2.4.3-alt1.1            ############################################################## [ 15%]
 7: libtevent-0.17.1-alt1               ############################################################## [ 18%]
 8: glibc-pthread-6:2.43.0.35.fe0ccc-alt############################################################## [ 20%]
 9: libwbclient-4.23.13-alt1            ############################################################## [ 23%]
10: libjansson4-2.15.1-alt1             ############################################################## [ 25%]
11: libldb-4.23.13-alt1                 ############################################################## [ 28%]
12: libavahi-0.8-alt6                   ############################################################## [ 30%]
13: libcups-2.4.21-alt1                 ############################################################## [ 33%]
14: tdb-utils-1.4.14-alt1               ############################################################## [ 35%]
15: libxml2_16-1:2.15.4-alt1            ############################################################## [ 38%]
16: libarchive13-3.8.5-alt1             ############################################################## [ 40%]
17: libicu78-1:7.8.3-alt1               ############################################################## [ 43%]
18: libsasl2-3-2.1.28-alt6              ############################################################## [ 45%]
19: libldap2-2.6.13-alt1                ############################################################## [ 48%]
20: samba-libs-4.23.13-alt1             ############################################################## [ 50%]
21: samba-common-libs-4.23.13-alt1      ############################################################## [ 52%]
22: libsmbclient-4.23.13-alt1           ############################################################## [ 55%]
23: samba-dcerpc-4.23.13-alt1           ############################################################## [ 58%]
24: libncurses6-6.5.20250705-alt1       ############################################################## [ 60%]
25: logrotate-3.20.1-alt2               ############################################################## [ 63%]
26: samba-common-4.23.13-alt1           ############################################################## [ 65%]
27: samba-4.23.13-alt1                  ############################################################## [ 68%]
28: samba-client-4.23.13-alt1           ############################################################## [ 70%]
29: samba-common-tools-4.23.13-alt1     ############################################################## [ 73%]
30: glibc-locales-6:2.43.0.35.fe0ccc-alt############################################################## [ 75%]
31: glibc-nss-6:2.43.0.35.fe0ccc-alt1   ############################################################## [ 78%]
32: glibc-gconv-modules-6:2.43.0.35.fe0c############################################################## [ 80%]
33: glibc-utils-6:2.43.0.35.fe0ccc-alt1 ############################################################## [ 83%]
Очистка / удаление... 
34: glibc-utils-6:2.40.0.142.2eb180-alt1############################################################## [ 85%]
35: glibc-gconv-modules-6:2.40.0.142.2eb############################################################## [ 88%]
36: glibc-nss-6:2.40.0.142.2eb180-alt1  ############################################################## [ 90%]
37: glibc-locales-6:2.40.0.142.2eb180-al############################################################## [ 93%]
38: glibc-pthread-6:2.40.0.142.2eb180-al############################################################## [ 95%]
39: glibc-core-6:2.40.0.142.2eb180-alt1 ############################################################## [ 98%]
40: glibc-preinstall-6:2.40.0.142.2eb180############################################################## [100%]
Завершено.

[student@student-08 ~]$ rpm -q samba samba-client samba-common-tools
samba-4.23.13-alt1.x86_64
samba-client-4.23.13-alt1.x86_64
samba-common-tools-4.23.13-alt1.x86_64
[student@student-08 ~]$ command -v testparm smbclient pdbedit
/usr/bin/testparm
/usr/bin/smbclient
/usr/bin/pdbedit
[student@student-08 ~]$ systemctl list-unit-files smb.service nmb.service
UNIT FILE   STATE    PRESET
nmb.service disabled disabled
smb.service disabled disabled

2 unit files listed.
~~~

После обновления списков пакетов APT установил **Samba 4.23.13** из репозитория Sisyphus. Команда **rpm -q** подтвердила установку сервера, клиента и пакета утилит. На ВМ появились **testparm**, **smbclient**, **pdbedit** и службы **smb.service** и **nmb.service**.

### 2. Назначение сетевого ресурса

Общий сетевой ресурс — это каталог или другой объект, к которому сервер предоставляет доступ по сети. Samba публикует каталоги по протоколу **SMB**, поэтому подключившиеся пользователи могут читать и сохранять файлы в одном месте. Например, преподаватели могут обновлять учебные материалы, а студенты — скачивать их с правами только на чтение.

### 3. Группы, пользователи и каталоги

Для проверки прав я создал три группы и четыре локальные учётные записи. У аккаунтов задана оболочка **/sbin/nologin**, а параметр **-M** отключает создание домашнего каталога.

~~~console
[student@student-08 ~]$ sudo groupadd teachers
[student@student-08 ~]$ sudo groupadd students
[student@student-08 ~]$ sudo groupadd smbteam
[student@student-08 ~]$ sudo useradd -M -s /sbin/nologin -G teachers teacher1
[student@student-08 ~]$ sudo useradd -M -s /sbin/nologin -G students student1
[student@student-08 ~]$ sudo useradd -M -U -s /sbin/nologin -G smbteam smbuser
[student@student-08 ~]$ sudo useradd -M -s /sbin/nologin outsider1
[student@student-08 ~]$ id teacher1
uid=1005(teacher1) gid=1010(teacher1) группы=1010(teacher1),1007(teachers)
[student@student-08 ~]$ id student1
uid=1006(student1) gid=1011(student1) группы=1011(student1),1008(students)
[student@student-08 ~]$ id smbuser
uid=1007(smbuser) gid=1012(smbuser) группы=1012(smbuser),1009(smbteam)
[student@student-08 ~]$ id outsider1
uid=1008(outsider1) gid=1013(outsider1) группы=1013(outsider1)
~~~

**teacher1** входит в **teachers**, **student1** — в **students**, **smbuser** — в **smbteam**. У **outsider1** есть только собственная группа, поэтому эта учётная запись подходит для проверки отказа.

~~~console
[student@student-08 ~]$ samba_pass='<учебный пароль>'
[student@student-08 ~]$ for u in teacher1 student1 smbuser outsider1; do
  printf '%s\n%s\n' "$samba_pass" "$samba_pass" | sudo smbpasswd -a -s "$u"
done
Added user teacher1.
Added user student1.
Added user smbuser.
Added user outsider1.
[student@student-08 ~]$ sudo pdbedit -L
teacher1:1005:
smbuser:1007:
student1:1006:
outsider1:1008:
~~~

Команда **smbpasswd -a** добавила локальных пользователей в базу Samba. Список **pdbedit -L** подтвердил наличие всех четырёх записей. В команде выше значение учебного пароля заменено обозначением.

~~~console
[student@student-08 ~]$ sudo install -d -o root -g root -m 0755 /srv/samba/public
[student@student-08 ~]$ sudo install -d -o smbuser -g smbuser -m 0770 /srv/samba/private
[student@student-08 ~]$ sudo install -d -o root -g smbteam -m 2770 /srv/samba/team
[student@student-08 ~]$ sudo install -d -o root -g teachers -m 2775 /srv/samba/school
[student@student-08 ~]$ echo 'Public read-only file' | sudo tee /srv/samba/public/readme.txt
Public read-only file
[student@student-08 ~]$ echo 'School shared file' | sudo tee /srv/samba/school/lesson.txt
School shared file
[student@student-08 ~]$ sudo chmod 644 /srv/samba/{public/readme,school/lesson}.txt
[student@student-08 ~]$ sudo ls -ld /srv/samba/{public,private,team,school}
drwxrwx--- 2 smbuser smbuser  4096 дек 12 13:16 /srv/samba/private
drwxr-xr-x 2 root    root     4096 дек 12 13:16 /srv/samba/public
drwxrwsr-x 2 root    teachers 4096 дек 12 13:16 /srv/samba/school
drwxrws--- 2 root    smbteam  4096 дек 12 13:16 /srv/samba/team
~~~

Каталоги **public** и **school** содержат файлы для проверки чтения. Владелец **private** — **smbuser**, группа каталога **team** — **smbteam**, а группа **school** — **teachers**. Режимы **2770** и **2775** устанавливают **setgid**, поэтому новые файлы и подкаталоги наследуют группу общего каталога.

### 4. Настройка общих ресурсов

**Резервная копия конфига**

~~~console
[student@student-08 ~]$ sudo cp -ai /etc/samba/smb.conf /etc/samba/smb.conf.before-samba8

[student@student-08 ~]$ sudo grep -Ei '^[[:space:]]*map to guest[[:space:]]*=' /etc/samba/smb.conf
    map to guest = Bad User
[student@student-08 ~]$ sudo sed -n '/^\[public\]/,$p' /etc/samba/smb.conf
[public]
    path = /srv/samba/public
    guest ok = yes
    read only = yes

[private]
    path = /srv/samba/private
    valid users = smbuser
    guest ok = no
    read only = no

[team]
    path = /srv/samba/team
    valid users = @smbteam
    force group = smbteam
    read only = no
    create mask = 0660
    force create mode = 0660
    directory mask = 2770
    force directory mode = 2770

[school]
    path = /srv/samba/school
    valid users = @teachers @students
    write list = @teachers
    read only = yes
    create mask = 0664
    force create mode = 0664
    directory mask = 2775
    force directory mode = 2775
~~~

В секцию **[global]** я добавил **map to guest = Bad User**, а в конец файла — четыре секции ресурсов. Строка **path** в каждой секции показывает каталог, доступный по SMB.

| Ресурс | Каталог | Доступ |
| --- | --- | --- |
| **public** | /srv/samba/public | Гость без пароля, только чтение |
| **private** | /srv/samba/private | smbuser после аутентификации, чтение и запись |
| **team** | /srv/samba/team | Участники smbteam, чтение и запись |
| **school** | /srv/samba/school | teachers читают и пишут, students читают, остальные получают отказ |

Для **school** директива **valid users** допускает только две группы. **read only = yes** задаёт режим чтения, а **write list = @teachers** разрешает преподавателям запись. Права общего ресурса действуют вместе с правами каталога в Linux. Для **team** параметры **force group** и **force create mode** дают группе **smbteam** доступ к новым файлам.

### 5. Проверка конфигурации и запуск

~~~console
[student@student-08 ~]$ sudo testparm -s /etc/samba/smb.conf &&
  sudo systemctl restart smb nmb &&
  systemctl is-active smb nmb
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
	guest ok = Yes
	path = /srv/samba/public


[private]
	path = /srv/samba/private
	read only = No
	valid users = smbuser


[team]
	create mask = 0660
	directory mask = 02770
	force create mode = 0660
	force directory mode = 02770
	force group = smbteam
	path = /srv/samba/team
	read only = No
	valid users = @smbteam


[school]
	create mask = 0664
	directory mask = 02775
	force create mode = 0664
	force directory mode = 02775
	path = /srv/samba/school
	valid users = @teachers @students
	write list = @teachers
active
active
~~~

Команда **testparm** прочитала **/etc/samba/smb.conf** и вывела **Loaded services file OK.**. Связка **&&** разрешила перезапуск после успешного завершения проверки. Две строки **active** подтверждают работу служб **smb** и **nmb**. Строка о GnuTLS относится к совместимости с NTLM, а проверка конфигурации завершилась успешно.

### 6. Слушающие порты

~~~console
[student@student-08 ~]$ sudo ss -tulpn | grep -E 'smbd|nmbd'
udp   UNCONN 0      0      192.168.6.255:137       0.0.0.0:*    users:(("nmbd",pid=6846,fd=15))
udp   UNCONN 0      0      192.168.6.108:137       0.0.0.0:*    users:(("nmbd",pid=6846,fd=14))
udp   UNCONN 0      0            0.0.0.0:137       0.0.0.0:*    users:(("nmbd",pid=6846,fd=12))
udp   UNCONN 0      0      192.168.6.255:138       0.0.0.0:*    users:(("nmbd",pid=6846,fd=17))
udp   UNCONN 0      0      192.168.6.108:138       0.0.0.0:*    users:(("nmbd",pid=6846,fd=16))
udp   UNCONN 0      0            0.0.0.0:138       0.0.0.0:*    users:(("nmbd",pid=6846,fd=13))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=6848,fd=29))
tcp   LISTEN 0      50           0.0.0.0:139       0.0.0.0:*    users:(("smbd",pid=6848,fd=30))
tcp   LISTEN 0      50              [::]:445          [::]:*    users:(("smbd",pid=6848,fd=27))
tcp   LISTEN 0      50              [::]:139          [::]:*    users:(("smbd",pid=6848,fd=28))
~~~

Процесс **smbd** слушал **TCP 139** и **TCP 445** на IPv4 и IPv6. Процесс **nmbd** использовал **UDP 137** и **UDP 138** для служб NetBIOS.

### 7. Проверка доступа к school

Проверки я выполнил на ВМ через **smbclient** по адресу **127.0.0.1**. Для проверки записи подготовил локальный файл **upload.txt**.

~~~console
[student@student-08 ~]$ test_dir=$(mktemp -d) && cd "$test_dir" &&
  echo 'Samba upload test' > upload.txt && ls -l upload.txt
-rw-r--r-- 1 student student 18 дек 12 13:27 upload.txt
~~~

#### teacher1 — чтение и запись

~~~console
[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/school -U "teacher1%$samba_pass" \
  -c 'get lesson.txt teacher-read.txt; put upload.txt teacher.txt; ls'
getting file \lesson.txt of size 19 as teacher-read.txt (4,6 KiloBytes/sec) (average 4,6 KiloBytes/sec)
putting file upload.txt as \teacher.txt (5,9 kB/s) (average 5,9 kB/s)
  .                                   D        0  Sat Dec 12 13:27:56 2026
  ..                                  D        0  Sat Dec 12 13:27:56 2026
  lesson.txt                          N       19  Sat Dec 12 13:26:16 2026
  teacher.txt                         A       18  Sat Dec 12 13:27:56 2026

		15454048 blocks of size 1024. 13056192 blocks available
~~~

Пользователь **teacher1** скачал **lesson.txt** и загрузил **teacher.txt**. Загруженный файл появился в списке ресурса.

#### student1 — только чтение

~~~console
[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/school -U "student1%$samba_pass" \
  -c 'get lesson.txt student-read.txt; put upload.txt student.txt'
getting file \lesson.txt of size 19 as student-read.txt (18,6 KiloBytes/sec) (average 18,6 KiloBytes/sec)
NT_STATUS_ACCESS_DENIED opening remote file \student.txt
~~~

Пользователь **student1** скачал **lesson.txt**. Попытка записать **student.txt** завершилась отказом **NT_STATUS_ACCESS_DENIED**.

#### outsider1 — отказ при подключении

~~~console
[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/school -U "outsider1%$samba_pass" -c 'ls'
tree connect failed: NT_STATUS_ACCESS_DENIED
~~~

Пользователь **outsider1** не состоит в группах **teachers** и **students**. Сервер отклонил подключение к ресурсу до просмотра каталога.

### 8. Проверка public, private и team

#### public — гостевой доступ

~~~console
[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/public -N -U samba_guest08 \
  -c 'get readme.txt public-read.txt; put upload.txt guest.txt'
getting file \readme.txt of size 22 as public-read.txt (21,5 KiloBytes/sec) (average 21,5 KiloBytes/sec)
NT_STATUS_ACCESS_DENIED opening remote file \guest.txt
~~~

Гость подключился без пароля и скачал **readme.txt**. Попытка загрузить **guest.txt** завершилась отказом, поэтому гостевой доступ ограничен чтением.

#### private — доступ после аутентификации

~~~console
[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/private -U "smbuser%$samba_pass" \
  -c 'put upload.txt private.txt; get private.txt private-read.txt; ls'
putting file upload.txt as \private.txt (8,8 kB/s) (average 8,8 kB/s)
getting file \private.txt of size 18 as private-read.txt (17,6 KiloBytes/sec) (average 17,6 KiloBytes/sec)
  .                                   D        0  Sat Dec 12 13:28:55 2026
  ..                                  D        0  Sat Dec 12 13:28:55 2026
  private.txt                         A       18  Sat Dec 12 13:28:55 2026

		15454048 blocks of size 1024. 13056172 blocks available

[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/private -U "teacher1%$samba_pass" -c 'ls'
tree connect failed: NT_STATUS_ACCESS_DENIED
~~~

Пользователь **smbuser** загрузил и скачал **private.txt**. Попытку подключения под **teacher1** сервер отклонил, поскольку ресурс разрешён только **smbuser**.

#### team — доступ для группы smbteam

~~~console
[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/team -U "smbuser%$samba_pass" \
  -c 'put upload.txt team.txt; get team.txt team-read.txt; ls'
putting file upload.txt as \team.txt (4,4 kB/s) (average 4,4 kB/s)
getting file \team.txt of size 18 as team-read.txt (8,8 KiloBytes/sec) (average 8,8 KiloBytes/sec)
  .                                   D        0  Sat Dec 12 13:29:23 2026
  ..                                  D        0  Sat Dec 12 13:29:23 2026
  team.txt                            A       18  Sat Dec 12 13:29:23 2026

		15454048 blocks of size 1024. 13056168 blocks available

[student@student-08 tmp.DwJkVBprp5]$ smbclient //127.0.0.1/team -U "teacher1%$samba_pass" -c 'ls'
tree connect failed: NT_STATUS_ACCESS_DENIED
~~~

Участник **smbteam** загрузил и скачал **team.txt**. Пользователь **teacher1** не входит в эту группу и получил отказ при подключении.

### Итог

На ВМ **student-08** я настроил четыре ресурса Samba и проверил их через SMB-клиент. На ресурсе **school** подтверждены три уровня доступа: чтение и запись для преподавателя, чтение для студента и отказ для пользователя вне обеих групп.
