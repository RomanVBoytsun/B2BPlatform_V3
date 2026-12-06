# Инфраструктура и эксплуатация

IaC, инструкции развёртывания, обновления, диагностики и восстановления.

## Архитектурная основа

- [PostgreSQL HA и отказовые домены](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md) — primary/standby, quorum, fencing, backup/WAL/PITR, DR и failback.
- [Перенос Tenant DB и восстановление](../../03-architecture/06-data-model/08-tenant-db-migration-and-recovery.md) — tenant-level Recovery Gate и перенос между DB targets.
- [Compromise Recovery](../../03-architecture/07-security-model/14-compromise-recovery.md) — восстановление доверия после компрометации.

## Обязательные runbooks к разработке

- PostgreSQL primary failover и fencing старого primary;
- quorum loss, network partition и безопасный отказ;
- восстановление standby и reseed;
- backup/WAL archive failure и проверка chain;
- PITR cluster и извлечение одной Tenant DB;
- DR и контролируемый failback;
- восстановление Placement Registry и fencing_epoch;
- компрометация backup, DBA identities или ключей.

Статус реализации и технических испытаний: Not Verified / Not Run. Конкретные HA manager, backup tools, IaC и физические узлы не выбраны.

[К модели развёртывания](../README.md)
