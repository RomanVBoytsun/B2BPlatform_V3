# Сверка логических доменных границ с C4 L2

**Статус:** Logical Mapping Review Complete (сверка логического размещения завершена). C4 L1/L2 приняты как логическая базовая модель P1; физическая топология и микросервисная декомпозиция не утверждаются. VT-33/VT-34-R1 Passed для DSL commit `201275ffbd1580ce46c6a596e64ed970d266aed4`; C4 workflow #14/VT-34-R2 Passed для commit `b28d383ed3efb18f6dd3886cc63abb5082e24af0`; C4 workflow #15/VT-34-R3 Passed для commit `f505096e91517928e54738cfa553b04ffd8ecfdd`. Дополнительный C4 workflow #17 для текущего канонического `workspace.dsl` (SHA `f00f543587f5fde595ed24601a424068883b2eb9`, source commit `d84a94f881f061c86285b2a947ae9de7aafe88a8`) завершился Success: Structurizr validation и рендеринг L1/L2 успешны. Этот результат подтверждает DSL/export, но не закрывает визуальную приёмку VT-34-R4. VT-34-R4 (визуальная повторная проверка текущего DSL после изменений P1/P2) и VT-35–38 остаются Not Run; физическая архитектура и технические гарантии остаются открытыми.

Источники: [DP/BC/RC audit](33-domain-boundary-contract-audit.md), [оценка BC](21-ddd-boundary-assessment.md), [C4 L2](../../01-c4/02-containers/README.md), [workspace.dsl](../../01-c4/workspace.dsl), [Owner Business delta](../../01-c4/owner-business-delta.md), [ARCH-02](../../service-granularity.md).

## 1. Сопоставление доменных групп с контейнерами C4

| Доменная группа | Логическое размещение C4 L2 | Проверка |
|---|---|---|
| BC-01 Identity & Employment / DP-01 | Platform Management API (CORE-04 Person/Account; CORE-03 Employment) + внешний IAM/Keycloak для аутентификации | Платформенные идентификационные и кадровые факты принадлежат BC в Control Plane; IAM хранит только технические данные аутентификации |
| BC-02 Authority & Access / DP-02 | Platform Management API | Root Authority, МЧД, IAD и Authority Decision; системные Role/Permission принадлежат CORE-04, Entitlement — Contract Management, Grant — DP-06 |
| BC-03 Organization Registry / DP-03 | Platform Management API (CORE-02) | organization_id, ExternalIdentifier/IdentityMatch и отдельный PlatformUserStatus; локальные карточки остаются в OB/TB |
| BC-04 Joining Contracts / DP-04 | Platform Management API | CT-001 и юридическое основание; PlatformUserStatus принадлежит CORE-02, Tenant Lifecycle владеет tenant_id/state/workflows; юридический и технический циклы раздельны |
| BC-05 Tenant Lifecycle / DP-05 | Platform Management API + Workflow Workers | TenantState/lifecycle_version и Provisioning/Reactivation/Decommissioning; Tenant Placement Registry отдельно владеет placement_version/fencing_epoch |
| BC-06 Contract Access / DP-06 | Platform Management API | Индивидуальные EmployeeGrant и их отзыв; Entitlement остаётся у Contract Management, Authority Decision — у DP-02, Permission — у CORE-04 |
| BC-06B Cross-Tenant Access / DP-07 | Platform Management API + Target Tenant Business API | GuestAccessRequest/Decision и согласие владельца ресурса; Approved не создаёт Grant, Target API выполняет финальную авторизацию |
| BC-07 Contractor Directory / DP-08 | Owner Business API + Owner Business DB и Tenant Business API + каждая Tenant DB | Одна доменная модель, отдельные локальные экземпляры; global organization_id — только ссылка DP-03; нет shared directory и межтенантной репликации |
| BC-08 Contract Management / DP-09 | Owner Business API + Owner Business DB / Tenant Business API + соответствующая Tenant DB | Общая модель ядра, раздельные локальные экземпляры: CT-014/015 у Владельца, CT-002–013 у Пользователей; типоспецифичные модели не унифицируются |
| BC-09 Service Fulfilment / DP-10 | Owner Business API / Tenant Business API | Локальные обязательства, работы и результаты исполнения; общая модель только при совпадении семантики; CT-014 остаётся детализированным профилем |
| BC-10 SLA / DP-11 | Модуль внутри Owner/Tenant Business API | Отдельный контейнер не обоснован; SLA активируется только по договорному основанию |
| BC-11 Service Acceptance / DP-12 | Для CT-014 — логический модуль Owner Business API, авторитетные данные в Owner Business DB | Acceptance Case и совокупный принятый объём; решение отдельно от WorkResult, договорных условий, SLA и финансовых фактов |
| BC-12 Financial Settlement / DP-13 | Модуль внутри Owner/Tenant Business API | Расчёты и документы отдельно от приёмки/платежа/титула |
| BC-13–20 / DP-14–21 | Модули Tenant Business API | Wagon Identity, Asset Rights, Availability, Transport, Maintenance, Fleet, Yard и Scrap/Disposal не требуют по одному контейнеру в Prototype |
| BC-21 1C Support / DP-22 | Модуль Owner Business API | Соответствует CT-015; не отдельный tenant и пока не отдельный BC |
| BC-22 Signing / Document Access / DP-23 + CC-06 | Функциональные возможности Owner/Tenant APIs + Document Storage; внешний ЭДО — future | Подписание и выдача документа различны; Document Storage не выдаёт право доступа сам |
| BC-23 Approval/Critical Operations / DP-24/25 | Сквозные модули бизнес-API и Platform Management по владельцу операции | Не создавать универсальный сервис, присваивающий себе бизнес-инвариант |
| BC-24 Independent Audit / DP-26 | Audit Storage + запись через разрешённые API/Workers/Event Broker | Логическая независимость хранения указана; физическая и отказовая независимость не доказаны |
| BC-25 External Integration/Observability / DP-27 | Notification Adapter, внешние интеграции/ACL, Observability | Адаптация внешнего факта и телеметрия должны оставаться разными способностями |

