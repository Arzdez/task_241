# iptables: входящий трафик и сохранение правил

[Условие](https://github.com/Arzdez/task_241/blob/master2/9-Firewall/task1.md) · [справка iptables-restore](https://manpages.debian.org/trixie/iptables/iptables-restore.8.en.html)

`sudo apt-get install iptables` устанавливает утилиты. Исходные политики и правила смотрят командой `iptables -S`, полную конфигурацию сохраняют через `iptables-save`. Команды изменения выполняются из консоли гостя, которая не зависит от SSH. В отдельном сетевом пространстве открывается SSH-сеанс до изменения правил и проверяется ещё один независимый сеанс после. SSH в этом опыте слушает нестандартный TCP-порт **22292** на адресе **10.203.19.1**. По умолчанию OpenSSH использует TCP 22, не UDP.

Правила собираются в новой цепочке прежде, чем направлять в неё трафик:

```bash
iptables -N COURSE_LAB9_IN
iptables -A COURSE_LAB9_IN -i lo -j ACCEPT
iptables -A COURSE_LAB9_IN -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A COURSE_LAB9_IN -p tcp --dport 22292 -j ACCEPT
iptables -A COURSE_LAB9_IN -p icmp --icmp-type echo-request -j ACCEPT
iptables -A COURSE_LAB9_IN -j DROP
iptables -I INPUT 1 -j COURSE_LAB9_IN
```

Последний DROP относится к трафику, не принятому предыдущими правилами. Политики OUTPUT и FORWARD не меняются; опыт относится к IPv4. Отдельная цепочка и сохранённый снимок исходного состояния упрощают откат из консоли, если новое SSH-подключение перестало устанавливаться.

Тестовый TCP-порт `18089` открывается правилом с `-I COURSE_LAB9_IN 4` перед DROP. Наличие слушателя не считается достаточным: проверяется TCP-подключение из отдельного сетевого пространства до открытия, после открытия и после удаления правила через `-D COURSE_LAB9_IN -p tcp --dport 18089 -j ACCEPT`.

Правила в ядре не сохраняются при перезагрузке сами по себе. Этот вариант сохраняет результат `iptables-save` в `/var/lib/course-firewall/persistent.rules`. Одноразовый unit `lab9-iptables-restore.service` с включённой автозагрузкой выполняет `iptables-restore` из этого файла. Доказательство перезагрузки — разные значения `/proc/sys/kernel/random/boot_id`, активный unit и вывод цепочки после загрузки. Перед запуском firewalld последующий этап возвращает исходный снимок iptables, чтобы не смешивать два способа фильтрации.

## Скриншоты прогона

- [Правила и сохранение](task1_sol_IPTABLES_RULES.png)
- [Восстановление правил и новый SSH-вход](task1_sol_IPTABLES_REBOOT.png)
- [Фактический вывод гостевой консоли с двумя boot ID](task1_sol_assets/iptables.txt)
- [Сценарий проверки после загрузки](task1_sol_assets/after-reboot.sh)


Сценарии: [firewall_common.sh](task1_sol_assets/firewall_common.sh), [guest_iptables.sh](task1_sol_assets/guest_iptables.sh).
