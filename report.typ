#import "report-style.typ": report
#import "title-page-template.typ": title-page

#show: report

#title-page(
  subject: "Теория виртуализации",
  work-type: "Лабораторная работа",
  work-number: "4",
  student-name: "Григорьев Давид Владимирович",
  student-group: "Р3415",
  reviewer-name: "к.т.н.,\nдоцент\nБелозубов Александр Владимирович",
  city: "Санкт-Петербург",
  year: "2026",
)

#pagebreak()
#outline(title: [Содержание])
#pagebreak()

= Цель работы

Изучить управление системными контейнерами LXC через LXD. Настроить хранилище
и сеть, проверить жизненный цикл экземпляров, исследовать изменение лимитов
CPU и RAM и развернуть приложения в контейнерах. Проверить создание
экземпляра через веб-интерфейс и независимость скопированного профиля.

= Ход работы

== Установка LXD и управление контейнерами

=== Подготовка стенда

Стенд развёрнут на CachyOS. Менеджер пакетов Pacman показывает пакет
`lxd 6.10.3-1.1`. Команда `lxc --version` вывела версию клиента
`6.10.3 LTS`.

#figure(
  image("screenshots/01-02-client-version.png", width: 65%),
  caption: [Проверка версии клиента LXD],
)

При первом запуске демон завершился с `SIGABRT` в dqlite при записи журнала
базы данных. Для службы LXD временно подключили SQLite 3.54.1 через
`LD_LIBRARY_PATH`. После этого служба перешла в состояние `active (running)`,
а `lxc list --all-projects` вывела пустую таблицу экземпляров.

#figure(
  image("screenshots/01-02-daemon.png", width: 90%),
  caption: [Проверка службы LXD и списка экземпляров],
)

В мастере `lxd init` отключили кластеризацию и сетевой доступ к API.
Выбрали драйвер `btrfs` и пул `My_GrigorevDavidVladimirovich_fs`
на отдельном loop-устройстве объёмом 5 GiB. Для моста `lxdbr0`
выбрали автоматический IPv4 и отключили IPv6. Выведенный YAML показывает,
что профиль `default` связывает сетевой интерфейс контейнера с мостом,
а корневой диск с пулом.

#figure(
  image("screenshots/01-03-init.png", height: 15cm),
  caption: [Инициализация LXD и параметры профиля по умолчанию],
)

Команда `lxc storage show` подтвердила, что пул Btrfs создан на
файле-образе размером 5 GiB. Команда `lxc network show` показала
адрес моста `10.123.50.1/24` и включённый IPv4 NAT.

#figure(
  image("screenshots/01-03-config.png", width: 85%),
  caption: [Применённая конфигурация пула и сетевого моста],
)

Списки компонентов подтвердили наличие профиля `default`, управляемого
моста `lxdbr0` и пула Btrfs в состоянии `CREATED`.

#figure(
  image("screenshots/01-04-profiles-networks.png", height: 15cm),
  caption: [Списки профилей и сетей],
)

#figure(
  image("screenshots/01-04-storage.png", width: 100%),
  caption: [Список пулов хранения],
)

=== Создание, фильтрация и удаление экземпляров

Командами `lxc init` из образа `ubuntu:24.04` созданы контейнеры
`apache`, `chrome` и `mc`. В выводе `lxc list` все три контейнера
имеют состояние `STOPPED`.

#figure(
  image("screenshots/01-05-create.png", width: 85%),
  caption: [Создание трёх контейнеров Ubuntu],
)

При первой попытке запуска `newuidmap` отклонил отображение UID.
Для пользователя `root`, от которого работает демон LXD, выделили
подчинённые UID и GID в диапазоне от 1000000 до 1000999999.
После перезапуска демона команда `lxc start apache mc` запустила оба контейнера.
В выводе `lxc list` контейнер `apache` получил адрес `10.123.50.126`,
`mc` — `10.123.50.9`, а `chrome` остался в состоянии `STOPPED`.

#figure(
  image("screenshots/01-06-start-list.png", width: 90%),
  caption: [Запуск Apache и MC и список контейнеров],
)

Команда `lxc list -c 46` вывела столбцы IPv4 и IPv6. Адреса IPv4
показаны у двух запущенных контейнеров, столбец IPv6 пуст.
Фильтр `status=STOPPED` оставил только контейнер `chrome`.

#figure(
  image("screenshots/01-08-09-filters.png", width: 52%),
  caption: [IP-адреса и список остановленных контейнеров],
)

Контейнер `mc` остановили командой `lxc stop mc` и удалили командой
`lxc delete mc`. В списке остались запущенный `apache` и остановленный
`chrome`. Команда `lxc list -c t` показала тип `CONTAINER` для обоих.

#figure(
  image("screenshots/01-10-delete.png", width: 40%),
  caption: [Удаление контейнера MC],
)

#figure(
  image("screenshots/01-11-types.png", width: 36%),
  caption: [Типы оставшихся экземпляров],
)

== Конфигурация и выполнение команд

=== Лимиты остановленного контейнера Big

Перед опытами повторно проверили версию клиента и список экземпляров.
Командами `lxc launch` из образа `ubuntu:24.04` создали и запустили
`big`, `medium` и `small`. В таблице все три в состоянии `RUNNING`
с адресами `10.123.50.205`, `10.123.50.91` и `10.123.50.233` соответственно.

#figure(
  image("screenshots/02-01-02-check-launch.png", height: 14cm),
  caption: [Проверка LXD и запуск контейнеров Big, Medium и Small],
)

Для каждого выполняются
`lxc info` и `lxc config show --expanded` с указанием имени экземпляра.

