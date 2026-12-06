# Data Architecture — архитектура данных Prototype P1

**Статус:** Design Baseline — логическая модель данных P1 и физическая модель размещения определены; DDL/миграции и runtime-проверки не подтверждены.  
**Дата:** 2026-12-06.  
**Основание:** Strategic DDD P1, Tactical DDD P1, Architecture of Applications and Services P1, матрица владения данными, ADR Owner Business и ADR-022–026.  
**Назначение:** единый baseline данных P1: логические сущности, группы таблиц, связи, ограничения целостности и физические границы хранения. Документ не заменяет профильные спецификации CT и не объявляет фактическую реализацию проверенной.

## 1. Итоговое решение по хранению данных

### 1.1. Логические базы данных Prototype

| БД | Контур | Назначение | Авторитетный владелец |
|---|---|---|---|
| Central Owner DB | Control Plane | Глобальная идентичность, учётные записи, занятость, присоединение, тенанты, размещение, центральные основания доступа и настройки платформы | Platform Management API |
| Owner Business DB | Owner Business | Локальные контрагенты Владельца, ограниченная карточка CT-014 и общие хозяйственные функции P1 | Owner Business API |
| Tenant DB каждого Пользователя | Tenant Business | Локальные контрагенты, ограниченный CT-002 и общие хозяйственные функции конкретной организации | Tenant Business API в scope выбранного tenant |
| IAM DB | Shared Infrastructure | Технические credentials, аутентификационные сессии и внутреннее состояние IAM | IAM / Keycloak |
| Temporal Persistence DB | Shared Infrastructure | Только внутреннее состояние Temporal Server: workflow history, task queues, timers и visibility metadata; не бизнес-объекты и не источник аудита | Temporal Server |

Дополнительно используются отдельные логические хранилища:

- **Document Storage** — бинарные объекты, версии, контрольные суммы и архивные копии файлов с разделением Owner/Tenant scope.
- **Audit Storage** — авторитетные независимые аудиторские доказательства; поисковая копия не является источником истины.
- **Event Broker storage** — техническое состояние брокера сообщений, не бизнес-данные.

### 1.2. Физическое размещение Prototype

Согласованная модель Prototype — один физический PostgreSQL instance для отдельных логических БД Central Owner, Owner Business, IAM, Temporal Persistence и каждой Tenant DB.

Это не одна общая БД и не общая схема таблиц. Обязательны:
- отдельная database для каждого контура и каждого tenant;
- отдельные runtime credentials, роли и пулы подключений;
- отдельные миграционные контуры и владельцы объектов;
- отсутствие межконтурных grants по умолчанию;
- отдельные backup/restore процедуры и возможность восстановления одной Tenant DB;
- внешний архив резервных копий и WAL.

Один PostgreSQL instance остаётся общим физическим отказовым и административным доменом. Логическое разделение не объявляется физической отказоустойчивостью.

Production topology, количество кластеров, HA, репликация и sharding не выводятся автоматически из Prototype и определяются по NFR и результатам испытаний.

## 2. Правила логического моделирования

1. Каждая таблица и изменяемый факт имеют одного авторитетного владельца. Temporal Persistence DB — техническое хранилище workflow runtime, не бизнес-владелец фактов.
2. Агрегат из этапа 5 — граница бизнес-инварианта; он не обязательно равен одной таблице. Вложенные сущности могут храниться в нескольких таблицах одной БД.
3. Один агрегат не пересекает границу логической БД. Распределённые инварианты решаются процессом, версионированными контрактами, Outbox/Inbox и сверкой.
4. Внешние ссылки между БД — только устойчивые идентификаторы и версии. Между разными БД физические FK запрещены.
5. Внутри одной БД допустимы FK, UNIQUE, CHECK и транзакционные проверки, если они соответствуют границе владельца.
6. Локальные карточки контрагентов Owner и каждого Tenant — отдельные записи. Совпадение ИНН или organization_id не даёт основания для автоматического слияния.
7. Юридические факты и опубликованные версии не переписываются. Исправления оформляются новыми версиями, корректировками или отдельными case-записями.
8. Текущие состояния хранятся реляционно; Event Sourcing не используется как единственный источник состояния. Доменные события и аудит — дополнительные потоки фактов.
9. JSONB допускается для ограниченных параметров процессов, внешних payload и расширяемых атрибутов. Ключевые идентификаторы, статусы, сроки, суммы и инварианты не прячутся в непрозрачный JSON.
10. Удаление бизнес-записей не применяется как универсальный способ изменения состояния. Архивирование, прекращение, обезличивание и физическое удаление выполняются по предметной и юридической политике.

