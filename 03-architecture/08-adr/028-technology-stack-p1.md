# ADR-028 — Технологический стек Prototype P1

**Статус:** Accepted — этап 11 закрыт; Architecture audit #1165 — Success. Отдельные продукты/эксплуатационные параметры имеют явные gates.  
**Дата:** 2026-12-06.

## Контекст

После закрытия этапа 10 требуется зафиксировать поддерживаемые версии технологий для старта реализации P1. Логические границы приложений, доменов, данных и интеграций уже приняты; технологический выбор не должен менять эти границы или автоматически означать Production readiness.

## Решение

1. Канонический стек и версии фиксируются в [Technology Stack P1](../../04-technology-stack/10-p1-technology-baseline.md).
2. Серверная платформа: .NET 10 LTS / ASP.NET Core 10 / EF Core 10 / Npgsql 10.x.
3. Frontend: React 19.3, TypeScript 6.0.x stable, Ant Design 6.7.x, Node.js 26 LTS, React Flow 12.11.x для P1.
4. PostgreSQL 18.7 — базовая СУБД Prototype; PostgreSQL 19 пересматривается после compatibility/upgrade review.
5. YARP 2.3.0 — API Gateway; Caddy 2.11.x — Edge reverse proxy.
6. RabbitMQ 4.4.1 — брокер доменных событий; Temporal Server 1.32.2 + .NET SDK 1.22.0 — предпочтительный self-hosted workflow runtime P1.
7. Keycloak 26.8.2 — human IAM; OpenBao 2.7.3 — предпочтительный secrets/PKI manager. Workload Identity и tenant-bound credentials остаются предметом PoC-WI-01; Keycloak не является корнем доверия workload.
8. Zabbix 8.0 LTS, OpenTelemetry и Jaeger 2.23.x — мониторинг/телеметрия/трассировка.
9. Docker Engine 29.x + Compose 5.x и GitHub Actions — базовый прототипный способ сборки/запуска/CI.
10. MinIO AIStor Enterprise — предпочтительный кандидат для S3 Object Storage/WORM; лицензия и PoC обязательны. MinIO OSS community edition не использовать, поскольку она больше не сопровождается.
11. PostgreSQL HA Manager/quorum, production backup/WAL/PITR, PKI/bootstrap, WORM product license и физическая топология не считаются выбранными/реализованными этим ADR.
12. Версии patch фиксируются lock-файлами и immutable image digests; floating latest запрещён.

## Последствия

- P1 получает воспроизводимую технологическую базу для разработки.
- Keycloak, OpenBao, Temporal, RabbitMQ и PostgreSQL проходят соответствующие integration/PoC tests до production adoption.
- Для MinIO AIStor Enterprise требуется подтверждение лицензии и условий использования; до этого Object Storage остаётся S3-compatible adapter с product gate.
- Технологический major upgrade выполняется только через compatibility branch, тесты, backup, migration plan и rollback.
- Выбор не отменяет юридический gate ПДн, PoC, NFR и проверку Production topology.

## Связанные документы

- [Technology Stack P1](../../04-technology-stack/10-p1-technology-baseline.md)
- [PoC-WI-01 — Workload Identity](../../08-development/02-proof-of-concept/poc-workload-identity.md)
- [PoC-BPM-01 — Temporal BPM runtime](../../08-development/02-proof-of-concept/poc-bpm-temporal.md)
- [PoC-AUDIT-WORM-01 — WORM Object Storage](../../08-development/02-proof-of-concept/poc-audit-worm.md)
- [PoC-3 — IAM/Authorization/BFF](../../08-development/02-proof-of-concept/poc-scenarios-03.md)
- [PoC-HA-01 — PostgreSQL HA/DR](../../08-development/02-proof-of-concept/poc-postgresql-ha.md)
- [Integration Architecture P1](../45-integration-architecture-p1-baseline.md)
- [BPM Platform](../03-business-processes/03-bpm-platform.md)