## 2. Проверка основных C4 взаимодействий

1. **Edge → Gateway → API:** внешняя маршрутизация идёт через Gateway; Gateway/BFF не читают прикладные БД напрямую. Доменные API выполняют окончательную проверку полномочий и scope.
2. **BFF:** формирует только разрешённые представления через Platform Management, Owner Business и Tenant Business API; не является владельцем доменной модели.
3. **Platform Management ↔ Owner Business:** два направления имеют разный смысл: CORE-10 передаёт агрегированные метрики использования; Owner Business передаёт коммерческие условия/подписки для проверки CORE-09. Это не единый общий объект и не распределённая транзакция.
4. **Owner Business ↔ Tenant Business:** прямой межконтурный доступ к БД отсутствует; публикации документов/данных выполняются через разрешённые API/события и Grant.
5. **Document Storage:** один логический контейнер может обслуживать несколько scope только при строгом owner-business/tenant разделении, проверке перед выдачей и отсутствии прямых публичных ссылок без авторизации.
6. **Event Broker / Workflow Workers:** асинхронная доставка и фоновые процессы; бизнес-факт фиксируется владельцем до публикации, повторы идемпотентны, неизвестный внешний эффект ведёт к сверке.
7. **Audit Storage:** отдельное авторитетное хранение доказательств; поисковая копия и Observability не становятся источниками аудита.
8. **Notification Adapter:** транспорт уведомлений и подтверждений не становится источником юридического факта или бизнес-состояния.

## 3. Выявленные архитектурные оговорки

| Оговорка | Решение |
|---|---|
| C4 L2 не показывает каждый DP как отдельный контейнер | Сохранить container-level модель; домены DP-14–21 детализировать на component/module view только после проверки границ и ARCH-02 |
| DP-22 не отдельный BC | Оставить модулем Owner Business API; RC-29/33 — внутренние модульные контракты |
| DP-23/24/25 не отдельные BC | Оставить сквозными функциями; не добавлять контейнеры только по наличию паспорта |
| DP-27 совмещает в паспорте адаптацию и Observability | В реализации и схемах ответственности разделить ACL/адаптер внешних фактов и телеметрию |
| Document Storage общий на схеме | Подтвердить namespace, encryption/access scope, проверку публикации и отзыв до первого байта; физическое разделение не предполагать |
| Audit Storage логически отдельный | Подтвердить права записи/чтения, WORM/immutability, восстановление и отдельный отказовый домен |
| Owner Business DB отдельная логически | В Prototype допускается общий физический PostgreSQL только как явно признанный общий отказовый домен |
| Внешний реестр вагонов/титула/вместимости не подтверждён | Не вводить автоматический внешний master; интеграции остаются ручными/заглушечными до юридического и технического основания |

## 4. Что подтверждено и что остаётся открытым

**Подтверждено документально:**
- состав контейнеров-кандидатов C4 L2 и основные маршруты соответствуют выбранной гипотезе A;
- Owner Business API/DB представлены в DSL и Owner Business delta;
- логические контуры Owner Business, Tenant Business и Platform Management различаются;
- доменные области DP-14–21 размещаются как модули Tenant Business API без необоснованного увеличения числа контейнеров;
- сквозные способности не требуют отдельного сервиса автоматически.

**Не подтверждено:**
- VT-34-R4 — визуальная повторная проверка текущей редакции DSL после P1/P2 уточнений;
- фактическая маршрутизация, серверная авторизация и отсутствие прямого доступа к чужой БД;
- Outbox/Inbox, аудит и отказ/восстановление;
- физическая независимость БД, RPO/RTO, нагрузка и отказовые домены;
- реальные внешние источники и юридическая применимость обмена.

C4 workflow #13 (source commit `201275ffbd1580ce46c6a596e64ed970d266aed4`) завершился Success: Structurizr validation и рендеринг L1, полного L2 и трёх сфокусированных L2 views в SVG/PNG. [Артефакт #13](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47629858867/artifacts/15979098777). VT-33 Passed подтверждён для актуального DSL. VT-34 Passed ([протокол](36-vt-34-c4-visual-consistency-result.md)) относится к source commit `0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00`. VT-34-R1 Passed для актуального source commit `201275ffbd1580ce46c6a596e64ed970d266aed4` ([протокол](37-vt-34-r1-c4-visual-consistency-result.md)); проверены L1, полный L2 и три сфокусированных L2 views. Публикация экспортов в каталоги уровней и формальное согласование C4 владельцем остаются открытыми.

## 5. Решение

**Результат этапа 3:** логическое сопоставление DP/BC с C4 L2 непротиворечиво при перечисленных оговорках. Базовая гипотеза A принята для P1: Platform Management API, Owner Business API и Tenant Business API как крупные модульные приложения; новые контейнеры не добавлять. C4 L1/L2 приняты как логическая основа прототипа. Это не утверждает физическую топологию, окончательные BC/микросервисы или Production readiness. VT-34-R4 остаётся Not Run как повторная визуальная проверка текущего DSL; BT-01–09 и VT-35–38 остаются открытыми техническими gates и не блокируют подготовительную реализацию P1 на синтетических данных.
