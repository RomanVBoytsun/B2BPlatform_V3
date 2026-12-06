# Конфигурация прототипа

**Назначение:** единое место для параметров физической VM, дисков, Docker runtime, сетей, портов, переменных окружения и секретов Prototype. Это конфигурация среды, а не изменение логической архитектуры C4.

## 1. Профиль виртуальной машины

| Параметр | Целевой профиль | Что фиксировать по факту |
|---|---:|---|
| ОС | Ubuntu Server 24.04 LTS | Версия, kernel, архитектура |
| CPU | 4 vCPU | Фактическое число доступных vCPU |
| RAM | 16 GiB | Общий объём, доступная память, swap |
| Системный диск | 40 GB SSD | Устройство, размер, тип/модель |
| Диск данных | от 150 GB SSD | Отдельное устройство, размер, тип/модель, UUID |
| Docker data-root | /srv/b2bplatform/docker | Фактический Docker Root Dir |
| Часовой пояс | UTC для сервисной среды | timedatectl, NTP synchronization |
| Управление | SSH из административной сети/VPN | CIDR, host key, sudo |

Указанные размеры — целевой профиль Prototype, а не результат проверки VM. Фактический профиль VM и результаты проверок фиксируются в Readiness Checklist; фактически выданные IP, DNS, интерфейсы и маршруты — в [Карте узлов и сетевой адресации Prototype](04-prototype-node-map.md). Если гипервизор не раскрывает тип виртуального носителя, SSD подтверждается в его панели управления.

## 2. Диски и каталоги

| Путь | Назначение |
|---|---|
| /srv/b2bplatform | Точка монтирования отдельного диска данных |
| /srv/b2bplatform/docker | Docker data-root и persistent volumes |
| /srv/b2bplatform/evidence/node-map | Runtime snapshots фактической адресации VM, Docker networks и контейнеров; хранится на data SSD |
| /opt/b2bplatform/prototype | Рабочая копия Compose-комплекта |
| /etc/b2bplatform/secrets | Защищённое размещение отдельных секретов, если используются |
| /opt/b2bplatform/prototype/.env | Env-файл рядом с compose.yaml; права 600 |

Для текущего Compose package файл .env находится рядом с compose.yaml в /opt/b2bplatform/prototype и должен иметь права 600. Секреты не коммитятся в Git, не помещаются в образы и не копируются в диагностические evidence.

### 2.1. Начальное распределение диска данных

Оценка является стартовым резервом для диска 150 GB, а не жёсткими квотами. Фактический рост и свободное место контролируются во время P2/P5/P6.

| Каталог / данные | Начальный резерв |
|---|---:|
| Образы Docker, слои и журналы контейнеров | 20 GB |
| PostgreSQL data | 45 GB |
| Документы и файлы | 25 GB |
| RabbitMQ persistent data | 5 GB |
| Audit / search | 15 GB |
| Zabbix / Jaeger | 5 GB |
| Временная staging-зона резервных копий | 10 GB |
| Свободный резерв | 25 GB |
| **Всего** | **150 GB** |

Локальный backups-staging не является внешней резервной копией и не заменяет Backup & Archive Storage.

### 2.2. Начальный memory budget VM

Это стартовая гипотеза для VM с 16 GiB RAM. Её требуется подтвердить измерениями на реальной нагрузке; значения не являются утверждёнными SLO или гарантией capacity.

| Компонент | Начальный memory budget |
|---|---:|
| Ubuntu + Docker + системный резерв | 2.0 GiB |
| PostgreSQL | 3.5 GiB |
| Keycloak | 1.5 GiB |
| Gateway + BFF + доменные сервисы | 3.0 GiB |
| RabbitMQ | 0.75 GiB |
| Zabbix Server/Web/Agent | 1.0 GiB |
| OpenTelemetry Collector + Jaeger | 0.75 GiB |
| Caddy | 0.25 GiB |
| OpenSearch (если включён) | 1.5 GiB |
| Незапланированный резерв | 1.75 GiB |
| **Всего** | **16 GiB** |

Если возникает memory pressure, сначала отложить необязательные профили Zabbix/OpenSearch и повторить измерения; не уменьшать память PostgreSQL/IAM/прикладных компонентов ниже безопасных значений без анализа.

## 3. Docker-сети

