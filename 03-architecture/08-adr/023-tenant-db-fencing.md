# ADR-023 — DB-side Fencing и безопасное переключение Tenant DB

**Статус:** Accepted — логический механизм; PostgreSQL PoC и реализация не подтверждены.  
**Дата фиксации:** 2026-12-06.

## Контекст

При переносе Tenant DB старый процесс может сохранять открытое PostgreSQL-соединение и прежние credentials. Одного обновления Registry, отзыва секрета или инвалидирования connection pool недостаточно для доказательства запрета записи.

## Решение

1. Для каждого tenant_id, db_target_id и fencing_epoch применяется отдельная PostgreSQL LOGIN identity, уникальная в пределах PostgreSQL instance/cluster.
2. В каждой Tenant DB действует защищённый DB-side WriteGuard (проверка права записи внутри БД), который использует аутентифицированный session_user и актуальное состояние TenantWriteFence.
3. Проверка записи и бизнес-изменение выполняются в одной транзакции; guard удерживает блокировку строки fence до завершения транзакции.
4. Cutover получает конфликтующую блокировку той же строки, ждёт ранее допущенные транзакции, отключает старую эпоху и фиксирует fence.
5. Target получает право записи только после подтверждения source fence, проверки данных, публикации новой placement version и активации новой LOGIN identity.
6. При неопределённости обе стороны остаются закрыты для записи. Dual-write и автоматический rollback после source fence запрещены.
7. Runtime identity не владеет служебными объектами guard и не может обходить его привилегиями владельца, администратора или replication.

## Последствия

- Смена пароля той же LOGIN role не считается fencing.
- Отзыв credentials и закрытие пулов дополняют, но не заменяют DB-side guard.
- Точная SQL-реализация, уровни изоляции, покрытие всех writable объектов, partitioning, COPY, HA и производительность требуют PoC-FENCE-01.
- Защита не распространяется на злонамеренный PostgreSQL superuser/администратора хоста; эти риски ограничиваются отдельной моделью привилегий и аудитом.

## Связанные документы

- [Fencing и переключение Tenant DB](../06-data-model/06-fencing-and-tenant-db-cutover.md)
- [Tenant Placement Registry](../06-data-model/05-tenant-placement-registry.md)
- [Service Identity и PostgreSQL roles](../06-data-model/03-service-identities-and-postgresql-roles.md)
- [PoC-FENCE-01](../../08-development/02-proof-of-concept/poc-writeguard-fencing.md)
- [VT-36-J](../../07-testing-methodology/02-test-specifications/VT-36-database-isolation.md)
