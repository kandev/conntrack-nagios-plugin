# Conntrack Nagios plugin

[English](#english) | [Български](#български)

## English

A lightweight Bash plugin for Nagios/NRPE that checks the number of active Linux connection tracking (conntrack) entries against the configured maximum. It reads two local kernel counters and does not list individual connections.

### Requirements and permissions

- Linux with Netfilter connection tracking available and Bash installed.
- Nagios/NRPE running on the monitored router.
- Read access to `/proc/sys/net/netfilter/nf_conntrack_count` and `/proc/sys/net/netfilter/nf_conntrack_max`.

The plugin runs as the unprivileged `nagios` user. On standard Linux kernels, these files are readable by ordinary users (permissions 0444 and 0644 respectively). No sudo rule, elevated privileges, kernel capabilities or `conntrack` utility are required for the check.

### Installation (Ubuntu/Debian)

Download or clone this repository, then run the installation commands as an administrator:

```bash
sudo install -o root -g root -m 0755 check_conntrack.sh /usr/lib/nagios/plugins/check_conntrack
```

Test the actual plugin as the NRPE user:

```bash
sudo -u nagios /usr/lib/nagios/plugins/check_conntrack
echo $?
```

If the result is UNKNOWN, check the counters using the same user:

```bash
sudo -u nagios cat /proc/sys/net/netfilter/nf_conntrack_count
sudo -u nagios cat /proc/sys/net/netfilter/nf_conntrack_max
```

If the counters are absent, check whether Netfilter connection tracking is enabled. If needed, an administrator can load the module with `sudo modprobe nf_conntrack`. If permission is denied, inspect the NRPE service's security restrictions (for example AppArmor or systemd sandboxing). Ensure NRPE runs in the router's network namespace. Do not make the sysctl files writable or grant Nagios root privileges.

### Command-line options

```bash
/usr/lib/nagios/plugins/check_conntrack -w 70 -c 85
/usr/lib/nagios/plugins/check_conntrack -h
```

Both options are optional. The defaults are `-w 80 -c 90`. Use whole percentages from 0 to 100, with warning strictly lower than critical. Invalid arguments return UNKNOWN (exit code 3).

### NRPE configuration

Add to `/etc/nagios/nrpe.cfg` or an included configuration file:

```ini
command[check_conntrack]=/usr/lib/nagios/plugins/check_conntrack -w 80 -c 90
```

Restart NRPE:

```bash
sudo systemctl restart nagios-nrpe-server
```

From the Nagios server, test the configured command (replace `ROUTER_IP` with the router's address):

```bash
/usr/lib/nagios/plugins/check_nrpe -H ROUTER_IP -c check_conntrack
```

Example Nagios service definition, assuming the standard `check_nrpe` command is already configured:

```cfg
define service {
    use                 generic-service
    host_name           router
    service_description Conntrack utilization
    check_command       check_nrpe!check_conntrack
}
```

Replace `router` with your Nagios host name and reload Nagios after validating the configuration.

### Status and performance data

With the default thresholds:

| Utilization | Status | Exit code |
|---|---|---:|
| Below 80% | OK | 0 |
| 80% to below 90% | WARNING | 1 |
| 90% or above | CRITICAL | 2 |
| Missing, unreadable or invalid counters | UNKNOWN | 3 |

The thresholds are inclusive. Performance data reflects the effective threshold values supplied on the command line.

Example output:

```text
CONNTRACK OK - 62031/2000000 connections (3.10%) | usage=3.10%;80;90;0;100 connections=62031;;;0;2000000
```

The performance data contains utilization in percent and the current number of entries for graphing. Nagios handles notifications according to its service and contact configuration.

## Български

Лек Bash плъгин за Nagios/NRPE, който сравнява текущия брой conntrack записи в Linux с максимално допустимия. Чете два локални брояча на ядрото, без да извежда списък на отделните връзки.

### Изисквания и права

- Linux с активиран Netfilter conntrack и инсталиран Bash.
- Nagios/NRPE на наблюдавания рутер.
- Права за четене на `/proc/sys/net/netfilter/nf_conntrack_count` и `/proc/sys/net/netfilter/nf_conntrack_max`.

Плъгинът се изпълнява с непривилегирования потребител `nagios`. При стандартно Linux ядро броячите са достъпни за четене от обикновени потребители (права съответно 0444 и 0644). За самата проверка не са необходими sudo правила, root права, допълнителни capabilities или програмата `conntrack`.

### Инсталиране (Ubuntu/Debian)

Изтеглете или клонирайте хранилището. Изпълнете инсталацията с административни права:

```bash
sudo install -o root -g root -m 0755 check_conntrack.sh /usr/lib/nagios/plugins/check_conntrack
```

Проверете изпълнението с потребителя на NRPE:

```bash
sudo -u nagios /usr/lib/nagios/plugins/check_conntrack
echo $?
```

При статус UNKNOWN проверете достъпа до броячите:

```bash
sudo -u nagios cat /proc/sys/net/netfilter/nf_conntrack_count
sudo -u nagios cat /proc/sys/net/netfilter/nf_conntrack_max
```

Ако броячите липсват, проверете дали Netfilter conntrack е активиран. При необходимост администратор може да зареди модула с `sudo modprobe nf_conntrack`. При отказан достъп проверете ограниченията на NRPE (например AppArmor или systemd sandboxing). NRPE трябва да работи в мрежовото пространство (network namespace) на рутера. Не променяйте правата на sysctl файловете за запис и не давайте root права на Nagios.

### Аргументи на командния ред

```bash
/usr/lib/nagios/plugins/check_conntrack -w 70 -c 85
/usr/lib/nagios/plugins/check_conntrack -h
```

Двата аргумента са незадължителни. Стойностите по подразбиране са `-w 80 -c 90`. Допускат се цели проценти от 0 до 100, като прагът за WARNING трябва да е строго по-нисък от CRITICAL. При невалидни аргументи се връща UNKNOWN (код 3).

### Конфигуриране на NRPE

Добавете в `/etc/nagios/nrpe.cfg` или включен конфигурационен файл:

```ini
command[check_conntrack]=/usr/lib/nagios/plugins/check_conntrack -w 80 -c 90
```

Рестартирайте NRPE:

```bash
sudo systemctl restart nagios-nrpe-server
```

От Nagios сървъра проверете командата, като замените `ROUTER_IP` с адреса на рутера:

```bash
/usr/lib/nagios/plugins/check_nrpe -H ROUTER_IP -c check_conntrack
```

Примерна услуга в Nagios, ако стандартната команда `check_nrpe` вече е конфигурирана:

```cfg
define service {
    use                 generic-service
    host_name           router
    service_description Conntrack utilization
    check_command       check_nrpe!check_conntrack
}
```

Заменете `router` с името на хоста в Nagios, валидирайте конфигурацията и презаредете Nagios.

### Статуси и данни за графики

При праговете по подразбиране:

| Запълване | Статус | Код |
|---|---|---:|
| Под 80% | OK | 0 |
| От 80% до под 90% | WARNING | 1 |
| 90% и повече | CRITICAL | 2 |
| Липсващи, недостъпни или невалидни броячи | UNKNOWN | 3 |

Праговете включват граничните стойности. В данните за графики се използват действителните прагове, зададени чрез аргументите.

Примерен резултат:

```text
CONNTRACK OK - 62031/2000000 connections (3.10%) | usage=3.10%;80;90;0;100 connections=62031;;;0;2000000
```

Плъгинът връща performance data с процента запълване и текущия брой записи за графики. Nagios изпраща известия според настройките на услугата и контактите.

## References / Източници

- [Linux kernel conntrack sysctl documentation](https://docs.kernel.org/networking/nf_conntrack-sysctl.html)
- [Linux kernel source (sysctl permissions)](https://github.com/torvalds/linux/blob/v6.8/net/netfilter/nf_conntrack_standalone.c)
- [Monitoring Plugins development guidelines](https://www.monitoring-plugins.org/doc/guidelines.html)
