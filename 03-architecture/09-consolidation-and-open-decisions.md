# Сквозная архитектурная консолидация B2BPlatform_V3

**Статус:** Stage 10 — Consolidation baseline Accepted/Completed; Architecture audit #1093 — Success.  
**Срез репозитория:** main, 2026-12-06.  
**Назначение:** единая точка согласованности P1-архитектуры, статусов, решений, открытых gates и технических доказательств. Документ сводит результаты этапов 1–9, не заменяет нормативные модели и не объявляет реализацию/PoC выполненными.

## 1. Правила чтения статусов

| Статус | Значение |
|---|---|
| Accepted — архитектурное решение | Логический принцип принят; техническая эффективность и runtime могут оставаться неподтверждёнными |
| Baseline | Каноническая сводная модель, применяемая следующими этапами |
| Candidate | Технология/вариант рассматривается, но не выбран окончательно |
| Passed | Конкретный проверочный сценарий выполнен с доказательством для указанной редакции |
| Not Run | Фактическое испытание не выполнялось |
| Pending | Запуск/проверка начаты, но завершение не подтверждено |
| Open | Требует отдельного решения, юридического подтверждения или технического доказательства |

Успешный Architecture audit подтверждает только проверки, выполняемые workflow: структуру документов, ссылки, целостность отдельных архитектурных артефактов и связанные проверки репозитория. Он не доказывает безопасность runtime, изоляцию БД, корректность IAM, HA/DR, доставку событий или успешность PoC.

## 2. Канонические источники P1

| Область | Канонический источник | Принятое решение / состояние |
|---|---|---|
| Функциональный состав P1 | [Функциональный состав прототипа](../02-functional-requirements/functional-model/54-prototype-functional-scope.md), [трассируемость](../02-functional-requirements/functional-model/56-functional-domain-traceability.md) | P1 scope и приоритеты задаются разделом 02; архитектура не расширяет функциональность самостоятельно |
| Strategic DDD | [40-strategic-ddd-p1-baseline.md](02-domain-model/01-ddd-foundations/40-strategic-ddd-p1-baseline.md) | BC-01–20 — логические границы; DP-22–27 классифицированы как специализация/общие способности/инфраструктура |
| Tactical DDD | [41-tactical-ddd-p1-baseline.md](02-domain-model/41-tactical-ddd-p1-baseline.md) | P1 агрегаты, TD-01–34, команды/события и TX-01–12; техническая реализация не подтверждена |
| Приложения и сервисы | [42-application-and-service-architecture-p1.md](42-application-and-service-architecture-p1.md) | Три модульных приложения: Platform Management API, Owner Business API, Tenant Business API; не создавать микросервис на каждый BC |
| Данные | [43-data-architecture-p1-baseline.md](43-data-architecture-p1-baseline.md) | Central Owner DB, Owner Business DB, отдельная Tenant DB на каждого Пользователя, IAM DB; Document/Audit Storage отдельно |
| Безопасность | [44-security-architecture-p1-baseline.md](44-security-architecture-p1-baseline.md) | IAM/Account, server-side authorization, tenant isolation, Grant/Entitlement, C0–C3/CE, Workload Identity, secrets, audit, STRIDE; юридический ПДн gate обязателен до реальных данных/пилота |
| Интеграции | [45-integration-architecture-p1-baseline.md](45-integration-architecture-p1-baseline.md) | IC-01–19, event envelope, P1 event catalog, Outbox/Inbox, retry/DLQ/reconciliation, P1/P2–P4 external scope |
| C4 L1/L2 | [workspace.dsl](01-c4/workspace.dsl), [C4 README](01-c4/README.md) | Логическая модель L1/L2 принята; C4 workflow #22 — Success, VT-34-R4 — Passed для source commit `2269119bd7a912a2b37050271af5fd4e37b21741` |
| Технологический стек | [Стек](../04-technology-stack/README.md), [матрица выбора](../04-technology-stack/09-selection-and-compatibility/01-stack-draft.md) | Базовый стек P1 описан; Keycloak 26.8.2 и OpenBao 2.7.3 выбраны как baseline; PKI bootstrap, HA manager, WORM product/license и storage deployment остаются gates |
| Развёртывание | [Модель развёртывания](../05-deployment/README.md) | Prototype/Production topology и сеть требуют отдельного этапа 12; один PostgreSQL instance в Prototype — общий физический отказовый домен |
| Технические контракты | [Техническое задание](../06-technical-specification/README.md) | OpenAPI 3.1, AsyncAPI и JSON Schema — выбранные форматы; конкретные схемы оформляются на этапе 14 |
| Тестирование и PoC | [Методика](../07-testing-methodology/README.md), [реестр VT](02-domain-model/01-ddd-foundations/24-ddd-verification-register.md), [реестр PoC](../08-development/02-proof-of-concept/README.md) | Design baseline не меняет статусы VT/PoC; Not Run сохраняется до выполнения с доказательством |

