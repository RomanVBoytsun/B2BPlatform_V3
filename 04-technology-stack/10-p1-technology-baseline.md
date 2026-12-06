# Technology Stack P1 — технологический baseline Prototype

**Статус:** Accepted — этап 11 завершён; базовый стек Prototype P1 выбран. Architecture audit #1165 — Success. Отдельные инфраструктурные продукты и эксплуатационные параметры оставлены кандидатами с явными gates.  
**Дата фиксации:** 2026-12-06.  
**Основание:** этапы 1–10, архитектура приложений/данных/безопасности/интеграций, NFR и официальные release/support policies производителей.  
**Назначение:** единый нормативный выбор технологий для реализации P1. Версии указаны как baseline на дату документа; patch-версии закрепляются lock-файлами и immutable container image digests на этапе 16/18. Запрещено использовать плавающие теги latest/stable в воспроизводимых окружениях.

## 1. Принципы выбора

1. Для серверной платформы выбирается LTS, если это не противоречит обязательной функции.
2. Стабильная поддерживаемая версия предпочтительнее свежего major, только что выпущенного и ещё не проверенного экосистемой.
3. Все runtime и infrastructure images фиксируются точной версией/digest; security patches обновляются регулярно.
4. Базовый стек Prototype не означает Production HA/DR, масштабирование или безопасность, подтверждённые без PoC.
5. Технология не изменяет доменные границы, владение фактами, транзакции и P1 scope.
6. Для компонентов-кандидатов задаются adapter/interface boundaries, чтобы не создавать необратимую привязку.
7. Устаревшие или неподдерживаемые community editions не используются в защищаемых средах.

## 2. Выбранный стек Prototype P1

