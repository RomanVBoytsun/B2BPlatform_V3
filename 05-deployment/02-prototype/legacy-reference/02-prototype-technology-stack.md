# Технологический стек прототипа

**Назначение:** зафиксировать технологии и конкретные версии, которые используются или предусмотрены для запуска Prototype. Документ конкретизирует общий [технологический стек B2BPlatform](../../05-technology-stack/README.md), но не меняет архитектурные решения C4.

## 1. Платформа VM и контейнеров

| Уровень | Технология | Версия / статус |
|---|---|---|
| Операционная система | Ubuntu Server LTS | 24.04 LTS — целевой профиль |
| Контейнерный runtime | Docker Engine | Установка из официального Docker APT repository; конкретная версия фиксируется при установке |
| Оркестрация Prototype | Docker Compose plugin | Установка из официального Docker APT repository; конкретная версия фиксируется при установке |
| Формат образов | OCI images | Образы и digest фиксируются при развёртывании |
| Файловое хранение Docker | Docker data-root | /srv/b2bplatform/docker на отдельном data SSD |

## 2. Инфраструктурные образы Compose

Версии ниже взяты из текущего deploy/prototype/.env.example и compose.yaml. Они являются настройками Prototype, а не самостоятельными архитектурными решениями C4.

| Компонент | Образ / версия в шаблоне | Назначение | Статус |
|---|---|---|---|
| Caddy | caddy:2.11.9-alpine | Edge reverse proxy, TLS, SPA и маршруты | Конфигурация подготовлена; фактический запуск не подтверждён |
| PostgreSQL | postgres:18.7-bookworm | Central Owner DB, Tenant DB, Keycloak DB, Zabbix DB | Compose/init script подготовлены; DB/role checks требуют VM |
| RabbitMQ | rabbitmq:4.4.1-management-alpine | Асинхронный транспорт для Relay/Worker | Базовый vhost/user шаблон; service users, queues и DLQ требуют отдельной настройки |
| Keycloak | quay.io/keycloak/keycloak:26.8.2 | IAM, OIDC и Token Exchange | Конфигурация подготовлена; PoC-3 NOT RUN |
| Jaeger | cr.jaegertracing.io/jaegertracing/jaeger:2.23.0 | Распределённая трассировка | Prototype all-in-one; временное in-memory хранение |
| OpenTelemetry Collector | otel/opentelemetry-collector:0.165.0 | Приём OTLP и экспорт traces в Jaeger | Конфигурация подготовлена; end-to-end telemetry NOT RUN |
| Zabbix Server | zabbix/zabbix-server-pgsql@sha256:<verified-digest> (TBD) | Мониторинг инфраструктуры | Опциональный профиль; запуск заблокирован до фактически проверенного immutable digest |
| Zabbix Web | zabbix/zabbix-web-nginx-pgsql@sha256:<verified-digest> (TBD) | UI мониторинга | Опциональный профиль; тег latest внутри minor-линейки следует заменить на проверенный immutable digest |
| OpenSearch | opensearchproject/opensearch:3.10.0 | Поисковая проекция аудита | Опциональный профиль; не первичное WORM-хранилище |

**Правило фиксации поставки:** перед запуском записывать полный image reference и resolved digest. Для mutable tags, включая Zabbix *-latest, требуется закрепить digest и не полагаться на неизменность тега.

## 3. Прикладной стек

| Слой | Технология | Применение в Prototype |
|---|---|---|
| Frontend | React + TypeScript | SPA, статические файлы раздаются через Caddy |
| API Gateway | YARP / ASP.NET Core | Отдельный API Gateway image |
| Backend | C# / ASP.NET Core | BFF, Control Plane API, Tenant Domain API |
| Identity | Keycloak, OIDC, Standard Token Exchange V2 | IAM и передача user identity; проверяется PoC-3 |
| Межсервисная аутентификация | mTLS + workload identity | BFF→CP, BFF→TD, TD→CP; реализация и PKI требуют проверки |
| Persistence | PostgreSQL, DB-per-tenant | Отдельная Central Owner DB и Tenant DB каждого tenant |
| Messaging | RabbitMQ, Outbox/Inbox | Для отдельных Central/Tenant Relay/Worker; сами Workers в базовом комплекте не реализованы |
| Audit | WORM primary + OpenSearch projection | WORM provider не выбран; OpenSearch не заменяет первичный audit store |
| Observability | OpenTelemetry, Jaeger, Zabbix | Трассировка, метрики и инфраструктурный мониторинг |

Точные версии .NET SDK/runtime, React, TypeScript, Node.js, npm/pnpm, YARP packages, EF Core и Npgsql должны фиксироваться по фактическим application repositories и OCI images. Не назначать версии по предположению.

## 4. Компоненты, для которых пока нет готовых образов

Текущий Compose application overlay содержит параметры для:
- api-gateway (YARP);
- bff;
- control-plane-api;
- tenant-domain-api;
- audit-projection.

Значения B2B_*_IMAGE в .env.example — placeholders. До появления реальных образов и configuration contracts эти компоненты не считаются развёрнутыми. Central Relay/Worker, Tenant Relay/Worker, Archive/Backup Processor и WORM backend также не следует считать готовыми только из-за наличия логических границ в C4.

## 5. Открытые технические параметры

- Точные версии Docker Engine и Compose plugin — фиксировать в evidence фактической VM.
- .NET SDK/runtime и версии frontend toolchain — фиксировать по репозиториям приложений.
- Keycloak realm/client/audience и TD→CP Token Exchange — PoC-3.
- PostgreSQL schema/roles, grants, tenant routing и pool limits — ADR-001, TR-01…24, Q-20.
- RabbitMQ topology, service permissions, retry/DLX и event contracts — AS-01…28.
- WORM provider и audit proof — ADR-007/018 и AS tests.
- External Backup & Archive Storage и backup/restore provider — ADR-008/012/018, PoC-5 и H.3.

## 6. Связанные документы

- [Глобальный технологический стек](../../05-technology-stack/README.md)
- [Конфигурация прототипа](01-prototype-configuration.md)
- [Архитектура контейнеров на VM](03-container-architecture.md)
- [Модель развёртывания](../README.md)
- [План установки](../../02-architecture/03-prototype-installation-plan.md)
- [Инфраструктурный комплект](../../../deploy/prototype/README.md)

[К разделу «Развертывания прототипа»](README.md).
