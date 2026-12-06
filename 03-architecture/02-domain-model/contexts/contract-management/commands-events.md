# Contract Management — команды и события

**Статус:** логическая семантика Accepted; API/event schemas и исполнение Not Run.

## Команды — кандидаты

- RegisterContract
- RegisterContractParty
- SubmitContractForVerification
- RecordContractApproval
- RecordContractSignature
- RegisterContractDocument
- AddContractPosition
- AmendContractPosition
- RegisterContractVersion
- ScheduleContractVersion
- ActivateContractVersion
- SupersedeContractVersion
- SuspendContract
- TerminateContract
- CorrectContractRecord
- EvaluateContractEntitlement
- ReconcileContractRepresentations

Команды принимаются только в локальном хозяйственном контуре, имеющем право вести договор. Юридическое событие (подписание/вступление в силу/расторжение) требует доказательства и полномочного инициатора. Команда ActivateContractVersion не должна обходить обязательные проверки даты действия, подписания и противоречий.

## События — кандидаты

- ContractRegistered
- ContractPartyRegistered
- ContractSubmittedForVerification
- ContractApproved
- ContractSigned
- ContractDocumentRegistered
- ContractPositionAdded / ContractPositionAmended
- ContractVersionRegistered
- ContractVersionScheduled
- ContractVersionActivated
- ContractVersionSuperseded
- ContractSuspended / ContractTerminated
- ContractEntitlementEvidencePublished
- ContractRepresentationReconciliationRequired
- ContractRepresentationReconciled

События отражают подтверждённые факты конкретного Contract Management instance и содержат contract_id, contract_type, contract_version, owner_scope, operation_id, correlation_id, schema_version, effective_from/effective_until и evidence reference.

Публикация выполняется через Outbox/Inbox либо эквивалент, at-least-once delivery, идемпотентность и reconciliation. Exactly-once между разными хозяйственными контурами не заявляется.

## Ограничения

- Событие ContractSigned не означает автоматическое создание WorkItem или EmployeeGrant.
- ContractVersionActivated не переписывает исторические обязательства и результаты исполнения.
- ContractTerminated не означает автоматическое удаление Tenant, ContractorCard, документов или истории.
- Повторная/устаревшая команда не должна активировать более старую версию условий.