| Слой | Выбор / baseline | Статус | Обоснование и ограничения |
|---|---|---|---|
| Frontend runtime | React 19.3 | Selected | Поддерживаемая актуальная ветка React |
| Язык frontend | TypeScript 6.0.x stable | Selected | Стабильный релиз; TypeScript 7.1 RC не использовать в базовом P1 |
| UI library | Ant Design 6.7.x | Selected | Основная компонентная библиотека; v5 не использовать для нового P1-кода |
| BPM visual designer | @xyflow/react 12.11.x | Selected for P1 | React Flow 13 вышел 16.11.2026 и является major с breaking changes; переход на 13 — только после отдельной проверки |
| JS runtime/tooling | Node.js 26 LTS; pnpm 10.x; Vite 7.x | Selected | LTS runtime и воспроизводимая сборка; точные patch закрепить в toolchain/lock |
| Backend | C# 14, ASP.NET Core 10, .NET 10.0.15 LTS | Selected | .NET 10 — LTS до 14.11.2028; .NET 11 — STS, не выбран для базового прототипа |
| ORM | Entity Framework Core 10.0.x | Selected | Совместимая major-линия с .NET 10 |
| PostgreSQL provider | Npgsql EF Core provider 10.x | Selected subject to integration tests | Major provider должен соответствовать EF Core 10; проверить migration/locking/JSONB behavior |
| API Gateway | YARP 2.3.0 | Selected | Поддерживает .NET 8+; использовать как gateway, не как бизнес-PDP |
| BFF | ASP.NET Core 10 module | Selected | Реализуется в backend; отдельный продукт/микросервис не требуется |
| Edge reverse proxy | Caddy 2.11.x (baseline 2.11.7) | Selected for Prototype | TLS termination и reverse proxy; конфигурация/обновление проверяются на этапе 12 |
| RDBMS | PostgreSQL 18.7 | Selected | Поддерживаемая зрелая ветка; PostgreSQL 19.0 вышел 19.11.2026, но слишком свеж для стартового P1 baseline; пересмотр после PoC/upgrade review |
| Messaging | RabbitMQ 4.4.1 | Selected | Брокер доменных событий и сообщений; AMQP 0-9-1, durable queues, publisher confirms, consumer acknowledgements, Outbox/Inbox |
| BPM runtime | Temporal Server 1.32.2 + Temporal .NET SDK 1.22.0 | Preferred P1 selection; PoC-BPM-01 gate | Durable workflow runtime для блока 32; self-hosted, не Temporal Cloud; отдельная Temporal Persistence DB на PostgreSQL 18.7. PoC обязателен до реализации |
| Human IAM | Keycloak 26.8.2 | Selected for P1; PoC-3 gate | OIDC/OAuth 2.0, пользователи и сессии; Organizations, account binding и revoke semantics подтверждаются PoC-3 |
| Workload identity | mTLS + краткоживущий сертификат на экземпляр; OAuth 2.0 Client Credentials с audience/scope | Selected architecture profile | Keycloak не является автоматически корнем доверия workloads; bootstrap и CA/issuer отдельны |
| Secrets management | OpenBao 2.7.3 | Preferred P1 selection; PoC-WI-01 gate | Открытый secrets manager; PostgreSQL dynamic credentials, PKI, policy mapping, revocation и recovery проверяются PoC-WI-01 |
| Object storage | S3-compatible Object Storage; MinIO AIStor Enterprise — preferred candidate | Candidate / license gate | MinIO OSS community edition заморожена и больше не сопровождается; AIStor требует коммерческой лицензии/условий. Не использовать старую OSS edition |
| Audit immutability | WORM Object Lock + отдельная поисковая проекция OpenSearch | Architecture selected; product gate | WORM должен быть независимо администрируемым и реально защищать версии от удаления/перезаписи; конкретный продукт/лицензия/PoC ещё нужны |
| Monitoring | Zabbix 8.0 LTS | Selected | LTS ветка с полным сопровождением до 30.11.2029 и ограниченным до 30.11.2031 |
| Telemetry | OpenTelemetry SDK/Collector | Selected | Единая модель метрик, логов и трассировок |
| Tracing | Jaeger 2.23.x | Selected | Использовать Jaeger v2; Jaeger v1 достиг EOL 31.12.2025 |
| Containers | Docker Engine 29.x + Docker Compose 5.x | Selected for Prototype | Compose для трёх приложений и инфраструктуры; Kubernetes не включать в P1 |
| CI | GitHub Actions | Selected | Build, test, security scans, artifact provenance и deployment workflow |
| API contracts | OpenAPI 3.1.x | Selected format | Синхронные HTTP API |
| Event contracts | AsyncAPI 3.x + JSON Schema 2020-12 | Selected format | События, сообщения и payload schemas |
| Testing | xUnit, Testcontainers for .NET, Playwright, k6 | Selected toolset | Unit/integration/UI/load tests; версии фиксируются на этапе 15 |
| OS baseline | Ubuntu Server 24.04 LTS для Prototype | Preferred target | Конкретный patch/kernel/репозитории и support matrix закрепить на этапе 12 |

## 3. Ключевые технологические разграничения

### 3.1. Keycloak и OpenBao

- Keycloak отвечает за аутентификацию людей, OIDC/OAuth 2.0 и пользовательские сессии.
- OpenBao отвечает за выдачу/ротацию/отзыв секретов, PKI и tenant-bound database credentials в пределах подтверждённых политик.
- Keycloak не является Workload Identity Root of Trust.
- OpenBao не доказывает происхождение контейнера/артефакта сам по себе: workload bootstrap должен опираться на доверенный deployment authorization.
- Реальная связка Keycloak + OpenBao + CA/issuer + PostgreSQL credentials остаётся PoC-WI-01; до его прохождения архитектурный профиль принят, runtime-гарантия не заявлена.

### 3.2. RabbitMQ и Temporal

