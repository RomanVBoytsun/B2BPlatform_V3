# Карта узлов и сетевой адресации Prototype

**Назначение:** единая эксплуатационная карта фактически выданных и обнаруженных параметров узлов Prototype (As-Built Node & Network Map). Карта заполняется по мере развёртывания, а не проектируется заранее как набор предполагаемых IP-адресов.

**Статус:** шаблон карты подготовлен. VM ещё не развёрнута; фактические IP/FQDN хоста и динамические адреса контейнеров пока не получены.

## 1. Что является картой узлов

Карта фиксирует три уровня адресации:

1. **Узел VM и физическая сеть:** hostname, интерфейсы, MAC, внутренний/публичный IP, префикс, шлюз, DNS resolver, маршруты, VLAN/VPN и внешний FQDN.
2. **Docker-сети и контейнеры:** фактически созданные Compose networks, subnet/gateway, сервисное DNS-имя, IP контейнера в каждой подключённой сети, aliases и опубликованные host ports.
3. **Внешние узлы и зависимости:** DNS/API endpoint Backup & Archive Storage и других внешних систем после выбора провайдера и выдачи параметров.

Карта является **as-built реестром**: в неё попадают только значения, полученные от провайдера/сетевого администратора/DNS или обнаруженные на реально развёрнутой VM. Плановые значения явно помечаются как Planned/TBD.

## 2. Правила ведения карты

- Карта — единственное место, где сводятся фактически выданные IP и DNS-имена Prototype. Конфигурация прототипа содержит целевые параметры и правила, но не дублирует фактический реестр.
- У каждого значения указываются источник назначения/обнаружения, дата и время фиксации, ответственный и статус проверки.
- Неизвестное значение записывается как TBD с владельцем и сроком получения. Неприменимое — как N/A с причиной. Нельзя подставлять предполагаемые адреса.
- Внешний DNS/FQDN и внутреннее Docker DNS-имя — разные сущности. Например, пользовательский FQDN указывает на адрес VM, а контейнеры обращаются к сервису по имени postgres, keycloak или rabbitmq.
- Для Docker фиксировать IP **отдельно для каждой сети**, к которой подключён контейнер. У одного контейнера может быть несколько IP.
- Динамические IP контейнеров — снимок состояния на конкретный момент. После пересоздания контейнера или Docker network адрес может измениться. Для межсервисных обращений использовать Compose service name/Docker DNS, а не зашивать динамический IP.
- Статический IP фиксировать только если он задан Compose или выдан сетевой инфраструктурой. На текущий момент в Compose явно задан только Caddy 172.30.10.10 в proxy_backend.
- Не фиксировать пароли, токены, private keys, содержимое .env, SSH private keys или иные секреты.
- IP, MAC, внутренние FQDN и сетевые маршруты относятся к чувствительной инфраструктурной информации. Вносить их в Git только при подтверждённом private-доступе к репозиторию. Для публичной публикации использовать обезличенную копию без внутренних адресов и MAC.

## 3. Когда заполнять карту

| Этап установки | Что идентифицировать и внести | Критерий |
|---|---|---|
| **P0 — до установки Ubuntu** | Выданные hostname VM, интерфейс/MAC, внутренний IP/prefix, gateway, DNS resolver, маршруты, VLAN/VPN, публичный IP (если есть), внешний FQDN и DNS A/AAAA/CNAME | Адреса подтверждены провайдером/сетевой командой; DNS проверен; неизвестные значения имеют владельца и срок |
| **P1 — защита Ubuntu** | Фактические имена интерфейсов, IP/prefix, маршруты, resolver после установки ОС; host firewall и разрешённые source CIDR | Фактическая сеть ОС совпадает с согласованной сетевой схемой |
| **P3/P4 — Docker и Compose** | Сверить ожидаемые subnet/port mappings с LAN/VPN/маршрутами; после фактического создания сетей зафиксировать их имена, subnet/gateway и режим internal (обычно при первом запуске сервиса на P5) | Конфликтов адресации нет; фактическая топология сверена с Compose |
| **P5 — базовые контейнеры** | Реальные container ID/name, Compose service name, IP/aliases каждого контейнера в каждой сети, image reference/ID, состояние и опубликованные порты | Все запущенные базовые компоненты отражены в карте; внутренние порты не опубликованы |
| **P6 — Monitoring/Search** | Фактические IP и сети Zabbix/OpenSearch, если соответствующий профиль включён | Для каждого включённого профиля заполнена запись; отложенные профили отмечены Deferred/N/A с причиной |
| **P7 — Application** | IP и сетевые подключения YARP, BFF, CP, TD, Audit Projection и других реально развёрнутых прикладных компонентов | Карта отражает фактические overlay-сети; отсутствующие образы/сервисы остаются Planned/Blocked |
| **P8 — Backup/Restore** | Endpoint/FQDN внешнего Backup & Archive Storage, тип endpoint, DNS resolution, порт/протокол, владелец и маршрут | Внешняя зависимость идентифицирована; доступность и TLS проверены отдельно |
| **После reboot/redeploy/change** | Повторный снимок host/container addressing, изменения IP, DNS, network IDs, портов и маршрутов | Карта актуализирована; предыдущий снимок сохранён как история |