## 3. Логическая модель Central Owner DB

Central Owner DB принадлежит Control Plane. В ней не хранятся хозяйственные договоры Пользователей, Owner Business и их локальные карточки контрагентов.

| Логическая группа / таблица-кандидат | Ключевые данные | Владелец / назначение |
|---|---|---|
| organization | organization_id, юридические реквизиты, тип, статус | CORE-02: глобальная идентичность |
| organization_identifier | identifier_id, organization_id, issuer/source, namespace, type, value, validity | CORE-02: внешние идентификаторы и происхождение |
| organization_match_case | case_id, кандидаты, основание, решение, версия | CORE-02: сопоставление и разрешение конфликтов |
| person | person_id, минимальные персональные сведения, состояние | CORE-04: физическое лицо |
| account | account_id, person_id, iam_subject_ref, account_state, generation | CORE-04: платформенная учётная запись; без пароля |
| employment | employment_id, person_id, organization_id, employee_id, status, validity | CORE-03: трудовая принадлежность |
| position | position_id, organization_id, name, code, status | CORE-03: справочник должностей |
| employment_position_history | employment_id, position_id, valid_from, valid_until, reason | CORE-03: история назначений |
| role_definition | role_id, owner_scope, name, version, status | CORE-04: системные и организационные роли |
| permission_definition | permission_id, resource_type, action, scope_type | CORE-04: каталог разрешений |
| role_permission | role_id, permission_id, validity/version | CORE-04: состав роли |
| permission_assignment | assignment_id, subject_ref, role_id/permission_id, scope, validity, generation, status | CORE-04: назначение и отзыв |
| joining_contract | joining_contract_id, organization_id, contract_state, active_version_ref | BC-04: договор CT-001 |
| joining_contract_version | version_id, joining_contract_id, terms_ref, validity, signing_evidence_ref, source | BC-04: юридическая версия CT-001 |
| organization_contract_basis | organization_id, active_contract_id, basis_version, continuity_ref | BC-04: единственное действующее основание CT-001 |
| contract_correction_case | case_id, contract_id, reason, evidence_ref, status, decision_ref | BC-04: процесс корректировки |
| contract_reverification_case | case_id, organization_id, contract_ref, evidence_ref, status, result | BC-04: повторная проверка основания |
| tenant | tenant_id, organization_id, tenant_state, lifecycle_version | BC-05: жизненный цикл тенанта |
| tenant_lifecycle_operation | operation_id, tenant_id, operation_type, expected_version, status, idempotency_key | BC-05: сериализация операций |
| tenant_provisioning_step | operation_id, step_code, status, attempt, result_ref | BC-05: шаги Saga provisioning |
| tenant_decommissioning_case | case_id, tenant_id, retention_gate, legal_hold_ref, status, completion_evidence | BC-05: контролируемый вывод |
| db_target_catalog | db_target_id, environment, cluster_ref, database_ref, capability, state | Инфраструктурный каталог разрешённых целей |
| tenant_placement | tenant_id, db_target_id, placement_version, fencing_epoch, placement_state, operation_ref | BC-05: единственная текущая запись размещения |
| tenant_placement_history | tenant_id, placement_version, db_target_id, fencing_epoch, state, operation_ref, timestamps | BC-05: история размещения |
| employee_grant | grant_id, employment_id, subject_ref, entitlement_ref, authority_ref, resource/action/scope, validity, generation, status | BC-06A: индивидуальный доступ |
| guest_access_request | request_id, tenant_id, owner_ref, subject_ref, resource/action/scope, request_version, status | BC-06B: гостевой запрос и решение; не EmployeeGrant |
| power_of_attorney_record | poa_id, owner_scope, principal_ref, representative_ref, authority_scope, document_ref, validity, status, manual_review_ref | Ограниченный TD-P10 P1, не полный CORE-05 |
| feature_definition | feature_id, code, version, category, status | CORE-09: каталог функциональности |
| feature_dependency | feature_id, dependency_id, rule_version | CORE-09: зависимости и совместимость |
| tenant_feature_assignment | tenant_id, feature_id, assignment_version, status, basis_ref | CORE-09: включение функциональности |
| usage_period | scope, period, period_version, status | CORE-10: период учёта |
| usage_event_receipt | source_context, source_event_id, received_at, payload_hash | CORE-10: дедупликация фактов |
| usage_counter / usage_snapshot | metric_code, value, unit, observed_at, source_ref | CORE-10: измерения и ежедневные агрегаты |
| configuration_set / configuration_entry | scope, key, value/type, version, validity | CORE-11: настройки без секретов |