У запущенного `big` команда `lxc info` показала 24 процесса и
273.01 MiB текущего потребления памяти. В раскрытой конфигурации
`eth0` подключён к мосту `lxdbr0`, корневой диск находится в пуле
`My_GrigorevDavidVladimirovich_fs`, применён профиль `default`.

#figure(
  image("screenshots/02-03-big-info.png", height: 15cm),
  caption: [Состояние и использование ресурсов контейнером Big],
)

#figure(
  image("screenshots/02-03-big-devices.png", width: 68%),
  caption: [Устройства и профиль контейнера Big],
)

Контейнер `medium` работал с IPv4-адресом `10.123.50.91/24`.
На момент проверки он использовал 178.24 MiB памяти. Раскрытая
конфигурация показывает профиль `default`, мост `lxdbr0` и тот же
пул для корневого диска.

#figure(
  image("screenshots/02-03-medium-info.png", height: 15cm),
  caption: [Состояние и использование ресурсов контейнером Medium],
)

#figure(
  image("screenshots/02-03-medium-config.png", width: 100%),
  caption: [Раскрытая конфигурация контейнера Medium],
)

Контейнер `small` работал и использовал 159.03 MiB памяти.
Раскрытая конфигурация подтверждает профиль `default`, мост `lxdbr0`
и пул `My_GrigorevDavidVladimirovich_fs`.

#figure(
  image("screenshots/02-03-small.png", height: 14cm),
  caption: [Состояние и устройства контейнера Small],
)

Контейнер `big` остановили командой `lxc stop big`. Список экземпляров
подтвердил состояние `STOPPED`. Через `lxc config set` установили
`limits.cpu=2` и `limits.memory=300MiB`. Команды `lxc config get`
вернули оба заданных значения.

#figure(
  image("screenshots/02-04-06-big-limits.png", width: 58%),
  caption: [Остановка Big и настройка лимитов CPU и памяти],
)

После запуска `big` перешёл в состояние `RUNNING`. Команда `free -m`,
выполненная внутри контейнера, показала 300 MiB общей памяти,
а `nproc` — два логических CPU, доступных процессу.

#figure(
  image("screenshots/02-07-08-big-runtime.png", width: 92%),
  caption: [Проверка лимитов изнутри работающего контейнера Big],
)

=== Изменение RAM работающих контейнеров

В первом терминале `lxc exec medium -- top` запускает наблюдение за
памятью Medium. Во втором терминале лимит меняется командой
`lxc config set medium limits.memory=200MiB`. Для Small опыт повторяется
с двумя последовательными значениями, 150 MiB и 800 MiB. При каждом
изменении сравниваются значение в конфигурации LXD и показания `top`.

Лимит работающего контейнера `medium` изменили на 200 MiB. Команда
`lxc config get medium limits.memory` вернула `200MiB`, и `top`
в контейнере показал `200.0` в поле общего объёма памяти.

#figure(
  image("screenshots/02-09-medium-200.png", width: 100%),
  caption: [Изменение лимита памяти работающего Medium],
)

Для работающего `small` сначала установили лимит 150 MiB.
Команда `lxc config get` вернула `150MiB`, а `top` показал
`150.0` в поле общего объёма памяти.

#figure(
  image("screenshots/02-10-small-150.png", width: 100%),
  caption: [Лимит памяти Small после снижения до 150 MiB],
)

Затем без остановки контейнера увеличили лимит до 800 MiB.
Команда `lxc config get` вернула `800MiB`, а тот же сеанс `top`
показал `800.0` в поле общего объёма памяти.

#figure(
  image("screenshots/02-10-small-800.png", width: 100%),
  caption: [Лимит памяти Small после увеличения до 800 MiB],
)

=== Описание и переименование Small

Описание задаётся параметром `description` экземпляра и проверяется через
`lxc list -c nd`. После остановки Small команда `lxc move small bigbig`
переименовывает экземпляр. Итоговый список показывает имена, состояния
и описания.

После присвоения описания контейнер `small` остановили и переименовали
в `bigbig`. Итоговый список подтвердил состояние `STOPPED` и сохранение
описания. Команда `lxc config get bigbig limits.memory` вернула `800MiB`.

#figure(
  image("screenshots/02-11-14-rename.png", height: 16cm),
  caption: [Описание, остановка и переименование Small],
)

== Практическое применение

=== Подготовка проекта и ограничение памяти

Для практической части предусмотрен отдельный проект LXD
`lab4-practice`. Он позволяет создать Apache с тем же именем, что и в
первой части. В задании указаны четыре экземпляра и перечислены три
имени. В плане четвёртому экземпляру присвоено имя `demo`. Для Apache,
Nextcloud, MC и Demo устанавливается `limits.memory=500MiB`.

Команда `lxc project show lab4-practice` подтвердила параметры
`features.images=false` и `features.profiles=false`. Список экземпляров
нового проекта был пуст.

#figure(
  image("screenshots/03-01-project.png", width: 100%),
  caption: [Создание и проверка проекта lab4-practice],
)

Для экземпляров практической части создали управляемый мост `lxdbr4`
с адресом `10.83.43.1/24`, IPv4 NAT и отключённым IPv6. В профиле
`practice-net` устройство `eth0` подключено к этому мосту.

#figure(
  image("screenshots/03-02-isolated-network.png", height: 15cm),
  caption: [Отдельный мост и сетевой профиль для практической части],
)

В проекте `lab4-practice` запустили четыре контейнера из образа
`ubuntu:24.04` с профилями `default` и `practice-net`. Все четыре
перешли в состояние `RUNNING`. Контейнеры `apache`, `nextcloud`,
`mc` и `demo` получили адреса `10.83.43.77`, `10.83.43.2`,
`10.83.43.167` и `10.83.43.47` соответственно.

