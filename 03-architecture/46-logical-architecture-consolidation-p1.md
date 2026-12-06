# Logical Architecture Consolidation — сквозная консолидация Prototype P1

**Статус:** Accepted — этап 10 завершён; C4 workflow #22, VT-34-R4 и Architecture audit #1093 — Passed.  
**Дата:** 2026-12-06.  
**Назначение:** единая точка входа для завершённой логической архитектуры P1 после этапов 1–10. Канонические нормативные документы сохраняют собственное владение и не дублируются здесь.

## 1. Архитектурный baseline P1

| Слой | Каноническая модель | Область ответственности |
|---|---|---|
| Функциональный scope | Functional Scope P1 | 34 основных блока и ограниченный договорный scope; P2–P4 исключены |
| Strategic DDD | BC-01–BC-20 | Доменные границы и владельцы фактов |
| Tactical DDD | Aggregate roots, TD-01–34, TX-01–12 | Инварианты, команды, события, транзакции |
| Приложения | Три модульных приложения | Platform Management API, Owner Business API, Tenant Business API |
| Данные | Central Owner DB, Owner Business DB, Tenant DB per tenant, IAM DB | Авторитетное хранение и логическая изоляция |
| Безопасность | Server-side authorization, tenant isolation, SoD/CRIT, Workload Identity | Проверка каждого действия, минимальные полномочия и независимый аудит |
| Интеграции | IC-01–19, event envelope, Outbox/Inbox | Направленные API, события и внешние адаптеры |
| C4 | L1/L2 logical baseline | Системный контекст и три прикладных контейнера с инфраструктурой |

## 2. Утверждённые инварианты архитектуры

1. BC и агрегаты — логические границы, не автоматические микросервисы.
2. Три модульных приложения сохраняются; отдельный Tenant API/процесс на каждого Пользователя не создаётся.
3. Central Owner, Owner Business, каждый Tenant и IAM хранятся в отдельных логических БД.
4. Один факт имеет одного авторитетного владельца; чужая БД не читается/изменяется напрямую.
5. Межконтекстные ссылки — ID/version; физические FK между БД запрещены.
6. Все защищённые действия авторизуются на сервере по применимым Account, Employment, Tenant, Entitlement, Permission, Grant, Authority и SoD основаниям.
7. JWT, роль, договор, МЧД, IAD, Entitlement и Guest Decision не подменяют друг друга.
8. Межконтекстный обмен — API или versioned events; локальная ACID + Outbox/Inbox, at-least-once, идемпотентность и reconciliation.
9. Gateway/BFF/Workers/BPM/Broker/Notification не владеют предметными бизнес-фактами.
10. P1 ограничения не расширяются наличием целевых BC, адаптеров или будущих функциональных модулей.
11. Keycloak 26.8.2, OpenBao 2.7.3, Temporal 1.32.2/.NET SDK 1.22.0 и RabbitMQ 4.4.1 выбраны как P1 baseline; их интеграции gated PoC. MinIO AIStor Enterprise/WORM license, PKI bootstrap и HA tooling остаются product/technical gates.
12. Юридический gate ПДн остаётся обязательным до реальных персональных данных и пилота.

## 3. Сверка P1/P2

| Область | P1 | Вне P1 |
|---|---|---|
| Control Plane | CORE-02/03/04, CT-001, Tenant Lifecycle/Placement, Contract Access, ограниченный Guest Access, Feature/Usage/Configuration, TD-P10 | Полный CORE-05, автоматизированная юридическая проверка полномочий |
| Owner Business | Локальные контрагенты, ограниченная карточка CT-014, общие модули | Полное DP-10–13 исполнение CT-014, CT-015/DP-22, Block 51 |
| Tenant Business | Локальные контрагенты, ограниченный CT-002, выбранные общие модули | Полные CT-003–013 и отраслевые BC-13–20 |
| Интеграции | IAM после PoC, почта, уведомления, ручной/файловый импорт, базовые справочники и календари | Диадок/ЭДО, 1С/ERP, железнодорожные системы, платежные API, внешние messaging channels |
| Технические способности | Outbox/Inbox, базовый BPM, Integration Center, аудит, контролируемое хранилище файлов | Production HA/DR, автоматизированные внешние реестры, полноценный SOC/SIEM |

