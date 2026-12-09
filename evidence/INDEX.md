# Подтверждения лабораторной работы 4

Стенд Ubuntu 24.04.5 LTS в libvirt, LXD 6.10.3 LTS. В отчёт включены результаты и иллюстрации.
Снимки сделаны в Konsole и Chrome на отдельном виртуальном дисплее. Снимки установки и длинного вывода `lxc info` получены из сохранённых выводов команд.

| Пункт | Снимок | Результат |
|---|---|---|
| Стенд | [00-environment.png](../screenshots/00-environment.png) · [вывод](00-environment.txt) | ОС стенда, версия snap и свободное место |
| 1.1 | [01-01-install.png](../screenshots/01-01-install.png) · [вывод](01-01-install.txt) | Установка LXD из snap |
| 1.2 | [01-02-version.png](../screenshots/01-02-version.png) · [вывод](01-02-version.txt) | Ответ демона и версия клиента LXD |
| 1.3 | [01-03-config.png](../screenshots/01-03-config.png) · [вывод](01-03-config.txt) | Пул ZFS и мост с NAT |
| 1.3 | [01-03-init.png](../screenshots/01-03-init.png) · [вывод](01-03-init.txt) | Параметры инициализации LXD |
| 1.4 | [01-04-components.png](../screenshots/01-04-components.png) · [вывод](01-04-components.txt) | Профили, сети и пулы |
| 1.5 | [01-05-create.png](../screenshots/01-05-create.png) · [вывод](01-05-create.txt) | Создание трёх остановленных контейнеров |
| 1.6 | [01-06-start.png](../screenshots/01-06-start.png) · [вывод](01-06-start.txt) | Запуск Apache и MC |
| 1.7 | [01-07-list.png](../screenshots/01-07-list.png) · [вывод](01-07-list.txt) | Общий список с состояниями и адресами |
| 1.8 | [01-08-ips.png](../screenshots/01-08-ips.png) · [вывод](01-08-ips.txt) | Только столбцы IPv4 и IPv6 |
| 1.9 | [01-09-stopped.png](../screenshots/01-09-stopped.png) · [вывод](01-09-stopped.txt) | Список остановленных экземпляров |
| 1.10 | [01-10-delete.png](../screenshots/01-10-delete.png) · [вывод](01-10-delete.txt) | Удаление MC и проверка списка |
| 1.11 | [01-11-types.png](../screenshots/01-11-types.png) · [вывод](01-11-types.txt) | Столбец типа экземпляра |
| 2.1 | [02-01-check.png](../screenshots/02-01-check.png) · [вывод](02-01-check.txt) | Проверка LXD перед опытом с лимитами |
| 2.2 | [02-02-launch.png](../screenshots/02-02-launch.png) · [вывод](02-02-launch.txt) | Запуск Big, Medium и Small |
| 2.3 | [02-03-big-info.png](../screenshots/02-03-big-info.png) · [вывод](02-03-big-info.txt) | Сведения |
| 2.3 | [02-03-big.png](../screenshots/02-03-big.png) · [вывод](02-03-big.txt) | Развёрнутая конфигурация Big |
| 2.3 | [02-03-medium-info.png](../screenshots/02-03-medium-info.png) · [вывод](02-03-medium-info.txt) | Сведения |
| 2.3 | [02-03-medium.png](../screenshots/02-03-medium.png) · [вывод](02-03-medium.txt) | Развёрнутая конфигурация Medium |
| 2.3 | [02-03-small-info.png](../screenshots/02-03-small-info.png) · [вывод](02-03-small-info.txt) | Сведения |
| 2.3 | [02-03-small.png](../screenshots/02-03-small.png) · [вывод](02-03-small.txt) | Развёрнутая конфигурация Small |
| 2.4 | [02-04-stop.png](../screenshots/02-04-stop.png) · [вывод](02-04-stop.txt) | Остановка Big |
| 2.5 | [02-05-cpu.png](../screenshots/02-05-cpu.png) · [вывод](02-05-cpu.txt) | Лимит CPU контейнера Big |
| 2.6 | [02-06-memory.png](../screenshots/02-06-memory.png) · [вывод](02-06-memory.txt) | Лимит RAM контейнера Big |
| 2.7 | [02-07-start.png](../screenshots/02-07-start.png) · [вывод](02-07-start.txt) | Запуск Big после изменения лимитов |
| 2.8 | [02-08-free.png](../screenshots/02-08-free.png) · [вывод](02-08-free.txt) | Показания free внутри Big |
| 2.9 | [02-09-medium-200.png](../screenshots/02-09-medium-200.png) · [вывод](02-09-medium-200.txt) | Изменение RAM работающего Medium до 200 MiB |
| 2.10 | [02-10-small-150.png](../screenshots/02-10-small-150.png) · [вывод](02-10-small-150.txt) | Изменение RAM работающего Small до 150 MiB |
| 2.10 | [02-10-small-800.png](../screenshots/02-10-small-800.png) · [вывод](02-10-small-800.txt) | Изменение RAM работающего Small до 800 MiB |
| 2.11 | [02-11-description.png](../screenshots/02-11-description.png) · [вывод](02-11-description.txt) | Описание экземпляра Small |
| 2.12 | [02-12-stop.png](../screenshots/02-12-stop.png) · [вывод](02-12-stop.txt) | Остановка Small |
| 2.13 | [02-13-rename.png](../screenshots/02-13-rename.png) · [вывод](02-13-rename.txt) | Переименование Small в BigBig |
| 2.14 | [02-14-list.png](../screenshots/02-14-list.png) · [вывод](02-14-list.txt) | Итоговый список с сохранённым описанием |
| 3.1 | [03-01-project.png](../screenshots/03-01-project.png) · [вывод](03-01-project.txt) | Проект практической части и его профиль |
| 3.2 | [03-02-dns-conflict.png](../screenshots/03-02-dns-conflict.png) · [вывод](03-02-dns-conflict.txt) | Конфликт имён Apache на общем мосту |
| 3.2 | [03-02-recovery.png](../screenshots/03-02-recovery.png) · [вывод](03-02-recovery.txt) | Повторный запуск на общем мосту после остановки первого Apache |
| 3.2 | [03-02-isolated-network.png](../screenshots/03-02-isolated-network.png) · [вывод](03-02-isolated-network.txt) | Мост lxdbr4 и сетевой профиль для практической части |
| 3.2 | [03-02-launch.png](../screenshots/03-02-launch.png) · [вывод](03-02-launch.txt) | Запуск четырёх экземпляров практической части |
| 3.3 | [03-03-list.png](../screenshots/03-03-list.png) · [вывод](03-03-list.txt) | Состояния и IP-адреса четырёх экземпляров |
| 3.4 | [03-04-memory.png](../screenshots/03-04-memory.png) · [вывод](03-04-memory.txt) | Лимит 500 MiB у каждого экземпляра |
| 3.5 | [03-05-apache.png](../screenshots/03-05-apache.png) · [вывод](03-05-apache.txt) | Установка Apache2 и состояние службы |
| 3.6 | [03-06-apache-page.png](../screenshots/03-06-apache-page.png) · [вывод](03-06-apache-page.txt) | Страница с ФИО, адрес и IP-адреса контейнеров |
| 3.7 | [03-07-proxy.png](../screenshots/03-07-proxy.png) · [вывод](03-07-proxy.txt) | Проброс порта 8088 на порт 80 контейнера Nextcloud |
| 3.7 | [03-07-install.png](../screenshots/03-07-install.png) · [вывод](03-07-install.txt) | Установка Nextcloud и проверка HTTP |
| 3.7 | [03-07-installed.png](../screenshots/03-07-installed.png) · [вывод](03-07-installed.txt) | Проверка установленного Nextcloud через проброшенный порт |
| 3.7 | [03-07-nextcloud-login.png](../screenshots/03-07-nextcloud-login.png) | Страница аутентификации Nextcloud |
| 3.7 | [03-07-dashboard.png](../screenshots/03-07-dashboard.png) | Панель Nextcloud после входа под учебной учётной записью |
| 3.8 | [03-08-install.png](../screenshots/03-08-install.png) · [вывод](03-08-install.txt) | Установка и версия Midnight Commander |
| 3.8 | [03-08-mc.png](../screenshots/03-08-mc.png) | Две панели Midnight Commander в графическом терминале |
| 3.9 | [03-09-https.png](../screenshots/03-09-https.png) · [вывод](03-09-https.txt) | Локальный HTTPS-адрес веб-интерфейса LXD |
| 3.9 | [03-09-create.png](../screenshots/03-09-create.png) | Создание экземпляра в веб-интерфейсе LXD |
| 3.9 | [03-09-result.png](../screenshots/03-09-result.png) · [вывод](03-09-result.txt) | Контейнер, созданный в браузере, и подтверждение через CLI |
| 3.9 | [03-09-compare.png](../screenshots/03-09-compare.png) · [вывод](03-09-compare.txt) | Сравнение таблицы интерфейса и произвольных столбцов CSV в CLI |
| 4.1 | [04-01-web-profile-before.png](../screenshots/04-01-web-profile-before.png) · [вывод](04-01-web-profile-before.txt) | Исходные лимиты профиля web-profile |
| 4.2 | [04-02-db-profile.png](../screenshots/04-02-db-profile.png) · [вывод](04-02-db-profile.txt) | Создание копии и изменение лимитов db-profile |
| 4.3 | [04-03-web-profile-unchanged.png](../screenshots/04-03-web-profile-unchanged.png) · [вывод](04-03-web-profile-unchanged.txt) | Сравнение оригинала до и после изменения копии |

До установки приложений проверили исходящее соединение из контейнера. Установленный ранее Docker выставил политику FORWARD DROP. В DOCKER-USER добавили правила только для исходящего трафика с lxdbr0 через внешний интерфейс VM и ответного трафика. После этого запрос по HTTPS из контейнера вернул 200. [Проверка](network-forwarding.txt)