#figure(
  image("screenshots/03-02-03-launch-list.png", width: 100%),
  caption: [Запуск и IPv4-адреса контейнеров практической части],
)

Для каждого экземпляра установили `limits.memory=500MiB`. Итоговый
список показал заданный лимит и состояние `RUNNING` у всех четырёх.

#figure(
  image("screenshots/03-04-memory.png", width: 95%),
  caption: [Проверка лимитов памяти в проекте lab4-practice],
)

=== Веб-сервер Apache2

На контейнер Apache устанавливается Apache2. Проверка
`systemctl is-active apache2` показывает состояние службы. Стартовая
HTML-страница содержит ФИО «Григорьев Давид Владимирович». Доступ
проверяется в браузере по IP-адресу контейнера.

В контейнере `apache` проекта `lab4-practice` обновили списки пакетов
и установили `apache2`. Проверка через `systemctl status apache2`
показала `active (running)`.

#figure(
  image("screenshots/03-05-apache-install.png", width: 100%),
  caption: [Установка Apache2 в контейнере],
)

#figure(
  image("screenshots/03-05-apache-status.png", width: 100%),
  caption: [Состояние службы Apache2 после установки],
)

В файл `/var/www/html/index.html` добавили заголовок с ФИО.
Страница открылась на хосте по адресу `http://10.83.43.77/`.
Адрес в браузере совпадает с IPv4 контейнера `apache` в списке LXD.

#figure(
  image("screenshots/03-06-apache-page.png", width: 100%),
  caption: [Страница Apache с ФИО и IPv4-адреса контейнеров],
)

=== Nextcloud и проброс порта

Устройство LXD типа `proxy` направляет подключения с порта 8088 на
HTTP-порт 80 внутри контейнера Nextcloud. Для учебного экземпляра
предусмотрены Apache, PHP и SQLite. Установка проверяется по HTTP через
проброшенный порт, после настройки открывается страница входа.

Устройство `web` типа `proxy` принимает подключения на
`127.0.0.1:8088` хоста и перенаправляет их на `127.0.0.1:80`
контейнера `nextcloud`.

#figure(
  image("screenshots/03-07-proxy.png", width: 100%),
  caption: [Проверка настройки проброса порта для Nextcloud],
)

В контейнере установили Apache и зависимости Nextcloud. Команда `php -v` подтвердила PHP 8.3.6.

#figure(image("screenshots/03-07-php.png", height: 14cm), caption: [Установка зависимостей и проверка версии PHP])

С официального сервера Nextcloud скачали архив версии `32.0.15`.
Проверка SHA-256 завершилась результатом `OK`.

#figure(
  image("screenshots/03-07-nextcloud-checksum.png", width: 100%),
  caption: [Загрузка и проверка контрольной суммы архива Nextcloud],
)

Nextcloud распаковали в `/var/www/html/nextcloud`, выделили каталог
данных `/var/lib/nextcloud-data` и выдали права пользователю
`www-data`. После загрузки конфигурации Apache остался активен.

#figure(
  image("screenshots/03-07-nextcloud-deploy.png", width: 100%),
  caption: [Развёртывание Nextcloud и проверка Apache],
)

В веб-мастере выбрали SQLite и каталог `/var/lib/nextcloud-data`.
После установки открылась панель Nextcloud, а запрос к
`http://127.0.0.1:8088/nextcloud/status.php` вернул `"installed":true`.

#figure(
  image("screenshots/03-07-nextcloud-dashboard.png", height: 12cm),
  caption: [Панель Nextcloud после завершения установки],
)

#figure(image("screenshots/03-07-nextcloud-installed.png", width: 100%), caption: [Проверка статуса установки через проброшенный порт])

#figure(image("screenshots/03-07-nextcloud-login.png", height: 11cm), caption: [Страница входа в Nextcloud])

=== Midnight Commander

Midnight Commander устанавливается в MC и запускается командой
`lxc exec mc --project lab4-practice -- mc`. Для демонстрации используется
двухпанельный режим в графическом терминале.

В контейнере `mc` установили пакет `mc` и запустили Midnight Commander
в интерактивном терминале с `TERM=xterm` и параметром `-b`. Открылись две панели файлового менеджера.

#figure(image("screenshots/03-08-mc-install.png", width: 90%), caption: [Установка Midnight Commander])
#figure(image("screenshots/03-08-mc.png", width: 100%), caption: [Двухпанельный интерфейс Midnight Commander])

=== Веб-интерфейс LXD

#figure(image("screenshots/03-09-https.png", width: 100%), caption: [Локальный HTTPS и отсутствие веб-интерфейса в исходной сборке LXD])

Файлы веб-интерфейса извлекли из официального Snap LXD 6.10.3
и подключили к службе через переменную `LXD_UI`. На адресе
`https://127.0.0.1:8443/ui/login` открылась страница выбора способа входа.

#figure(image("screenshots/03-09-ui-login.png", width: 100%), caption: [Страница входа в LXD UI и локальный адрес сервера])

#figure(image("screenshots/03-09-create.png", width: 100%), caption: [Форма создания контейнера ui-demo в LXD UI])

#figure(image("screenshots/03-09-ui-memory.png", width: 100%), caption: [Сохранённый лимит памяти ui-demo в веб-интерфейсе])

В UI вошли по временной ссылке, выпущенной командой
`lxd init --ui-initial-access-link`. Через форму создали контейнер
`ui-demo` на Ubuntu 24.04 в проекте `lab4-practice` и установили
лимит 500 MiB в разделе ресурсов. Команда `lxc list` подтвердила
состояние `RUNNING` и адрес `10.83.43.58`.

