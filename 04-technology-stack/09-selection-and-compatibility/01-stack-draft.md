# Матрица выбора и совместимости технологического стека P1

**Статус:** Accepted — актуальный выбор задаётся [Technology Stack P1](../10-p1-technology-baseline.md) и ADR-028.  
Матрица фиксирует версионную совместимость, product gates и обязательные доказательства. Исторические значения без точной версии заменены актуальным baseline.

| Область | Выбранный baseline | Статус | Обязательная проверка |
|---|---|---|---|
| Frontend | React 19.3, TypeScript 6.0.x, Ant Design 6.7.x, Node 26 LTS | Selected | Build/test, browser compatibility, a11y |
| BPM designer | @xyflow/react 12.11.x | Selected for P1 | Compatibility with React 19; v13 major deferred |
| Backend | .NET 10.0.15 LTS, ASP.NET Core 10, C#14 | Selected | Patch cadence, runtime support |
| ORM/provider | EF Core 10.0.x, Npgsql 10.x | Selected subject to integration tests | Migrations, locking, JSONB, concurrency |
| Gateway / Edge | YARP 2.3.0 / Caddy 2.11.x | Selected | Forwarded headers, TLS, limits, routing |
| Database | PostgreSQL 18.7 | Selected | Tenant DB isolation, migrations, restore, driver compatibility |
| Messaging | RabbitMQ 4.4.1 | Selected | Publisher confirms, durability, retry, DLQ, monitoring |
| BPM runtime | Temporal 1.32.2 + .NET SDK 1.22.0 | Preferred P1; PoC gate | Restart/replay, determinism, persistence, tenant isolation |
| Human IAM | Keycloak 26.8.2 | Selected for P1; PoC-3 gate | Organizations, account lifecycle, revoke/session behavior |
| Secrets / PKI | OpenBao 2.7.3.3 | Preferred P1; PoC-WI-01 gate | PKI, workload auth, dynamic PostgreSQL credentials, revocation |
| Object Storage | S3-compatible; MinIO AIStor Enterprise preferred | Candidate / license gate | License, encryption at rest, versioning, lifecycle, object lock |
| Audit WORM | WORM Object Lock + OpenSearch projection | Architecture selected; product gate | Immutability, independent admin domain, retention, recovery |
| Monitoring / tracing | Zabbix 8.0 LTS, OpenTelemetry, Jaeger 2.23.x | Selected | Metrics, logs, traces, alerting, retention |
| Containers / CI | Docker Engine 29.x, Compose 5.x, GitHub Actions | Selected for Prototype | Immutable tags/digests, secret handling, rollback |
| PostgreSQL HA | Primary/standby + quorum + fencing | Architecture profile only | PoC-HA-01; Patroni/quorum/backup products not selected |
| Backup / WAL / PITR | Independent backup target + WAL archive | Requirement selected; product open | PoC-5/HA-01, PITR and tenant-level restore |
| Workload PKI bootstrap | mTLS + short-lived workload certificate | Architecture profile only | PoC-WI-01; CA/issuer trust bootstrap |
| OS | Ubuntu Server 24.04 LTS preferred for Prototype | Preferred target | Final image/kernel/network package set at stage 12 |

## Правила совместимости

1. Major versions компонентов одного runtime должны поддерживаться официальными матрицами поставщиков.
2. EF Core provider major must match EF Core major; не использовать provider другого major.
3. .NET runtime, SDK, ASP.NET Core и EF Core обновляются в пределах поддерживаемой .NET 10 LTS линии.
4. PostgreSQL 19 не входит в стартовый baseline; переход возможен после проверки расширений, Npgsql, migrations и backup/restore.
5. RabbitMQ 4.4 community support заканчивается 31.07.2027; review upgrade обязателен до этой даты.
6. TypeScript 7.1 RC, React Flow 13 и прочие pre-release версии не включать в базовую сборку.
7. MinIO OSS community edition не использовать: она заморожена и больше не сопровождается.
8. Production HA, WORM, Workload Identity и secrets lifecycle не считаются подтверждёнными до PoC.

## Критерии принятия

- Поддерживаемая версия и срок сопровождения.
- Совместимость с соседними компонентами и целевой ОС.
- Лицензия, стоимость и возможность коммерческого использования.
- Security updates, secrets, audit и upgrade path.
- Автоматизированное тестирование, воспроизводимая сборка и откат.
- Резервный сценарий и выход от выбранного продукта.

[К технологическому стеку](../README.md) · [Technology Stack P1](../10-p1-technology-baseline.md)