### 3.1. Обязательные уточнения Central Owner

- person_id, account_id, employment_id, organization_id и tenant_id — разные идентификаторы и не взаимозаменяемы.
- iam_subject_ref — внешняя техническая ссылка на IAM subject; IAM DB не является источником истины Person/Account/Employment.
- organization_contract_basis защищает инвариант единственного применимого основания CT-001. Нельзя полагаться только на проверку в приложении без транзакционного механизма Central Owner DB.
- tenant_placement хранит db_target_id, версии, эпоху и состояние. Credentials и connection strings в Registry не хранятся.
- guest_access_request хранит решение о согласии. Если требуется индивидуальный доступ, employee_grant создаётся DP-06 после самостоятельной проверки оснований.
- TD-P10 не создаёт автоматическое юридическое Authority Decision и не означает включение полного CORE-05.
- Коммерческая подписка, цены и начисления блока 51 в Central Owner DB не размещаются.

## 4. Логическая модель Owner Business DB

Owner Business DB — отдельный хозяйственный контур Владельца. В P1 она хранит ограниченную договорную карточку CT-014 и необходимые общие модули. Полный цикл DP-10–13 для CT-014, CT-015 и блок 51 исключены из P1.

| Логическая группа / таблица-кандидат | Ключевые данные | Владелец / назначение |
|---|---|---|
| contractor_card | contractor_card_id, owner_scope, organization_id nullable, реквизиты, status | DP-08: локальная карточка Владельца |
| contractor_contact | contact_id, contractor_card_id, данные контакта, validity | DP-08: контакты |
| contractor_bank_account | bank_account_id, contractor_card_id, реквизиты, validity | DP-08: банковские реквизиты при применимости |
| contract | contract_id, contract_type, parties, contract_state, active_version_ref | DP-09: локальная карточка CT-014 |
| contract_version | version_id, contract_id, terms, validity, evidence_ref, status | DP-09: неизменяемые редакции условий |
| contract_position | position_id, version_id, typed_position_code, unit, quantity/terms, tariff_ref | DP-09: типизированная позиция версии |
| contract_document_ref | reference_id, contract_id/version_id, document_id, role, source | DP-09: ссылка на документ |
| price_list / price_list_version | price_list_id, version_id, currency, tax_profile, validity, state | Блок 16: хозяйственные тарифы |
| price_item | price_item_id, price_list_version_id, item_code, unit, price, conditions | Блок 16: тарифная позиция |
| document / document_version | document_id, version_id, type, metadata, checksum_ref, status | Блок 17: карточка и версии |
| document_relation | source_document_id, target_document_id, relation_type | Блок 17: связи документов |
| document_number | numbering_scope, sequence_code, current_value, version | Блок 17: нумераторы |
| document_template / template_version | template_id, version, format, variables_schema, publication_state | Блок 17: шаблоны |
| approval_case / approval_step / approval_decision | case_id, target_ref/version, route_version, step, actor, decision | DP-24: согласование версии |
| signing_record | signing_id, document_ref, signer_ref, external_evidence_ref, signed_at, provenance | DP-23: внешний факт подписания |
| user_task / task_history | task_id, assignee_ref, target_ref, status, due_at, history | Блок 22: пользовательские поручения |
| process_definition / process_instance | definition_id/version, instance_id, status, context_ref, temporal_workflow_id, temporal_namespace, workflow_version | Блок 32: бизнес-определение и карточка процесса; техническая history хранится в Temporal Persistence DB |
| reference_dataset / reference_item | dataset_id, version, source_ref, code, value, validity | Блок 13: НСИ |
| calendar / calendar_version / calendar_day | calendar_id, version, date, work_status, timezone | Блок 23: календарь |
| conversation / conversation_message | conversation_id, message_id, participants, content_ref, status | Блок 25: чат |
| mail_connection / mail_sync_state | connection_id, provider_ref, sync_cursor, state | Блок 24: почта |
| notification_delivery | notification_id, recipient_ref, channel, status, attempts | Блок 26: доставка |
| integration_connection / integration_run | connection_id, adapter, mapping_version, run_id, status | Блок 29: интеграции |
| support_case | case_id, requester_ref, category, assignee_ref, status | Блок 34: обращения |
| knowledge_article / article_version | article_id, version, content_ref, publication_state | Блок 35: база знаний |
| data_quality_case | case_id, source_record_ref, finding, status, resolution_ref | Блок 36: проблема качества |
| outbox_message / inbox_message | message_id, aggregate_ref, event_type, schema_version, delivery_state | Техническая доставка событий |