P0 не требует заранее знать IP будущих контейнеров. На P0 заполняется фактическая адресация VM; адреса Docker-узлов появляются в карте только после создания сетей и запуска соответствующих сервисов.

## 4. Карта физического узла VM

### 4.1. Идентификация VM

| Параметр | Фактически выданное / обнаруженное значение | Источник | Дата проверки | Статус |
|---|---|---|---|---|
| VM hostname | TBD | Провайдер / гипервизор / hostnamectl | TBD | Planned |
| Внешний FQDN VM | TBD / N/A | DNS administrator | TBD | Planned |
| Пользовательский FQDN Prototype (SITE_ADDRESS) | TBD | DNS administrator | TBD | Planned |
| Публичный IPv4/IPv6 | TBD / N/A | Провайдер / NAT gateway | TBD | Planned |
| Владелец VM / площадка | TBD | Владелец инфраструктуры | TBD | Planned |
| Администратор / контакт | TBD | Владелец инфраструктуры | TBD | Planned |

### 4.2. Интерфейсы и IP-адреса VM

Одна строка — один интерфейс и один назначенный ему IP/prefix. Если на интерфейсе несколько адресов IPv4/IPv6, записывать каждый адрес отдельной строкой.

| VM / hostname | Интерфейс | MAC | IP/prefix | Тип назначения (static/DHCP/reservation) | VLAN / сеть | Gateway | DNS resolver | Источник выдачи | Зафиксировано | Статус |
|---|---|---|---|---|---|---|---|---|---|---|
| TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | TBD | Planned |

### 4.3. DNS-записи внешней/корпоративной зоны

Одна строка — одна запись DNS. Для A/AAAA указывать фактический target IP; для CNAME — целевое имя и отдельно результат его разрешения.

| FQDN | Тип (A/AAAA/CNAME) | Target / IP | TTL | DNS zone/provider | Resolver, которым проверено | Последний результат Resolve | Владелец записи | Дата проверки | Статус |
|---|---|---|---|---|---|---|---|---|---|
| TBD | TBD | TBD | TBD | TBD | TBD | NOT RUN | TBD | TBD | Planned |

Внутренние имена Compose (caddy, postgres, keycloak и т. п.) не добавлять в эту таблицу как корпоративные DNS-записи: это Docker DNS service names.

## 5. Карта Docker-сетей

Одна строка — одна фактически созданная Docker network.

| Compose network | Фактическое имя Docker network | Driver | Subnet/CIDR | Gateway | Internal | Источник (base/overlay) | Дата обнаружения | Статус |
|---|---|---|---|---|---|---|---|---|
| edge | TBD | bridge | Автоматически назначается Docker | TBD | false | compose.yaml | После P5 | Planned |
| proxy_backend | TBD | bridge | 172.30.10.0/24 | TBD | true | compose.yaml | После P5 | Planned |
| app | TBD | bridge | Автоматически назначается Docker | TBD | true | compose.yaml | После P5 | Planned |
| data | TBD | bridge | Автоматически назначается Docker | TBD | true | compose.yaml | После P5 | Planned |
| cp_data | TBD | bridge | Автоматически назначается Docker | TBD | true | application overlay | После P7 | Planned |
| tenant_data | TBD | bridge | Автоматически назначается Docker | TBD | true | application overlay | После P7 | Planned |
| messaging | TBD | bridge | Автоматически назначается Docker | TBD | true | compose.yaml | После P5 | Planned |
| observability | TBD | bridge | Автоматически назначается Docker | TBD | true | compose.yaml | После P5 | Planned |
| monitoring | TBD | bridge | Автоматически назначается Docker | TBD | true | compose.yaml | После P6 | Deferred |
| search | TBD | bridge | Автоматически назначается Docker | TBD | true | compose.yaml | После P6 | Deferred |

