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

## Доставка

Команда/событие содержит operation_id, business_basis_id, contract_id, contract_version, position_id, work_item_id, owner_scope, tenant_id (где применимо), aggregate_version, correlation_id, schema_version, occurred_at и evidence references.

Используются локальная транзакция с Outbox и идемпотентная обработка получателя (Inbox или эквивалент), at-least-once delivery и reconciliation. Exactly-once между доменами не заявляется. Секреты/токены и лишние персональные данные не включаются.
