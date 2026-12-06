# 04. Технологический стек

Технологический стек Prototype P1 выбран в [Technology Stack P1](10-p1-technology-baseline.md). Базовые версии закреплены по состоянию на 06.12.2026; patch и container digests фиксируются lock-файлами и deployment manifests. Кандидаты и gates не объявляются реализованными без PoC.

## Канонический baseline

[Technology Stack P1](10-p1-technology-baseline.md) — нормативный перечень версий, выбранных продуктов, границ ответственности, открытых product gates, правил обновления и совместимости.

| Область | Baseline P1 |
|---|---|
| Frontend | React 19.3, TypeScript 6.0.x, Ant Design 6.7.x, Node.js 26 LTS |
| BPM designer | React Flow 12.11.x |
| Backend | .NET 10 LTS, ASP.NET Core 10, EF Core 10, Npgsql 10.x |
| Gateway / Edge | YARP 2.3.0 / Caddy 2.11.x |
| Database | PostgreSQL 18.7 |
| Messaging / BPM | RabbitMQ 4.4.1 / Temporal 1.32.2 + .NET SDK 1.22.0 |
| Human IAM / Secrets | Keycloak 26.8.2 / OpenBao 2.7.3.3 |
| Observability | Zabbix 8.0 LTS, OpenTelemetry, Jaeger 2.23.x |
| Containers / CI | Docker Engine 29.x, Compose 5.x, GitHub Actions |
| Object/Audit storage | S3-compatible; MinIO AIStor Enterprise preferred candidate, license/PoC gate |

## Состав подразделов

1. [Frontend](01-frontend/README.md).
2. [Backend](02-backend/README.md).
3. [API и интеграции](03-api-and-integration/README.md).
4. [IAM и управление доступом](04-identity-and-access/README.md).
5. [Хранение данных](05-data-storage/README.md).
6. [Обмен сообщениями](06-messaging/README.md).
7. [Наблюдаемость](07-observability/README.md).
8. [Безопасность и аудит](08-security-and-audit/README.md).
9. [Выбор и совместимость](09-selection-and-compatibility/README.md).

## Правила окончательного выбора и эксплуатации

- Канонический статус продукта/версии задаётся только в Technology Stack P1 и ADR-028.
- По каждой технологии проверяются поддержка, лицензия, уязвимости, совместимость и стоимость владения.
- В CI запрещены плавающие версии и неподтверждённые container tags.
- Major upgrade требует compatibility tests, backup, migration plan и rollback.
- PoC/VT Not Run не превращается в Passed из-за фиксации технологии в baseline.
- Физическое размещение и конфигурации окружений описываются в [разделе 05 «Модель развёртывания»](../05-deployment/README.md).

[К оглавлению проекта](../README.md)
