# Брандт Егор, 241 группа

# Запрещаем

1. Ограничить вход в систему для `user1` из предыдущего задания.
2. Показать, как введено ограничение и как проверить состояние учётной записи.
3. Описать другие способы запретить интерактивный вход.
4. Проверить, допускаются ли две учётные записи с одним именем.
5. Проверить, можно ли двум записям назначить один UID и как это отобразится в системе.
6. Восстановить вход для `user1`.

## Критерии приёмки

- команда, которой ограничили вход для `user1`.
- вывод проверки состояния учётной записи.
- описание хотя бы двух способов запрета интерактивного входа.
- результат проверки повторяющегося имени пользователя.
- результат проверки одинаковых UID и объяснение последствий.
- команда восстановления доступа.
- вывод, подтверждающий, что вход снова возможен.

# Отчёт по практической работе «Запрещаем»

## 1. Ограничение входа для `user1`

**Команда**

```bash
sudo usermod -L user1
```

**Результат**

Для самой команды отдельного сообщения в журнале нет. Изменение проверено в пункте 2.

**Пояснение**

Командой `usermod -L` я заблокировал вход по паролю для `user1`.

## 2. Проверка состояния учётной записи

### Исходное состояние

**Команды**

```bash
getent passwd user1
sudo passwd -S user1
sudo chage -l user1
```

**Результат**

```text
[student@student-08 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/bin/bash
[student@student-08 ~]$ sudo passwd -S user1
Password set, yescrypt encryption.
[student@student-08 ~]$ sudo chage -l user1
Последний раз пароль был изменён				: дек 10, 2026
Срок действия пароля истекает					: никогда
Пароль будет деактивирован через				: никогда
Срок действия учётной записи истекает				: никогда
Минимальное количество дней между сменой пароля			: -1
Максимальное количество дней между сменой пароля		: -1
Количество дней с предупреждением перед деактивацией пароля	: -1
```

**Пояснение**

У user1 был установлен пароль, оболочкой был /bin/bash, срок действия учётной записи не был ограничен.

### После блокировки пароля

**Команды**

```bash
sudo passwd -S user1
su - user1
```

**Результат**

```text
[student@student-08 ~]$ sudo passwd -S user1
Locked password, yescrypt encryption.
[student@student-08 ~]$ su - user1
Password:
su: Authentication failure
```

**Пояснение**

После usermod -L статус стал Locked password. Вход по паролю через su завершился отказом. Блокировка пароля сама по себе не отключает все способы входа.

## 3. Другие способы запрета интерактивного входа

### Оболочка `nologin`

**Команды**

```bash
nologin_shell=$(command -v nologin || printf '%s\n' /usr/sbin/nologin)
sudo test -x "$nologin_shell" &&
  sudo usermod -s "$nologin_shell" user1
getent passwd user1
sudo su - user1
```

**Результат**

```text
[student@student-08 ~]$ nologin_shell=$(command -v nologin || printf '%s\n' /usr/sbin/nologin)
[student@student-08 ~]$ sudo test -x "$nologin_shell" &&
>   sudo usermod -s "$nologin_shell" user1
[student@student-08 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/usr/sbin/nologin
[student@student-08 ~]$ sudo su - user1
This account is currently not available.
```

**Пояснение**

В записи user1 появилась оболочка /usr/sbin/nologin. Попытка открыть интерактивную оболочку завершилась сообщением о недоступности учётной записи.

### Истечение срока действия учётной записи

**Команды**

```bash
sudo usermod -s /bin/bash user1
sudo chage -E 0 user1
sudo usermod -U user1
sudo chage -l user1
su - user1
```

**Результат**

```text
[student@student-08 ~]$ sudo usermod -s /bin/bash user1
sudo chage -E 0 user1
sudo usermod -U user1
usermod: изменения не внесены
[student@student-08 ~]$ sudo chage -l user1
Последний раз пароль был изменён				: дек 10, 2026
Срок действия пароля истекает					: никогда
Пароль будет деактивирован через				: никогда
Срок действия учётной записи истекает				: янв 01, 1970
Минимальное количество дней между сменой пароля			: -1
Максимальное количество дней между сменой пароля		: -1
Количество дней с предупреждением перед деактивацией пароля	: -1
[student@student-08 ~]$ su - user1
Password:
Your account has expired; please contact your system administrator.
su: User account has expired
```

**Пояснение**

Я вернул Bash и выполнил снятие блокировки пароля. chage показала дату истечения 1 января 1970 года. При попытке входа su сообщила, что срок действия учётной записи истёк.

## 4. Проверка одинаковых имён пользователей

**Команды**

```bash
sudo useradd user1
printf 'Код завершения: %s\n' "$?"
getent passwd | grep -c '^user1:'
```

**Результат**

```text
[student@student-08 ~]$ sudo useradd user1
useradd: пользователь «user1» уже существует
[student@student-08 ~]$ printf 'Код завершения: %s\n' "$?"
Код завершения: 9
[student@student-08 ~]$ getent passwd | grep -c '^user1:'
1
```

**Пояснение**

Создать вторую локальную запись user1 не удалось. В базе осталась одна запись с этим именем.

## 5. Проверка одинаковых UID и их последствий

### Попытка без ключа `-o`

**Команды**

```bash
uid_a="uidlab_a_${RANDOM}"
uid_b="uidlab_b_${RANDOM}"
no_login=$(command -v nologin || printf '%s\n' /usr/sbin/nologin)
if sudo useradd -M -s "$no_login" "$uid_a"; then
  shared_uid=$(id -u "$uid_a")
  printf 'Первая запись: %s; UID: %s\n' "$uid_a" "$shared_uid"
fi
sudo useradd -M -u "${shared_uid:?}" -s "$no_login" "$uid_b"
printf 'Код завершения: %s\n' "$?"
```

