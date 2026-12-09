# Лабораторная работа 4. LXC и LXD

[Отчёт PDF](report.pdf) · [Исходник Typst](report.typ) · [Пошаговое выполнение](WALKTHROUGH.md) · [Карта подтверждений](evidence/INDEX.md)

Стенд — Ubuntu 24.04.5 LTS в libvirt, LXD 6.10.3 LTS из snap, контейнеры на образе Ubuntu 24.04. Пул ZFS на loop-файле настроен на 5 GB. Основные опыты выполнены в проекте `default` на мосту `lxdbr0`. Для второй группы контейнеров использованы проект `lab4-practice`, мост `lxdbr4` и профиль `practice-net`.

Для проверки на стенде выполните:

```bash
lxc list --project default
lxc list --project lab4-practice -c ns4,limits.memory:RAM
lxc profile show web-profile --project default
lxc profile show db-profile --project default
```

Apache доступен по IPv4 своего контейнера. Nextcloud слушает `127.0.0.1:8088` на Ubuntu VM, LXD UI — `127.0.0.1:8443`. Для доступа с хоста используйте SSH-туннель к VM:

```bash
ssh -N -D 127.0.0.1:19080 \
  -L 127.0.0.1:8088:127.0.0.1:8088 \
  -L 127.0.0.1:8443:127.0.0.1:8443 USER@VM_IP
```

Порт 19080 можно указать как SOCKS5-прокси в браузере для доступа к IPv4 контейнера Apache. Для двух перенаправленных портов используйте адреса loopback хоста. Если начальная ссылка входа в LXD UI истекла, выпустите новую на VM через `lxd init --ui-initial-access-link`. Docker на использованной VM менял политику FORWARD. Разрешения для мостов добавлялись в работающий набор правил, поэтому после перезапуска VM стоит проверить их наличие. [Подтверждение маршрутизации](evidence/network-forwarding.txt)

Для входа в учебный Nextcloud задайте новый пароль интерактивно на стенде:

```bash
lxc exec nextcloud --project lab4-practice -- runuser -u www-data -- \
  php /var/www/html/nextcloud/occ user:resetpassword lab4admin
```

Сборка отчёта:

```bash
typst compile report.typ report.pdf
```
