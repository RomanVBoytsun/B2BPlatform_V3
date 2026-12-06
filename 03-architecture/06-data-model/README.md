# Модель данных

Раздел определяет владение бизнес-фактами, логические источники истины и будущие ER-модели. Физическая схема БД, таблицы и индексы разрабатываются после закрепления доменных границ и контрактов.

## Итоговый baseline Prototype P1\n\n[Data Architecture P1 baseline](../43-data-architecture-p1-baseline.md) — каноническая сводная модель логических данных Central Owner DB, Owner Business DB, каждой Tenant DB и IAM DB; внешние хранилища документов/аудита, связи, ключи, ограничения целостности и правила миграций. Детальные механизмы изоляции, placement, fencing, credentials и восстановления ниже сохраняются как профильные нормативные документы.\n\n## Текущее состояние

- Логические области владения данными и источники истины описаны в [матрице CT-001–015](../02-domain-model/01-ddd-foundations/17-data-ownership-source-of-truth.md); взаимодействие CORE-04 с IAM и синхронизация статуса Account определены в [модели Account/IAM](../07-security-model/22-account-iam-lifecycle-and-synchronization.md).
- Сводное распределение данных между Control Plane, Owner Business и Tenant Business приведено в [модели владения данными](01-data-ownership-draft.md).
- Согласованная логическая архитектура изоляции БД, доступа служебных идентичностей и Tenant DB Resolver закреплена в [модели изоляции БД и маршрутизации к БД тенанта](02-database-isolation-and-tenant-resolution.md).
- Классы DB roles, матрица полномочий компонентов, ограничения grants и tenant-bound выдача credentials закреплены в [матрице служебных идентичностей и ролей PostgreSQL](03-service-identities-and-postgresql-roles.md).
- Полный жизненный цикл tenant-bound credentials — выдача, ротация, отзыв, завершение соединений, placement change и аудит — определён в [модели жизненного цикла tenant-bound credentials](04-tenant-bound-credential-lifecycle.md).
- Авторитетный Tenant Placement Registry и протокол переноса Tenant DB определены в [модели реестра размещения тенантов](05-tenant-placement-registry.md).
- Полная модель физического переноса Tenant DB, Offline Consistent Copy для Prototype, условного Online Copy + CDC, сверки данных и Recovery Gate закреплена в [модели переноса Tenant DB и восстановления](08-tenant-db-migration-and-recovery.md).
- Целевая модель PostgreSQL HA, отказовых доменов, quorum, backup/WAL/PITR и DR закреплена в [модели PostgreSQL HA и отказовых доменов](09-postgresql-ha-and-failure-domains.md).
- Логическая модель агрегата, внутренних API, конкурентного управления, CAS, Outbox и отказного поведения определена в [модели API и согласованности Tenant Placement](07-tenant-placement-api-and-consistency.md).
- Механизм DB-side fencing, эпохи LOGIN identities и fail-closed cutover определён в [модели Fencing и переключения Tenant DB](06-fencing-and-tenant-db-cutover.md); проверяемый сценарий stale writer включён в VT-36-J. Проект технической проверки WriteGuard подготовлен в [PoC-FENCE-01](../../08-development/02-proof-of-concept/poc-writeguard-fencing.md).
- Физическая ER-модель и спецификация таблиц ещё не подготовлены.
- Отдельные решения по владению Entitlement, Grant, Appointment, документами и двусторонними хозяйственными фактами остаются открытыми.

## Основные материалы

1. [Владение данными и источники истины](01-data-ownership-draft.md).
2. [Изоляция БД и маршрутизация к БД тенанта](02-database-isolation-and-tenant-resolution.md).
3. [Матрица служебных идентичностей и ролей PostgreSQL](03-service-identities-and-postgresql-roles.md).
4. [Жизненный цикл tenant-bound credentials](04-tenant-bound-credential-lifecycle.md).
5. [Tenant Placement Registry](05-tenant-placement-registry.md).
6. [Fencing и переключение Tenant DB](06-fencing-and-tenant-db-cutover.md).
7. [Tenant Placement API и конкурентная согласованность](07-tenant-placement-api-and-consistency.md).
8. [Перенос Tenant DB и восстановление](08-tenant-db-migration-and-recovery.md).
9. [PostgreSQL HA и отказовые домены](09-postgresql-ha-and-failure-domains.md).
10. [Матрица владельцев данных CT-001–015](../02-domain-model/01-ddd-foundations/17-data-ownership-source-of-truth.md).
11. [DDD Context Map](../02-domain-model/01-ddd-foundations/01-context-map-draft.md).
12. [ADR Owner Business](../08-adr/02-owner-business-storage.md).
13. [ADR-022 — Tenant Placement Registry](../08-adr/022-tenant-placement-registry.md).
14. [ADR-023 — DB-side Fencing](../08-adr/023-tenant-db-fencing.md).
15. [ADR-025 — PostgreSQL HA](../08-adr/025-postgresql-ha.md).
16. [ADR-026 — Tenant DB Migration](../08-adr/026-tenant-db-migration.md).

## Принципы

- Один авторитетный владелец каждого бизнес-факта.
- Разделение глобальной идентичности, локальных карточек и хозяйственных данных.
- Раздельные области Central Owner DB, Owner Business DB и Tenant DB.
- Запрет прямого доступа к чужой БД.
- Доступ Tenant Business к БД только через Tenant DB Resolver по доверенному серверному контексту; клиент не выбирает БД, endpoint или credentials.
- Runtime, migration, backup/restore, monitoring и DBA identities разделены; runtime identities не владеют объектами БД и не выдают права.
- Версионирование юридических фактов и сохранение истории исправлений.
- Независимость авторитетного аудита от телеметрии и поисковых копий.

[К архитектуре](../README.md)

**Исторический источник:** [Legacy Archive/Backup Lifecycle](legacy-archive-backup-lifecycle.md) сохранён для сверки дополнительных сценариев и требований. Каноническая архитектура данных P1 и C4-008 имеет приоритет.