Значения TBD в колонках фактического имени/subnet/gateway заменяются результатами docker network inspect. Не считать автоматически назначенный Docker subnet утверждённым, пока не проверено отсутствие конфликта с LAN/VPN/маршрутами VM.

## 6. Карта контейнерных узлов

**Правило:** одна строка — один контейнер в одной Docker network. Если контейнер подключён к трём сетям, в карте должно быть три строки с одним Compose service name и разными network/IP.

В колонке **Docker network** указывается логический Compose network key (`edge`, `proxy_backend`, `app` и т. д.). Фактическое имя Docker network, которое обычно содержит префикс Compose project, фиксируется в §5. В evidence-файле `container-network-addresses.tsv` поле `network_name` содержит фактическое имя; его Compose key определяется по `compose_network_key` в `docker-networks.tsv`. Для IP/prefix адрес контейнера берётся из `container-network-addresses.tsv`, а prefix — из subnet соответствующей сети в `docker-networks.tsv`.

Начальный перечень ниже — инвентаризация ожидаемых сервисов, а не утверждение, что контейнеры уже запущены или получили адреса. Фактические container ID, network IP, aliases, image ID и timestamp заполняются после запуска.

| Compose service | Назначение | Compose profile / файл | Docker network | Внутреннее DNS-имя / alias | Фактический IP/prefix | Container ID / name | Image reference / image ID | Состояние | Время снимка | Статус |
|---|---|---|---|---|---|---|---|---|---|---|
| caddy | Edge / reverse proxy | base | edge | caddy | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| caddy | Edge / reverse proxy | base | proxy_backend | caddy | 172.30.10.10/24 — задан Compose | TBD | TBD | NOT RUN | TBD | Configured |
| postgres | PostgreSQL | base | data | postgres | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| postgres | PostgreSQL | application overlay | cp_data | postgres | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| postgres | PostgreSQL | application overlay | tenant_data | postgres | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| rabbitmq | Messaging | base | messaging | rabbitmq | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| keycloak | IAM / OIDC | base | proxy_backend | keycloak | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| keycloak | IAM / OIDC | base | app | keycloak | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| keycloak | IAM / OIDC | base | data | keycloak | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| jaeger | Tracing | base | observability | jaeger | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| otel-collector | Telemetry collector | base | observability | otel-collector | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Planned |
| zabbix-server | Monitoring | monitoring profile | data | zabbix-server | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Deferred |
| zabbix-server | Monitoring | monitoring profile | monitoring | zabbix-server | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Deferred |
| zabbix-web | Monitoring UI | monitoring profile | data | zabbix-web | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Deferred |
| zabbix-web | Monitoring UI | monitoring profile | monitoring | zabbix-web | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Deferred |
| opensearch | Audit search projection | search profile | search | opensearch | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Deferred |
| api-gateway | YARP API Gateway | application overlay | proxy_backend | api-gateway | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| api-gateway | YARP API Gateway | application overlay | app | api-gateway | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| api-gateway | YARP API Gateway | application overlay | observability | api-gateway | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| bff | Backend for Frontend | application overlay | app | bff | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| bff | Backend for Frontend | application overlay | observability | bff | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| control-plane-api | Central control plane | application overlay | app | control-plane-api | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| control-plane-api | Central control plane | application overlay | cp_data | control-plane-api | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| control-plane-api | Central control plane | application overlay | observability | control-plane-api | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| tenant-domain-api | Tenant operations | application overlay | app | tenant-domain-api | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| tenant-domain-api | Tenant operations | application overlay | tenant_data | tenant-domain-api | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| tenant-domain-api | Tenant operations | application overlay | observability | tenant-domain-api | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| audit-projection | Audit search projection worker | application overlay | app | audit-projection | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| audit-projection | Audit search projection worker | application overlay | messaging | audit-projection | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| audit-projection | Audit search projection worker | application overlay | search | audit-projection | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |
| audit-projection | Audit search projection worker | application overlay | observability | audit-projection | TBD — получить из inspect | TBD | TBD | NOT RUN | TBD | Blocked: image |

