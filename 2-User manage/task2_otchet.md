# Рассохацкий Вадим 241 группа
# Запрещаем

1) Запретите пользователю `user1` из предыдущего задания выполнять вход в систему.
2) Покажите, как именно вы это сделали, и как проверить состояние учётной записи.
3) Какие ещё способы запретить интерактивный вход вы знаете?
4) Можно ли создать двух пользователей с одинаковым `username`?
5) Можно ли создать двух пользователей с одинаковым UID? Что в таком случае увидит система?
6) Верните пользователю `user1` возможность входа.

## Критерий приёмки

В отчёте должны быть:
- команда, которой был запрещён вход `user1`;
- вывод, подтверждающий текущее состояние учётной записи;
- описание как минимум двух способов запрета интерактивного входа;
- ответ на вопрос о возможности одинаковых `username`;
- ответ на вопрос о возможности одинаковых UID и краткое описание последствий;
- команда восстановления возможности входа;
- подтверждение, что после восстановления вход снова разрешён.

# Отчёт по практической работе: Запрещаем


---

## 0. Исходное состояние `user1`

Сначала проверим состояние учётной записи пользователя.

**Команды:**

```bash
getent passwd user1
sudo passwd -S user1
sudo chage -l user1
```

**Результат:**

```text
[student@student-25 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/bin/bash
[student@student-25 ~]$ sudo passwd -S user1
Password set, yescrypt encryption.
[student@student-25 ~]$ sudo chage -l user1
Последний раз пароль был изменён				: дек 02, 2026
Срок действия пароля истекает					: никогда
Пароль будет деактивирован через				: никогда
Срок действия учётной записи истекает				: никогда
Минимальное количество дней между сменой пароля			: -1
Максимальное количество дней между сменой пароля		: -1
Количество дней с предупреждением перед деактивацией пароля	: -1
```


**Пояснение:** учётная запись активна, пароль установлен, срок действия не ограничен, оболочка — `/bin/bash`.

## 1. Запрет входа

Для блокировки пароля пользователя используем команду `usermod -L`.

**Команда:**

```bash
sudo usermod -L user1
```

**Пояснение:** команда блокирует пароль, добавляя символ `!` перед его хэшем. При этом сам пароль сохраняется и может быть восстановлен при разблокировке.

## 2. Проверка состояния учётной записи

**Команды:**

```bash
sudo passwd -S user1
sudo awk -F: '$1=="user1"{print $1":"substr($2,1,2)}' /etc/tcb/user1/shadow
su - user1
```

**Результат:**

```text
[student@student-25 ~]$ sudo passwd -S user1
Locked password, yescrypt encryption.
[student@student-25 ~]$ sudo awk -F: '$1=="user1"{print $1":"substr($2,1,2)}' /etc/tcb/user1/shadow
user1:!$
[student@student-25 ~]$ su - user1
Password: 
su: Authentication failure
```

**Пояснение:** статус `Locked password` и символ `!` перед хэшем подтверждают блокировку пароля. Попытка входа обычным пользователем завершается ошибкой `Authentication failure`. Блокировка относится к входу по паролю: `root` по-прежнему может войти от имени `user1` через `sudo su - user1`, а вход по SSH-ключу тоже остаётся возможным.


## 3. Другие способы запретить интерактивный вход

### Способ 1. Использование оболочки `nologin`

**Команды:**

```bash
sudo usermod -s /usr/sbin/nologin user1
getent passwd user1
sudo su - user1
```

**Результат:**

```text
[student@student-25 ~]$ sudo usermod -s /usr/sbin/nologin user1
[student@student-25 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/usr/sbin/nologin
[student@student-25 ~]$ sudo su - user1
This account is currently not available.
```

**Пояснение:** оболочка `nologin` запрещает пользователю открывать интерактивную сессию.

### Способ 2. Истечение срока действия учётной записи

Установим оболочку обратно и зададим дату окончания действия учётной записи в прошлом.

**Команды:**

```bash
sudo usermod -s /bin/bash user1
sudo chage -E 0 user1
sudo chage -l user1 | grep 'Account expires'
```

