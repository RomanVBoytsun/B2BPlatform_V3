# Сквозная архитектурная консолидация B2BPlatform_V3

**Статус:** In Progress (консолидация выполняется).  
**Срез репозитория:** main, 2026-12-06.  
**Назначение:** единый реестр согласованности архитектуры, решений, технологического стека, развёртывания и проверок. Документ не заменяет нормативные модели и не объявляет незавершённые проверки пройденными.

## 1. Правила чтения статусов

| Статус | Значение |
|---|---|
| Accepted — архитектурное решение | Логический принцип согласован; реализация и техническая эффективность могут оставаться неподтверждёнными |
| Draft | Рабочая модель, не утверждённая как окончательная |
| Candidate | Технология/вариант рассматривается, но не выбран |
| Passed | Выполнен конкретный проверочный сценарий с сохранённым доказательством для указанной версии |
| Not Run | Фактическое испытание не выполнялось |
| Pending | Запуск или проверка начаты, но завершение ещё не подтверждено |
| Open | Требует отдельного решения, доказательства или согласования |

Успешный GitHub Actions подтверждает только те проверки, которые действительно выполняет соответствующий workflow (например, структуру Markdown, ссылки, Structurizr validation или экспорт). Он не подтверждает безопасность БД, работу runtime-компонентов, HA или восстановление.

## 2. Сводная оценка архитектуры

| Область | Канонический источник | Текущее состояние | Оставшийся вопрос / ограничение |
|---|---|---|---|
| Архитектурные принципы и логические области | [Обзор архитектуры](01-architecture-overview.md) | Control Plane, Owner Business, Tenant Business и Shared Infrastructure разделены логически | Финальная сквозная сверка с требованиями и физической моделью продолжается |
| C4 L1/L2 | [workspace.dsl](01-c4/workspace.dsl), [C4 logical boundary review](02-domain-model/01-ddd-foundations/34-c4-logical-boundary-review.md) | L1/L2 приняты как логическая базовая модель Prototype P1; гипотеза A — три крупных модульных приложения. Канонический DSL уточнён под P1/P2 scope в commit `ddd9181072c7645a78ec8a4eaf642b287f974f46` | Новая DSL-редакция ожидает автоматической проверки после итогового commit; VT-34-R4 — Not Run; физическая топология, L3 и микросервисная декомпозиция не утверждаются |
| DDD и доменные границы | [DP/BC/RC audit](02-domain-model/01-ddd-foundations/33-domain-boundary-contract-audit.md), [C4 logical boundary review](02-domain-model/01-ddd-foundations/34-c4-logical-boundary-review.md), [DP-11 passport](02-domain-model/contexts/sla-management/README.md) | DP-01/02 — утверждённые BC; DP-03–10 и DP-12–13 — логические кандидаты/модули с отдельным владением; DP-11 консолидирован как логическая область и модуль-кандидат в раздельных OB/TB экземплярах. IC-02/03/08/09 сопоставлены с SLA-01/02/03/04; SLA-05 ведёт к DP-26; IC-10 — отдельный информационный обратный поток DP-13 → DP-10; DP-12 начал отдельную детализацию Acceptance Case, совокупного принятого объёма и контрактов IC-04/05/06/08 | Границы BC, формальные типы отношений и физические сервисы не утверждены; VT-62–108 и D-10–D-14 — Not Run; DP-12/13 требуют самостоятельной детализации; BT-01–09 и физические доказательства остаются открытыми |
| Модель данных и владение | [Модель данных](06-data-model/README.md) | Логические владельцы и области хранения определены | Физическая ER-модель, таблицы, индексы, DDL и миграции не подготовлены полностью |
| Tenant Placement | [Registry](06-data-model/05-tenant-placement-registry.md), [API и согласованность](06-data-model/07-tenant-placement-api-and-consistency.md) | Логический агрегат, API-поведение, версии, CAS, Outbox и роли определены | OpenAPI 3.1, физическая ER-модель, конкурентная реализация и нагрузочные пределы открыты |
| Tenant DB fencing | [Fencing и cutover](06-data-model/06-fencing-and-tenant-db-cutover.md) | Логический DB-side WriteGuard и epoch-specific LOGIN identities согласованы | PostgreSQL SQL/trigger coverage, уровни изоляции, HA и производительность не доказаны; PoC-FENCE-01 Not Run |
| Workload Identity | [Модель Workload Identity](07-security-model/21-workload-identity-and-service-authentication.md) | mTLS + краткоживущая identity экземпляра и OAuth 2.0 audience/scope приняты как профиль | CA/PKI, bootstrap agent, Keycloak/Vault интеграция и отзыв не проверены; PoC-WI-01 Not Run |
| Account / IAM lifecycle | [Модель Account/IAM](07-security-model/22-account-iam-lifecycle-and-synchronization.md), [транзакционный протокол](07-security-model/23-account-iam-transactional-guarantees.md) | CORE-04 владеет платформенным Account; IAM — credentials и сессиями; at-least-once, Outbox/Inbox, generation, сериализация и reconciliation определены; ADR-027 Accepted | Keycloak integration, отзыв сессий, SLO ≤5 минут, stale token rejection и failure recovery не проверены; PoC/implementation Not Run |
| Tenant DB migration / recovery | [Модель переноса и восстановления](06-data-model/08-tenant-db-migration-and-recovery.md) | Offline Consistent Copy принят для Prototype; Online Copy + CDC — условный будущий вариант | Инструменты, совместимость, сверка данных и восстановление не проверены; PoC-MOVE-01 Not Run |
| PostgreSQL HA / DR | [Модель HA и отказовых доменов](06-data-model/09-postgresql-ha-and-failure-domains.md) | Логическая модель Primary/Standby/Quorum, fencing, backup/WAL/PITR и DR определена | Физическая топология, HA manager, репликация, backup product и RTO/RPO для Production открыты; PoC-HA-01 Not Run |
| Технологический стек | [Матрица выбора](../04-technology-stack/09-selection-and-compatibility/01-stack-draft.md) | PostgreSQL и базовый Prototype stack определены; Keycloak/Vault и HA продукты остаются кандидатами | Версии, лицензии, интеграции, безопасность и эксплуатационная пригодность требуют проверки |
| Развёртывание | [Модель развёртывания](../05-deployment/README.md) | Prototype topology Draft; Production topology Draft; общий Prototype PostgreSQL — общий отказовый домен | Физическая Production топология, сеть, failure domains, IaC и runbooks не завершены |
| API и технические спецификации | [Техническое задание](../06-technical-specification/README.md) | OpenAPI 3.1, AsyncAPI и JSON Schema выбраны как форматы | Конкретные API/event schemas, ER и data contracts ещё предстоит разработать |
| Тестирование | [Методика](../07-testing-methodology/README.md), [реестр VT](02-domain-model/01-ddd-foundations/24-ddd-verification-register.md) | VT-33 Passed для актуального DSL; VT-34 Passed для предыдущей редакции; VT-34-R1 Passed для актуальной редакции; VT-35/36 Not Run | VT-35/36 и прочие испытания — после соответствующих Execution Gates |
| PoC | [Реестр PoC](../08-development/02-proof-of-concept/README.md) | 8 исходных обязательных PoC / 95 сценариев сохранены; добавлены дополнительные PoC-WI-01, PoC-FENCE-01, PoC-MOVE-01, PoC-HA-01 | Все дополнительные PoC имеют Design Ready / Not Run; исходные PoC также не объявляются пройденными без протоколов |

