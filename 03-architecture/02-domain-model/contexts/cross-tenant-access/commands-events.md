# Cross-Tenant Access — команды и события

**Статус:** логическая семантика Accepted; API/event schemas и исполнение Not Run.

## Команды

- SubmitGuestAccessRequest
- ValidateGuestAccessRequest
- ApproveGuestAccessRequest
- RejectGuestAccessRequest
- RevokeGuestAccessDecision
- ExpireGuestAccessDecision
- CancelGuestAccessRequest
- ReconcileGuestAccessRequest

Команды проверяют полномочия согласующего, целевой tenant/resource, scope и самостоятельное основание субъекта. Команда Approve не создаёт Grant и не открывает доступ.

## События

- GuestAccessRequested
- GuestAccessRequestValidated
- GuestAccessApproved
- GuestAccessRejected
- GuestAccessDecisionRevoked
- GuestAccessDecisionExpired
- GuestAccessRequestCancelled
- GuestAccessReconciliationRequired

Каждое событие отражает зафиксированный факт DP-07, содержит request_id, request_version, tenant_id, resource owner, subject reference, scope, operation_id, correlation_id и schema_version. Секреты/токены не передаются.

Применяются Outbox/Inbox, at-least-once delivery, идемпотентность и reconciliation. GuestAccessApproved является доказательством согласия в указанном scope, не самостоятельным разрешением на чтение/запись.
