# Tenant Lifecycle — доменная модель

Канонические состояния и правила: [Tenant Lifecycle state model](../../../04-state-models/01-tenant-lifecycle-draft.md) и [CT-001](../../02-contract-model/05-joining-contract.md).

## Концептуальные объекты

| Объект | Назначение | Владелец |
|---|---|---|
| Tenant | Экземпляр пользовательского тенанта с неизменяемым tenant_id | Tenant Lifecycle |
| Tenant Lifecycle State | Provisioning, Active, Suspended, Terminated, Decommissioned | Tenant Lifecycle |
| Lifecycle Operation | Идентифицированная операция подключения, реактивации, приостановки, возобновления, прекращения или decommissioning | Tenant Lifecycle |
| Provisioning Workflow | Подготовка ресурсов и подключение нового tenant | Tenant Lifecycle |
| Reactivation Workflow | Возврат Terminated tenant в работу до Decommissioned | Tenant Lifecycle |
| Decommissioning Workflow | Контролируемый вывод tenant и его ресурсов из эксплуатации | Tenant Lifecycle |
| Tenant Placement | Текущее DB target, placement_version, fencing_epoch и история размещения | Tenant Placement Registry внутри Tenant Lifecycle |
| Resource Readiness Evidence | Подтверждения готовности БД, схемы, credentials, связей и обязательных компонентов | Исполнитель соответствующего ресурса; Tenant Lifecycle хранит ссылки/результат |
| Lifecycle Reconciliation Case | Неопределённый/конфликтный результат операции | Tenant Lifecycle |

Это концептуальные объекты, не утверждённая физическая ER-модель.

## Кандидаты агрегатов

| ID | Кандидат | Инвариант |
|---|---|---|
| TL-AG-01 | Tenant | Один tenant_id имеет одно авторитетное состояние и монотонную lifecycle_version |
| TL-AG-02 | Lifecycle Operation | Конфликтующие операции над одним tenant_id не исполняются одновременно |
| TL-AG-03 | Tenant Placement | Один текущий DB target; монотонные placement_version/fencing_epoch; история неизменяема |
| TL-AG-04 | Decommissioning Case | Decommissioned возможен только после обязательных Gate, сохранения/удаления данных и подтверждения фактического вывода ресурсов |

Окончательное разделение агрегатов не утверждается. TL-AG-03 описывает отдельную логическую область согласованности, уже нормативно определённую ADR-022; она не сливается с Tenant aggregate.

## Независимые жизненные циклы

| Измерение | Состояния/значение | Авторитетный владелец |
|---|---|---|
| CT-001 | Draft, PendingVerification, PendingEffective, Effective, Expired, Terminated, Cancelled | Joining Contracts |
| PlatformUserStatus | True/False | Organization Registry / CORE-02 |
| Tenant Lifecycle | Provisioning, Active, Suspended, Terminated, Decommissioned | Tenant Lifecycle |
| Provisioning/Reactivation Workflow | Собственные состояния исполнения, включая Cancelling/Cancelled и ошибки/сверку | Tenant Lifecycle |
| Placement Lifecycle | Preparing, CutoverInProgress, Active, Retiring, Retired и иные состояния по модели Placement | Tenant Placement Registry |

Эти измерения не сводятся к универсальному OrganizationStatus. Placement Active не означает Tenant Active; Tenant Suspended не означает Placement Suspended; CT-001 Effective не означает завершённый Provisioning.

## Основные инварианты

1. tenant_id неизменяем в течение жизненного цикла конкретного tenant; перенос DB не меняет его.
2. У организации может быть только один применимый пользовательский tenant в соответствии с CT-001/TD-05; исторические и decommissioned экземпляры сохраняются в истории.
3. Tenant Active устанавливается только после Activation Gate: действующее применимое CT-001, актуальная проверка непрерывности основания, завершённая подготовка ресурсов, локальная запись администратора/Account по применимым правилам, проверенное placement и fencing, отсутствие блокирующих ограничений и подтверждённая операция.
4. Effective CT-001 и готовность БД по отдельности не активируют tenant.
5. Tenant Suspended закрывает рабочий доступ, но сам по себе не прекращает CT-001 и не снимает PlatformUserStatus.
6. Reactivation из Terminated до Decommissioned сохраняет прежние tenant_id и историческую связь ресурсов; запись открывается только после нового Activation Gate и новой безопасной эпохи записи.
7. Decommissioned необратим в рамках прежнего tenant_id. Повторное подключение создаёт новый tenant_id и новую Tenant DB, сохраняя organization_id и юридическую историю.
8. Decommissioning не является автоматическим следствием CT-001 Terminated: выполняются retention/export/legal hold, проверки зависимостей, независимые подтверждения и подтверждение удаления/вывода ресурсов.
9. Placement migration не меняет юридическое основание, PlatformUserStatus и tenant_id; она имеет собственную операцию, версию и fencing epoch.
10. Конфликтующие lifecycle operations (provision, reactivate, suspend/resume, terminate, decommission) сериализуются через Tenant Lifecycle Operation Guard.
11. Повторная/устаревшая команда не может отменить более новую версию состояния или активировать отменённый workflow.
12. Неизвестный результат внешнего исполнения требует reconciliation; отсутствие подтверждения не трактуется как успех.

## Gate-модель

- Contract Basis Gate — Joining Contracts предоставляет актуальное применимое основание и состояние замены.
- Organization/Platform User Gate — Organization Registry предоставляет organization_id и, когда применимо, PlatformUserStatus; статус выдаётся только по подтверждённому результату успешной активации/реактивации.
- Lifecycle Operation Guard — Tenant Lifecycle подтверждает отсутствие конфликтующей операции и актуальность lifecycle_version.
- Resource Readiness Gate — исполнители ресурсов подтверждают фактическую готовность/вывод.
- Placement/Fencing Gate — Tenant Placement Registry и DB-side fencing подтверждают допустимый target и единственного writer.
- Authority & Access Gate — полномочия, Account/Employment, Permission/Grant и ограничения проверяются по соответствующим владельцам.
- Retention/Decommission Gate — документные/аудиторские и юридические условия хранения, экспорта и удаления выполнены.

Gate — логические проверки, а не обязательные отдельные сервисы или сетевые вызовы. Для критических операций применяется CRIT/SOD и независимый аудит.

## Не входит в утверждение

Физические агрегаты/таблицы, точные статусы worker jobs, протоколы API, SLA готовности, RTO/RPO и фактическая работа Operation Guard не подтверждены. Они требуют TD/PoC и соответствующих VT.