**Результат:**

```text
[student@student-25 ~]$ sudo usermod -s /bin/bash user1
[student@student-25 ~]$ sudo chage -E 0 user1
[student@student-25 ~]$ sudo LC_ALL=C chage -l user1 | grep 'Account expires'
Account expires						: Jan 01, 1970
```

Для проверки сначала попробуем войти через `sudo su - user1`:

```text
[student@student-25 ~]$ sudo su - user1
Your account has expired; please contact your system administrator.
Account management:- User account has expired
(Ignored)
```

Затем проверим ограничение от обычного пользователя. Для этого временно снимем блокировку пароля:

```bash
sudo usermod -U user1
sudo passwd -S user1
su - user1
```

**Результат:**

```text
[student@student-25 ~]$ sudo usermod -U user1
[student@student-25 ~]$ sudo passwd -S user1
Password set, yescrypt encryption.
[student@student-25 ~]$ su - user1
Password: 
Your account has expired; please contact your system administrator.
su: User account has expired
```

**Пояснение:** при запуске от `root` (`sudo su - user1`) сообщение об истёкшем сроке помечено `(Ignored)`: `root` может обходить это ограничение. Поэтому проверка выполнена от обычного пользователя: даже при разблокированном пароле вход запрещён из-за истёкшего срока действия учётной записи (`User account has expired`).

### Другие способы

Также можно использовать:

- `DenyUsers user1` в `/etc/openssh/sshd_config` — запрет входа по SSH для указанного пользователя;
- `pam_access` — ограничение входа с помощью правил PAM;
- файл `/etc/nologin` — запрет входа обычным пользователям на время технических работ.

Важно: блокировка пароля через `usermod -L` сама по себе не запрещает вход по SSH-ключу.
3
## 4. Можно ли создать двух пользователей с одинаковым username?

Нет. В системе имя пользователя должно быть уникальным.

```bash
sudo useradd user1
echo "код возврата: $?"
getent passwd | grep -c '^user1:'
```

**Результат:**

```text
[student@student-25 ~]$ sudo useradd user1
useradd: user 'user1' already exists
[student@student-25 ~]$ echo "код возврата: $?"
код возврата: 9
[student@student-25 ~]$ getent passwd | grep -c '^user1:'
1
```

**Пояснение:** система отклоняет создание пользователя с уже существующим именем. В базе остаётся только одна запись `user1`.

## 5. Можно ли создать двух пользователей с одинаковым UID?

Да, но для этого необходимо использовать ключ `-o`. Без него система запрещает повторное использование UID.

**Проверка без ключа `-o`:**

```bash
sudo useradd -m -u 1001 user3
echo "код возврата: $?"
```

**Результат:**

```text
[student@student-25 ~]$ sudo useradd -m -u 1001 user3
useradd: UID 1001 не является уникальным
[student@student-25 ~]$ echo "код возврата: $?"
код возврата: 4
```

**Создание пользователя с одинаковым UID:**

```bash
sudo useradd -m -o -u 1001 -s /bin/bash user3
echo "код возврата: $?"
getent passwd | awk -F: '$3==1001'
```

**Результат:**

```text
[student@student-25 ~]$ sudo useradd -m -o -u 1001 -s /bin/bash user3
[student@student-25 ~]$ echo "код возврата: $?"
код возврата: 0
[student@student-25 ~]$ getent passwd | awk -F: '$3==1001'
user1:x:1001:1002::/home/user1:/bin/bash
user3:x:1001:1005::/home/user3:/bin/bash
```

**Проверка идентификаторов:**

```bash
id user1
id user3
```

**Результат:**

```text
[student@student-25 ~]$ id user1
uid=1001(user1) gid=1002(user1) группы=1002(user1),10(wheel),1004(labusers)
[student@student-25 ~]$ id user3
uid=1001(user1) gid=1005(user3) группы=1002(user1)
```

**Проверка владельца файла:**