- RabbitMQ — транспорт доменных событий, команд и интеграционных сообщений; Outbox/Inbox, дедупликация и DLQ обязательны.
- Temporal — долговременный workflow runtime для исполнения процессов BPM и технических Saga.
- Temporal не заменяет доменные агрегаты, UserTask, ApprovalCase, Grant или бизнес-аудит.
- Temporal Server использует отдельную Temporal Persistence DB на PostgreSQL 18.7; она хранит только workflow history/task queues/timers/visibility metadata. Бизнес-карточка ProcessInstance и ProcessDefinition остаются в Owner/Tenant DB.
- RabbitMQ не заменяет durable state/history процесса Temporal.
- Одно событие может инициировать Workflow, но его доставка не должна повторять бизнес-эффект.
- PoC BPM проверяет restart/replay, workflow determinism, worker deployment, идемпотентность Activities, parallel approval и tenant isolation.

### 3.3. PostgreSQL и объектное хранилище

- PostgreSQL 18.7 — стартовая версия для всех логических БД Prototype; отдельные базы и service identities сохраняются.
- PostgreSQL 19 не принимается в стартовый baseline из-за недавнего major-релиза; переход допускается после проверки драйверов, расширений, backup/restore и миграций.
- Object Storage не заменяет авторитетные метаданные Document/Contract/Audit в доменных БД.
- Document Storage и Audit WORM должны иметь раздельные credentials, политики, retention и административные роли.
- MinIO AIStor Enterprise — предпочтительный S3/WORM кандидат, но окончательное принятие зависит от лицензии и PoC. MinIO OSS community edition не использовать: она больше не поддерживается.
- AIStor Free не считать заменой защищённому WORM-хранилищу без подтверждения требуемого шифрования и функций.

### 3.4. API Gateway и BFF

- YARP выполняет инфраструктурную маршрутизацию, TLS trust boundary за Caddy и технические политики.
- BFF агрегирует представления и обращается только к API-владельцам.
- Gateway/BFF не имеют прикладных DB credentials и не выносят окончательное бизнес-решение о доступе.
- Каждый backend повторно проверяет Account, Employment, Tenant, Entitlement, Permission, Grant, Authority и SoD по применимой политике.

## 4. Открытые продуктовые и эксплуатационные gates

| Gate | Что требуется | Владелец этапа |
|---|---|---|
| TS-01 | PoC-3: Keycloak Organizations, единая Account, сессии и отзыв | PoC-3 / этап 15 |
| TS-02 | PoC-WI-01: OpenBao auth/PKI, workload bootstrap, mTLS-bound tokens, tenant-bound PostgreSQL credentials и revoke | PoC-WI-01 |
| TS-03 | PoC-BPM-01: Temporal Server + .NET SDK + отдельная Temporal Persistence DB на PostgreSQL; durable execution, restart, replay, worker isolation | PoC-BPM-01 |
| TS-04 | PostgreSQL 18.7 + Npgsql/EF Core 10: migrations, locking, JSONB, concurrency, backup/restore | Этап 15/18–21 |
| TS-05 | RabbitMQ 4.4.1: publisher confirms, durable delivery, retry/DLQ, upgrade lifecycle и monitoring | Этап 15/18 |
| TS-06 | PoC-AUDIT-WORM-01: MinIO AIStor Enterprise license, Object Lock, encryption at rest, versioning, backup, независимое администрирование | Этап 12/15 |
| TS-07 | Production PostgreSQL HA Manager/quorum, WAL/PITR, DR и restore drills | Этап 12 + PoC-HA-01 |
| TS-08 | OpenBao HA, auto-unseal/KMS, PKI issuer и recovery | Этап 12 + PoC-WI-01 |
| TS-09 | Docker Engine/Compose, Caddy, GitHub Actions deployment и rollback на целевой Ubuntu | Этап 12 |
| TS-10 | Security scanning, SBOM, signed images/artifacts, dependency pinning и supply-chain controls | Этап 12/15 |

Открытые gates не означают, что стек не выбран: они отделяют принятую технологическую базу от доказательства конкретных интеграций и production readiness. Если PoC выявляет несовместимость, изменяется конкретная запись и ADR, а не весь стек без основания.