#figure(image("screenshots/03-09-result.png", width: 100%), caption: [Контейнер ui-demo и его лимит памяти в веб-интерфейсе и CLI])

CLI позволяет выбрать произвольный набор столбцов, добавить столбец
из ключа конфигурации, например `limits.memory:RAM`, и получить список
в CSV для автоматизации. В опыте веб-интерфейс использовали для
создания экземпляра и интерактивного изменения лимита памяти.

= Контрольные вопросы

== Контейнер и виртуальная машина

Контейнер запускает процессы в изолированных окружениях поверх общего
ядра хоста. Виртуальная машина получает виртуальное оборудование и
загружает гостевое ядро. За счёт совместного использования ядра расходы
на запуск и память контейнеров обычно ниже, что увеличивает плотность
размещения. Контейнеры подходят для служб, тестовых окружений и сборок.
ВМ позволяют запускать другое ядро или гостевую ОС и дают отдельную
границу изоляции на уровне гипервизора.

== Chroot, пространства имён и cgroups

`chroot` меняет видимый корень файловой системы процесса. Сам по себе он
не изолирует процессы, сеть и права. Пространства имён Linux изолируют
представления о PID, сети, точках монтирования, IPC, имени хоста,
идентификаторах пользователей, иерархии cgroups и часах. Cgroups
группируют процессы для учёта и ограничения ресурсов, например CPU,
памяти, ввода-вывода и количества процессов.

== Назначение LXC и LXD

LXC предоставляет низкоуровневые библиотеки и инструменты для запуска
системных контейнеров Linux, например `lxc-start` и `lxc-attach`.
LXD использует LXC для контейнеров и добавляет управление образами,
сетями, хранилищами и экземплярами. Клиент LXD называется `lxc` и
обращается к демону LXD. Образ служит основой корневой файловой системы
нового контейнера. Образы хранятся локально или загружаются из
настроенного удалённого репозитория.

== Архитектура LXD

Демон LXD управляет экземплярами и предоставляет REST API. Локальный
клиент обычно обращается к нему через Unix-сокет, удалённый клиент
и веб-интерфейс могут обращаться по HTTPS. Конфигурация хранится в
базе данных LXD. В кластере общие данные конфигурации реплицируются
через dqlite, а операции выполняются на соответствующих узлах.
Веб-интерфейс использует API и даёт браузерный доступ к управлению.

== Системные и прикладные контейнеры

Системный контейнер обычно загружает init-систему и содержит окружение,
похожее на установленный дистрибутив. LXD подходит для нескольких служб
в одном окружении и управления им как отдельной системой. Прикладной
контейнер Docker обычно строится вокруг приложения, его основного
процесса и зависимостей. При выборе учитывают необходимость init,
способ обновления, длительность жизни экземпляра и устройство поставки.

== Хранилища LXD

Пул хранения объединяет ресурсы под управлением драйвера, например
ZFS, Btrfs, LVM или dir. LXD создаёт тома для экземпляров и обслуживает
тома образов согласно возможностям драйвера. Снимок фиксирует состояние
тома или экземпляра для последующего отката. Возможности быстрого
клонирования и стоимость снимков зависят от драйвера. Для защиты от
потери самого пула резервную копию хранят отдельно.

== Сети LXD

Управляемый мост соединяет интерфейсы контейнеров с виртуальной сетью.
DHCP выдаёт адреса, DNS может разрешать имена экземпляров, а NAT позволяет
выходить во внешнюю сеть через адрес хоста. Помимо bridge, в LXD доступны
другие типы сетей, например OVN, physical, macvlan и SR-IOV. Для входящих
подключений применяются сетевые перенаправления или устройства
`proxy`, связывающие адрес и порт прослушивания с адресом и портом
назначения.

== Профили и настройки экземпляров

Профиль объединяет параметры и устройства для нескольких экземпляров.
Типовой профиль `default` задаёт базовые устройства, включая корневой
диск и сетевой интерфейс, если они настроены при инициализации.
Профили применяются в указанном порядке, а локальные настройки
экземпляра имеют приоритет. Лимиты CPU и памяти можно проверить
по эффективной конфигурации. Часть настроек, включая лимит памяти
контейнера, можно менять во время работы при поддержке ядра и LXD.

== Безопасность контейнеров

В непривилегированном контейнере пространство имён пользователей
сопоставляет UID и GID контейнера с другими идентификаторами на хосте.
Поэтому root внутри контейнера обычно соответствует непривилегированному
UID хоста. В привилегированном контейнере такого переназначения root
нет, что увеличивает последствия нарушений изоляции. Для разделения
контейнеров используются пространства имён, ограничения capabilities,
фильтры системных вызовов и политики доступа, например AppArmor.

= Вывод

На CachyOS настроили LXD, хранилище Btrfs и два моста с IPv4 NAT.
Проверили создание, запуск, остановку и удаление контейнеров,
а также изменение лимитов ресурсов. В `big` подтвердили 2 CPU и
300 MiB RAM. В работающем `small` подтвердили изменение лимита
с 150 до 800 MiB.

В отдельном проекте развернули Apache, Nextcloud и Midnight Commander.
Nextcloud ответил через проброшенный порт с признаком завершённой
установки. Через LXD UI создали `ui-demo` и установили лимит 500 MiB,
который подтвердили в CLI. При копировании профиля настройки исходника
сохранились. Для запуска LXD и подключения UI на этом стенде
использовались временные настройки службы в `/run`.

= Дополнительное задание. Копирование профиля

*Задание.* Скопируйте профиль: `lxc profile copy web-profile db-profile`.
Измените в копии лимиты и проверьте, что оригинал не затронут.