```bash
sudo -u user3 touch /home/user3/test_uid.txt
sudo ls -l /home/user3/test_uid.txt
sudo ls -ln /home/user3/test_uid.txt
sudo stat -c 'owner=%U uid=%u group=%G gid=%g' /home/user3/test_uid.txt
```

**Результат:**

```text
[student@student-25 ~]$ sudo -u user3 touch /home/user3/test_uid.txt
[student@student-25 ~]$ sudo ls -l /home/user3/test_uid.txt
-rw-r--r-- 1 user1 user3 0 ноя 27 18:05 /home/user3/test_uid.txt
[student@student-25 ~]$ sudo ls -ln /home/user3/test_uid.txt
-rw-r--r-- 1 1001 1005 0 ноя 27 18:05 /home/user3/test_uid.txt
[student@student-25 ~]$ sudo stat -c 'owner=%U uid=%u group=%G gid=%g' /home/user3/test_uid.txt
owner=user1 uid=1001 group=user3 gid=1005
```

**Пояснение:** система определяет владельца файла по числовому UID, а имя подставляет по первой найденной записи с этим UID. Поэтому файл, созданный `user3`, показан как принадлежащий `user1` (`ls -ln` показывает один и тот же UID `1001`), и в выводе `id user3` в поле `uid` тоже стоит имя `user1`. Фактически `user1` и `user3` получают одинаковые права на файлы этого UID. Это приводит к путанице с владельцами файлов и нарушает разграничение доступа, поэтому дублировать UID без необходимости не следует.

Это может привести к путанице с владельцами файлов и проблемам безопасности.

После проверки удалим тестового пользователя.

**Команды:**

```bash
sudo userdel -r user3
getent passwd user3
getent passwd | awk -F: '$3==1001'
```

**Результат:**

```text
[student@student-25 ~]$ sudo userdel -r user3
[student@student-25 ~]$ getent passwd user3
[student@student-25 ~]$ getent passwd | awk -F: '$3==1001'
user1:x:1001:1002::/home/user1:/bin/bash
```

Тестовый пользователь удалён, первоначальная запись `user1` сохранена.

## 6. Восстановление возможности входа

Для восстановления доступа необходимо снять блокировку пароля, вернуть стандартную оболочку и отменить ограничение срока действия учётной записи.

**Команды:**

```bash
sudo usermod -U user1
sudo usermod -s /bin/bash user1
sudo chage -E -1 user1
sudo passwd -S user1
sudo chage -l user1 | grep 'Account expires'
getent passwd user1
sudo awk -F: '$1=="user1"{print $1":"substr($2,1,2)}' /etc/tcb/user1/shadow
```

**Результат:**

```text
[student@student-25 ~]$ sudo usermod -U user1
[student@student-25 ~]$ sudo usermod -s /bin/bash user1
[student@student-25 ~]$ sudo chage -E -1 user1
[student@student-25 ~]$ sudo passwd -S user1
Password set, yescrypt encryption.
[student@student-25 ~]$ sudo chage -l user1 | grep 'Account expires'
Account expires                                         : never
[student@student-25 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/bin/bash
[student@student-25 ~]$ sudo awk -F: '$1=="user1"{print $1":"substr($2,1,2)}' /etc/tcb/user1/shadow
user1:$y
```

**Пояснение:** ключ `-U` снимает блокировку пароля, `usermod -s` возвращает оболочку `/bin/bash`, а `chage -E -1` отменяет срок окончания учётной записи. Проверка показывает, что пароль установлен и разблокирован, срок действия не ограничен, оболочка `/bin/bash` на месте. Последняя команда выводит только первые два символа хэша (`$y` означает yescrypt), сам хэш не раскрывается.

### Проверка возможности входа

**Команды:**

```bash
su - user1
whoami
exit
```

**Результат:**

```text
[student@student-25 ~]$ su - user1
Password:
[user1@student-25 ~]$ whoami
user1
[user1@student-25 ~]$ exit
logout
```

**Пояснение:** вход под `user1` выполнен, команда `whoami` вернула `user1`, значит, ограничения сняты и возможность входа восстановлена.

---