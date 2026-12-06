# Tenant Lifecycle — владение данными, транзакции и безопасность

## Владение данными

| Данные/факт | Авторитетный владелец | Граница |
|---|---|---|
| organization_id, IdentityMatch | Organization Registry / CORE-02 | Tenant Lifecycle использует ссылку |
| CT-001, Contract Basis | Joining Contracts | Tenant Lifecycle не изменяет юридические факты |
| PlatformUserStatus | Organization Registry / CORE-02 | Обновляется по подтверждённому lifecycle result и правилам JC-307/308 |
| tenant_id, TenantState, lifecycle_version | Tenant Lifecycle | Единственный источник истины технического жизненного цикла |
| Lifecycle Operation / Workflow state | Tenant Lifecycle | Версии, идемпотентность, Operation Guard и reconciliation |
| tenant_id → DB target, placement_version, fencing_epoch | Tenant Placement Registry | Отдельный агрегат/история; ADR-022 |
| DB credentials, secrets, connection pools | соответствующие Credential/Secrets/Pool components | Tenant Lifecycle получает только readiness/operation references |
| Person, Account, Employment | Identity & Employment | В Tenant Lifecycle — только ссылки/результаты |
| IAM credentials/sessions | IAM / Keycloak | Не копируются в Tenant Registry |
| фактические ресурсы DB/backup/storage/jobs | соответствующие Resource Workers/Infrastructure | Исполнитель подтверждает факт; Tenant Lifecycle фиксирует результат |
| хозяйственные данные | Tenant Business / соответствующий Tenant DB | Не принадлежат Tenant Lifecycle |
| документы, legal hold и audit evidence | Document Storage / Retention & Export / Independent Audit по их ответственности | Decommissioning не обходит политики |

## Транзакционные гарантии

1. Изменение TenantState, lifecycle_version, Lifecycle Operation и Outbox intent фиксируются одной локальной транзакцией авторитетного хранилища Tenant Lifecycle.
2. Конкурирующие операции над tenant_id защищаются Operation Guard и ожидаемой lifecycle_version; для одной пары tenant_id допускается только одна конфликтующая активная lifecycle operation.
3. Повтор команды с тем же idempotency key и тем же payload возвращает/продолжает исходную операцию; другой payload с тем же ключом — конфликт.
4. Внешний ресурсный эффект не является частью локальной транзакции. Его результат подтверждается по operation_id и readiness evidence; неопределённость ведёт к reconciliation.
5. Tenant Lifecycle не объявляет placement active без Registry CAS и подтверждённого DB-side fencing, где оно требуется.
6. Устаревшие команды и результаты с меньшей lifecycle_version не изменяют актуальное состояние.
7. При отмене Provisioning/Reactivation ресурсы компенсируются контролируемо; Cancelled фиксируется только после обязательных действий отмены.
8. Decommissioned фиксируется только после всех обязательных Gate и подтверждения фактического вывода ресурсов. Запрос удаления или успешное удаление одной БД не достаточно.
9. Публикация TenantActivationCompleted и междоменное обновление PlatformUserStatus не являются одной распределённой транзакцией; применяются Outbox/Inbox, идемпотентность и сверка.
10. Placement migration и recovery выполняются по собственным операциям и fencing epoch, не меняя TenantState автоматически.

## Безопасность

- Служебные команды принимаются только от аутентифицированных Workload Identities с минимальными scope.
- Внешний клиент не может передать произвольный db_target_id, tenant endpoint, fencing_epoch или DB credentials.
- TenantState и tenant_id проверяются на сервере; Tenant DB Resolver использует только авторитетный Placement API.
- Защитная блокировка выполняется без ожидания завершения обычной фоновой операции, но не нарушает fencing/commit guarantees.
- Decommissioning требует подтверждённого основания, CRIT/SOD, legal hold/retention checks и независимого аудита.
- Ошибка, конфликт или неизвестная готовность — fail-closed для активации и открытия бизнес-записи.
- Аудит содержит инициатора, основание, версии, operation_id, результаты и ссылки на доказательства, но не секреты/токены.

**Статус реализации:** Not Run. Логические гарантии требуют PoC и проверок VT; этот паспорт не подтверждает фактическую работу worker, DB fence, удаления или восстановления.