## 3. C4 и доказательства

### 3.1 Актуальная версия DSL

- Каноническая система в Structurizr DSL именуется B2BPlatform_V3.
- C4 workflow #13 для commit `201275ffbd1580ce46c6a596e64ed970d266aed4` завершился Success.
- Артефакт: [c4-diagrams, workflow #13](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47629858867/artifacts/15979098777).
- Успех подтверждает Structurizr validation и генерацию SVG/PNG; ручная визуальная приёмка выполнена отдельно.
- VT-33 Passed для актуального DSL. VT-34 Passed относится к commit `0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00`.
- VT-34-R1 Passed: L1, полный L2 и три сфокусированных L2 views визуально проверены по PNG из артефакта workflow #13. Протокол: [VT-34-R1](02-domain-model/01-ddd-foundations/37-vt-34-r1-c4-visual-consistency-result.md). После уточнения подписей IAM и Platform Management в DSL требуется повторный validation/export и VT-34-R2; новый source commit: `b28d383ed3efb18f6dd3886cc63abb5082e24af0`.
- Полный L2 отмечен как плотное обзорное представление; специализированные views используются для детального чтения. Критических наложений, скрывающих контейнеры или смысл ключевых связей, не выявлено.
- C4 L1/L2 приняты как логическая базовая модель P1; VT-34-R4 для текущей редакции DSL остаётся Not Run. Это не утверждает физическую топологию или Production deployment.

### 3.2 DDD и исполняемые границы

- Сохраняется базовая гипотеза A: Platform Management API, Owner Business API и Tenant Business API как крупные модульные приложения.
- Не вводить отдельный физический сервис только на основании наличия DP/BC паспорта.
- Только Identity & Employment и Authority & Access остаются утверждёнными BC; остальные границы — логические кандидаты/модули. BC-06B обозначает Cross-Tenant Access, BC-07 — Contractor Directory.
- DP-22 остаётся специализацией Owner Business Service Fulfilment; DP-27 не превращается автоматически в единый BC.
- BT-01–09 остаются Open до полного набора относящихся доказательств.

## 4. Реестр архитектурных решений

Согласованные логические решения зарегистрированы в ADR:

| ADR | Решение | Статус |
|---|---|---|
| [ADR-022](08-adr/022-tenant-placement-registry.md) | Tenant Placement Registry и управление размещением | Accepted — логическая модель |
| [ADR-023](08-adr/023-tenant-db-fencing.md) | DB-side Fencing и переключение Tenant DB | Accepted — механизм; PoC Pending |
| [ADR-024](08-adr/024-workload-identity.md) | Workload Identity и аутентификация сервисов | Accepted — профиль; PoC Pending |
| [ADR-025](08-adr/025-postgresql-ha.md) | PostgreSQL HA и отказовые домены | Accepted — логическая модель; топология Pending |
| [ADR-026](08-adr/026-tenant-db-migration.md) | Tenant DB Placement Migration и восстановление | Accepted — Prototype profile; PoC Pending |
| [ADR-027](08-adr/027-account-iam-transactional-synchronization.md) | Транзакционная синхронизация Account с IAM | Accepted — логический протокол; PoC Pending |

Эти ADR уточняют связанные темы ADR-001, 002, 004, 005, 008, 012, 014, 017 и 021, но не закрывают их автоматически. Остальные ADR сохраняют статусы из [реестра ADR](08-adr/01-adr-roadmap-draft.md).

## 5. Обязательные открытые решения и доказательства

1. Проверить GitHub Actions Architecture audit для актуального DSL commit `ddd9181072c7645a78ec8a4eaf642b287f974f46`; VT-34-R4 визуальная повторная проверка остаётся Not Run и выполняется отдельно от принятия логической основы P1.
2. Завершение DDD blocker resolution: BT-01–09, уточнение агрегатов Root Authority/МЧД/IAD, Appointment ownership, Grant/GuestAccessRequest/ContractorCard/ContractVersion/Position/WorkItem/WorkResult, контрактов DP-02/DP-06/DP-07/DP-08/DP-09/DP-10 и CC/TL-CC/CA/XTA/CD/CM/SF для DP-03–10, юридических источников Organization Registry/CT-001, Operation Guard/Decommissioning, SLO отзыва, локальной дедупликации и полной трассировки требований/контрактов.
3. Физическая ER-модель Central Owner DB, Owner Business DB, IAM DB и Tenant DB; физические ограничения и миграции.
4. OpenAPI 3.1 / AsyncAPI / JSON Schema для внутренних и внешних контрактов, включая Tenant Placement API.
5. Выбор PKI/CA и Workload Identity Authority, проверка связки Keycloak/Vault и PoC-WI-01.
6. PoC Account/IAM: provision, binding, дублированная доставка, неопределённый IAM outcome, block/reactivate race, stale token rejection, SLO отзыва ≤5 минут и восстановление IAM.
7. PoC-FENCE-01: DB-side WriteGuard, блокировки, stale writer и полное покрытие writable объектов.
8. PoC-MOVE-01: перенос Tenant DB, backup/restore, validation, source retention и восстановление.
9. PoC-HA-01: quorum, split-brain prevention, primary fencing, WAL/PITR, DR и failback.
10. Утверждение NFR для доступности, нагрузки, latency, RTO/RPO и допустимого окна placement cutover; не подменять ими исходные критерии PoC-5.
11. Выбор Production failure domains, PostgreSQL HA manager, backup/WAL tooling, объектного хранилища, WORM и KMS.
12. Завершение сетевой модели: CIDR, порты, ingress/egress, replication, quorum, backup и management network.
13. Разработка IaC, runbooks, мониторинга, alerting, restore drills и процедур независимого аудита.
14. Согласование оставшихся ADR-001–021 по их приоритетам и устранение дублирования/пробелов в решениях.

## 5.1. Консолидация DP-11 — SLA Management

**Статус:** логическая модель и межконтекстные границы DP-11 консолидированы документально; реализация, технические PoC и испытания не подтверждены.

- Единственный профильный паспорт: [DP-11 SLA Management](02-domain-model/contexts/sla-management/README.md); сводный паспорт DP-01–27 ссылается на него, не дублируя полную спецификацию.
- Владение: DP-09 — юридические SLA-условия и Calendar Revision; DP-10/профильные домены — исходные факты; DP-11 — профили, измерения, паузы/исключения, расчёты, нарушения и эскалации; DP-12 — решения о приёмке; DP-13 — финансовые последствия и документы; DP-26 — независимые аудиторские доказательства.
- Кандидаты агрегатов DP-11: SLA Profile и SLA Measurement. Breach/Escalation остаются производными состояниями до доказательства самостоятельных инвариантов.
- Каталог IC-02/03/08/09 связан с профильными SLA-01/02/03/04. SLA-05 — DP-11 → DP-26. IC-10 — отдельный обратный информационный поток DP-13 → DP-10, не меняющий исполнение.
- C4: DP-11 размещается по согласованной модели в раздельных Owner/Tenant экземплярах; для CT-014 DP-12 и DP-13 — логические модули Owner Business API с авторитетными данными в Owner Business DB. Отдельные контейнеры не добавляются. Канонический Structurizr DSL успешно прошёл workflow #17; визуальная проверка текущего экспорта VT-34-R4 остаётся Open.
- Технические статусы: VT-62–108 = Not Run; наборы D-10–D-14 и технические PoC не считаются выполненными. Workflow Architecture audit #789 = Success для commit `35cf60c`; workflow #787 = Cancelled для предыдущего commit.

**Открытые вопросы DP-11:** типоспецифичные метрики/события CT-002–015; юридическая политика перехода ContractVersion для открытого измерения; источники/доказательства и пределы рассогласования времени; tzdb/calendar horizon и ретроспективные исправления; полномочия и независимость пауз/исключений; эскалационные политики; конкретные API/event schemas, ER, PoC и выполнение VT-62–108. Эти вопросы не блокируют консолидацию логических границ, но блокируют техническую готовность.

## 5.2. Проработка DP-12 — Service Acceptance

**Статус:** логическая модель TX-06 и авторитетная граница хранения DP-12 для CT-014 уточнены; архитектурная консолидация DP-12 не завершена.

- Профильный комплект: [DP-12 passport](02-domain-model/contexts/service-acceptance/README.md), domain model, commands/events, context contracts, ownership/transactions, [TX-06 consistency boundary](02-domain-model/contexts/service-acceptance/transaction-boundary.md), [Authorization Commit Confirmation](02-domain-model/contexts/service-acceptance/authorization-commit-confirmation.md), state transitions и VT-109–187.
- Ключевой кандидат агрегата — Acceptance Case по устойчивому acceptance_basis_id и конкретной revision WorkResult. Решения неизменяемы; совокупный принятый объём не превышает доступный предъявленный объём.
- Владение: DP-09 — юридические условия; DP-10 — WorkResult/evidence; DP-11 — SLA Assessment; DP-12 — решение/объём приёмки; DP-13 — финансовые факты; DP-26 — независимый аудит.
- Контракты CT-014: IC-04/05/08 входят в DP-12; IC-06 передаёт только подтверждённый принятый объём DP-13. Успешная передача не равна счёту или оплате.
- C4-размещение DP-12 для CT-014 — модуль Owner Business API; авторитетная БД — Owner Business DB. Отдельный контейнер не добавляется.
- Все VT-109–187 — Not Run; API/event schemas, ER, SQL/изоляция, точные ключи scope/idempotency, юридические формы документов и полномочия/SoD открыты. Для защищённой записи применяется однооперационное подтверждение и локальная блокировка той же строки по Приложению G.1–G.4; CA-08 DP-06 подтверждает только собственный EmployeeGrant, DP-01/02 подтверждают свои основания, DP-09 для CT-014 проверяется локально в Owner Business DB. Distributed lease reservation не используется. PoC-ACCEPT-AUTH-CONFIRM-01 — Design Ready / Not Run.

**Следующие вопросы DP-12:** точная нормализация acceptance_scope_ref/scope_item_id и физические ключи ER; договорная measure basis (Quantity/Deliverable/Milestone/Period/Criteria), единицы/точность/округление; окончательная семантика revision_change_scope и полномочия/SoD принимающей стороны; конкретные юридические условия deemed acceptance, споров/апелляций и корректировок ранее принятого объёма; физическая реализация TX-06: SQL/ER, isolation level, compare-and-swap vs row lock, idempotency retention, authority revalidation на commit и PoC. Логическая граница TX-06 и принадлежность CT-014 к Owner Business DB определены; физическая гарантия не проверена; revoke-vs-commit применяется по Приложению G.1–G.4; физическая реализация и [PoC-ACCEPT-AUTH-CONFIRM-01](../08-development/02-proof-of-concept/poc-acceptance-authorization-lease.md) остаются Not Run/Design Ready.

## 6. Критерий завершения архитектурной консолидации

Подэтап 6 может быть закрыт только после:
- устранения выявленных противоречий и ошибок ссылок;
- актуализации единственных источников истины и реестра ADR;
- завершения проверки C4/DDD и трассировки критических архитектурных требований;
- подтверждения, что каждое открытое техническое решение явно зарегистрировано с владельцем/следующим действием;
- проверки GitHub Actions для итогового commit;
- явного отделения принятых архитектурных моделей от непроверенной реализации и PoC.

**Текущий вывод:** логическая архитектурная основа по рассматриваемому потоку сформирована, но сквозная консолидация не завершена. Нельзя объявлять всю архитектуру B2BPlatform_V3 завершённой или Production-ready.