## 3. Результат сквозной проверки согласованности

### 3.1. Проверка границ ответственности

| Проверка | Результат |
|---|---|
| Домен → приложение | BC-01–06 размещены в Control Plane; BC-07/08 и общие хозяйственные способности реализуются раздельно в Owner/Tenant контурах по scope; отраслевые BC-13–20 не включены в P1 |
| Приложение → БД | Platform Management API → Central Owner DB; Owner Business API → Owner Business DB; Tenant Business API → выбранная Tenant DB; IAM → IAM DB |
| Владелец факта → интеграция | Потребитель получает API/event/reference, но не изменяет хранилище поставщика |
| Безопасность → операция | JWT не является бизнес-разрешением; целевой API проверяет Account, Employment, Tenant, Entitlement, Permission, Grant, Authority и SoD в применимом scope |
| События → транзакции | Outbox в локальной транзакции, Inbox/dedup у потребителя, at-least-once, version check и reconciliation; exactly-once между БД и брокером не заявляется |
| P1 → P2/P4 | Ограниченный CT-002/CT-014 scope отделён от полного DP-10–13, CT-015/DP-22, блока 51 и отраслевых интеграций |
| Технологии → архитектура | RabbitMQ 4.4.1, Keycloak 26.8.2, OpenBao 2.7.3 и Temporal 1.32.2/.NET SDK 1.22.0 выбраны как P1 baseline; интеграции gated PoC; MinIO AIStor/WORM license и HA tooling остаются gates |

### 3.2. Расхождения, выявленные и устранённые на этапе 10

1. **C4 / полномочия:** в описании Platform Management API был указан полный DP-02 Authority & Access, хотя P1 включает только ограниченный TD-P10; описание исправлено, полный CORE-05 оставлен Deferred.
2. **C4 / владение CORE-09 и CORE-10:** удалены прямые связи, ошибочно представлявшие коммерческие подписки в CORE-09 и передачу usage-метрик от Platform Management к Owner Business. Usage facts распространяются через события и владельцев; CORE-09 — управление включением функциональности, не коммерческая подписка.
3. **Технические требования §12:** историческая таблица, где только два контекста назывались Bounded Context, заменена принятой классификацией BC-01–20 и P1/P2 границами Strategic DDD.
4. **BPM / технологический стек:** ссылки на B2BPlatform_V2 исправлены на B2BPlatform_V3; на этапе 10 Temporal оставался кандидатом, на этапе 11 выбран Temporal Server 1.32.2 + .NET SDK 1.22.0 с обязательным PoC-BPM-01.
5. **C4 документация:** статусы L1/L2 приведены к принятому логическому baseline; исторические VT-34-R1–R3 больше не трактуются как доказательство визуальной проверки изменённой редакции DSL.
6. **Интеграции:** RabbitMQ согласован с разделом 04 как базовый выбор P1; sequence draft обозначен вспомогательным, а нормативный приоритет отдан Integration Architecture P1.
7. **Границы данных:** сохранено разделение Central Owner, Owner Business, Tenant и IAM DB; физические FK между БД и прямой межконтурный SQL запрещены.
8. **P1 юридический gate:** архитектурное закрытие этапа 8 не отменяет необходимость юридически подтверждённой матрицы ПДн до загрузки реальных ПДн и пилота.

