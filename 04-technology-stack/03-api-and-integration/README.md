# API и интеграции

## Выбранный стек P1

- YARP 2.3.0 — API Gateway.
- Caddy 2.11.x — внешний Edge reverse proxy.
- BFF — модуль ASP.NET Core 10.
- OpenAPI 3.1.x — синхронные HTTP API.
- AsyncAPI 3.x + JSON Schema 2020-12 — асинхронные сообщения.
- RabbitMQ 4.4.1 — транспорт событий и сообщений.
- Temporal 1.32.2 + .NET SDK 1.22.0 — долговременное исполнение BPM/Saga после PoC.

## Обязательные правила

- Gateway/BFF не имеют прямого доступа к прикладным БД.
- Доменные API самостоятельно проверяют полномочия и tenant scope.
- Внешние системы изолируются адаптерами; их формат не проникает в доменную модель.
- Контракты имеют версию, владельца и правила совместимости.
- Для сообщений заданы event_id, type, schema_version, source, occurred_at и correlation_id.
- Outbox/Inbox, retry, DLQ, dedup и reconciliation обязательны.
- RabbitMQ доставляет доменные сообщения; Temporal хранит долговременную историю исполнения процесса. Эти функции не дублируются.

## Проверки

YARP routing/security, Caddy TLS/headers, OpenAPI/AsyncAPI generation, RabbitMQ confirms/retry/DLQ и Temporal workflow restart/replay.

[Technology Stack P1](../10-p1-technology-baseline.md) · [Integration Architecture P1](../../03-architecture/45-integration-architecture-p1-baseline.md)