## 4. Исправления, выполненные на этапе 10

- C4 workspace DSL: ограниченный TD-P10 вместо полного DP-02/CORE-05; CORE-10 usage facts направлены через Event Broker; ошибочные связи, связывавшие CORE-09 с коммерческими подписками и CORE-10 с прямой записью в Owner Business, удалены.
- Технические требования §12: устаревшая классификация «только два BC» заменена утверждённым перечнем BC-01–20 и scope P1.
- BPM: ссылки B2BPlatform_V2 исправлены на B2BPlatform_V3; на этапе 10 Temporal оставался кандидатом; этап 11 выбрал Temporal Server 1.32.2 + .NET SDK 1.22.0 с PoC-BPM-01 gate.
- C4 README: логический статус L1/L2 приведён к Accepted; исторические VT-34-R1–R3 не используются как доказательство визуальной проверки последней редакции.
- Integration Architecture и sequence draft: RabbitMQ согласован с базовым стеком P1; sequence draft подчинён нормативному Integration Architecture P1.
- Сквозной реестр 09 обновлён и теперь является актуальным реестром согласованности/открытых gates.

## 5. Оставшиеся gates — не противоречия baseline

| Gate | Следующий этап/доказательство | Статус |
|---|---|---|
| C4 Structurizr validation/export текущего DSL и визуальная VT-34-R4 | C4 workflow #22 и визуальная проверка артефакта | Passed; протокол VT-34-R4 создан |
| Конкретные технологические версии и продуктовые решения | Этап 11 + PoC | Open |
| Физическая topology, сети, failure domains, CI/CD | Этап 12 | Open |
| OpenAPI/AsyncAPI/JSON Schema и DDL | Этап 14 | Open |
| Тестовые сценарии и contract tests | Этап 15 | Open |
| Реальная безопасность, tenant isolation, revoke, fencing, HA/DR, backup restore | VT/PoC этапов 18–21 | Not Run до испытаний |
| Юридическая матрица обработки ПДн | Внешнее юридическое подтверждение до пилота | Open; реальные ПДн запрещены до закрытия |

## 6. Решение этапа 10

Сквозная логическая архитектура P1 согласована. Обнаруженные противоречия исправлены в нормативных источниках; оставшиеся вопросы классифицированы как технологические, физические, юридические или технически проверяемые gates. Они не требуют повторного открытия этапов 1–9.

**Этап 10 закрыт:** Architecture audit #1089 завершился Success для итогового комплекта документов. Audit подтверждает структурную целостность документации, но не runtime-эффективность защитных механизмов, физическую архитектуру или прохождение PoC.

## 7. Канонические документы

- [Functional Scope P1](../02-functional-requirements/functional-model/54-prototype-functional-scope.md)
- [Strategic DDD P1](02-domain-model/01-ddd-foundations/40-strategic-ddd-p1-baseline.md)
- [Tactical DDD P1](02-domain-model/41-tactical-ddd-p1-baseline.md)
- [Application and Service Architecture P1](42-application-and-service-architecture-p1.md)
- [Data Architecture P1](43-data-architecture-p1-baseline.md)
- [Security Architecture P1](44-security-architecture-p1-baseline.md)
- [Integration Architecture P1](45-integration-architecture-p1-baseline.md)
- [Cross-stage consolidation register](09-consolidation-and-open-decisions.md)
- [C4 Structurizr DSL](01-c4/workspace.dsl)

[К архитектуре](README.md) · [К плану проекта](../project-management/02-project-plan/README.md)
