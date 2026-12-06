# Service Fulfilment — команды и события

**Статус:** логическая семантика; типоспецифичные API/event schemas и реализация Not Run.

## Команды — кандидаты

- RegisterServiceRequest
- AcceptServiceRequest
- RegisterIncident
- RegisterChange
- CreateWorkItem
- AmendWorkItem
- AssignWorkItem
- StartWorkItem
- RecordTaskResult
- CompleteWorkItem
- SubmitWorkResult
- CorrectWorkResult
- CancelWorkItem
- ReopenWorkItem
- ReconcileFulfilmentOperation

Команды проверяют актуальный Contract Terms / Obligation Basis, owner_scope, полномочия и ожидаемую версию. Внешний вызывающий компонент не может произвольно менять tenant scope или источник обязательства.

## События — кандидаты

- ServiceRequestRegistered / Accepted / Rejected
- IncidentRegistered / Resolved
- ChangeRegistered / Approved / Implemented / Rejected
- WorkItemCreated / Amended / Assigned / Started / Completed / Cancelled / Reopened
- TaskCompleted
- WorkResultSubmitted / Corrected
- FulfilmentReconciliationRequired / Reconciled

Событие WorkItemCompleted не означает Service Acceptance, оплату или закрытие финансового обязательства. WorkResultSubmitted означает предъявление результата на оценку, а не принятие результата.



### SLA-relevant events — кандидаты расширения DP-10

Существующие ServiceRequestRegistered, IncidentRegistered и WorkItemStarted могут быть исходными фактами SLA при совпадении договорного mapping и scope. Для однозначного разделения IT-49 предлагаются дополнительные типизированные факты:
- Commands: AcknowledgeServiceRequest, AcknowledgeIncident, RecordWorkaround, RecordServiceRestoration, VerifyIncidentResolution.
- Events: ServiceRequestAcknowledged, IncidentAcknowledged, WorkaroundProvided, ServiceRestored, IncidentResolutionVerified.

IncidentResolved остаётся событием жизненного цикла инцидента и не считается автоматически подтверждением окончательного устранения. WorkItemAssigned и WorkItemCompleted также не подменяют факты фактического старта, восстановления или верифицированного разрешения. Все события DP-10 сохраняют source event ID/revision, occurred_at, recorded_at, actor/authority reference, subject correlation, owner_scope/tenant_id и evidence reference. Их семантика и применимость к метрике определяются договорным mapping DP-09; DP-11 не становится владельцем исходных событий.

## Контракт событий для SLA

Подробные поля, авторитетность и доказательства исходных событий определены в [контракте DP-10 → DP-11](../sla-management/event-contracts.md). DP-10 публикует исходные факты; DP-11 не формирует их от имени исполнения.

## Доставка

Команда/событие содержит operation_id, business_basis_id, contract_id, contract_version, position_id, work_item_id, owner_scope, tenant_id (где применимо), aggregate_version, correlation_id, schema_version, occurred_at и evidence references.

Используются локальная транзакция с Outbox и идемпотентная обработка получателя (Inbox или эквивалент), at-least-once delivery и reconciliation. Exactly-once между доменами не заявляется. Секреты/токены и лишние персональные данные не включаются.