Общие способности в Owner Business DB содержат только данные Owner scope. Они не являются общими таблицами для Пользователей.

## 5. Логическая модель Tenant DB

Для каждого tenant создаётся самостоятельная Tenant DB с одинаковым логическим шаблоном. В P1 она содержит ограниченный CT-002 и разрешённые общие функции.

| Логическая группа / таблица-кандидат | Ключевые данные | Владелец / назначение |
|---|---|---|
| contractor_card / contractor_contact / contractor_bank_account | Tenant-local реквизиты, контакты, статус, owner_scope | DP-08: локальный каталог данного тенанта |
| contract / contract_version / contract_position | Карточка CT-002, версии, стороны, позиции и условия | DP-09: ограниченный договорный сценарий |
| contract_document_ref | contract/version ref, document ref, role | DP-09: связь договора с документами |
| price_list / price_list_version / price_item | Тарифы, валюты, единицы и периоды | Блок 16, если требуется ограниченному P1-сценарию |
| document / document_version / document_relation | Карточки, версии и связи документов | Блок 17 |
| document_number / document_template / template_version | Нумераторы и печатные шаблоны | Блок 17 |
| approval_case / approval_step / approval_decision | Согласование документов/объектов | DP-24 |
| signing_record | Регистрация подтверждённых фактов внешнего подписания | DP-23 |
| user_task / task_history | Задачи сотрудников тенанта | Блок 22 |
| process_definition / process_instance | Определения и карточки экземпляров; temporal_workflow_id, namespace и workflow_version | Блок 32; техническая history хранится в Temporal Persistence DB |
| reference_dataset / reference_item | Локальные и импортируемые справочники | Блок 13 |
| calendar / calendar_version / calendar_day | Производственные календари | Блок 23 |
| conversation / conversation_message | Чаты и история сообщений | Блок 25 |
| mail_connection / mail_sync_state | Подключения корпоративной почты | Блок 24 |
| notification_delivery | Уведомления сотрудников | Блок 26 |
| integration_connection / integration_run | Внешние подключения и обмен | Блок 29 |
| support_case / knowledge_article / data_quality_case | Поддержка, база знаний, проблемы качества | Блоки 34–36 |
| outbox_message / inbox_message | Локальные исходящие/входящие сообщения | Техническая доставка событий |

Шаблон Tenant DB не означает автоматическое включение всех возможностей. Фактическая доступность определяется P1 scope, Feature Management, договорным основанием и правами. Неиспользуемые модули могут оставаться неразвёрнутыми.

## 6. Document Storage и Independent Audit Storage

### 6.1. Document Storage

- Бинарное содержимое не хранится как единственная копия в таблицах бизнес-БД.
- В БД владельца документа хранятся document_id, version_id, owner_scope/tenant_id, тип, статус, метаданные, checksum/hash reference, retention/legal hold и ссылка на объектное хранилище.
- Файл адресуется непрозрачным storage_object_id; клиент не задаёт bucket, путь или endpoint.
- Доступ выдаётся через контролируемый API после проверки Grant, scope, статуса и версии перед первым байтом.
- Версия подписанного документа и её checksum неизменяемы; замена создаёт новую версию.
- Owner и Tenant содержимое изолировано по namespace, credentials и policy; публичные постоянные ссылки запрещены.

### 6.2. Independent Audit Storage

- AuditEvidence — отдельный поток неизменяемых доказательств, не таблица обычного бизнес-аудита с правом UPDATE/DELETE у приложения.
- Доказательство содержит actor, action, target, scope, timestamp, correlation/causation, source version, result и provenance в минимально необходимом объёме.
- Авторитетная запись хранится в независимом WORM-профиле; OpenSearch и другие поисковые индексы — восстанавливаемые проекции.
- Сбой audit writer для критических операций обрабатывается по fail-closed или гарантированному durable protocol, установленному моделью безопасности; молчаливая потеря аудита запрещена.

### 6.3. Temporal Persistence DB

Temporal Server использует отдельную логическую PostgreSQL database для собственного runtime state. Она содержит workflow execution history, task queues, timers, retry metadata и visibility metadata.

