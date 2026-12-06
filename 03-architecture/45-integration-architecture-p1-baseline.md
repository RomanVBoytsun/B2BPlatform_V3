# Integration Architecture — архитектура интеграций Prototype P1

**Статус:** Design Baseline — логическая архитектура внутренних и внешних интеграций P1 определена; OpenAPI/AsyncAPI/JSON Schema, конкретные endpoint и технические подключения оформляются отдельно и не считаются реализованными.  
**Дата:** 2026-12-06.  
**Основание:** [Security Architecture P1](44-security-architecture-p1-baseline.md), [Application and Service Architecture P1](42-application-and-service-architecture-p1.md), [Data Architecture P1](43-data-architecture-p1-baseline.md), Tactical DDD P1, функциональные требования и [Integration Management](../02-functional-requirements/functional-model/50-integration-management.md).  
**Назначение:** определить интеграционные границы, типы взаимодействий, контракты, события, надёжность, безопасность, обработку ошибок и P1-приоритет внешних подключений.

## 1. Архитектурное решение

Интеграции строятся вокруг трёх прикладных API и явных владельцев фактов:

- Platform Management API — центральные идентичности, Account/Employment, организация, CT-001, Tenant Lifecycle/Placement, Grant, Feature Management и технический Usage.
- Owner Business API — хозяйственные факты Владельца и интеграции Owner scope.
- Tenant Business API — хозяйственные факты конкретной организации и интеграции подтверждённого tenant scope.
- Shared Infrastructure — API Gateway/BFF, IAM, Event Broker, Workflow Workers, Temporal Server, Integration Center/Adapters, Notification Adapter, Document Storage и Independent Audit.

**Отдельный микросервис на каждую интеграцию не создаётся.** Integration Center — логическая способность и набор модулей/адаптеров в существующих приложениях/общей инфраструктуре. Внешняя система никогда не подключается непосредственно к прикладной БД.

Синхронный API применяется, когда вызывающему нужен немедленный ответ и решение владельца факта. События/очереди применяются для распространения уже зафиксированного факта, длительных операций и интеграций с неопределённой доступностью. Долгие межконтекстные сценарии оркестрируются Saga/BPM/Workers, но бизнес-инварианты остаются у владельцев.

## 2. Каталог интеграционных границ

| ID | Поставщик → потребитель | Тип | Назначение | P1 |
|---|---|---|---|---|
| INT-01 | Web SPA → API Gateway/BFF | HTTPS/REST | Пользовательские запросы, агрегированные представления | Да |
| INT-02 | Gateway/BFF → Platform/Owner/Tenant API | HTTPS/REST | Маршрутизация и сборка разрешённых данных | Да |
| INT-03 | Platform Management API ↔ IAM | OIDC/OAuth 2.0/Admin API | Аутентификация, связывание subject, provision/disable/revoke sessions | Да, после PoC-3 |
| INT-04 | Tenant Business API → Platform Management API | mTLS + внутренний REST | Проверка tenant state, placement, центральных ссылок и разрешённых Grant/Entitlement references | Да |
| INT-05 | Owner/Tenant API ↔ Event Broker | Outbox/Inbox + AMQP 0-9-1 (RabbitMQ 4.4.1) | Асинхронные события, фоновые команды, повтор и сверка | Да |
| INT-06 | Workflow Workers → API владельцев | mTLS + OAuth scope | Выполнение длительных процессов, provisioning и зарегистрированных бизнес-команд | Да |
| INT-20 | Owner/Tenant API и Workflow Workers ↔ Temporal Server | Temporal gRPC/API + Workload Identity | Start/signal/query workflow, polling task queues, выполнение Activities; Temporal Persistence DB доступна только Temporal Server | Да, PoC-BPM-01 gate |
| INT-07 | Owner/Tenant API → Document Storage | Защищённый внутренний API | Хранение/чтение бинарных версий файлов с проверкой scope | Да |
| INT-08 | Приложения/Workers → Independent Audit | Durable audit contract | Независимая фиксация доказательств | Да |
| INT-09 | Domain events → Notification Adapter → Email provider | Adapter API/SMTP provider | Почтовые уведомления | Да, выбранный провайдер/канал после настройки |
| INT-10 | Owner/Tenant API → Mail provider | IMAP/SMTP/Graph API adapter | Подключённая почта и синхронизация | P1 по функциональному scope, конкретный провайдер определяется отдельно |
| INT-11 | Integration Center → Import/Export | HTTPS/file upload/SFTP adapter | Ручной импорт/экспорт файлов, staging и отчёт ошибок | Да |
| INT-12 | Integration Center → Reference Data sources | HTTPS/file import | Базовая загрузка справочников и календарей | Да, ручной/файловый профиль |
| INT-13 | Integration Center → external calendar providers | API/ICS/file adapter | Импорт/синхронизация календарей при выбранном P1-сценарии | Ограниченно |
| INT-14 | Integration Center → FNS/EGRUL, MChD, Diadoc/EDO | External HTTPS/API | Проверка организаций/МЧД, ЭДО | P2; не подключать в P1 |
| INT-15 | Integration Center → 1C/ERP/accounting | API/file/EDI | Учётные системы и сопровождение 1С | P2/P3; CT-015/DP-22 исключены из P1 |
| INT-16 | Integration Center → rail systems (ETRAN/GVC RZD/etc.) | External API/file/EDI | Железнодорожные данные | P3/P4; отраслевые BC не входят в P1 |
| INT-17 | Integration Center → banking/payment systems | API/file | Банковские данные и платежи | Справочники банков/валют — P1 импорт; платежные API — P3/P4 |
| INT-18 | Integration Center → messaging providers (Telegram/MAX/SMS) | Provider API | Внешние коммуникационные каналы | P3/P4, не блокируют P1 |
| INT-19 | Build/Deploy/Workload Identity → security authorities | Signed deployment + mTLS | Доверенный выпуск workload credentials | Да, профиль архитектурно принят; реализация/PoC отдельно |