## 5. Версионирование и обновления

1. Major/minor версии закрепляются в этом baseline; patch закрепляется lock-файлами и immutable image digest.
2. Для .NET, PostgreSQL, RabbitMQ, Keycloak, OpenBao, Temporal, Zabbix, Jaeger и Docker назначается ежемесячный security/patch review.
3. Major upgrade не выполняется автоматически: отдельная compatibility branch, integration tests, backup, migration plan и rollback.
4. Не использовать latest, stable и плавающие image tags в test/prod.
5. Все зависимости имеют SBOM и автоматическую проверку известных уязвимостей.
6. EOL/deprecation календарь пересматривается ежеквартально; RabbitMQ 4.4 community support заканчивается 31.07.2027 — запланировать review до этой даты.
7. TypeScript 7.1 RC, React Flow 13 и PostgreSQL 19 не входят в стартовый baseline; повторная оценка после стабилизации и тестов.

## 6. Что не входит в Prototype P1

- Kubernetes и service mesh.
- Отдельный микросервис на каждый BC, агрегат или внешний коннектор.
- Production PostgreSQL HA/DR как уже развёрнутая гарантия.
- Temporal Cloud и внешнее управление workflow.
- Полный SOC/SIEM и круглосуточная эксплуатационная модель.
- Автоматизированные внешние интеграции с ЭДО, 1С, железнодорожными и государственными системами, если они не включены отдельным P1 решением.
- Реальные ПДн до юридического gate 152-ФЗ.

## 7. Критерий завершения этапа 11

Этап 11 считается завершённым, если:
- базовые версии и продукты Prototype P1 зафиксированы;
- кандидаты и продуктовые gates отделены от выбранных компонентов;
- есть compatibility matrix и политика patch/major upgrade;
- ключевые технологические решения связаны с PoC и ADR;
- стек не противоречит трём приложениям, Data/Security/Integration Architecture;
- не заявлена production readiness без испытаний.

**Итог:** технологический стек Prototype P1 выбран как воспроизводимая база для старта разработки. Продуктовые gates MinIO/WORM, HA/DR, Workload Identity и некоторые эксплуатационные конфигурации остаются открытыми до лицензирования и PoC.

## 8. Официальные источники версий

- [ .NET Support Policy](https://dotnet.microsoft.com/en-us/platform/support/policy).
- [React Blog / React Versions](https://react.dev/versions).
- [Ant Design Changelog](https://ant.design/changelog/).
- [Node.js Release Schedule](https://nodejs.org/en/about/previous-releases).
- [TypeScript Release Blog](https://devblogs.microsoft.com/typescript/).
- [PostgreSQL Versioning Policy](https://www.postgresql.org/support/versioning/).
- [RabbitMQ Release Information](https://www.rabbitmq.com/release-information).
- [Keycloak Release Notes](https://www.keycloak.org/docs/latest/release_notes/).
- [YARP Releases](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/servers/yarp?view=aspnetcore-10.0).
- [Temporal Server Releases](https://docs.temporal.io/self-hosted).
- [Temporal .NET SDK Releases](https://docs.temporal.io/develop/dotnet).
- [OpenBao Release Notes](https://openbao.org/docs/release-notes/2-7-0/).
- [Zabbix Release Policy](https://www.zabbix.com/life_cycle_and_release_policy).
- [Jaeger Downloads](https://www.jaegertracing.io/download/).
- [Caddy Downloads](https://caddyserver.com/download).
- [Docker Release Notes](https://docs.docker.com/desktop/release-notes/).
- [MinIO AIStor Licensing](https://www.min.io/pricing) and [Object Lock](https://docs.min.io/aistor/administration/object-locking-and-immutability/).

[К технологическому стеку](README.md) · [К архитектуре](../03-architecture/README.md) · [К плану проекта](../project-management/02-project-plan/README.md)
