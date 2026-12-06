# ADR-022 — Tenant Placement Registry и управление размещением тенантов

**Статус:** Accepted — логическое архитектурное решение; физическая схема и реализация не подтверждены.  
**Дата фиксации:** 2026-12-06.

## Контекст

Платформе требуется авторитетно определять, в какой Tenant DB размещены данные конкретного tenant_id, какая версия размещения актуальна и какая эпоха имеет право записи. Размещение не должно становиться клиентским параметром или источником произвольных DB endpoints.

## Решение

1. Tenant Placement Registry является модулем Tenant Lifecycle внутри Platform Management API и хранится в Central Owner DB.
2. Отдельный физический микросервис и отдельная БД для Registry этим решением не вводятся.
3. Tenant DB Resolver и Credential Issuer получают placement только через защищённый внутренний API; прямое чтение Central Owner DB запрещено.
4. На tenant_id существует одна актуальная запись размещения; история версий неизменяема для штатных прикладных ролей.
5. Registry хранит tenant_id, db_target_id, placement_version, fencing_epoch, placement_state и ссылки на операцию/доказательства, но не credentials и не connection strings.
6. Изменения выполняются явными командами с idempotency key, ожидаемыми версиями, compare-and-swap (сравнение и условное обновление), конкурентным контролем и Outbox.
7. Registry не объявляет source DB fenced по факту команды Freeze; требуется прямое подтверждение DB-side fence.

## Последствия

- Platform Management API — единственный авторитетный владелец placement.
- Resolver не может выбирать произвольную БД и не полагается на устаревший кэш для новой записи.
- Неизвестное/конфликтующее состояние приводит к fail-closed (отказу при неопределённости).
- OpenAPI 3.1 и физическая ER-модель разрабатываются отдельно.
- Конкурентность, транзакции и Outbox требуют технической детализации и испытаний.

## Не входит в решение

Физическое число кластеров, PostgreSQL HA manager, схема таблиц, индексы, API DTO, TTL кэша и production-топология.

## Связанные документы

- [Tenant Placement Registry](../06-data-model/05-tenant-placement-registry.md)
- [Tenant Placement API и согласованность](../06-data-model/07-tenant-placement-api-and-consistency.md)
- [Перенос Tenant DB и восстановление](../06-data-model/08-tenant-db-migration-and-recovery.md)
- [Workload Identity](../07-security-model/21-workload-identity-and-service-authentication.md)
- [VT-36](../../07-testing-methodology/02-test-specifications/VT-36-database-isolation.md)