Каталог INT-01–19 задаёт логические связи. Он не является утверждённым каталогом URL, конкретных поставщиков, лицензий или API-версий.

## 3. Внутренние API-контракты

### 3.1. Протокол и формат

- Для синхронных внутренних и внешних API используется HTTPS REST.
- Контракты документируются OpenAPI 3.1; JSON — основной формат обмена.
- Версия API задаётся явно в path или согласованном media/header contract; скрытое несовместимое изменение запрещено.
- Имена полей и коды ошибок стабильны и не зависят от внутренних названий таблиц.
- Даты/время передаются в RFC 3339 с timezone; деньги — decimal string/number по утверждённой схеме без двоичной floating-point семантики.
- Пагинация — cursor-based для изменяемых и многотенантных наборов; offset допускается только для ограниченных справочных списков.
- Большие файлы передаются через Document Storage API, а не через payload бизнес-команд.
- Контракт и бизнес-правила принадлежат API-владельцу; Gateway/BFF не меняют семантику.

### 3.2. Общие метаданные запроса

Для каждого изменяющего запроса предусматриваются:
- request_id — идентификатор запроса;
- correlation_id — сквозная корреляция процесса;
- causation_id — причина/исходное сообщение, если есть;
- idempotency_key — стабильный ключ повторяемой бизнес-команды;
- expected_version — ожидаемая версия агрегата, если требуется optimistic concurrency;
- actor context — серверно подтверждённый пользователь/служебная identity;
- organization_id/tenant_id — только в качестве заявленного контекста, подлежащего серверной проверке;
- API/schema version.

Клиент не передаёт доверенные service identity, DB target, connection string, permission decision или подтверждение юридического полномочия.

### 3.3. Контракты ошибок

| HTTP class / code | Значение | Поведение клиента/потребителя |
|---|---|---|
| 400 ValidationFailed | Некорректный формат или бизнес-структура запроса | Исправить запрос; автоматический retry запрещён |
| 401 Unauthenticated | Нет действительной аутентификации | Повторная аутентификация |
| 403 AccessDenied | Не выполнено обязательное условие авторизации | Не повторять без изменения оснований/прав |
| 404 ResourceNotFound | Ресурс отсутствует или недоступен в текущем scope | Не раскрывать существование чужого ресурса |
| 409 VersionConflict / IdempotencyConflict | Конкурентное изменение или повтор с другим payload | Получить актуальное состояние/создать новую команду |
| 410 BasisExpired / ResourceRetired | Основание или ресурс прекращены | Не повторять автоматически |
| 422 DomainRuleViolation | Нарушено предметное правило/инвариант | Исправить предметные данные |
| 429 RateLimited | Превышен лимит | Повторить после Retry-After с jitter |
| 5xx / 503 DependencyUnavailable | Временная техническая недоступность | Ограниченный retry для безопасных/идемпотентных операций |
| 504 OutcomeUnknown | Результат внешнего side effect неизвестен | Сначала status query/reconciliation; не отправлять противоположную команду вслепую |