### 3.3. Проверка доменной и функциональной полноты

- Все P1 функциональные области распределены по трём модульным приложениям или общим инфраструктурным способностям.
- UI, поиск, отчётность, BPM, задачи и интеграционные адаптеры не получают собственного авторитетного хозяйственного факта без отдельного доменного основания.
- Контрагентские карточки, договоры, документы и справочники Owner/Tenant остаются локальными.
- CORE-01 — административная проекция; CORE-09 — техническое подключение функциональности; CORE-10 — измерение использования; блок 51 — будущая коммерческая модель, не P1.
- Полный CORE-05, DP-10–13 для полного исполнения CT-014, CT-015/DP-22 и BC-13–20 остаются вне P1.
- Существующие профильные спецификации CT и security/data passports сохраняют нормативный приоритет в пределах своей предметной области.

## 4. Реестр архитектурных решений и технологического статуса

| Область | Решение | Статус |
|---|---|---|
| Архитектурные границы | Три модульных приложения и три хозяйственных контура | Accepted — logical |
| Данные | Отдельные логические БД; один PostgreSQL instance в Prototype | Accepted — logical; физический instance общий failure domain |
| IAM людей | Keycloak 26.8.2 | Selected P1 baseline; PoC-3 подтверждает Organizations/account/revoke configuration |
| Workload Identity | mTLS + краткоживущая identity workload + OAuth audience/scope | Accepted — profile; CA/agent/PoC-WI-01 Pending |
| Секреты | OpenBao 2.7.3 | Selected preferred P1 baseline; PoC-WI-01 подтверждает workload auth/PKI/dynamic credentials |
| Сообщения | RabbitMQ + Transactional Outbox/Inbox | Base stack P1; версия, HA и эксплуатация pending |
| BPM engine | Temporal 1.32.2 + .NET SDK 1.22.0 | Preferred P1 selection; PoC BPM обязателен до реализации |
| API contracts | OpenAPI 3.1 | Format selected; concrete schema pending stage 14 |
| Event contracts | AsyncAPI + JSON Schema | Format selected; concrete schema pending stage 14 |
| Document Storage | S3-compatible Object Storage | Класс выбран; продукт и lifecycle pending |
| Audit | WORM + поисковая проекция | Логическая модель принята; продукт и независимость администрирования требуют PoC |
| PostgreSQL HA | Primary/Standby/Quorum profile | Logical profile; Patroni/etcd/Consul candidates, PoC-HA-01 Not Run |
| Tenant fencing/migration | DB-side WriteGuard, epoch credentials, Offline Consistent Copy for Prototype | Accepted profile; PoC-FENCE-01/PoC-MOVE-01 Not Run |

Согласованные ADR-022–027 остаются источниками решений по Placement, Fencing, Workload Identity, PostgreSQL HA, Tenant DB migration и Account/IAM. Они не подтверждают выполнение PoC.

## 5. Открытые gates и дальнейшая последовательность