Имена сетей являются целевыми логическими зонами Prototype Compose. Они не описывают Production CNI или физическую топологию. Фактические имена сетей, subnet/gateway, IP контейнеров и DNS aliases после развёртывания фиксируются только в [Карте узлов и сетевой адресации Prototype](04-prototype-node-map.md); не дублировать runtime-адреса в этой таблице.

| Сеть | Назначение и участники | Режим |
|---|---|---|
| edge | Внешний интерфейс Caddy | Bridge |
| proxy_backend | Caddy, Keycloak; YARP подключается в application overlay | Internal; подсеть 172.30.10.0/24 |
| app | YARP, BFF, CP, TD, Keycloak и Audit Projection (application overlay) | Internal |
| data | PostgreSQL и инфраструктурные клиенты БД | Internal |
| cp_data | CP → Central Owner DB path | Internal; только application overlay compose.application.example.yaml |
| tenant_data | TD → выбранная Tenant DB path | Internal; только application overlay compose.application.example.yaml |
| messaging | RabbitMQ, отдельные Relay/Worker и Audit Projection (application overlay) | Internal |
| observability | OTel Collector, Jaeger и telemetry clients | Internal |
| monitoring | Zabbix Server/Web и monitoring clients | Internal |
| search | OpenSearch и audit projection | Internal |

CP и TD подключаются к разным сетям доступа к PostgreSQL, но в Prototype используют один процесс PostgreSQL. Сетевое разделение не заменяет отдельные базы, роли, credentials и tenant routing. YARP/BFF не получают прямого доступа к БД и RabbitMQ.

## 4. Внешние порты и административный доступ

### 4.1. Порты, публикуемые на интерфейсах VM

| Порт | Протокол | Назначение | Фактическое поведение и ограничение |
|---:|---|---|---|
| 80 | TCP | HTTP redirect и получение/обновление сертификата Caddy при public DNS | Текущий Compose публикует 80:80 на всех интерфейсах VM. Если внешний HTTP не нужен, ограничить Firewall или изменить mapping |
| 443 | TCP | HTTPS через Caddy | Текущий Compose публикует 443:443 на всех интерфейсах VM. Разрешать только согласованный пользовательский путь: public DNS либо VPN/private network |
| 443 | UDP | HTTP/3 через Caddy | Текущий Compose публикует 443/udp. Если HTTP/3 не используется, удалить mapping или заблокировать его на Firewall |
| 22 | TCP | SSH хоста Ubuntu | Не Compose-порт; только административный CIDR или VPN, не открывать всему интернету |

**Важно для текущего комплекта:** Compose mappings для 80/TCP, 443/TCP и 443/UDP заданы без привязки к конкретному IP интерфейса, поэтому Docker публикует их на всех интерфейсах VM. Значение SITE_ADDRESS само по себе не ограничивает сетевую доступность. В VPN-only режиме обязательно ограничить доступ host/provider Firewall до VPN/private CIDR либо изменить mappings на согласованный private interface. Не считать режим VPN-only достигнутым только за счёт настройки hostname или Caddyfile.

### 4.2. Только loopback VM и SSH tunnel

| Порт | Протокол | Компонент | Привязка |
|---:|---|---|---|
| 15672 | TCP | RabbitMQ Management UI | 127.0.0.1 |
| 16686 | TCP | Jaeger UI | 127.0.0.1 |
| 8081 | TCP | Zabbix Web | 127.0.0.1 |
| 10051 | TCP | Zabbix Server | 127.0.0.1 |

Доступ к этим интерфейсам — через SSH tunnel или согласованный VPN-доступ. Не добавлять для них публичные правила Firewall.

Пример туннеля с рабочей станции Windows:

~~~powershell
ssh -L 15672:127.0.0.1:15672 -L 16686:127.0.0.1:16686 -L 8081:127.0.0.1:8081 -L 10051:127.0.0.1:10051 prototype-admin@VM_IP
~~~

### 4.3. Не публиковать на host и не открывать наружу

| Порт | Протокол | Компонент / назначение |
|---:|---|---|
| 5432 | TCP | PostgreSQL |
| 5672 | TCP | RabbitMQ AMQP |
| 4317 | TCP | OpenTelemetry OTLP gRPC |
| 4318 | TCP | OpenTelemetry OTLP HTTP |
| 9200 | TCP | OpenSearch |
| 8080 | TCP | Внутренние API и Keycloak HTTP |
| 5601 | TCP | OpenSearch Dashboards, если будет добавлен |

