# Архитектурные проверки PoC

Реализации PoC-1–8, конфигурации, автоматизированные проверки, замеры и отчёты. Условия проверок определяются требованиями и проектными решениями.

Определены 8 обязательных PoC и 95 сценариев. Реализации, стенды и результаты испытаний не подтверждены; статус сценариев — Not Run (Не выполнено).

[К разделу разработки](../README.md)

[Матрица PoC-1–8](poc-audit.md) — критерии, сценарии и их текущий статус проверки.

## Дополнительные PoC по безопасности, изоляции и переносу

- [PoC-WI-01 — Workload Identity и tenant-bound Secrets](poc-workload-identity.md) — bootstrap, mTLS, OAuth 2.0 audience/scope, tenant-bound секреты, ротация и отзыв. Дополнительный PoC; Design Ready / Not Run.
- [PoC-FENCE-01 — PostgreSQL WriteGuard и fencing](poc-writeguard-fencing.md) — DB-side guard, блокировки, гонки и stale writer. Дополнительный PoC; Design Ready / Not Run.
- [PoC-MOVE-01 — перенос Tenant DB между DB targets](poc-tenant-db-migration.md) — согласованная копия, restore, проверка целостности, cutover и восстановление. Дополнительный PoC; Design Ready / Not Run.

- [PoC-HA-01 — PostgreSQL HA и Disaster Recovery](poc-postgresql-ha.md) — quorum, split-brain prevention, primary fencing, backup/WAL/PITR, tenant restore и DR. Дополнительный PoC; Design Ready / Not Run.
- [PoC-ACCEPT-AUTH-CONFIRM-01 — однооперационное подтверждение полномочия для DP-12](poc-acceptance-authorization-lease.md) — применение Приложения G, 5-секундное окно, локальная блокировка той же строки и много-БД отзыв. Дополнительный PoC; Design Ready / Not Run.
- [PoC-BPM-01 — Temporal workflow runtime](poc-bpm-temporal.md) — durable execution, restart/replay, Activity idempotency, tenant isolation и persistence boundary. Дополнительный PoC; Design Ready / Not Run.
- [PoC-AUDIT-WORM-01 — WORM Object Storage](poc-audit-worm.md) — Object Lock, retention/legal hold, независимое администрирование, encryption at rest и восстановление. Дополнительный PoC; Design Ready / Not Run.

## Сценарии испытаний

- [PoC-1 и PoC-2](poc-scenarios-01-02.md).
- [PoC-3](poc-scenarios-03.md).
- [PoC-4 и PoC-5](poc-scenarios-04-05.md).
- [PoC-6–8](poc-scenarios-06-08.md).

Открытые архитектурные и технические вопросы CT-001 ведутся в [реестре открытых вопросов](../../project-management/05-open-questions/README.md) и профильных спецификациях.

## Дополнительные планы испытаний предыдущей редакции

[Legacy PoC test plans](legacy-reference/README.md) — подробные тестовые сценарии PoC-01…08, tenant routing, revocation SLO, backup/restore и шаблон отчёта. Это вспомогательный источник тестовых идей; нормативные критерии задаются разделами 02 и 07, а текущие PoC — архитектурой и разделом 08.