*Команды выполнения.*

```bash
lxc profile create web-profile --project default
lxc profile set web-profile limits.cpu=1 limits.memory=256MiB --project default
lxc profile show web-profile --project default | tee ~/web-profile-before.yaml

lxc profile copy web-profile db-profile --project default
lxc profile set db-profile limits.cpu=2 limits.memory=512MiB --project default
lxc profile show db-profile --project default
lxc profile show web-profile --project default | tee ~/web-profile-after.yaml
diff -s ~/web-profile-before.yaml ~/web-profile-after.yaml
```

Исходный профиль `web-profile` создали в проекте `default` с
лимитами 1 CPU и 256 MiB. Конфигурацию сохранили в
`~/web-profile-before.yaml` для последующего сравнения.

#figure(image("screenshots/04-01-web-profile-before.png", width: 100%), caption: [Исходная конфигурация web-profile])

Профиль `web-profile` скопировали в `db-profile`. Копии задали
2 CPU и 512 MiB. Повторный вывод `web-profile` сохранили в
`~/web-profile-after.yaml`. Команда `diff -s` подтвердила, что файлы
идентичны. Исходный профиль сохранил лимиты 1 CPU и 256 MiB.

#figure(image("screenshots/04-02-03-profile-copy.png", width: 100%), caption: [Настройки db-profile и сравнение исходной конфигурации])