1. **C4 current DSL:** Structurizr validation/export и VT-34-R4 Passed для актуальной редакции; формальное согласование C4 владельцем проекта остаётся отдельным действием. Результат не подменяется Architecture audit.
2. **Этап 11 — технологический стек:** финальные версии, совместимость, лицензии и продуктовые решения; OpenBao/PKI bootstrap, Temporal BPM PoC, WORM/Object Storage license, PostgreSQL HA tooling.
3. **Этап 12 — развёртывание:** физические узлы, сети, отказовые домены, среды, CI/CD, backup/restore topology и runbooks.
4. **Этап 14 — ТЗ и контракты:** конкретные OpenAPI/AsyncAPI/JSON Schema, таблицы/DDL, интеграционные и бизнес-спецификации.
5. **Этап 15 — тестирование:** contract tests, negative authorization, concurrency, tenant isolation, recovery, security и acceptance tests.
6. **PoC/VT:** Account/IAM, workload identity, fencing, tenant migration, HA/DR, BFF, database isolation и restore; все Not Run остаются Not Run до протоколов.
7. **Юридический ПДн gate:** матрица целей, ролей оператора/обработчика, оснований, локализации, трансграничной передачи, retention, прав субъектов и уничтожения; до утверждения только синтетические/надлежащим образом обезличенные данные.
8. **Эксплуатационные ограничения:** p95/p99, RPS, RTO/RPO, доступность и SLO отзыва являются целями требований; их выполнение подтверждается нагрузочными/отказными испытаниями, не архитектурным описанием.

Открытые gates не отменяют принятую логическую архитектуру и не требуют повторного согласования этапов 1–9. Возврат к предыдущему решению возможен только при обнаружении конкретного противоречия с нормативным требованием или доказанным ограничением.

## 6. Критерий завершения этапа 10

Этап 10 считается завершённым, когда:
- нормативные источники P1 однозначно перечислены;
- обнаруженные междокументные противоречия устранены либо адресно зарегистрированы;
- DDD, приложения, данные, безопасность, интеграции и функциональные границы согласованы;
- C4 логически соответствует трём приложениям, владельцам фактов и P1 scope;
- технологические кандидаты отделены от принятых решений;
- юридические и технические gates явно сохранены;
- Architecture audit для финальной редакции прошёл успешно.

**Итог:** сквозная логическая архитектура Prototype P1 консолидирована. Она пригодна как единая проектная основа для перехода к выбору и фиксации технологического стека. Консолидация не объявляет runtime, DDL, безопасность, внешние интеграции или PoC реализованными.

[К архитектуре](README.md) · [К C4](01-c4/README.md) · [К плану проекта](../project-management/02-project-plan/README.md)

## 5.1. Консолидация DP-11 — SLA Management

**Статус:** логическая модель и межконтекстные границы DP-11 консолидированы документально; реализация, технические PoC и испытания не подтверждены.

- Единственный профильный паспорт: [DP-11 SLA Management](02-domain-model/contexts/sla-management/README.md); сводный паспорт DP-01–27 ссылается на него, не дублируя полную спецификацию.
- Владение: DP-09 — юридические SLA-условия и Calendar Revision; DP-10/профильные домены — исходные факты; DP-11 — профили, измерения, паузы/исключения, расчёты, нарушения и эскалации; DP-12 — решения о приёмке; DP-13 — финансовые последствия и документы; DP-26 — независимые аудиторские доказательства.
- Кандидаты агрегатов DP-11: SLA Profile и SLA Measurement. Breach/Escalation остаются производными состояниями до доказательства самостоятельных инвариантов.
- Каталог IC-02/03/08/09 связан с профильными SLA-01/02/03/04. SLA-05 — DP-11 → DP-26. IC-10 — отдельный обратный информационный поток DP-13 → DP-10, не меняющий исполнение.
- C4: DP-11 размещается по согласованной модели в раздельных Owner/Tenant экземплярах; для CT-014 DP-12 и DP-13 — логические модули Owner Business API с авторитетными данными в Owner Business DB. Отдельные контейнеры не добавляются. Канонический Structurizr DSL прошёл workflow #22; визуальная проверка текущего экспорта VT-34-R4 — Passed ([протокол](02-domain-model/01-ddd-foundations/40-vt-34-r4-c4-visual-consistency-result.md)).
- Технические статусы: VT-62–108 = Not Run; наборы D-10–D-14 и технические PoC не считаются выполненными. Workflow Architecture audit #789 = Success для commit `35cf60c`; workflow #787 = Cancelled для предыдущего commit.

