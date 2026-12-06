# Реестр переноса материалов B2BPlatform → B2BPlatform_V3

**Статус:** миграция выполнена; [PR #1](https://github.com/RomanVBoytsun/B2BPlatform_V3/pull/1) объединён в main. Перенесённые исходники удалены из B2BPlatform отдельным коммитом; обсуждения и комментарии в исходном репозитории не создавались.  
**Источник:** `RomanVBoytsun/B2BPlatform` (предыдущая редакция).  
**Цель:** `RomanVBoytsun/B2BPlatform_V3` (основная редакция).  
**Принцип:** нормативные документы V3 сохраняют приоритет; исторические исходники перенесены только как справочные материалы, где автоматическое слияние могло бы изменить утверждённые решения.

## 1. Перенесено в V3

### 1.1. Комплект реализации Prototype

Целевой каталог: [05-deployment/02-prototype/implementation](../05-deployment/02-prototype/implementation/README.md).

Перенесены:
- Compose infrastructure template и application overlay;
- Caddyfile и .env.example;
- PostgreSQL database initialization;
- OpenTelemetry Collector config;
- генерация локального env;
- сбор фактической карты узлов;
- проверка SPA assets;
- PowerShell Stage runner и тесты Gate Validator;
- операторская инструкция к инфраструктурному комплекту.

Все файлы помечены как legacy/template. Они не являются готовым P1 deployment. Перед запуском необходима сверка с P1 Technology Stack, Application/Data/Security Architecture и Deployment Model.

### 1.2. Документы Prototype

Целевой каталог: [05-deployment/02-prototype/legacy-reference](../05-deployment/02-prototype/legacy-reference/README.md).

Перенесены конфигурация VM, старый стек, схема контейнеров, node map, подробный план установки, Stage Gate register, SPA delivery, environment readiness checklist и аудит deployment documentation.

Материалы сохраняют эксплуатационные детали и критерии, но старые значения и последовательности не являются baseline V3.

### 1.3. Планы PoC и испытаний

Целевой каталог: [08-development/02-proof-of-concept/legacy-reference](../08-development/02-proof-of-concept/legacy-reference/README.md).

Перенесены планы:
- PoC-01 — Gateway и tenant isolation;
- PoC-02 — Provisioning Saga;
- PoC-03 — Keycloak/OBO;
- PoC-04 — multi-tenant migration;
- PoC-05 — active tenant backup/restore;
- PoC-06 — organization matching/onboarding race;
- PoC-07 — suspend/resume/reactivation;
- PoC-08 — cross-tenant write revocation;
- tenant routing;
- async workers/audit;
- revocation SLO;
- шаблон отчёта PoC.

Они являются источником дополнительных тестовых сценариев. Действующие критерии задаются требованиями и методикой тестирования V3.

### 1.4. Архив и аудит

- [Legacy Appendix H](../02-functional-requirements/appendices/legacy-h-audit-export-and-archive.md) сохраняет дополнительные процедуры старой редакции: уведомление, эскалация, проверка выгрузки, подтверждение получения и выдача документов из архива.
- [Legacy Archive/Backup Lifecycle](../03-architecture/06-data-model/legacy-archive-backup-lifecycle.md) сохраняет архитектурные детали старой модели для сверки с P1/P2.

Канонические требования остаются в актуальном приложении H и архитектуре V3.

## 2. Что сознательно не копировалось

- Старые C4 L1/L2 и восемь C4-L2 решений: логическая архитектура V3 уже перестроена на три модульных приложения и имеет собственный канонический Structurizr DSL.
- Старые ADR register, domain decisions и организационная модель: соответствующие области уже переработаны в DDD, Data Architecture, Application Architecture и ADR V3.
- Старые STRIDE и Security Controls Matrix: V3 имеет отдельную Security Architecture и актуальную модель угроз; старые черновики не должны подменять их.
- Старые технологические версии: приоритет у Technology Stack P1 V3.
- Старые deployment topology и сетевые адреса: физическая модель V3 отличается; применимы только проверенные общие принципы.
- Старые рабочие аудиты и roadmap: они отражают последовательность предыдущей редакции и не должны смешиваться с текущим планом V3.

## 3. Исходные файлы, подлежащие удалению из B2BPlatform

Удаляются только исходники, содержимое которых перенесено в V3:
- `deploy/prototype/README.md`, `compose.yaml`, `compose.application.example.yaml`, `Caddyfile`, `.env.example`, `otel-collector-config.yaml`, `postgres/init/01-create-databases.sh`, скрипты `init-env.sh`, `capture-node-map.sh`, `verify-spa-assets.sh`, `Invoke-PrototypeStage.ps1`, `Test-PrototypeGateValidator.ps1`;
- `docs/06-deployment/prototype/01-prototype-configuration.md` … `06-spa-delivery.md`, `docs/06-deployment/prototype/assets/container-architecture.svg` не переносился и не удаляется;
- `docs/02-architecture/03-prototype-installation-plan.md`;
- `docs/04-analysis/04-poc-3-keycloak-obo-test-plan.md`, `05-poc-tenant-routing-test-plan.md`, `06-poc-async-workers-audit-test-plan.md`, `07-revocation-slo-test-plan.md`, `08-poc-8-cross-tenant-write-revocation-test-plan.md`, `09-poc-execution-report-template.md`, `12-poc-5-active-tenant-backup-restore-test-plan.md`, `14-poc-1-gateway-tenant-isolation-test-plan.md`, `15-poc-2-provisioning-saga-test-plan.md`, `16-poc-4-multi-tenant-migration-test-plan.md`, `17-poc-6-organization-matching-onboarding-race-test-plan.md`, `18-poc-7-suspend-resume-reactivation-test-plan.md`;
- `docs/03-appendices/H-audit-export-and-archive.md` и `docs/02-architecture/15-archive-backup-lifecycle.md`.

Также в V3 уже присутствует тот же исходный DOCX постановки задачи (совпадает Git blob SHA), а Markdown-представление имеет практически идентичное содержание; оба файла исходной постановки могут быть удалены из старой редакции после проверки ссылок.

**Не удалять автоматически:** старые исходные требования A–G, C4/DDD, threat model, NFR, анализы и изображения. Они не были перенесены как самостоятельные документы; их сведения уже переработаны в V3 либо требуют отдельной проверки, а не механического удаления.

## 4. Контроль

Перед удалением проверяются:
1. наличие целевого файла в V3;
2. совпадение содержимого либо явное обозначение legacy/reference;
3. наличие ссылки из README целевого раздела;
4. отсутствие зависимости от исходного пути в активных файлах V3.

Удаление выполняется только для перечня раздела 3, без комментариев, PR-комментариев или иных записей в обсуждениях старого репозитория.