Если Compose profile или application overlay не включён, строка остаётся Deferred/Blocked и не заполняется вымышленным IP. Если фактический состав сетей отличается от шаблона, фиксируется реальный результат и создаётся задача на анализ расхождения.

## 7. Опубликованные адреса и порты хоста

Эта таблица связывает адрес VM с портами, опубликованными Docker на host. Она нужна для проверки внешней доступности и Firewall.

| Узел / сервис | Host bind IP | Host port/protocol | Container port | Разрешённые source CIDR | Фактическая проверка снаружи | Дата | Статус |
|---|---|---|---|---|---|---|---|
| Caddy | Сейчас Compose default bind на все интерфейсы | 80/TCP | 80/TCP | TBD — по режиму доступа | NOT RUN | TBD | Planned |
| Caddy | Сейчас Compose default bind на все интерфейсы | 443/TCP | 443/TCP | TBD — по режиму доступа | NOT RUN | TBD | Planned |
| Caddy | Сейчас Compose default bind на все интерфейсы | 443/UDP | 443/UDP | TBD — если HTTP/3 включён | NOT RUN | TBD | Planned |
| RabbitMQ Management | 127.0.0.1 | 15672/TCP | 15672/TCP | Только local/SSH tunnel | NOT RUN | TBD | Planned |
| Jaeger UI | 127.0.0.1 | 16686/TCP | 16686/TCP | Только local/SSH tunnel | NOT RUN | TBD | Planned |
| Zabbix Server | 127.0.0.1 | 10051/TCP | 10051/TCP | Только local/SSH tunnel | NOT RUN | TBD | Deferred |
| Zabbix Web | 127.0.0.1 | 8081/TCP | 8080/TCP | Только local/SSH tunnel | NOT RUN | TBD | Deferred |

PostgreSQL 5432, RabbitMQ AMQP 5672, OTLP 4317/4318, OpenSearch 9200 и внутренние API не должны иметь host published binding. Фактический результат проверять через Docker inspect, docker compose config, ss и внешний сетевой тест.

## 8. Внешние зависимости

| Внешняя система | Назначение | FQDN / endpoint | IP, если статический | Port/protocol | DNS/TLS проверка | Владелец | Статус |
|---|---|---|---|---|---|---|---|
| Backup & Archive Storage | Внешний backup/archive target | TBD — после выбора provider | TBD / динамический | TBD | NOT RUN | TBD | Blocked: provider |
| Container Registry | Получение OCI images | TBD — по фактическому registry | Обычно динамический | HTTPS 443 | NOT RUN | TBD | TBD |
| NTP | Синхронизация времени VM | TBD — согласованные NTP servers | По DNS/выдаче | NTP UDP 123 или иной утверждённый механизм | NOT RUN | TBD | TBD |
| DNS Resolver | Разрешение внешних/внутренних имён | TBD | Выданные IP resolver | DNS 53 UDP/TCP | NOT RUN | TBD | TBD |

Не назначать IP внешних систем вручную, если провайдер использует динамические адреса/CDN. В таких случаях главным идентификатором является утверждённый FQDN/endpoint и TLS identity, а IP фиксируется как диагностический результат на момент проверки.

## 9. Автоматический сбор фактических параметров

Для заполнения контейнерной части карты используется [скрипт capture-node-map.sh](../../../deploy/prototype/scripts/capture-node-map.sh) в инфраструктурном комплекте. Он запускается на VM после принятия P2 (data disk смонтирован) и старта соответствующих Compose-сервисов; при использовании стандартного пути отказывается сохранять evidence, если `/srv/b2bplatform` не является mount point. Скрипт собирает:

- hostname, имена сетевых интерфейсов VM и MAC-адреса;
- IPv4/IPv6 addresses и маршруты;
- DNS resolver configuration;
- все фактически созданные Docker networks проекта, включая сети без подключённых контейнеров, а также их subnets и gateways;
- Compose service name, container name/ID, image reference/image ID и состояние; поиск выполняется по Compose project label и включает контейнеры базовых и включённых optional profiles;
- IP-адреса и DNS aliases контейнера в каждой Docker network;
- опубликованные host/container ports.

Скрипт не считывает и не экспортирует environment variables контейнеров, содержимое `.env`, пароли, токены или private keys. Он перечисляет Docker networks по project label, а не только через текущие подключения контейнеров, поэтому в snapshot попадают и созданные, но пока пустые сети. Это утверждение относится только к NodeMap snapshot: другие стадии runner могут сохранять фрагменты application/container logs, которые перед передачей необходимо проверять и редактировать. По умолчанию результаты сохраняются с ограниченными правами в `/srv/b2bplatform/evidence/node-map` на отдельном data SSD; путь можно переопределить через `NODE_MAP_EVIDENCE_DIR`. Статический синтаксис Bash проверен командой bash -n; фактический запуск на VM пока NOT RUN, поскольку Prototype ещё не развёрнут.

Основной запуск с административной Windows-станции (Windows PowerShell 5.1+):

~~~powershell
$Target = 'prototype-admin@VM_HOST_OR_IP'
$Script = '.\\deploy\\prototype\\scripts\\Invoke-PrototypeStage.ps1'
& $Script -Target $Target -Stage NodeMap
~~~

Runner по SSH запускает сбор на VM, сохраняет краткий результат локально в `prototype-evidence` и оставляет полный snapshot на VM. Если требуется ручной запуск непосредственно на VM:

~~~bash
cd /opt/b2bplatform/prototype
sudo bash scripts/capture-node-map.sh
~~~

Если установлен application overlay compose.application.yaml, скрипт автоматически использует его при сборе. Отсутствующие/не запущенные сервисы не получают фиктивных записей с IP.

После сбора:
1. Проверить timestamp и имя VM в evidence.
2. Сопоставить сети и IP с ожидаемой топологией.
3. Перенести подтверждённые значения в §§4–8 этой карты.
4. Отметить источник и статус проверки.
5. Сохранить исходный evidence snapshot с датой; не перезаписывать предыдущий снимок.

Внешние DNS A/AAAA/CNAME записи скрипт автоматически не назначает: их выдаёт DNS administrator/provider. После выдачи проверять их через Resolve-DnsName на Windows или dig/getent на Linux и вручную фиксировать в §4.3.

## 10. История изменений карты

Каждое изменение адресации, DNS, сетевой привязки, port binding или внешнего endpoint фиксируется отдельной записью. Предыдущие значения не затирать без истории.

| Дата/время UTC | Узел / поле | Предыдущее значение | Новое значение | Причина изменения | Источник/evidence | Проверил | Change/ticket reference |
|---|---|---|---|---|---|---|---|
| TBD | Первичное заполнение | — | — | Первичное развёртывание Prototype | P0/P5 evidence | TBD | TBD |

## 11. Критерии актуальности карты

- [ ] VM hostname, все интерфейсы, MAC и IP/prefix сверены с гипервизором/ОС.
- [ ] Gateway, DNS resolvers и маршруты сверены с фактической конфигурацией VM.
- [ ] Внешние FQDN и DNS A/AAAA/CNAME разрешаются в ожидаемые значения.
- [ ] Docker network names, subnets, gateways и internal flags получены из фактического Docker runtime.
- [ ] Каждый запущенный контейнер имеет запись на каждую подключённую Docker network.
- [ ] Service names и aliases соответствуют Compose; обращения сервисов не завязаны на динамические IP.
- [ ] Host port bindings соответствуют утверждённому режиму доступа и Firewall.
- [ ] Отсутствующие сервисы имеют Planned/Deferred/Blocked, а не вымышленные IP.
- [ ] После reboot/recreate выполнено повторное сравнение адресации.
- [ ] Evidence snapshots и история изменений сохранены.

**Приёмка:** карта считается актуальной для конкретной стадии только после проверки соответствующего набора строк и сохранения evidence. Общая готовность Prototype определяется Stage Gates плана установки, а не наличием заполненной таблицы.

[К разделу «Развертывания прототипа»](README.md).