Обязательные границы:
- Temporal Persistence DB не заменяет бизнес-таблицы process_definition/process_instance в Owner/Tenant DB.
- Бизнес-карточка ProcessInstance и определение процесса остаются в авторитетной БД Owner/Tenant контура; temporal_workflow_id и namespace — ссылки на runtime execution.
- Temporal Server — единственный runtime-владелец Temporal Persistence DB; приложение и Workflow Workers не получают прямой SQL доступ к ней.
- Temporal Persistence DB имеет отдельные credentials, DB roles, migration history и backup policy.
- Workflow history не должна содержать документы, секреты, полные ПДн или большие бизнес-payload. Передаются минимальные идентификаторы, tenant scope, correlation/causation и ссылки на бизнес-объекты.
- Клиент не получает прямого доступа к Temporal UI/API; чтение и управление процессом идут через авторизованный backend.
- Для Tenant isolation каждый workflow связан с owner_scope/tenant_id; все Activities повторно проверяют tenant scope через API владельца. Workflow ID не является доказательством доступа.
- Temporal Persistence DB может содержать технические записи нескольких tenant scopes; это не общая хозяйственная БД. Доступ операторов, поиск и retention должны учитывать межтенантную конфиденциальность.
- Аудиторские доказательства критических действий по-прежнему пишутся в Independent Audit Storage; Temporal history не является независимым аудитом.

## 7. Связи между логическими БД

Между разными БД физические внешние ключи запрещены. Связи оформляются ссылочными полями и проверяются через API/контракт владельца:

| Источник | Ссылка | Получатель / проверка |
|---|---|---|
| Central Owner DB | organization_id, person_id, account_id, employment_id | Авторитетные центральные идентификаторы |
| Central Owner DB | tenant_id, placement_version, db_target_id | Tenant Placement Registry и Tenant Lifecycle |
| Owner Business DB | organization_id, contractor_card_id, contract_id | Organization Registry по ссылке; локальные карточки и договоры остаются Owner-local |
| Tenant DB | organization_id, tenant_id, contractor_card_id, contract_id | Центральная идентичность/placement по API; хозяйственные факты остаются tenant-local |
| Owner/Tenant DB | document_id, version_id, storage_object_id | Document Storage по scope и ACL |
| Owner/Tenant DB | grant_id, entitlement_ref, authority_ref | Central Owner/Contract Management API по применимому контракту |
| Owner/Tenant DB | actor_ref, audit_correlation_ref | Independent Audit по отдельному контракту |
| Owner/Tenant DB | source_event_id, message_id, correlation_id | Outbox/Inbox и потребитель события |
| Owner/Tenant DB | process_instance_id, temporal_workflow_id, namespace | Temporal Server API; workflow history остаётся в Temporal Persistence DB |

Ссылка на центральный факт не означает его копирование или возможность изменения. Разрешённые проекции содержат минимальные данные и сохраняют source_id, source_version и время получения.

## 8. Типы данных, ключи и ограничения целостности

### 8.1. Базовые типы

| Категория | Логический тип | Правило |
|---|---|---|
| Идентификаторы | UUID | Внутренние ID устойчивы и не несут бизнес-смысл; алгоритм генерации уточняется при реализации |
| Денежные значения | NUMERIC(precision, scale) | Не использовать float/double; точность задаётся валютой и CT-профилем |
| Количество | NUMERIC(precision, scale) или целое | Точность и единица определяются типом договорной позиции |
| Даты юридического действия | DATE | Отдельно от времени регистрации |
| Временные метки | TIMESTAMPTZ | Нормализованное UTC-представление; timezone исходного правила сохраняется отдельно, если важен для расчёта |
| Статусы | Код/enum с версией справочника | Переходы валидируются доменным владельцем |
| Внешние идентификаторы | VARCHAR + issuer/namespace/type | Уникальность только в области источника и периода |
| Хеши | BYTEA или строковое кодирование алгоритма | Хранить алгоритм и версию; hash не является самостоятельным юридическим доказательством |
| Структурированные параметры | JSONB ограниченного назначения | Схема версионируется; не заменяет нормализованные ключевые факты |

### 8.2. Ключевые ограничения