Также не публиковать напрямую BFF, YARP, Control Plane API, Tenant Domain API и административные endpoints Keycloak.

**Важно:** Docker port publishing может создавать доступ в обход ожидаемой модели UFW. Поэтому для внутренних компонентов host port mapping запрещён; проверять docker compose config, docker port, ss -tulpn и доступность портов с внешней рабочей станции.

## 5. Переменные окружения и секреты

Единственный шаблон текущего Compose package — deploy/prototype/.env.example. Фактический .env создаётся на VM скриптом init-env.sh и не коммитится.

| Группа | Переменные |
|---|---|
| Публичный адрес и proxy | SITE_ADDRESS, KEYCLOAK_HOSTNAME, ADMIN_ALLOWED_CIDRS, API_GATEWAY_UPSTREAM |
| Образы инфраструктуры | CADDY_IMAGE, POSTGRES_IMAGE, RABBITMQ_IMAGE, KEYCLOAK_IMAGE, JAEGER_IMAGE, OTELCOL_IMAGE, ZABBIX_SERVER_IMAGE, ZABBIX_WEB_IMAGE, OPENSEARCH_IMAGE |
| PostgreSQL | POSTGRES_SUPERUSER_PASSWORD, B2B_OWNER_DB_PASSWORD, B2B_TENANT_DEMO_DB_PASSWORD, KEYCLOAK_DB_PASSWORD, ZABBIX_DB_PASSWORD |
| RabbitMQ | RABBITMQ_DEFAULT_USER, RABBITMQ_DEFAULT_PASS, RABBITMQ_DEFAULT_VHOST |
| Keycloak | KEYCLOAK_ADMIN_USERNAME, KEYCLOAK_ADMIN_PASSWORD |
| OpenSearch | OPENSEARCH_INITIAL_ADMIN_PASSWORD |
| Приложения | B2B_GATEWAY_IMAGE, B2B_BFF_IMAGE, B2B_CONTROL_PLANE_API_IMAGE, B2B_TENANT_DOMAIN_API_IMAGE, B2B_AUDIT_PROJECTION_IMAGE |

Секреты генерируются на сервере. Не выводить содержимое .env, пароли и токены в консольные отчёты, логи или Git. Демонстрационная роль/БД b2b_tenant_demo — только fixture, не шаблон общего доступа к данным всех tenant.

**Требование к Zabbix P6:** значения ZABBIX_SERVER_IMAGE/ZABBIX_WEB_IMAGE в `.env.example` намеренно оставлены безопасными заполнителями; запуск разрешён только с проверенным `repository@sha256:<64 hex>` после provenance review. Плавающие `latest` запрещены. Изображения, digest и provenance записывать в evidence перед принятием Gate.

## 6. Профили Compose и порядок запуска

| Компонент/профиль | Назначение | Условие |
|---|---|---|
| Базовые сервисы | PostgreSQL, RabbitMQ, Keycloak, Caddy, Jaeger, OTel Collector | Каждый запускается отдельно и принимается своим Gate |
| monitoring | Zabbix Server и Zabbix Web | Отдельные стадии; Agent 2 на Ubuntu host устанавливается отдельно |
| search | OpenSearch | Отдельное решение после оценки RAM/disk pressure |
| application | YARP, BFF, CP, TD, audit projection | Только после появления реальных OCI images и configuration contracts |

Не использовать единый docker compose up -d для всего стека. Команды, предварительные условия и Gate находятся в плане установки, §9.

## 7. Куда вносить результаты изменения конфигурации

- Целевые параметры VM, дисков, Docker-сетей и портов — этот документ; фактически выданные/обнаруженные IP, DNS и адреса контейнеров — [Карта узлов Prototype](04-prototype-node-map.md). Статусы и evidence — Readiness Checklist.
- Выбор/изменение технологии или версии образа — Технологический стек Prototype и глобальный технологический стек, если изменение влияет на системный выбор.
- Изменение логической границы или ответственности контейнера — C4 L2 и реестр решений после согласования.
- Результаты проверок — Readiness Checklist, реестр архитектурных проверок и соответствующий PoC report.
- Секреты, IP, SSH fingerprints и серийные номера не публиковать в открытой архитектурной документации.

[К разделу «Развертывания прототипа»](README.md).