Ответ об ошибке содержит стабильный error_code, безопасное описание, correlation_id и при необходимости список полевых ошибок. Он не раскрывает внутренние таблицы, SQL, секреты, чужие идентификаторы и сведения о существовании ресурсов вне scope.

## 4. Направленные внутренние контракты

| ID | Контракт | Поставщик факта | Потребитель | Правило |
|---|---|---|---|---|
| IC-01 | Organization Identity | CORE-02 | Owner/Tenant, CT-001, Access | Потребитель получает organization_id и разрешённую версию/проекцию; не изменяет Registry |
| IC-02 | Account/Employment/Permission | CORE-03/04 | Gateway/API владельцев, Grant, Audit | IAM subject не подменяет платформенную Account; прекращение Employment адресно |
| IC-03 | Joining Basis | BC-04 / CORE-06 | Tenant Lifecycle, Contract Access | Только актуальный действующий CT-001 и версия; локальный кэш не источник истины |
| IC-04 | Tenant Lifecycle | BC-05 / CORE-07 | Tenant Business, Gateway, Workers | Состояние и lifecycle_version; запрещённые состояния закрывают новые операции |
| IC-05 | Tenant Placement | BC-05 / Placement Registry | Tenant DB Resolver, Credential Issuer | db_target_id/version/epoch через защищённый API; credentials и connection strings не возвращаются |
| IC-06 | Contract Entitlement | BC-08 Owner/Tenant | Contract Access | Договорные права по типу CT, версии, scope и периоду |
| IC-07 | Employee Grant | BC-06A | Защищаемые Owner/Tenant API | Generation, resource/action/scope и актуальность проверяются при исполнении |
| IC-08 | Guest Access Decision | BC-06B | DP-06 и целевой API | Согласие владельца — отдельный факт; не создаёт Grant автоматически |
| IC-09 | Authority Evidence | DP-02/TD-P10 в ограниченном P1 | Защищаемый API/Grant | Только подтверждённые сведения; ручная регистрация не означает автоматическое юридическое решение |
| IC-10 | Document Metadata/Version | Document Management | Contract, Approval, Signing, File API | Версия и checksum фиксированы; бизнес-объект остаётся у домена-владельца |
| IC-11 | File Content | Document Storage | Owner/Tenant Document API | Непрозрачный object reference; авторизация перед выдачей первого байта |
| IC-12 | Approval Decision | DP-24 | BPM и домен-владелец объекта | Решение привязано к конкретной версии; BPM не меняет бизнес-объект напрямую |
| IC-13 | Signing Evidence | DP-23 | Document/Contract | Только подтверждённый внешний факт подписания и provenance |
| IC-14 | Audit Evidence | DP-26 | Security/authorized audit readers | Авторитетная независимая запись; обычная телеметрия не заменяет |
| IC-15 | Reference Dataset | Reference Data module | Owner/Tenant modules | Версия, источник и время применимости сохраняются |
| IC-16 | User Task | Task module | BPM/Workspace | BPM ссылается на задачу; не создаёт вторую очередь и не меняет её напрямую |
| IC-17 | Process Execution | BPM | Domain APIs | Только зарегистрированные команды/Activities; процесс хранит orchestration state |
| IC-18 | Usage Facts | CORE-10 | Reporting и будущий Owner Commercial P2 | Измерения не содержат коммерческой цены и не создают начисление |
| IC-19 | Integration Connection | Integration Center | Adapters/Workers | Каталог, scope, mapping version и статус; секрет выдаётся через Secrets Management |

Контракты направлены. Обратный вызов допускается только как отдельная команда/событие к владельцу факта, а не как прямое изменение данных поставщика.

## 5. Событийная архитектура

### 5.1. Envelope доменного события

Каждое интеграционное событие использует общий envelope:

| Поле | Назначение |
|---|---|
| event_id | Глобально уникальный идентификатор сообщения |
| event_type | Стабильное имя факта |
| schema_version | Версия схемы payload |
| source_context | Авторитетный BC/модуль-поставщик |
| source_aggregate_id | Идентификатор агрегата-источника |
| source_aggregate_version | Версия агрегата после фиксации факта |
| occurred_at | Время возникновения факта у источника |
| published_at | Время публикации |
| tenant_id / owner_scope | Scope, если применимо; не является самостоятельным доказательством доступа |
| actor_ref | Субъект действия, если применимо |
| correlation_id | Сквозной процесс |
| causation_id | Команда/событие-причина |
| operation_id | Идентификатор длительной операции/Saga |
| payload | Типизированное содержимое события |

Событие содержит минимально необходимые данные. Большие документы, ПДн и секреты не помещаются в event payload; используются защищённые ссылки с отдельной авторизацией.

### 5.2. P1-каталог доменных событий

| Источник | События P1 | Основные потребители |
|---|---|---|
| CORE-02 | OrganizationRegistered, OrganizationDetailsCorrected, IdentityMatchConfirmed, IdentityMatchRejected | CT-001, Tenant Lifecycle, аудит, проекции |
| CORE-03/04 | EmployeeRegistered, PositionAssigned, EmploymentClosed, AccountActivated, AccountBlocked, AccountReactivated, RoleAssigned, RoleRevoked | Access, Workspace, IAM adapter, аудит |
| IAM adapter | IamIdentityProvisioned, IamIdentityDisabled, IamSessionsRevoked, IamOperationOutcomeUnknown | CORE-04 reconciliation, Security |
| BC-04 / CT-001 | JoiningContractRegistered, ExternalSigningRecorded, JoiningBasisActivated, JoiningBasisReplaced, JoiningBasisTerminated | Tenant Lifecycle, Access, уведомления, аудит |
| BC-05 | TenantCreated, TenantActivated, TenantSuspended, TenantReactivated, TenantDecommissioned, PlacementChanged, WriterFenced, ProvisioningFailed | Tenant Resolver, Workers, Feature Management, аудит |
| BC-06A | EmployeeGrantIssued, EmployeeGrantAmended, EmployeeGrantSuspended, EmployeeGrantRevoked, EmployeeGrantExpired | Защищаемые API, кэши/проекции, аудит |
| BC-06B | GuestRequestSubmitted, GuestAccessApproved, GuestAccessRejected, GuestAccessRevoked | DP-06, принимающая организация, уведомления, аудит |
| BC-08 | ContractCreated, ContractVersionAdded, ContractVersionActivated, ContractSuspended, ContractTerminated, PriceListVersionPublished | Access/Entitlement, документы, отчёты, аудит |
| Document/DP-23/24 | DocumentRegistered, DocumentVersionAdded, ApprovalStarted, ApprovalDecisionRecorded, ApprovalCompleted, ExternalSignatureRecorded | BPM, Contract, уведомления, аудит |
| BPM/Tasks | ProcessStarted, ProcessActionCompleted, ProcessCompleted, ProcessFailed, TaskCreated, TaskAssigned, TaskCompleted | Workspace, Notification, отчётные проекции |
| Reference/Calendar | ReferenceDatasetPublished, CalendarVersionPublished | Owner/Tenant modules, импорт, проекции |
| Integration Center | IntegrationConfigured, IntegrationPaused, ImportStarted, ImportCompleted, ImportFailed | Администратор интеграции, поддержка, аудит |
| CORE-10 | UsageRecorded, UsageReconciled, UsagePeriodClosed | Reporting; будущий блок 51 P2 |
| Notification | NotificationQueued, NotificationDelivered, NotificationDeliveryFailed | Workspace, support/monitoring |

Событие является фактом после commit у владельца. Команды (например, ActivateTenant) и технические сообщения транспорта не публикуются как доменные факты под видом события.

### 5.3. Транспорт и гарантии

