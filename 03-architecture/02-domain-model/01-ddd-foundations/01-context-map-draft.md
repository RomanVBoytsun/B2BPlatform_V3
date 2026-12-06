# DDD Context Map — стратегическая карта контекстов B2BPlatform_V3

**Статус:** Accepted — логические границы BC-01–BC-20 и направления взаимодействий согласованы.  
**Не утверждается:** физические сервисы, транспорт, OpenAPI/AsyncAPI schemas и выполнение BT/VT/PoC.

## 1. Назначение

Карта фиксирует ограниченные контексты, их владельцев бизнес-фактов и направления обмена. Она является детализацией [Strategic DDD](strategic-ddd.md) и не заменяет матрицу источников истины и профильные контракты.

## 2. Логические контуры

1. **Control Plane** — BC-01–BC-06B: идентичность, полномочия, реестр организаций, присоединение, жизненный цикл тенанта и доступ.
2. **Owner Business** — экземпляры BC-07–BC-12 и специализация DP-22 в границах Owner Business.
3. **Tenant Business** — отдельные экземпляры BC-07–BC-20 для каждого Пользователя по применимости.
4. **Shared Capabilities / Infrastructure** — DP-23–DP-27 и технические средства, не присваивающие себе хозяйственные инварианты.

## 3. Реестр ограниченных контекстов

| BC | Домен / DP | Контур | Источник истины и инвариант | Размещение Prototype |
|---|---|---|---|---|
| BC-01 | Identity & Employment / DP-01 | Control Plane | CORE-04: Person/Account/Permission; CORE-03: Employment | Platform Management API |
| BC-02 | Authority & Access / DP-02 | Control Plane | Root Authority, МЧД, IAD, Authority Decision; не владеет Permission/Entitlement/Grant | Platform Management API |
| BC-03 | Organization Registry / DP-03 | Control Plane | CORE-02: organization_id, ExternalIdentifier, IdentityMatch, PlatformUserStatus | Platform Management API |
| BC-04 | Joining Contracts / DP-04 | Control Plane | CT-001, Contract Basis, версии и юридическое признание | Platform Management API |
| BC-05 | Tenant Lifecycle / DP-05 | Control Plane | tenant_id, TenantState, lifecycle_version; placement_version/fencing_epoch отдельны | Platform Management API + Workflow Workers |
| BC-06A | Contract Access / DP-06 | Control Plane | EmployeeGrant, generation, scope и отзыв | Platform Management API |
| BC-06B | Cross-Tenant Access / DP-07 | Control Plane | GuestAccessRequest/Decision и согласие владельца ресурса | Platform Management API; финальная проверка в целевом API |
| BC-07 | Contractor Directory / DP-08 | Owner / Tenant Business | Локальные карточки, owner_scope, права и история | Owner Business API/DB и Tenant Business API/DB |
| BC-08 | Contract Management / DP-09 | Owner / Tenant Business | Contract, ContractVersion, ContractPosition, юридические условия, Entitlement Evidence | Раздельные экземпляры Owner/Tenant DB |
| BC-09 | Service Fulfilment / DP-10 | Owner / Tenant Business | Obligation, WorkItem, WorkResult | Раздельные экземпляры OB/TB |
| BC-10 | SLA Management / DP-11 | Owner / Tenant Business | Активированные SLA Profile, Calendar, Measurement, Assessment, Breach/Escalation | Раздельные модули OB/TB |
| BC-11 | Service Acceptance / DP-12 | Owner / Tenant Business | Acceptance Case, решения и совокупный принятый объём | Раздельные модули OB/TB; CT-014 P1 не включает полный цикл |
| BC-12 | Financial Settlement / DP-13 | Owner / Tenant Business | Расчётные основания, начисления и финансовые документы | Раздельные модули OB/TB |
| BC-13 | Wagon Identity / DP-14 | Tenant Business | Внутренний wagon_id и scoped external identifiers | Tenant Business |
| BC-14 | Asset Rights / DP-15 | Tenant Business | Подтверждённые титул, права пользования/распоряжения и обременения | Tenant Business |
| BC-15 | Wagon Availability / DP-16 | Tenant Business | Совместимость интервалов и резервирование в авторитетном scope | Tenant Business |
| BC-16 | Transport Operations / DP-17 | Tenant Business | Перевозочные заказы, поручения и факты перевозки | Tenant Business |
| BC-17 | Wagon Maintenance / DP-18 | Tenant Business | Ремонтные и обслуживающие процессы и факты | Tenant Business |
| BC-18 | Fleet Transactions / DP-19 | Tenant Business | Предоставление, передача/возврат, аренда, лизинг и продажа | Tenant Business |
| BC-19 | Yard Operations / DP-20 | Tenant Business | Вместимость площадки/зоны и факты размещения | Tenant Business |
| BC-20 | Scrap & Disposal / DP-21 | Tenant Business | Образование, учёт, продажа лома, утилизация/разделка | Tenant Business |