**Открытые вопросы DP-11:** типоспецифичные метрики/события CT-002–015; юридическая политика перехода ContractVersion для открытого измерения; источники/доказательства и пределы рассогласования времени; tzdb/calendar horizon и ретроспективные исправления; полномочия и независимость пауз/исключений; эскалационные политики; конкретные API/event schemas, ER, PoC и выполнение VT-62–108. Эти вопросы не блокируют консолидацию логических границ, но блокируют техническую готовность.

## 5.2. Проработка DP-12 — Service Acceptance

**Статус:** логическая модель TX-06 и авторитетная граница хранения DP-12 для CT-014 уточнены; полная профильная детализация DP-12 для будущего полного цикла CT-014 остаётся Open и не входит в P1.

- Профильный комплект: [DP-12 passport](02-domain-model/contexts/service-acceptance/README.md), domain model, commands/events, context contracts, ownership/transactions, [TX-06 consistency boundary](02-domain-model/contexts/service-acceptance/transaction-boundary.md), [Authorization Commit Confirmation](02-domain-model/contexts/service-acceptance/authorization-commit-confirmation.md), state transitions и VT-109–187.
- Ключевой кандидат агрегата — Acceptance Case по устойчивому acceptance_basis_id и конкретной revision WorkResult. Решения неизменяемы; совокупный принятый объём не превышает доступный предъявленный объём.
- Владение: DP-09 — юридические условия; DP-10 — WorkResult/evidence; DP-11 — SLA Assessment; DP-12 — решение/объём приёмки; DP-13 — финансовые факты; DP-26 — независимый аудит.
- Контракты CT-014: IC-04/05/08 входят в DP-12; IC-06 передаёт только подтверждённый принятый объём DP-13. Успешная передача не равна счёту или оплате.
- C4-размещение DP-12 для CT-014 — модуль Owner Business API; авторитетная БД — Owner Business DB. Отдельный контейнер не добавляется.
- Все VT-109–187 — Not Run; API/event schemas, ER, SQL/изоляция, точные ключи scope/idempotency, юридические формы документов и полномочия/SoD открыты. Для защищённой записи применяется однооперационное подтверждение и локальная блокировка той же строки по Приложению G.1–G.4; CA-08 DP-06 подтверждает только собственный EmployeeGrant, DP-01/02 подтверждают свои основания, DP-09 для CT-014 проверяется локально в Owner Business DB. Distributed lease reservation не используется. PoC-ACCEPT-AUTH-CONFIRM-01 — Design Ready / Not Run.

**Следующие вопросы DP-12:** точная нормализация acceptance_scope_ref/scope_item_id и физические ключи ER; договорная measure basis (Quantity/Deliverable/Milestone/Period/Criteria), единицы/точность/округление; окончательная семантика revision_change_scope и полномочия/SoD принимающей стороны; конкретные юридические условия deemed acceptance, споров/апелляций и корректировок ранее принятого объёма; физическая реализация TX-06: SQL/ER, isolation level, compare-and-swap vs row lock, idempotency retention, authority revalidation на commit и PoC. Логическая граница TX-06 и принадлежность CT-014 к Owner Business DB определены; физическая гарантия не проверена; revoke-vs-commit применяется по Приложению G.1–G.4; физическая реализация и [PoC-ACCEPT-AUTH-CONFIRM-01](../08-development/02-proof-of-concept/poc-acceptance-authorization-lease.md) остаются Not Run/Design Ready.

## 6. Статус профильной детализации DP-12

Оставшиеся вопросы DP-12 относятся к будущему полному циклу CT-014, который не входит в P1. Они не отменяют согласованную логическую границу DP-12, размещение модуля в Owner Business API/Owner Business DB и не блокируют закрытие этапа 10 для Prototype P1. Физическая реализация TX-06, ER/DDL, API/event schemas, SoD и PoC должны быть закрыты при включении полного цикла в соответствующий scope и на этапах технического задания/испытаний.

**Статус этапа 10:** общий P1 consolidation baseline и C4 VT-34-R4 завершены; итоговое закрытие этапа 10 определяется Architecture audit финального комплекта документов, зафиксированным в дорожной карте.