- RabbitMQ — базовый выбор прототипа по разделу 04 «Технологический стек»; конкретная версия, конфигурация, HA и эксплуатационные параметры подлежат проверке.
- Публикация через Transactional Outbox: изменение агрегата и запись Outbox в одной локальной транзакции.
- Потребитель использует Inbox/deduplication с уникальным event_id/consumer_id.
- Базовая доставка — at-least-once. Exactly-once между БД и брокером не заявляется.
- Порядок гарантируется только в пределах конкретного агрегата/partition key, где это необходимо; глобальный порядок событий не предполагается.
- Потребитель хранит source_context, source_aggregate_id, source_aggregate_version, occurred_at и correlation_id.
- Событие с устаревшей версией не перезаписывает более новое состояние; конфликт переводится в retry/reconciliation.
- Poison messages после ограниченных повторов переводятся в DLQ с мониторингом и управляемым replay.
- Replay не обходит текущую авторизацию и не повторяет бизнес-эффект; исходный event_id сохраняется, replay получает отдельный delivery/replay identifier.
- Аудит фиксируется отдельным гарантированным контрактом DP-26.

## 6. Внешние интеграции P1

### 6.1. Включённые подключения и обмен

| Интеграция | P1-профиль | Направление и данные | Ограничения |
|---|---|---|---|
| IAM / Keycloak | Внутренний IAM-кандидат | OIDC login, subject binding, provision/disable/session revoke | PoC-3 обязателен; не считать продуктовую конфигурацию доказанной |
| Почта | Подключение выбранного провайдера | SMTP отправка; IMAP/Graph или иной согласованный read adapter для получения | Пользовательские credentials хранятся в защищённом профиле; не логируются |
| Уведомления | Выбранный email provider | События владельцев → шаблон → канал → delivery status | Отказ доставки не отменяет бизнес-событие |
| Import/Export | Файловый обмен и ручной запуск | CSV/XLSX/JSON по утверждённому профилю; staging → validation → owner commands | Импортёр не записывает в чужие таблицы |
| Справочники | Ручной/файловый импорт | Банки, БИК, валюты, адресные/общие справочники по согласованному набору | Версия, источник, время загрузки; внешний источник не становится внутренним авторитетом без валидации |
| Календари | Локальные календари + импорт при необходимости | ICS/файл/выбранный API | Часовой пояс, версия календаря и provenance сохраняются |
| Integration Center | Реестр подключений, ручной запуск, расписание, журнал, mapping, retry | Общеплатформенные, Owner и Tenant подключения | Секреты через Secrets Management; scope изолирован |

Провайдер почты, формат импорта, точный состав справочников и календарный источник выбираются в техническом стеке/при настройке P1. Если конкретное подключение не требуется пилоту, оно остаётся выключенным, а ручной процесс сохраняется.

### 6.2. Исключено из P1

- Диадок и другие операторы ЭДО, криптографическое подписание платформой.
- Автоматическая проверка ЕГРЮЛ/ЕГРИП и МЧД через внешние реестры; P1 использует ручную проверку/регистрацию.
- Интеграции с 1С/ERP и полный CT-015/DP-22.
- ЭТРАН, ГВЦ РЖД, дислокация, пробег, ремонты и иные отраслевые железнодорожные источники.
- Платёжные банковские API и автоматические расчёты.
- Telegram/MAX/SMS/телефония как внешние каналы, если не включены отдельным P1 решением.
- Автоматические внешние интеграции с государственными и судебными реестрами.

Наличие адаптера в каталоге Integration Center не означает, что внешний коннектор входит в P1.

## 7. Профиль адаптера Integration Center

Каждое подключение описывается записью IntegrationConnection:

- integration_id и integration_type;
- owner_scope / tenant_id;
- provider_code и environment;
- direction (inbound/outbound/bidirectional);
- protocol/adapter_type;
- endpoint reference (не секрет и не пользовательский URL);
- credential reference в Secrets Management;
- mapping_version и schema_version;
- schedule/trigger;
- allowed data scope и разрешённые операции;
- status, pause reason и configuration version;
- last_success_at, last_attempt_at и correlation_id.

Adapter реализует:
1. аутентификацию и проверку TLS/подлинности внешней стороны;
2. ограничение направления и scope;
3. schema validation и проверку происхождения;
4. преобразование в каноническую команду/событие;
5. дедупликацию по provider event ID/business key;
6. передачу команде владельца доменного факта;
7. журналирование технической доставки без секретов/избыточных ПДн;
8. retry/backoff, DLQ/quarantine и ручную сверку;
9. управление версией mapping и безопасное отключение.

Входящий payload считается недоверенным. Он не изменяет бизнес-агрегат до проверки владельцем: идентификаторов, полномочий источника, версии, времени, полноты и предметных инвариантов.