1. organization_identifier: уникальность по issuer/source + namespace + identifier_type + normalized_value + применимому периоду/статусу; конфликты проходят отдельное разрешение.
2. organization_contract_basis: не более одного действующего основания CT-001 на organization_id в авторитетном scope.
3. tenant: неизменяемый tenant_id; связь с organization_id проверяется по CT-001 и Tenant Lifecycle.
4. tenant_placement: одна текущая запись на tenant_id; изменение через CAS по placement_version, fencing_epoch монотонно возрастает.
5. employee_grant: привязан к одному employment_id, resource/action/scope/period и generation; отзыв не удаляет историю.
6. guest_access_request не является Grant; отдельный Grant создаётся только DP-06.
7. contract_version неизменяема после юридического подтверждения; исправление создаёт новую редакцию или correction case.
8. contract_position принадлежит конкретной contract_version и типизирована по CT.
9. document_version неизменяема; доказательство подписания связывается с конкретной версией и checksum.
10. approval_decision привязано к конкретному target/version; изменение версии требует повторного согласования по политике.
11. usage_event_receipt дедуплицирует по source_context + source_event_id; корректировка метрики создаёт отдельную запись.
12. outbox_message имеет устойчивый message_id; Inbox уникален по consumer_id + message_id, бизнес-идемпотентность — по operation_id/business key.
13. Локальные карточки контрагентов уникальны и дедуплицируются только внутри owner_scope/tenant_id.
14. Нумератор уникален в пределах scope + document type + numbering series; выдача номера сериализуется транзакционно.
15. Критические уникальные и временные инварианты проверяются владельцем агрегата в транзакции; проверки UI/API до транзакции недостаточно.

### 8.3. Логические связи и кардинальности

Кардинальности ниже задают логическую модель. Внутренние связи одной БД реализуются FK после утверждения DDL; ссылки между БД остаются reference ID и проверяются контрактом.

| Родитель | Дочерняя сущность | Кардинальность | Ограничение |
|---|---|---|---|
| organization | organization_identifier | 1 : 0..N | Идентификатор принадлежит одной организации и одному source namespace |
| organization | employment | 1 : 0..N | Занятость всегда относится к одной организации |
| person | employment | 1 : 0..N | Employment связывает Person с Organization на период |
| person | account | 1 : 0..N | Account имеет одного владельца Person; допустимое число активных Account уточняется политикой CORE-04 |
| organization | position | 1 : 0..N | Должность принадлежит организации, не глобальному каталогу |
| employment | employment_position_history | 1 : 1..N | История назначений относится к одной занятости; интервалы не конфликтуют по правилам CORE-03 |
| role_definition | role_permission | 1 : 0..N | Состав роли версионируется |
| permission_definition | role_permission | 1 : 0..N | Связь Role–Permission реализует many-to-many через таблицу состава |
| joining_contract | joining_contract_version | 1 : 1..N | Версии принадлежат одному договору и не перезаписывают друг друга |
| organization | joining_contract | 1 : 0..N | История договоров сохраняется; одновременно применимое основание ограничено отдельным инвариантом |
| organization | organization_contract_basis | 1 : 0..1 current | Для organization_id не более одного текущего действующего основания |
| organization | tenant | 1 : 0..N historical | Исторические/decommissioned tenants сохраняются; одновременно активный tenant регулируется CT-001 |
| tenant | tenant_placement_history | 1 : 1..N | История версий размещения; ровно одна текущая запись |
| tenant | tenant_lifecycle_operation | 1 : 0..N | Конфликтующие операции сериализуются Operation Guard |
| tenant | tenant_feature_assignment | 1 : 0..N | Не более одной текущей версии назначения feature на заданный scope |
| employment | employee_grant | 1 : 0..N | Каждый Grant относится к одному employment_id и имеет собственный generation |
| guest_access_request | employee_grant | 0..1 : 0..1 reference | Guest Decision может быть основанием для отдельной проверки DP-06, но не создаёт Grant автоматически |
| contractor_card | contractor_contact | 1 : 0..N | Контакты локальны для карточки и контура |
| contract | contract_version | 1 : 1..N | Карточка имеет историю редакций |
| contract_version | contract_position | 1 : 0..N | Позиции принадлежат конкретной версии и типу CT |
| price_list | price_list_version | 1 : 1..N | Версии прайс-листа не перезаписывают историю |
| price_list_version | price_item | 1 : 0..N | Тарифные позиции принадлежат версии |
| document | document_version | 1 : 1..N | Версия бинарного содержимого и метаданных неизменяема |
| document | document_relation | 1 : 0..N | Связи типизированы; удаление документа не должно разрушать юридическую историю |
| approval_case | approval_step / approval_decision | 1 : 0..N | Решение привязано к версии целевого объекта |
| process_definition | process_instance | 1 : 0..N | Экземпляр фиксирует версию определения при запуске |
| conversation | conversation_message | 1 : 0..N | Сообщения принадлежат одному conversation scope |
| usage_period | usage_counter / usage_snapshot | 1 : 0..N | Измерения дедуплицируются по источнику и событию |