/*
Пошаговое выполнение и перечень снимков

# Лабораторная работа 4. Пошаговое выполнение

Нумерация совпадает с [методичкой](lab.pdf) и [чеклистом](TODO.md). Команды выполняйте по одному этапу в Ubuntu VM. Браузер и графический терминал удобно открыть в этой же VM: тогда доступны адреса контейнеров и локальные порты VM.

Для каждого пункта сделайте PNG сразу после проверки. На снимке терминала должны читаться команда и результат. Если команда ничего не выводит, оставьте её на экране и добавьте указанную проверку. При длинном выводе допустимы два кадра с суффиксами `-a`, `-b`. В `evidence/INDEX.md` запишите номер пункта, имя PNG и фактический результат. Пароли, ключи и токены оставляйте за пределами кадра.

## Подготовка

В новой Ubuntu VM откройте терминал. Следующая команда создаёт папки для материалов, если её выполнить из каталога ЛР4. Если репозиторий открыт на хосте, сохраняйте туда PNG из VM.

```bash
mkdir -p screenshots evidence
cat /etc/os-release
snap version
df -h /
```

**Снимок `00-environment.png`.** ОС, наличие snap и свободное место для пула 5 GB и загрузки образов.

В примерах используются образ `ubuntu:24.04`, мост `lxdbr0`, пул `My_GrigorevDavidVladimirovich_fs` и имена контейнеров в нижнем регистре. Если вы выбрали другое имя моста или пула, подставляйте его в дальнейших командах.

## Часть 1. Основы LXD

### 1.1. Установить LXD

```bash
sudo snap install lxd
snap list lxd
```

Если обычному пользователю отказано в доступе к сокету LXD, выполните `sudo usermod -aG lxd "$USER"` и заново войдите в сеанс. Настраивайте группу только для своей учебной VM.

**Снимок `01-01-install.png`.** Команда установки, её итог и версия установленного snap.

### 1.2. Проверить клиент и демон

```bash
lxc list
lxc --version
```

**Снимок `01-02-version.png`.** Обе команды, таблица экземпляров и версия клиента. На новом стенде таблица будет пустой.

### 1.3. Инициализировать стенд

Выполните `lxd init`. Выберите следующие ответы, ориентируясь на формулировки в установленной версии:

| Вопрос | Ответ |
|---|---|
| Кластер | no |
| Новый пул | yes |
| Имя пула | `My_GrigorevDavidVladimirovich_fs` |
| Драйвер | `zfs`, если он доступен в VM |
| Имеющийся диск или блоковое устройство | no, используем loop-файл |
| Размер loop-файла | `5GB` |
| Подключение к MAAS | no |
| Новый локальный мост | yes, `lxdbr0` |
| IPv4 и IPv6 моста | auto либо IPv4 auto и IPv6 none, если нужен только IPv4 |
| Сетевой доступ к серверу LXD | no, локальный UI настроим в 3.9 |

Проверьте параметры. При выключенном IPv6 достаточно показать IPv4 NAT.

```bash
lxc storage show My_GrigorevDavidVladimirovich_fs
lxc network show lxdbr0
```

Если в конфигурации моста `ipv4.nat` выключен, выполните `lxc network set lxdbr0 ipv4.nat true` и повторите просмотр. Если ZFS недоступен, проверьте доступные драйверы до завершения инициализации и выберите вариант с loop-пулом заданного размера. При отказе в имени пула используйте `my-grigorevdavidvladimirovich-fs` и запишите фактическое имя.

**Снимки `01-03-init.png` и `01-03-config.png`.** Ответы установщика, имя и размер пула, имя моста и `ipv4.nat: "true"`.

### 1.4. Вывести списки компонентов

```bash
lxc profile list
lxc network list
lxc storage list
```

**Снимок `01-04-components.png`.** Три команды и три таблицы с профилем, мостом и пулом.

### 1.5. Создать три остановленных контейнера

```bash
lxc init ubuntu:24.04 apache
lxc init ubuntu:24.04 chrome
lxc init ubuntu:24.04 mc
lxc list -c nst
```

**Снимок `01-05-create.png`.** Команды создания и три строки `STOPPED`.

### 1.6. Запустить Apache и MC

```bash
lxc start apache mc
lxc list -c ns
```

**Снимок `01-06-start.png`.** Apache и MC в `RUNNING`, Chrome в `STOPPED`.

### 1.7. Вывести полный список

```bash
lxc list
```

**Снимок `01-07-list.png`.** Все три контейнера, состояния, типы и адреса запущенных контейнеров. Если DHCP ещё выдаёт адреса, повторите команду через несколько секунд.

### 1.8. Вывести только IP-адреса

```bash
lxc list -c 46
```

**Снимок `01-08-ips.png`.** Таблица только со столбцами IPv4 и IPv6. Пустая строка остановленного экземпляра допустима.

### 1.9. Вывести только остановленные контейнеры

```bash
lxc list status=STOPPED -c ns
```

**Снимок `01-09-stopped.png`.** В результате только Chrome.

### 1.10. Удалить MC

```bash
lxc stop mc
lxc delete mc
lxc list -c ns
```

**Снимок `01-10-delete.png`.** Команды остановки и удаления, итоговый список из Apache и Chrome.

### 1.11. Вывести только тип экземпляров

```bash
lxc list -c t
```

**Снимок `01-11-types.png`.** Один столбец `TYPE` со значениями `CONTAINER`.

[Справка Canonical по фильтрам и столбцам lxc list](https://canonical.com/lxd/docs/latest/reference/manpages/lxc/list/)

## Часть 2. Конфигурация и выполнение команд

### 2.1. Проверить LXD

```bash
lxc --version
lxc list
```

**Снимок `02-01-check.png`.** Версия и список экземпляров после части 1.

### 2.2. Создать и запустить Big, Medium и Small

```bash
lxc launch ubuntu:24.04 big
lxc launch ubuntu:24.04 medium
lxc launch ubuntu:24.04 small
lxc list -c ns4
```

**Снимок `02-02-launch.png`.** Команды запуска и состояние `RUNNING` у трёх новых контейнеров.

### 2.3. Получить информацию о каждом контейнере

Для каждого имени выполните `lxc info`, затем покажите эффективную конфигурацию. Повторите блок с `medium` и `small`.

```bash
lxc info big
lxc config show big --expanded
```

**Снимки `02-03-big.png`, `02-03-medium.png`, `02-03-small.png`.** На каждом кадре имя, состояние и вывод для соответствующего экземпляра. Сделайте второй кадр на экземпляр, если информация и конфигурация вместе не помещаются.

### 2.4. Остановить Big

```bash
lxc stop big
lxc list -c ns
```

**Снимок `02-04-stop.png`.** Команда остановки и Big в `STOPPED`.

### 2.5. Установить лимит CPU для Big

```bash
lxc config set big limits.cpu=2
lxc config get big limits.cpu
```

**Снимок `02-05-cpu.png`.** Команда изменения и результат `2`.

### 2.6. Установить лимит RAM для Big

```bash
lxc config set big limits.memory=300MiB
lxc config get big limits.memory
```

**Снимок `02-06-memory.png`.** Команда изменения и результат `300MiB`.

### 2.7. Запустить Big

```bash
lxc start big
lxc list -c ns4
```

**Снимок `02-07-start.png`.** Big снова в `RUNNING`.

### 2.8. Выполнить free внутри Big

```bash
lxc exec big -- free -m
```

**Снимок `02-08-free.png`.** Полная команда и таблица памяти. Запишите фактический результат, включая отличие показаний утилиты от установленного лимита, если оно есть.

### 2.9. Изменить RAM работающего Medium

Расположите два терминала рядом. В первом запустите `lxc exec medium -- top`. Во втором выполните:

```bash
lxc config set medium limits.memory=200MiB
lxc config get medium limits.memory
lxc list -c ns
```

Дождитесь обновления `top`. Если итоговая память в `top` расходится с настройкой, дополнительно проверьте `lxc exec medium -- cat /sys/fs/cgroup/memory.max` на cgroup v2 и запишите оба результата.

**Снимок `02-09-medium-200.png`.** Оба окна, строка памяти в `top`, команда изменения, результат `200MiB` и состояние `RUNNING`.

### 2.10. Изменить RAM работающего Small дважды

В первом терминале запустите `lxc exec small -- top`. Во втором выполните первые две команды и сделайте снимок. Только затем выполняйте последние две.

```bash
lxc config set small limits.memory=150MiB
lxc config get small limits.memory
lxc config set small limits.memory=800MiB
lxc config get small limits.memory
```

**Снимки `02-10-small-150.png` и `02-10-small-800.png`.** В каждом кадре оба окна и соответствующие команда, лимит и показания `top`.

### 2.11. Изменить и вывести описание Small

```bash
lxc config set small --property description="Проверка изменения лимита RAM"
lxc list -c nd
```

**Снимок `02-11-description.png`.** Команда изменения и таблица имён с описанием Small.

### 2.12. Остановить Small

```bash
lxc stop small
lxc list -c ns
```

**Снимок `02-12-stop.png`.** Small в `STOPPED`.

### 2.13. Переименовать Small в BigBig

```bash
lxc move small bigbig
lxc config get bigbig limits.memory
```

**Снимок `02-13-rename.png`.** Команда переименования и чтение сохранённого значения `800MiB` по новому имени.

### 2.14. Вывести итоговый список

```bash
lxc list -c ns4d
```

**Снимок `02-14-list.png`.** Big, Medium и остановленный BigBig с сохранённым описанием. Строки Small больше нет.

## Часть 3. Практическое применение

### 3.1. Проверить LXD и создать отдельный проект

Проект `lab4-practice` позволяет повторно использовать имя Apache и наследовать образы и профиль проекта `default`. Все команды ниже указывают проект явно.

```bash
lxc --version
lxc project create lab4-practice --config features.images=false --config features.profiles=false
lxc project show lab4-practice
lxc profile show default --project lab4-practice
lxc list --project lab4-practice
```

**Снимок `03-01-project.png`.** Версия, параметры проекта, доступный профиль и пустой список.

[Настройка проектов LXD](https://canonical.com/lxd/docs/latest/howto/projects_create/)

### 3.2. Создать и запустить четыре контейнера

Методичка перечисляет три имени при требовании создать четыре экземпляра. В этом сценарии четвёртый экземпляр называется `demo`. Укажите это решение в отчёте.

```bash
for instance in apache nextcloud mc demo; do
  lxc launch ubuntu:24.04 "$instance" --project lab4-practice
done
```

**Снимок `03-02-launch.png`.** Цикл запуска и результаты по четырём именам.

### 3.3. Вывести список и адреса

```bash
lxc list --project lab4-practice -c ns46
```

**Снимок `03-03-list.png`.** Четыре контейнера в `RUNNING` и их IP-адреса.

### 3.4. Применить лимит 500 MiB ко всем четырём

```bash
for instance in apache nextcloud mc demo; do
  lxc config set "$instance" limits.memory=500MiB --project lab4-practice
done
lxc list --project lab4-practice -c ns,limits.memory:RAM
```

**Снимок `03-04-memory.png`.** Цикл настройки и четыре строки с лимитом `500MiB`.

### 3.5. Установить Apache2

```bash
lxc exec apache --project lab4-practice -- apt-get update
lxc exec apache --project lab4-practice -- apt-get install -y apache2
lxc exec apache --project lab4-practice -- systemctl is-active apache2
```

**Снимок `03-05-apache.png`.** Команда установки с последними строками вывода и проверка `active`.

### 3.6. Создать и показать страницу с ФИО

```bash
cat > /tmp/lab4-apache-index.html <<'HTML'
<!doctype html>
<html lang="ru">
<meta charset="utf-8">
<title>Лабораторная работа 4</title>
<h1>Григорьев Давид Владимирович</h1>
</html>
HTML
lxc file push /tmp/lab4-apache-index.html apache/var/www/html/index.html --project lab4-practice
lxc list --project lab4-practice -c ns46
```

В браузере внутри VM откройте `http://IP_APACHE/`, подставив IPv4 из таблицы. Поставьте терминал и браузер рядом.

**Снимок `03-06-apache-page.png`.** В одном кадре страница с ФИО, адресная строка и терминал со списком четырёх контейнеров и их IP.

### 3.7. Пробросить порт и установить Nextcloud

В терминале VM добавьте проброс с порта 8088 VM на HTTP-порт контейнера. В этом сценарии браузер запущен в самой VM.

```bash
lxc config device add nextcloud web proxy listen=tcp:127.0.0.1:8088 connect=tcp:127.0.0.1:80 --project lab4-practice
lxc config device show nextcloud --project lab4-practice
lxc config get nextcloud limits.memory --project lab4-practice
```

**Снимок `03-07-proxy.png`.** Оба конца проброса и лимит 500 MiB.

Войдите в контейнер и установите зависимости. Возьмите точный номер поддерживаемого релиза, совместимого с PHP 8.3, из [официального списка релизов](https://download.nextcloud.com/server/releases/). Для Ubuntu 24.04 подходит ветка 32. В примере используется Apache и SQLite для одного учебного пользователя.

```bash
lxc exec nextcloud --project lab4-practice -- bash
```

Следующий блок выполняется **внутри** контейнера. В переменную `nc_version` введите точный номер вида `32.0.N`, выбранный из списка. К распаковке переходите после успешной проверки SHA-256.

```bash
apt-get update
apt-get install -y apache2 libapache2-mod-php php-cli php-gd php-curl php-mbstring php-intl php-xml php-zip php-sqlite3 php-bcmath curl bzip2
cd /tmp
read -r -p 'Версия Nextcloud: ' nc_version
nc_archive="nextcloud-${nc_version}.tar.bz2"
nc_url="https://download.nextcloud.com/server/releases"
curl -fLO "$nc_url/$nc_archive"
curl -fLO "$nc_url/$nc_archive.sha256"
sha256sum -c "$nc_archive.sha256"
```

```bash
tar -xjf "$nc_archive" -C /var/www/html
chown -R www-data:www-data /var/www/html/nextcloud
install -d -o www-data -g www-data -m 750 /var/lib/nextcloud-data
a2enmod rewrite headers env dir mime
systemctl reload apache2
systemctl is-active apache2
exit
curl -fsS http://127.0.0.1:8088/nextcloud/status.php
```

**Снимок `03-07-install.png`.** Результат проверки архива, работающий Apache и ответ Nextcloud по проброшенному порту. При необходимости разделите на два кадра.

В браузере откройте `http://127.0.0.1:8088/nextcloud/`. Создайте учебную учётную запись в мастере, укажите каталог данных `/var/lib/nextcloud-data` и SQLite. После завершения выйдите из аккаунта или откройте приватное окно. Если мастер открыл адрес с перенаправлением, используйте итоговую страницу входа с тем же портом 8088. Повторите запрос к `status.php` и проверьте `installed: true`.

**Снимок `03-07-nextcloud-login.png`.** Страница аутентификации с адресной строкой и пустым полем пароля.

[Прокси-устройства LXD](https://canonical.com/lxd/docs/latest/reference/devices_proxy/) · [Требования Nextcloud](https://docs.nextcloud.com/server/32/admin_manual/installation/system_requirements.html) · [Мастер установки Nextcloud](https://docs.nextcloud.com/server/stable/admin_manual/installation/installation_wizard.html)

### 3.8. Установить и показать Midnight Commander

```bash
lxc exec mc --project lab4-practice -- apt-get update
lxc exec mc --project lab4-practice -- apt-get install -y mc
lxc exec mc --project lab4-practice -- mc --version
```

В графическом терминале выполните `lxc exec mc --project lab4-practice -- mc`. Оставьте видимыми обе панели. Если полноэкранный MC скрыл команду, поставьте рядом второе окно с командой проверки версии из контейнера.

**Снимки `03-08-install.png` и `03-08-mc.png`.** Установка и версия, затем двухпанельный режим MC в графическом терминале.

### 3.9. Настроить LXD UI и создать контейнер

Откройте веб-интерфейс в браузере внутри VM. Сначала включите локальный HTTPS-адрес и проверьте настройку.

```bash
lxc config set core.https_address 127.0.0.1:8443
lxc config get core.https_address
snap get lxd ui.enable
```

Если `ui.enable` выключен, выполните `sudo snap set lxd ui.enable=true` и снова проверьте параметр. Перейдите на `https://127.0.0.1:8443`. Для учебной VM с самоподписанным сертификатом сверяйте адрес и сертификат своего стенда. Пройдите шаги UI по установке клиентского сертификата и подключению. Если UI запрашивает токен доверия, создайте его командой `lxc config trust add ui-lab4` и вставьте в UI вне кадра. Если установленная версия предлагает начальную ссылку и в справке `lxd init --help` есть соответствующий флаг, доступ можно начать с `lxd init --ui-initial-access-link`. Используйте инструкцию для установленной версии.

В UI выберите проект `lab4-practice`, откройте список экземпляров, нажмите **Create instance**, выберите **Container** и Ubuntu 24.04, задайте имя `ui-demo` и создайте экземпляр. Запустите его через UI, если он остался остановленным. Установите лимит в UI либо выполните в терминале:

```bash
lxc config set ui-demo limits.memory=500MiB --project lab4-practice
lxc list --project lab4-practice -c ns4t,limits.memory:RAM
```

**Снимки `03-09-https.png`, `03-09-create.png` и `03-09-result.png`.** Локальный адрес HTTPS в терминале, заполненная форма создания до отправки, затем UI со строкой нового контейнера и терминал с проверкой. Снимайте страницу после входа с обычным URL, без токена в адресной строке.

Для ответа о границах UI сопоставьте экран экземпляра с возможностями CLI. Например, проверьте, доступны ли произвольные фильтры, выбор столбцов и CSV-вывод из пункта 1.8 или 1.9. Сохраните `03-09-compare.png` с проверенным примером и укажите версию LXD и конкретное действие, для которого потребовался CLI.

[Доступ к веб-интерфейсу LXD](https://canonical.com/lxd/docs/latest/howto/access_ui/)

## Сборка отчёта

1. Сверьте кадры с [TODO.md](TODO.md). Запишите в `evidence/INDEX.md` фактические результаты, имена файлов и особенности стенда, включая выбранный четвёртый экземпляр.
2. Возьмите оформление из [исходника ЛР2](../virtualization-technologies-lab2/report.typ). В `report.typ` добавьте титульный лист, цель, три части работы, девять ответов на контрольные вопросы и вывод. Для каждого рисунка подпишите, какой результат он подтверждает.
3. Соберите `typst compile report.typ report.pdf`. Просмотрите PDF, включая адресные строки на браузерных снимках, подписи и читаемость терминала. Сверьте с [примером готового отчёта ЛР2](../virtualization-technologies-lab2/report.pdf). Контрольным вопросам отдельные скриншоты не требуются.

## Дополнительное задание. Копирование профиля и изменение лимитов

Выполняйте команды в проекте `default`. Сначала проверьте, есть ли исходный профиль и свободно ли имя для копии.

```bash
lxc profile list --project default
```

Если `web-profile` отсутствует, создайте его с исходными лимитами 1 CPU и 256 MiB RAM. Если профиль уже существует, используйте его текущие настройки. Если `db-profile` уже существует, выясните, откуда он появился, прежде чем продолжать.

```bash
lxc profile create web-profile --project default
lxc profile set web-profile limits.cpu=1 limits.memory=256MiB --project default
```

### Доп. 1. Сохранить исходную конфигурацию

```bash
mkdir -p evidence
lxc profile show web-profile --project default | tee evidence/web-profile-before.yaml
```

**Снимок `04-01-web-profile-before.png`.** Команда и исходная конфигурация `web-profile` с текущими лимитами.

### Доп. 2. Скопировать профиль и изменить лимиты копии

Для исходных значений 1 CPU и 256 MiB установите в копии 2 CPU и 512 MiB. Если существующий `web-profile` уже использует одно из этих значений, подберите другое значение для соответствующего лимита.

```bash
lxc profile copy web-profile db-profile --project default
lxc profile set db-profile limits.cpu=2 limits.memory=512MiB --project default
lxc profile show db-profile --project default
```

**Снимок `04-02-db-profile.png`.** Команда копирования, изменение лимитов и новые значения в `db-profile`.

### Доп. 3. Проверить, что оригинал не изменился

```bash
lxc profile show web-profile --project default | tee evidence/web-profile-after.yaml
diff -u evidence/web-profile-before.yaml evidence/web-profile-after.yaml
echo "Код завершения diff: $?"
```

Пустой вывод `diff` и код `0` подтверждают совпадение конфигурации оригинала до и после опыта. В отчёте приведите исходные и новые значения CPU и RAM и результат сравнения.

**Снимок `04-03-web-profile-unchanged.png`.** Конфигурация оригинала после опыта, команда `diff` и её код завершения `0`.
*/
