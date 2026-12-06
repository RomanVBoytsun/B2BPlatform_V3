# ADR-026 — Tenant DB Placement Migration и восстановление

**Статус:** Accepted — профиль Prototype; Online CDC и инструменты миграции не выбраны/не проверены.  
**Дата фиксации:** 2026-12-06.

## Контекст

Перемещение Tenant DB между DB targets должно сохранять tenant_id и подтверждённые бизнес-данные, не допускать dual-write, утечки между тенантами или одновременного права записи у source и target. Перенос размещения, миграция схемы и disaster recovery — разные операции.

## Решение

1. Для Prototype обязателен Offline Consistent Copy (согласованная копия с остановкой бизнес-записи): freeze/drain, source fence, database-scoped backup/copy, restore target, validation, Registry CAS, target activation новой fencing_epoch и resume.
2. Online Copy + CDC (онлайн-копирование с захватом изменений) остаётся условным будущим режимом для MVP/Production и допускается только после отдельного PoC, подтверждающего транзакционные границы, полноту объектов и ограничения DDL/sequence/large objects/partitioning.
3. Target не принимает бизнес-запись до завершения validation, публикации placement и активации нового fence.
4. После source fence автоматический rollback запрещён; восстановление выполняется отдельной recovery operation с новой эпохой.
5. Backup/restore, schema migration, placement migration, reactivation и decommissioning остаются разными жизненными циклами.
6. Для восстановления действующего тенанта сохраняется Recovery Gate; восстановленная копия не активирует старые credentials и fencing_epoch.

## Последствия

- Prototype допускает временную недоступность записи ради доказуемой целостности.
- Инструменты backup/restore, совместимость PostgreSQL, критерии сверки, retention и допустимые окна простоя требуют PoC-MOVE-01 и PoC-5.
- RTO ≤ 4 ч / RPO ≤ 1 ч остаются критериями исходного PoC-5, а не измеренными SLA.

## Связанные документы

- [Перенос Tenant DB и восстановление](../06-data-model/08-tenant-db-migration-and-recovery.md)
- [Tenant Placement Registry](../06-data-model/05-tenant-placement-registry.md)
- [Fencing и переключение Tenant DB](../06-data-model/06-fencing-and-tenant-db-cutover.md)
- [PoC-MOVE-01](../../08-development/02-proof-of-concept/poc-tenant-db-migration.md)
- [PoC-5](../../../../08-development/02-proof-of-concept/poc-scenarios-04-05.md)