**Межконтурные ссылки:** Owner/Tenant Contract ссылается на organization_id и при необходимости на central grant/authority references; Tenant Business получает DB target только через Tenant Placement API; Document/Signing references связывают бизнес-версию с Document Storage; Audit references связывают действие с Independent Audit. Для этих связей физические FK через границу БД не создаются.

### 8.4. Физическая организация схем PostgreSQL

Для Prototype фиксируется физическая организация на уровне отдельных database. Внутри каждой database допускаются отдельные PostgreSQL schemas как namespace модулей (например, identity, organization, joining, tenant, access, platform для Central Owner; directory, contracts, documents, workflow, workspace, reference, integration для Owner/Tenant Business). Конкретные имена schemas утверждаются миграционным проектом.

Schema namespace — средство организации объектов, а не самостоятельная граница безопасности. В P1 права DB назначаются исполняемому приложению и его служебной identity согласно матрице PostgreSQL roles; фиктивное разделение ролей по модулю без независимой границы исполнения не вводится. DB_OWNER roles — NOLOGIN, runtime identities не владеют таблицами и не выполняют DDL.

## 9. Индексация и производительность — логические требования

Физические индексы создаются после DDL, планов запросов и нагрузочного профиля. Кандидаты индексации:

- PK агрегатов и FK внутри одной БД;
- organization_id, person_id, account_id, employment_id, tenant_id и owner_scope;
- contract_id, contract_type, contract_state и периоды действия;
- document_id/version_id, storage_object_id и статус публикации;
- grant_id, subject/employment/resource/scope/generation и validity;
- tenant_placement tenant_id, placement_version, state;
- operation_id, idempotency_key, message_id, consumer_id и delivery state;
- due_at/status/assignee для задач;
- period/metric_code/source identity для usage;
- created_at/updated_at и audit correlation в разрешённых проекциях.

Требования:
- уникальные ограничения соответствуют доказуемым бизнес-инвариантам;
- составные индексы строятся по реальным фильтрам и сортировкам;
- большие JSONB payload и бинарное содержимое не индексируются без необходимости;
- полнотекстовый поиск файлов не включён в P1;
- поисковые и аналитические проекции не становятся источником истины;
- p95/p99 и объёмные лимиты подтверждаются нагрузочными испытаниями.

## 10. Миграции, версии и резервирование

### 10.1. Миграции схемы

- Каждая логическая БД имеет независимую версию схемы и собственный migration history.
- DDL запускается только временной MIGRATOR identity; runtime APP_RW не имеет DDL и не владеет объектами.
- Миграция Tenant DB выполняется по шаблону и tenant_id/placement scope, с регистрацией версии схемы и результата.
- Изменение схемы поддерживает контролируемый rollout: expand → migrate/backfill → validate → contract, если применимо.
- Ошибка миграции не должна переводить tenant в Active или открывать новую эпоху записи.
- Миграции повторяемы или имеют безопасную проверку применённой версии; ручная правка БД без фиксации в migration history запрещена.

### 10.2. История и корректировки

- Для юридических фактов сохраняются исходная редакция, доказательства и цепочка корректировок.
- Для обычных изменяемых карточек хранится необходимая история; полное дублирование каждой таблицы в event log не требуется.
- Tenant Lifecycle, Placement, Grant, Contract, Document и Approval имеют явную версию/ревизию.
- created_at, updated_at, effective_from/effective_until, recorded_at и received_at не смешиваются, когда их семантика различается.
- Сроки хранения, legal hold, обезличивание и уничтожение определяются моделью безопасности и юридически проверенной политикой; этот документ не придумывает сроки.

### 10.3. Backup и восстановление

Для Prototype сохраняются требования действующей модели PostgreSQL:
- base backup и непрерывный WAL archive вне локального отказового домена;
- контроль целостности backup и WAL chain;
- отдельная процедура восстановления одной Tenant DB;
- восстановление в изолированную цель и сверка tenant_id, schema version, placement/fencing epoch;
- восстановление не возвращает старые credentials и не открывает запись до новой безопасной эпохи;
- успешный backup не равен успешному restore test.

Production HA/DR, quorum, failover, RPO/RTO и физические кластеры остаются в отдельной целевой модели и подтверждаются PoC/испытаниями.

## 11. Разделение P1 и отложенных данных

