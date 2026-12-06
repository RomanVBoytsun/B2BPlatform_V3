# Backend

## Выбранный стек P1

- C# 14, ASP.NET Core 10, .NET 10.0.15 LTS.
- Entity Framework Core 10.0.x.
- Npgsql EF Core provider 10.x.
- YARP 2.3.0 как API Gateway; BFF реализуется на ASP.NET Core 10.
- Temporal .NET SDK 1.22.0 для выбранного workflow runtime P1 после PoC.

## Архитектурные требования

- Presentation, Application, Domain, Infrastructure.
- Доменная модель не зависит от инфраструктурных библиотек.
- Сервер — окончательная точка проверки полномочий и доступа к данным.
- Control Plane, Owner Business и Tenant Business остаются раздельными.
- Межконтекстное взаимодействие — явные API/events, не прямое чтение чужих таблиц.
- Outbox в одной локальной транзакции с изменением агрегата; Inbox/dedup и идемпотентность у потребителя.

## Проверки

Npgsql/EF Core 10 совместимость с PostgreSQL 18.7, migrations, locking, JSONB, concurrency, transactions, OpenTelemetry и worker shutdown/restart.

[Technology Stack P1](../10-p1-technology-baseline.md) · [К технологическому стеку](../README.md)
