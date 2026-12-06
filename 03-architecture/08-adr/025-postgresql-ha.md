# ADR-025 — PostgreSQL HA и отказовые домены

**Статус:** Accepted — логическая модель; физическая топология, HA manager и PoC не подтверждены.  
**Дата фиксации:** 2026-12-06.

## Контекст

Prototype использует один PostgreSQL instance с отдельными логическими БД. Это общий физический, административный и отказовый домен. Production требует отдельного проектирования доступности, восстановления и ограничения радиуса отказа.

## Решение

1. Логическое разделение Central Owner DB, Owner Business DB, IAM DB и Tenant DB сохраняется независимо от физической топологии.
2. Для Production критичные PostgreSQL clusters проектируются по паттерну единственного Primary, Standby в независимом failure domain, quorum/consensus, failover controller и fencing старого Primary.
3. Promotion Standby запрещён, пока fencing прежнего Primary не подтверждён. При неоднозначности действует fail-closed.
4. Backup и WAL archive находятся в отдельном административном и отказовом домене; backup считается пригодным только после фактического restore.
5. PITR и восстановление отдельной Tenant DB из общего cluster backup выполняются через изолированную recovery environment и Recovery Gate.
6. Cluster-level fencing не заменяет tenant-level fencing при переносе Tenant DB; оба механизма проверяются совместно.
7. Синхронная/асинхронная репликация, количество узлов/зон и целевые RTO/RPO выбираются по NFR и измерениям.

## Последствия

- Prototype не объявляется HA и не обещает автоматический failover.
- Patroni, etcd/Consul и другие средства остаются кандидатами, а не утверждённым стеком.
- Нужны PoC-HA-01, restore drills, runbooks, мониторинг и доказательства реальных отказовых доменов.

## Связанные документы

- [PostgreSQL HA и отказовые домены](../06-data-model/09-postgresql-ha-and-failure-domains.md)
- [Tenant DB migration and recovery](../06-data-model/08-tenant-db-migration-and-recovery.md)
- [Production topology](../../05-deployment/03-production/01-topology-draft.md)
- [PoC-HA-01](../../08-development/02-proof-of-concept/poc-postgresql-ha.md)