Не включаются в P1 как реализуемые бизнес-модели:
- полная модель CORE-05 Authority & Delegation; TD-P10 включён только как ограниченный реестр доверенностей;
- полный цикл CT-014: Service Fulfilment, SLA, Acceptance и Financial Settlement;
- CT-015 и DP-22 — сопровождение продуктов 1С;
- коммерческий блок 51: тарифные планы, подписки, коммерческие начисления и задолженность;
- полноценные отраслевые модели CT-003–013 и BC-13–20;
- полноценная эксплуатационная модель Production HA/DR и sharding.

Таблицы общих возможностей, не используемые в P1, не должны автоматически разворачиваться как активные функции. P1 использует только необходимый срез, указанный в функциональном составе прототипа.

## 12. Открытые технические решения, не блокирующие логический baseline

| Вопрос | Статус | Этап/основание |
|---|---|---|
| Точные SQL DDL, типы конкретных колонок, имена схем и таблиц | Не утверждены | Техническая спецификация/реализация; baseline задаёт логические группы и ограничения |
| Конкретный UUID generator и политика ключей | Не утверждены | Технологический стек и реализация |
| Индексы, partitioning и объёмы | Кандидаты перечислены | Нагрузочные профили и этап реализации |
| Точные precision/scale денежных и количественных значений | По типам CT | Договорные спецификации и этап 14 |
| Retention, legal hold, deletion и PII anonymization | Требуют юридической проверки | Этап 8 — безопасность |
| Физическая топология Production и HA | Не утверждена | Этапы 11–12 и PoC |
| API для Placement, Credential Issuer и event schemas | Логическая семантика есть | Этап 9 — интеграции |
| Фактические backup/restore, fencing, tenant isolation и конкурентность | Not Run до испытаний | PoC/VT и этапы 18–21 |

Открытые вопросы по авторитетным внешним источникам вагонов, титула, прав распоряжения и доступности относятся к отложенным отраслевым доменам и не создают пробела в P1.

## 13. Критерий готовности этапа 7

Этап 7 достаточен для передачи в этапы 8–10 и подготовки реализации P1, если:
- каждая логическая БД имеет однозначного владельца и назначение;
- все P1-агрегаты размещены в авторитетной БД или внешнем хранилище;
- межконтурные ссылки не требуют прямых FK или записи в чужую БД;
- определены ключевые сущности, связи, версии и ограничения целостности;
- сохранены Tenant DB Resolver, tenant-bound credentials и fencing;
- Owner Business отделён от Central Owner и Tenant Business;
- IAM, документы, аудит, телеметрия и бизнес-данные не смешаны;
- физическая модель Prototype отделена от целевой Production topology;
- технические гарантии не объявлены проверенными без фактических PoC/VT.

**Итог:** архитектура данных Prototype P1 определена на логическом уровне и на уровне физического размещения логических БД. Она достаточна как baseline для дальнейшей детализации безопасности, интеграций, DDL и реализации. Этап 7 не утверждает, что физическая схема уже создана или что испытания изоляции/восстановления пройдены.

## 14. Нормативные документы и связи

- [Владение данными и источники истины](06-data-model/01-data-ownership-draft.md).
- [Изоляция БД и Tenant DB Resolver](06-data-model/02-database-isolation-and-tenant-resolution.md).
- [Служебные идентичности и роли PostgreSQL](06-data-model/03-service-identities-and-postgresql-roles.md).
- [Жизненный цикл tenant-bound credentials](06-data-model/04-tenant-bound-credential-lifecycle.md).
- [Tenant Placement Registry](06-data-model/05-tenant-placement-registry.md).
- [Fencing и переключение Tenant DB](06-data-model/06-fencing-and-tenant-db-cutover.md).
- [Tenant Placement API и согласованность](06-data-model/07-tenant-placement-api-and-consistency.md).
- [Перенос Tenant DB и восстановление](06-data-model/08-tenant-db-migration-and-recovery.md).
- [PostgreSQL HA и отказовые домены](06-data-model/09-postgresql-ha-and-failure-domains.md).
- [Матрица источников истины CT-001–015](02-domain-model/01-ddd-foundations/17-data-ownership-source-of-truth.md).
- [ADR Owner Business](08-adr/02-owner-business-storage.md).
- [ADR-022 — Tenant Placement Registry](08-adr/022-tenant-placement-registry.md).
- [ADR-023 — DB-side Fencing](08-adr/023-tenant-db-fencing.md).
- [ADR-025 — PostgreSQL HA](08-adr/025-postgresql-ha.md).
- [ADR-026 — Tenant DB Migration](08-adr/026-tenant-db-migration.md).

[К архитектуре](README.md) · [К модели данных](06-data-model/README.md) · [К плану проекта](../project-management/02-project-plan/README.md)
