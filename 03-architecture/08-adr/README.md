# Архитектурные решения (ADR)

Architecture Decision Records в Markdown. Архитектурные решения фиксируются отдельно от требований и архитектурных представлений.

Статус: ADR-022–027 и Owner Business OB-01–10 фиксируют согласованные логические архитектурные решения. ADR-001–021 сохраняют собственные статусы; продуктовые решения и технические доказательства не считаются принятыми автоматически.

[К разделу архитектуры](../README.md)

[Перечень ADR — Draft](01-adr-roadmap-draft.md)

[Owner Business — вариант Б, OB-01–10](02-owner-business-storage.md) — Accepted.

## Согласованные логические решения

- [ADR-022 — Tenant Placement Registry](022-tenant-placement-registry.md).
- [ADR-023 — DB-side Fencing и переключение Tenant DB](023-tenant-db-fencing.md).
- [ADR-024 — Workload Identity](024-workload-identity.md).
- [ADR-025 — PostgreSQL HA и отказовые домены](025-postgresql-ha.md).
- [ADR-026 — Tenant DB Placement Migration и восстановление](026-tenant-db-migration.md).
- [ADR-027 — Транзакционная синхронизация Account с IAM](027-account-iam-transactional-synchronization.md).\n- [ADR-028 — Технологический стек Prototype P1](028-technology-stack-p1.md).

[Сквозной реестр архитектурной консолидации](../09-consolidation-and-open-decisions.md) связывает эти решения с C4, DDD, технологическим стеком, моделью развёртывания и VT.
