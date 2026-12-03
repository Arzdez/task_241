# firewalld: зоны, сервисы и постоянные правила

[Условие](https://github.com/Arzdez/task_241/blob/master2/9-Firewall/task2.md) · [runtime и permanent](https://firewalld.org/documentation/configuration/runtime-versus-permanent.html)

В Debian установка: `sudo apt-get install firewalld`. Запуск после восстановления исходных правил iptables: `systemctl start firewalld`. Управляется только замкнутым интерфейсом `labfw0` внутри гостя; для клиента создан противоположный конец veth в отдельном сетевом пространстве. У зоны `public` проверяются привязанные интерфейсы командой `firewall-cmd --get-active-zones`, сервисы и порты — `firewall-cmd --zone=public --list-all`.

В отличие от номера порта, определение сервиса описывает необходимые протоколы и порты по имени. Здесь используются штатные `ssh` на TCP 22 и `samba`. Если SSH уже разрешён исходной зоной, повторно менять runtime не требуется; при подготовке постоянной конфигурации проверка или повторное добавление безопасны. Для Samba подключение проверяется реальным SMB-клиентом с другого конца veth.

```bash
firewall-cmd --zone=public --add-service=ssh
firewall-cmd --zone=public --add-service=samba
firewall-cmd --zone=public --add-port=18090/tcp
firewall-cmd --zone=public --list-ports
firewall-cmd --zone=public --remove-port=18090/tcp
firewall-cmd --permanent --zone=public --change-interface=labfw0
firewall-cmd --permanent --zone=public --add-service=ssh
firewall-cmd --permanent --zone=public --add-service=samba
firewall-cmd --permanent --zone=public --list-all
firewall-cmd --reload
firewall-cmd --zone=public --list-all
```

Без `--permanent` меняется действующее состояние; после `--reload` оно пересобирается из постоянных настроек. Тестовый TCP-порт не включается в постоянные правила. Backend проверяется не на глаз по файлу настроек, а по факту наличия активной таблицы `inet firewalld` в `nft list tables`: в этом варианте это nftables.

## Скриншоты прогона

- [Настройки зоны после reload](task2_sol_FIREWALLD_RELOAD.png)
- [Подключение к Samba и активный backend nftables](task2_sol_FIREWALLD_BACKEND.png)
- [Фактический вывод: зона до изменений, SSH, отказ и разрешение Samba, runtime, permanent, reload](task2_sol_assets/firewalld.txt)


Сценарии: [firewall_common.sh](task2_sol_assets/firewall_common.sh), [guest_firewalld.sh](task2_sol_assets/guest_firewalld.sh).
