# Tenant Lifecycle — межконтекстные контракты

Направления показывают предоставление авторитетных фактов, а не обязательно синхронные вызовы. Протоколы, схемы и формальные DDD relationship types остаются открытыми.

| ID | Источник → получатель | Контракт/смысл | Обязательные правила |
|---|---|---|---|
| CC-04 | Joining Contracts → Tenant Lifecycle | Applicable Contract Basis / основание CT-001 | contract_id, organization_id, contract version, effective status/time, termination/replacement status, verification/evidence reference; Effective не активирует tenant автоматически |
| CC-05 | Tenant Lifecycle → Joining Contracts | Provisioning/Reactivation/Termination Outcome | tenant_id, operation_id, lifecycle_version, outcome, readiness/activation/termination evidence; транспортный ACK не равен результату |
| CC-09 | Tenant Lifecycle → Organization Registry | Подтверждённый lifecycle result для PlatformUserStatus | organization_id, tenant_id, operation_id, lifecycle_version, result type, applicable contract reference/version; CORE-02 идемпотентно фиксирует Granted/Revoked по JC-307/308 |
| TL-CC-01 | Organization Registry → Tenant Lifecycle | Organization Reference и PlatformUserStatus | organization_id, identity verification/status, PlatformUserStatus version; не заменяет CT-001 |
| TL-CC-02 | Identity & Employment → Tenant Lifecycle | Account/Employment readiness references | account/person/employment references и применимые статусы; Tenant Lifecycle не владеет кадровыми данными |
| TL-CC-03 | Authority & Access / Contract Access → Tenant Lifecycle | Authority/Grant/Permission decision | актуальная полномочная сторона, назначение администратора, допустимые операции и scope |
| TL-CC-04 | Tenant Lifecycle → Tenant Placement Registry | Prepare/Activate/Retire placement operation | tenant_id, operation_id, expected placement_version/fencing_epoch, target policy; только Registry владеет placement |
| TL-CC-05 | Tenant Placement Registry / Resource Workers → Tenant Lifecycle | Placement and resource readiness evidence | target/version/epoch, fencing proof, readiness outcome, resource operation reference |
| TL-CC-06 | Tenant Lifecycle → Resource Workers | Ограниченная команда создать/подготовить/приостановить/восстановить/вывести ресурс | tenant_id, operation_id, lifecycle_version, desired operation; worker не меняет авторитетный TenantState |
| TL-CC-07 | Tenant Lifecycle → Contract Document Access / Retention & Export | Разрешённый export/retention/decommission request | owner, tenant scope, legal hold, document/audit references, approval evidence; не означает прямое удаление документов |
| TL-CC-08 | Critical Operations Management → Tenant Lifecycle | C2/C3/CE approval reference | операция и версия параметров, независимые подтверждения; не создаёт само по себе право на исполнение |

## Принципы

1. Tenant Lifecycle — единственный владелец TenantState и lifecycle_version.
2. Joining Contracts владеет CT-001; Tenant Lifecycle получает Contract Basis и не меняет юридические факты.
3. Organization Registry владеет PlatformUserStatus; он меняется только по подтверждённому результату lifecycle и правилам CT-001.
4. Tenant Placement Registry владеет placement_version/fencing_epoch и DB target; Tenant Lifecycle не подменяет DB-side fence.
5. Resource Workers исполняют ограниченные команды и возвращают доказательства; они не устанавливают TenantState напрямую.
6. При неопределённом/конфликтном результате выполняется reconciliation по авторитетным версиям, а не слепое повторное переключение.