## 4. Не-Bounded Context способности

| DP | Область | Классификация |
|---|---|---|
| DP-22 | 1C Support Specialization | Специализация BC-09 Service Fulfilment в Owner Business |
| DP-23 | Document Signing | Общая способность доказательства юридического подписания |
| DP-24 | Approval Workflow | Общая способность внутреннего согласования |
| DP-25 | Critical Operations Management | Общая способность координации критических действий/SoD |
| DP-26 | Independent Audit | Независимая способность аудиторских доказательств |
| DP-27 | External Integration / Observability | Инфраструктура: адаптеры внешних данных и телеметрия разделены |

## 5. Основные отношения

| Поставщик | Потребитель | Контракт / смысл |
|---|---|---|
| DP-01 | DP-02, DP-06 | Employment/Identity reference |
| CORE-04 | DP-02, DP-06 | Permission и состояние Account |
| DP-02 | Защищённые домены | Authority Decision |
| DP-03 | DP-04, DP-08 | organization_id / IdentityMatch |
| DP-04 | DP-05 | Contract Basis / действующее основание CT-001 |
| DP-05 | CORE-02, Tenant Business | Lifecycle result и Tenant Placement |
| DP-09 | DP-06 | Entitlement Evidence (RC-03) |
| DP-06 | DP-09 / Target API | Grant Reference/generation (RC-04) |
| DP-07 | DP-06 / Target API | GuestAccessDecision; не автоматическая выдача Grant |
| DP-09 | DP-10, DP-11, DP-12 | Contract Terms, Obligation Basis, SLA criteria |
| DP-10 | DP-11, DP-12 | WorkItem/WorkResult evidence |
| DP-11 | DP-12, DP-13 | SLA Assessment |
| DP-12 | DP-13 | Accepted Basis (IC-06) |
| DP-13 | DP-10 | Информационный финансовый статус (IC-10) |
| DP-14 | DP-15–21 | Стабильная идентичность вагона |
| DP-15 | DP-16, DP-19, DP-21 | Asset Authority Evidence |
| DP-16 | DP-20 | Availability Decision |
| DP-20 | DP-16 | Yard Occupancy Evidence |
| DP-19/21 | DP-15 | Ownership Transfer / Disposal Evidence |
| DP-17–21 | DP-10 | Профильные факты исполнения |
| DP-27 | Доменные владельцы | Проверяемый внешний envelope |
| Доменные владельцы | DP-26 | Independent Audit Evidence |

## 6. Применимость P1

P1 реализует BC-01–06B, необходимые части BC-07 и ограниченные сценарии BC-08. DP-23/24/26 включаются только в необходимом объёме. Полное исполнение DP-09–13 для CT-014, отраслевые BC-13–20, CT-015/DP-22 и Block 51 не входят в P1.

## 7. Правила

- Один бизнес-факт — один авторитетный владелец.
- Потребитель не изменяет данные поставщика напрямую.
- Проекции и кэши не становятся источниками истины.
- Обратные направления передают другие факты и не означают циклического владения.
- DDD relationship patterns и транспорт выбираются для конкретного контракта, а не выводятся из одной стрелки.
- Любая не подтверждённая техническая гарантия остаётся Not Run/Open до фактического доказательства.

Связанные материалы: [Strategic DDD](strategic-ddd.md), [источники истины](17-data-ownership-source-of-truth.md), [каталог направленных контрактов](20-ddd-directed-contracts.md), [реестр проверок](24-ddd-verification-register.md).