**Результат**

```text
[student@student-08 ~]$ uid_a="uidlab_a_${RANDOM}"
[student@student-08 ~]$ uid_b="uidlab_b_${RANDOM}"
[student@student-08 ~]$ no_login=$(command -v nologin || printf '%s\n' /usr/sbin/nologin)
[student@student-08 ~]$ if sudo useradd -M -s "$no_login" "$uid_a"; then
>   shared_uid=$(id -u "$uid_a")
>   printf 'Первая запись: %s; UID: %s\n' "$uid_a" "$shared_uid"
> fi
Первая запись: uidlab_a_2671; UID: 1002
[student@student-08 ~]$ sudo useradd -M -u "${shared_uid:?}" -s "$no_login" "$uid_b"
useradd: UID 1002 не является уникальным
[student@student-08 ~]$ printf 'Код завершения: %s\n' "$?"
Код завершения: 4
```

**Пояснение**

Для проверки я использовал временные учётные записи без прав администратора. Без ключа -o команда отклонила занятый UID.

### Создание второй записи с ключом `-o`

**Команды**

```bash
sudo useradd -M -o -u "${shared_uid:?}" -s "$no_login" "$uid_b"
getent passwd "$uid_a" "$uid_b"
id "$uid_a"
id "$uid_b"
```

**Результат**

```text
[student@student-08 ~]$ sudo useradd -M -o -u "${shared_uid:?}" -s "$no_login" "$uid_b"
[student@student-08 ~]$ getent passwd "$uid_a" "$uid_b"
uidlab_a_2671:x:1002:1005::/home/uidlab_a_2671:/usr/sbin/nologin
uidlab_b_27883:x:1002:1006::/home/uidlab_b_27883:/usr/sbin/nologin
[student@student-08 ~]$ id "$uid_a"
uid=1002(uidlab_a_2671) gid=1005(uidlab_a_2671) группы=1005(uidlab_a_2671)
[student@student-08 ~]$ id "$uid_b"
uid=1002(uidlab_a_2671) gid=1006(uidlab_b_27883) группы=1005(uidlab_a_2671)
```

**Пояснение**

Ключ -o позволил создать вторую запись с UID 1002. Имена и основные GID различаются. В поле uid команды id для обеих записей выводится имя uidlab_a_2671.

### Проверка владельца файла

**Команды**

```bash
uid_file=$(sudo -u "$uid_b" mktemp /tmp/uid-lab.XXXXXXXX)
ls -l -- "${uid_file:?}"
ls -ln -- "${uid_file:?}"
stat -c 'owner=%U uid=%u group=%G gid=%g' "${uid_file:?}"
```

**Результат**

```text
[student@student-08 ~]$ uid_file=$(sudo -u "$uid_b" mktemp /tmp/uid-lab.XXXXXXXX)
[student@student-08 ~]$ ls -l -- "${uid_file:?}"
-rw------- 1 uidlab_a_2671 uidlab_b_27883 0 дек 10 13:21 /tmp/uid-lab.JbhGwrwc
[student@student-08 ~]$ ls -ln -- "${uid_file:?}"
-rw------- 1 1002 1006 0 дек 10 13:21 /tmp/uid-lab.JbhGwrwc
[student@student-08 ~]$ stat -c 'owner=%U uid=%u group=%G gid=%g' "${uid_file:?}"
owner=uidlab_a_2671 uid=1002 group=uidlab_b_27883 gid=1006
```

**Пояснение**

Файл был создан командой от имени uidlab_b_27883. Система хранит владельца как число 1002, которое относится к обеим записям. При показе имени владельца система выбрала uidlab_a_2671. Для проверки прав владельца обе записи имеют один и тот же UID.

### Удаление временных записей и файла

**Команды**

```bash
sudo rm -- "${uid_file:?}"
sudo userdel "${uid_b:?}"
sudo userdel "${uid_a:?}"
getent passwd "$uid_a" "$uid_b"
```

**Результат**

```text
[student@student-08 ~]$ sudo rm -- "${uid_file:?}"
[student@student-08 ~]$ sudo userdel "${uid_b:?}"
[student@student-08 ~]$ sudo userdel "${uid_a:?}"
[student@student-08 ~]$ getent passwd "$uid_a" "$uid_b"
```

**Пояснение**

В присланном выводе после удаления файла и учётных записей команда getent не показала ни одной записи.

## 6. Восстановление входа для `user1`

**Команды**

```bash
sudo usermod -s /bin/bash user1
sudo chage -E -1 user1
su - user1
getent passwd user1
sudo passwd -S user1
sudo chage -l user1
```

**Результат**

```text
[student@student-08 ~]$ su - user1
Password:
[user1@student-08 ~]$ getent passwd user1
user1:x:1001:1002::/home/user1:/bin/bash

[student@student-08 ~]$ sudo passwd -S user1
Password set, yescrypt encryption.
[student@student-08 ~]$ sudo chage -l user1
Последний раз пароль был изменён				: дек 10, 2026
Срок действия пароля истекает					: никогда
Пароль будет деактивирован через				: никогда
Срок действия учётной записи истекает				: никогда
Минимальное количество дней между сменой пароля			: -1
Максимальное количество дней между сменой пароля		: -1
Количество дней с предупреждением перед деактивацией пароля	: -1
```

**Пояснение**

Для проверки я собрал строки статуса после восстановления. Пароль установлен, ограничение по сроку снято, оболочка снова /bin/bash. Приглашение user1 в терминале подтвердило успешный вход через su.
