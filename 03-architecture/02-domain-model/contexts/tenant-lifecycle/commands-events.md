# Tenant Lifecycle — команды и события

**Статус:** логическая семантика Accepted; API/event schemas и исполнение Not Run.

## Команды — кандидаты

| Команда | Назначение | Инициатор/условие |
|---|---|---|
| RequestTenantProvisioning | Запросить создание нового tenant | Joining Contracts после подтверждения основания и потребности в подключении |
| StartTenantProvisioning | Начать workflow | Tenant Lifecycle после проверки idempotency и Gate |
| RecordResourceReadiness | Зафиксировать подтверждение готовности ресурса | Уполномоченный Resource Worker |
| ActivateTenant | Активировать tenant после Activation Gate | Tenant Lifecycle |
| SuspendTenant | Закрыть рабочий доступ по допустимому основанию | Уполномоченная защитная/бизнес-операция |
| ResumeTenant | Снять приостановку после проверки всех оснований | Tenant Lifecycle |
| RequestTenantReactivation | Запустить реактивацию Terminated tenant до Decommissioned | Joining Contracts/уполномоченный процесс |
| TerminateTenant | Перевести tenant в Terminated по подтверждённому основанию | Tenant Lifecycle |
| RequestTenantDecommissioning | Создать процесс вывода из эксплуатации | Уполномоченная критическая операция |
| ConfirmResourceDecommissioned | Подтвердить фактический вывод/удаление ресурса | Resource Worker |
| ReconcileTenantLifecycle | Сверить неизвестный или конфликтный результат | Tenant Lifecycle |
| CancelLifecycleOperation | Запустить контролируемую отмену процесса | Уполномоченный процесс до точки необратимости |

Команды не должны позволять внешнему вызывающему компоненту напрямую устанавливать TenantState, db_target_id или fencing_epoch.

## Доменные события — кандидаты

- TenantProvisioningRequested / TenantProvisioningStarted
- TenantResourceReadinessRecorded
- TenantActivationCompleted
- TenantSuspended / TenantResumed
- TenantReactivationRequested / TenantReactivationCompleted
- TenantTerminated
- TenantDecommissioningRequested / TenantDecommissioningStarted
- TenantResourceDecommissioned
- TenantDecommissioned
- TenantLifecycleOperationCancelled
- TenantLifecycleReconciliationRequired / TenantLifecycleReconciled

События отражают уже зафиксированный факт у авторитетного владельца, а не запрос или разрешение. TenantActivationCompleted означает, что Activation Gate пройден и Tenant Lifecycle зафиксировал Active; оно не означает само по себе, что IAM или PlatformUserStatus уже обновились, пока не завершены отдельные междоменные подтверждения.

## Метаданные и доставка

Каждая команда/событие содержит как минимум operation_id, tenant_id, organization_id, lifecycle_version, correlation_id, causation_id, schema_version, occurred_at/recorded_at и инициатора/служебную identity. Внешние payload не содержат секретов или connection strings.

Используется надёжная публикация через Outbox/Inbox либо эквивалент, at-least-once delivery, идемпотентные consumer и reconciliation. Exactly-once между разными владельцами данных не заявляется. Результаты исполнителей привязаны к operation_id и lifecycle_version; устаревший результат не меняет актуальное состояние.

## Важное разделение событий

- JoiningContractBecameEffective принадлежит Joining Contracts.
- TenantActivationCompleted принадлежит Tenant Lifecycle.
- PlatformUserStatusGranted/Revoked принадлежит Organization Registry / CORE-02 и фиксируется по подтверждённому lifecycle result с учётом CT-001.
- TenantPlacementChanged принадлежит Tenant Placement Registry и не означает TenantActivated.
- DB target readiness не равна tenant activation.
