# Contract Access — команды и события

**Статус:** логическая семантика Accepted; контракты и исполнение Not Run.

## Команды

| Команда | Назначение |
|---|---|
| EvaluateGrantEligibility | Проверить наличие оснований и допустимый scope |
| IssueEmployeeGrant | Создать индивидуальный Grant |
| AmendEmployeeGrant | Изменить scope/срок/условия с новой версией |
| SuspendEmployeeGrant | Временно приостановить назначение |
| RevokeEmployeeGrant | Отозвать назначение |
| ExpireEmployeeGrant | Зафиксировать истечение срока |
| ReconcileGrantState | Сверить конфликтный/неопределённый результат |

Команда не может задавать права шире Entitlement, Authority Decision или Permission. Повтор с тем же idempotency key и payload идемпотентен; иной payload с тем же ключом — конфликт.

## События

- EmployeeGrantEligibilityEvaluated
- EmployeeGrantIssued
- EmployeeGrantAmended
- EmployeeGrantSuspended
- EmployeeGrantRevoked
- EmployeeGrantExpired
- GrantStateReconciliationRequired
- GrantStateReconciled

Событие фиксирует факт DP-06, а не разрешение API на конкретный запрос. Получение события само по себе не открывает доступ.

## Метаданные и доставка

События содержат grant_id, grant_generation, employment_id, grantee/resource-owner organization references, entitlement/authority references and versions, operation_id, correlation_id, schema_version и occurred_at. Секреты, токены и избыточные персональные данные не включаются.

Применяются Outbox/Inbox, at-least-once delivery, идемпотентность и reconciliation. Exactly-once между DP-06, Contract Management, DP-02 и Tenant Business API не заявляется.
