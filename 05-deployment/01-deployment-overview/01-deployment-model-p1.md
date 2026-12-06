# Deployment Model P1 — модель развёртывания Prototype и Production

**Статус:** Architecture Design — Proposed baseline этапа 12; не является подтверждением развёрнутой инфраструктуры.  
**Дата:** 2026-12-06.  
**Область:** физическое размещение трёх приложений P1, инфраструктурных компонентов, данных, сетевых зон и CI/CD.  
**Нормативные зависимости:** [Application and Service Architecture P1](../../03-architecture/42-application-and-service-architecture-p1.md), [Data Architecture P1](../../03-architecture/43-data-architecture-p1-baseline.md), [Security Architecture P1](../../03-architecture/44-security-architecture-p1-baseline.md), [Integration Architecture P1](../../03-architecture/45-integration-architecture-p1-baseline.md), [Technology Stack P1](../../04-technology-stack/10-p1-technology-baseline.md), [Trusted Deployment](../../03-architecture/07-security-model/11-trusted-deployment.md).

## 1. Цель и границы

Модель определяет, где размещаются компоненты P1 и как разделяются окружения, сеть, данные и полномочия публикации. Она не задаёт IaC, окончательные IP/CIDR/порты, точное количество production-узлов или эксплуатационные SLO.

Разделяются три понятия:

- **Development — разработка:** локальная рабочая среда разработчика; не является серверным окружением.
- **Prototype/Test — прототип и тестовое окружение:** первоначальный запуск P1 на одной машине по заданному владельцем профилю.
- **Production — промышленное окружение:** отдельная целевая инфраструктура с независимыми отказовыми доменами; перенос выполняется после проверки прототипа.

Test и Production не размещаются на одном физическом сервере. Локальная разработка не получает прямого доступа к production-данным и секретам.

## 2. Принятые архитектурные решения

1. Prototype P1 разворачивается на одном сервере Ubuntu Server 24.04 LTS с Docker Engine и Docker Compose.
2. Целевой профиль Prototype: 4 vCPU, 16 GiB RAM, системный SSD 40 GB и отдельный SSD данных от 150 GB; Docker data-root — `/srv/b2bplatform/docker`; системный часовой пояс сервисов — UTC; административный SSH — только из административной сети/VPN.
3. В P1 сохраняются три модульных приложения: Platform Management API, Owner Business API и Tenant Business API. Логические Bounded Context не превращаются автоматически в отдельные контейнеры/микросервисы.
4. Внешний HTTP(S)-вход проходит через Edge reverse proxy Caddy, затем API Gateway YARP и соответствующие BFF/API. Gateway и BFF не имеют прикладных DB credentials.
5. PostgreSQL использует отдельные логические БД и отдельные service identities для Central Owner, Owner Business, каждого Tenant, IAM и Temporal Persistence. Физическое размещение в Prototype допускает один PostgreSQL cluster как общий отказовый домен; прямые межконтурные чтение и запись запрещены.
6. RabbitMQ отвечает за доставку доменных/интеграционных сообщений; Temporal — за долговременное исполнение workflow. Temporal Persistence DB не объединяется с бизнес-таблицами.
7. Секреты, сертификаты и credentials не хранятся в Git, образах, открытых Compose-файлах или frontend. OpenBao — выбранный предпочтительный продукт, интеграция и bootstrap остаются PoC-WI-01 gate.
8. GitHub Actions строит и проверяет артефакт; в целевое окружение продвигается тот же immutable artifact digest. Build, verification, signing, publish и deployment полномочия разделяются.
9. Production проектируется как набор независимых отказовых доменов с PostgreSQL HA, quorum, fencing, backup/WAL/PITR и DR. Конкретные продукты и число узлов не утверждаются этим документом.
10. Kubernetes не входит в Prototype P1 и не выбран для Production.

## 3. Размещение Prototype P1

### 3.1. Логические группы контейнеров

| Группа | Компоненты | Назначение и ограничения |
|---|---|---|
| Edge / Web | Caddy, статические ресурсы Web SPA | TLS termination и внешний вход; SPA не обращается к БД или внутренним сервисам напрямую |
| API | YARP Gateway, BFF | Маршрутизация и агрегация представлений; без предметных правил окончательной авторизации и DB credentials |
| Business applications | Platform Management API, Owner Business API, Tenant Business API | Три модульных приложения; каждый backend проверяет полномочия на сервере |
| Background processing | Workflow Workers, Notification Adapter | Фоновые действия и интеграции; отдельные service identities и ограниченные права |
| Identity / Secrets | Keycloak, OpenBao | Human IAM и secrets/PKI; Keycloak DB отделена от бизнес-данных; OpenBao bootstrap — PoC gate |
| Messaging / Workflow | RabbitMQ, Temporal Server | Сообщения и долговременные workflow; Temporal использует отдельную Persistence DB |
| Relational data | PostgreSQL | Изолированные логические БД/роли; один physical cluster в Prototype — единый отказовый домен |
| Files / Audit | S3-compatible Object Storage, WORM-capable storage, OpenSearch projection | Файлы и независимые audit evidence; конкретный WORM продукт/лицензия gated PoC-AUDIT-WORM-01 |
| Observability | OpenTelemetry Collector, Jaeger, Zabbix | Телеметрия, трассировка и мониторинг; доступ к диагностике ограничен |