## 8. Надёжность, повтор и согласованность

### 8.1. Классы доставки

| Тип операции | Режим | Правило |
|---|---|---|
| Чтение справочной/проекционной информации | Синхронный REST | Ограниченный timeout, cache только с явной freshness policy |
| Изменяющая бизнес-команда | Синхронный REST или command endpoint | Idempotency key + expected_version; ответ только после локального commit |
| Длительный бизнес-процесс | Saga/BPM + события | Устойчивое operation_id, checkpoints, timeout, retry, compensation только если допустима |
| Публикация факта | Outbox → Broker | At-least-once, event_id, version |
| Обработка факта | Broker → Inbox → consumer | Дедупликация, version check, retry/DLQ |
| Внешний side effect | Adapter/Worker | OutcomeUnknown при timeout; сначала reconciliation |
| Массовый импорт | Upload → staging → validation → owner commands | Ошибки по строкам, частичный результат только если это явно разрешено профилем импорта |

### 8.2. Retry policy

- Автоматически повторяются только технически временные ошибки и операции с доказанной идемпотентностью.
- Применяются ограниченное число попыток, exponential backoff с jitter и верхний предел ожидания.
- 4xx предметные/авторизационные ошибки не повторяются автоматически.
- Timeout внешнего side effect не означает, что эффект не произошёл.
- Для неизвестного исхода запрещена отправка противоположной команды до status query/reconciliation.
- DLQ — не кладбище сообщений: у неё есть владелец, мониторинг, срок разбора и процедура безопасного replay.
- Компенсация Saga выполняется только если обратная операция семантически допустима; юридические факты, подписанные версии и совершившиеся платежи не «откатываются» техническим удалением.

### 8.3. BFF multi-source aggregation

Для единого клиентского интерфейса BFF может собирать данные из нескольких разрешённых Tenant/Owner API:
- Contract Access/Grant определяет допустимые источники и scope.
- Каждый источник повторно авторизует свой запрос до фильтрации/лимита.
- BFF не читает БД напрямую и не объединяет неразрешённые данные.
- Ответы имеют source status; частичный результат допускается только по согласованной политике и явно помечается.
- Курсор привязан к субъекту, фильтрам, scope и участвующим источникам; подмена курсора не расширяет доступ.
- Исходные performance цели E (p95 ≤600 ms, дедлайн 800 ms, до 10 параллельных источников, неполные ответы ≤1%) остаются целями PoC-3, а не подтверждёнными гарантиями.

## 9. Безопасность интеграций

1. Внутренние API защищаются Workload Identity: mTLS, ограниченный audience/scope и отдельная identity каждого workload.
2. Внешние интеграции имеют отдельные credentials по provider, environment и owner/tenant scope.
3. Tenant-specific secret не может быть использован в другом tenant; массовая выдача секретов запрещена.
4. Gateway/BFF не имеют DB credentials.
5. Worker не использует долговременный пользовательский JWT; выполняет команду собственной Workload Identity и подтверждённого основания.
6. Секреты, bearer tokens, закрытые ключи, полные connection strings и полные ПДн не записываются в event payload, логи, трассы и DLQ без необходимости.
7. Каждый входящий payload проходит schema validation и domain validation; подпись webhook проверяется, если протокол её предусматривает.
8. Сетевой egress ограничивается разрешёнными endpoint; произвольные URL из пользовательской конфигурации запрещены или проходят отдельную SSRF-защиту и allowlist.
9. Внешний callback не может сам выбрать tenant DB, owner scope или доменный агрегат; target scope определяется из серверной IntegrationConnection.
10. Изменение конфигурации подключения, секрета, mapping и scope аудируется; секретное значение не включается в аудит.
11. Недоступность IAM, Placement, Credential Issuer, Audit или обязательной проверки приводит к отказу/безопасному удержанию операции.
12. Юридический gate ПДн сохраняется: реальные данные и внешние подключения с передачей ПДн допускаются только после документального подтверждения применимых оснований, локализации и условий трансграничной передачи.

## 10. Версионирование и совместимость контрактов

