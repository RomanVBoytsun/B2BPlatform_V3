# Эксплуатация данных

Размещение БД, миграции, резервное копирование, восстановление и жизненный цикл данных.

## Архитектурная основа

- [Перенос Tenant DB, синхронизация, cutover и восстановление](../../03-architecture/06-data-model/08-tenant-db-migration-and-recovery.md) — разделение schema migration, placement migration и disaster recovery; Offline Consistent Copy для Prototype; Online Copy + CDC как условный будущий режим.
- [Tenant Placement Registry](../../03-architecture/06-data-model/05-tenant-placement-registry.md) — авторитетное размещение и версии.
- [Fencing и переключение Tenant DB](../../03-architecture/06-data-model/06-fencing-and-tenant-db-cutover.md) — защита единственного writer.
- [PostgreSQL HA и отказовые домены](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md) — cluster HA, quorum, backup/WAL/PITR, tenant restore и DR.
- [PoC-4/5](../../08-development/02-proof-of-concept/poc-scenarios-04-05.md) — миграции схемы и аварийное восстановление.
- [PoC-MOVE-01](../../08-development/02-proof-of-concept/poc-tenant-db-migration.md) — перенос Tenant DB между DB targets.

## Область дальнейшей детализации

- физические backup/restore runbooks и шифрование копий;
- расписания, retention и независимость отказовых доменов;
- инвентаризация схем, drift detection и миграционные окна;
- CDC/replication только при отдельном выборе online-режима;
- мониторинг lag, checksum, времени копирования и cutover;
- процедуры recovery, ручного вмешательства и уничтожения устаревших копий.

Статус реализации и технических испытаний: Not Verified / Not Run. Наличие архитектурной модели не подтверждает готовность стенда или работоспособность backup/restore.

[К модели развёртывания](../README.md)