Таблица задаёт логические группы размещения, а не утверждает, что каждый компонент уже упакован в отдельный контейнер. Фактический compose topology и resource limits фиксируются при подготовке инфраструктуры.

### 3.2. Данные и отказовые домены

В Prototype один сервер означает общий отказовый домен для приложений и локально размещённых инфраструктурных контейнеров. Отдельные логические БД, роли, credentials, схемы, connection pools и миграции обязательны, но не создают физической отказоустойчивости.

- Central Owner DB хранит центральные платформенные факты.
- Owner Business DB хранит хозяйственные факты Владельца.
- Каждая Tenant DB изолирует данные соответствующего Пользователя.
- IAM DB обслуживает Keycloak и не содержит прикладные бизнес-факты.
- Temporal Persistence DB хранит только workflow history, task queues, timers и служебные метаданные Temporal.
- Document Storage и Audit WORM отделены от авторитетных бизнес-метаданных; OpenSearch — восстанавливаемая поисковая проекция, не источник истины.

Запрещены физические FK между БД и прямой доступ одного домена к чужой БД. Межконтекстное взаимодействие — API или версионированные события с Outbox/Inbox и идемпотентностью.

### 3.3. Ресурсный профиль

Целевые параметры машины (4 vCPU / 16 GiB / 40 GB + 150 GB SSD) являются входным ограничением, а не доказательством достаточности.

Существующий RAM budget 16 GiB создан до окончательного выбора Temporal, OpenBao и полного набора observability-компонентов; он не принимается как действующий лимит распределения памяти. До инфраструктурного развёртывания требуется пересчитать RAM/CPU/disk budget по фактическому compose-набору, определить memory/cpu limits, резервы ОС и поведение при пиковых нагрузках.

Оценка 50 GB/год на Tenant × 10 Tenant = 500 GB/год не покрывается диском 150 GB без политики роста/архивации/расширения. Поэтому диск 150 GB — минимальная стартовая конфигурация, не ёмкостная гарантия. Нагрузочные тесты и SLO 99,9% не считаются пройденными.

## 4. Production — целевая модель

Production размещается отдельно от Prototype и использует независимые отказовые домены. Обязательные логические зоны:

1. **Public Edge:** внешняя балансировка и Caddy/Edge; только необходимые публичные endpoints.
2. **Application:** Gateway/BFF и три приложения; горизонтальное масштабирование по измеренной нагрузке.
3. **Identity and secrets:** отказоустойчивые IAM и secrets/PKI компоненты с независимыми административными полномочиями.
4. **Messaging and workflow:** RabbitMQ и Temporal; durable storage, мониторинг, восстановление и контроль версий.
5. **Data:** PostgreSQL clusters и объектные хранилища с раздельным размещением по владельцам данных и отказовым доменам.
6. **Operations / Management:** CI/CD agents, мониторинг, трассировка, аудит, административный доступ.
7. **Backup / DR:** отдельный административный и отказовый домен для backup/WAL archive, ключей и восстановления.

Для PostgreSQL предусматриваются primary/standby в независимых failure domains, quorum/consensus, failover controller, fencing старого primary, backup/WAL/PITR, tenant-level restore и DR. Репликация, quorum и backup traffic не доступны публичным/пользовательским сетям.

Не выбраны: число узлов/зон, конкретный HA manager, sync/async replication, DR site, storage vendor, Kubernetes/иной orchestrator, балансировщик, backup product и production sizing. Эти решения требуют NFR, нагрузочных измерений и PoC-HA-01; не подменять их предположениями.

## 5. Сетевые зоны и потоки

| Поток | Разрешённое направление | Запрет / контроль |
|---|---|---|
| User → Edge | Публичный HTTPS к Caddy | Нет прямого доступа к API-контейнерам и БД |
| Edge → Gateway | Только опубликованные маршруты | Не передавать доверие к пользовательским заголовкам без валидации |
| Gateway/BFF → Application APIs | Разрешённые API-вызовы | Нет DB credentials и обхода backend authorization |
| Application → owned DB | Только DB владельца через отдельную identity | Нет межконтурных DB grants |
| Application/Workers → RabbitMQ/Temporal | Только необходимые exchanges/queues/namespaces и операции | Нет административных прав брокера/Temporal без необходимости |
| Application → Object Storage | Ограниченные bucket/object policies | Раздельные document и audit identities |
| Observability → telemetry endpoints | Приём телеметрии от разрешённых workloads | Нет произвольного доступа к бизнес-БД |
| PostgreSQL replication/quorum | Только между назначенными DB nodes | Не доступно Edge, клиентам и обычным application identities |
| Backup → backup target | Односторонний/контролируемый поток по утверждённой политике | Backup identity не получает runtime DB privileges |
| Admin → management | SSH/административные endpoints из VPN/allowlist | Нет публичного административного доступа |