- REST API имеет явную major version; совместимые добавления полей/опций не ломают старых потребителей.
- Event schema version находится в envelope и отдельно указывает версию payload.
- Breaking change требует новой major/schema version, периода совместной поддержки и плана миграции подписчиков.
- Потребитель не должен падать от неизвестного необязательного поля; неизвестный обязательный тип/enum приводит к контролируемому отказу/quarantine.
- Старые версии событий не удаляются, пока существует поддерживаемый consumer/replay horizon.
- Изменение семантики event_type без смены версии запрещено.
- Mapping внешнего источника версионируется; replay старого payload использует исходную mapping version или явную миграцию.
- Контракты публикуются в репозитории рядом с архитектурой/кодом и проходят CI schema validation и consumer contract tests.

## 11. Каталог открытых контрактов и последующие артефакты

Следующие спецификации создаются на этапе 9/в ТЗ, не подменяя данный baseline:

| Артефакт | Содержание | Статус |
|---|---|---|
| OpenAPI Platform Management API | Account, Organization, Joining, Tenant Lifecycle, Placement, Grant, Feature, Usage | Logical contract defined; schema pending |
| OpenAPI Owner Business API | Contractor, Contract, Document, Approval, Task, BPM, Integration | Logical contract defined; schema pending |
| OpenAPI Tenant Business API | Tenant-local Contractor/Contract/Document/Approval/Task/BPM/Integration | Logical contract defined; schema pending |
| Internal API catalog | IC-01–19: направление, операции, scope, ошибки и SLA | Defined at logical level |
| AsyncAPI / Event catalog | Envelope, event_type, payload, schema version, consumers | Logical event set defined; schema pending |
| JSON Schema registry | Схемы команд, событий, импорта и BPM payload | Pending |
| External connector specifications | Почта, SMTP/IMAP/Graph, файловый импорт, справочники, календари | Provider-specific pending |
| Error catalog | Стабильные коды ошибок и правила retry | Logical baseline defined |
| Integration runbooks | Provision, secret rotation, retry, DLQ, reconciliation, disable | Operational design pending |
| Contract tests | Producer/consumer compatibility and negative authorization | Test design stage 15 |

## 12. Критерии готовности этапа 9

- Определены внутренние и внешние интеграционные границы.
- Для каждого критического контракта известен поставщик и владелец факта.
- Синхронные API отделены от событий и длительных Saga.
- Определены event envelope, каталог P1 событий и правила Outbox/Inbox.
- Определены идемпотентность, versioning, retry, DLQ и reconciliation.
- P1 подключения отделены от P2–P4; Диадок, 1С и железнодорожные интеграции не протащены в прототип.
- Зафиксированы требования Workload Identity, tenant scope, secrets и защита входящих payload.
- Не объявлены созданными OpenAPI/AsyncAPI schemas или подключёнными внешние системы, если они фактически не реализованы.
- Сохранена связь с DDD, C4, Data Architecture и Security Architecture.

**Итог:** логическая архитектура интеграций Prototype P1 определена. Внутренние API, направленные контракты IC-01–19, доменные события, Integration Center, внешние P1-подключения, надёжность, безопасность и versioning описаны. Следующий этап 10 — сквозная консолидация и проверка логической архитектуры. Технологические продукты, конкретные схемы контрактов и фактические интеграции остаются предметом этапов 11, 14, 18–21 и технических испытаний.

## 13. Нормативные связи

- [Security Architecture P1](44-security-architecture-p1-baseline.md).
- [Application and Service Architecture P1](42-application-and-service-architecture-p1.md).
- [Data Architecture P1](43-data-architecture-p1-baseline.md).
- [Tactical DDD P1](02-domain-model/41-tactical-ddd-p1-baseline.md).
- [Integration Management — функциональная модель](../02-functional-requirements/functional-model/50-integration-management.md).
- [Reference Data Management](../02-functional-requirements/functional-model/49-reference-data-management.md).
- [Взаимодействия](05-interactions/01-interactions-draft.md).
- [BPM Platform](03-business-processes/03-bpm-platform.md).
- [Workload Identity](07-security-model/21-workload-identity-and-service-authentication.md).
- [Account/IAM transactional guarantees](07-security-model/23-account-iam-transactional-guarantees.md).
- [ADR-024 — Workload Identity](08-adr/024-workload-identity.md).

[К архитектуре](README.md) · [К взаимодействиям](05-interactions/README.md) · [К плану проекта](../project-management/02-project-plan/README.md)