Физические VLAN/subnets, CIDR, firewall rules, DNS, service discovery, порты и network policies — открытая детализация. Значения нельзя назначать без утверждённой адресации и инвентаризации сервисов.

## 6. CI/CD и продвижение артефактов

1. Изменение исходников запускает GitHub Actions: build, unit/integration/architecture checks, security scans, SBOM и публикацию артефакта.
2. Build artifact получает неизменяемый digest и provenance; повторная сборка для Production в рамках того же релиза запрещена.
3. Verification и signing выполняются отдельными identities; deployment identity не используется для сборки.
4. Prototype/Test deployment разрешается только для проверенного digest и соответствующей конфигурации окружения.
5. Production deployment требует отдельного approval/gate, проверки подписи, digest, обязательных security results, совместимости API/events/schema migrations и готовности rollback.
6. Секреты и конфигурация поставляются отдельно от образа; значения разных сред не переиспользуются.
7. Deployment lifecycle и фактическая версия фиксируются в аудите; drift выявляется сравнением desired/actual artifact digest и конфигурации.

GitHub Actions выбран как CI. Конкретный container registry, signing/provenance tooling, deployment runner/agent, environment approvals и автоматический rollback остаются задачами инфраструктурной детализации и PoC. Успешный CI не означает, что контейнеры реально развёрнуты.

## 7. Переход Prototype → Production

Перенос не является копированием работающих контейнеров на другой сервер. Минимальная последовательность:

1. Подготовить Production failure domains, сети, secrets/PKI, storage и monitoring.
2. Зафиксировать release manifest и immutable digests; подтвердить совместимость версий приложений, API, событий и схем.
3. Выполнить backup и проверенный restore в целевую среду; не переносить секреты Prototype.
4. Выполнить schema migrations и контролируемое размещение Tenant DB через Tenant Placement Registry/Recovery Gate.
5. Перенести и проверить файлы/аудит с сохранением retention и integrity evidence.
6. Проверить IAM, workload identities, grants, DB roles, network policies и аудит.
7. Выполнить smoke/integration tests, сверку данных, readiness checks и только затем разрешить переключение трафика.
8. Сохранить проверенный rollback/recovery path; не выполнять destructive cutover без подтверждённого Recovery Gate.

Offline Consistent Copy — стартовый вариант для Prototype; Online Copy + CDC не включается без отдельного решения и доказательств.

## 8. Статусы, ограничения и gates

| Область | Статус |
|---|---|
| Один сервер Prototype и базовый ресурсный профиль | Принято как целевой профиль; фактически не проверено |
| Docker Engine + Compose | Выбрано для Prototype; фактический compose/deploy Not Run |
| Три приложения и logical DB ownership | Архитектурно принято |
| Production failure domains и PostgreSQL HA | Архитектурные требования приняты; физические решения открыты |
| Caddy/YARP и сетевые границы | Продуктовый baseline выбран; firewall/CIDR/ports не утверждены |
| GitHub Actions и trusted artifact promotion | Архитектурная модель принята; полный deployment pipeline Not Run |
| OpenBao/Workload Identity | PoC-WI-01 — Design Ready / Not Run |
| Temporal + Persistence DB | PoC-BPM-01 — Design Ready / Not Run |
| WORM Object Storage | PoC-AUDIT-WORM-01 и лицензия — Open / Not Run |
| PostgreSQL HA/DR | PoC-HA-01 — Design Ready / Not Run |
| RAM/disk sizing и SLO | Требуют пересчёта и нагрузочной проверки |
| Реальные ПДн | Запрещены до закрытия юридического gate 152-ФЗ |

## 9. Критерий завершения этапа 12

Этап 12 закрывается после согласования и фиксации: deployment views Prototype/Production, размещения всех компонентов P1, границ окружений и сетевых зон, логической топологии БД, CI/CD promotion flow, перехода Prototype → Production, открытых физических решений и доказательных gates. Проверка Markdown/ссылок подтверждает только целостность документации; физическое развёртывание и PoC выполняются на последующих этапах.

## Связанные документы

- [Prototype profile](../02-prototype/README.md)
- [Production profile](../03-production/README.md)
- [Network and configuration](../04-network-and-configuration/README.md)
- [Data operations](../05-data-operations/README.md)
- [Infrastructure and runbooks](../06-infrastructure-and-runbooks/README.md)
- [Environment transition](../07-environment-transition/README.md)
- [Project plan](../../project-management/02-project-plan/README.md)
