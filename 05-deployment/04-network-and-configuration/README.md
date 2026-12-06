# Сеть и конфигурация

Сетевые границы, маршрутизация, параметры окружений и управление конфигурацией.

Архитектурные требования к сетевой изоляции PostgreSQL и запрету прямого доступа Gateway/BFF и клиентских сетей закреплены в [модели изоляции БД и маршрутизации к БД тенанта](../../03-architecture/06-data-model/02-database-isolation-and-tenant-resolution.md). Для PostgreSQL HA дополнительно выделяются и ограничиваются сетевые потоки: app-to-primary, replication, quorum/consensus, HA control, backup/WAL archive и administrative access. Потоки replication/quorum не доступны публичным и пользовательским сетям; backup identities не имеют runtime DB privileges. Конкретные CIDR, порты, firewall/security groups, сетевые сегменты и правила окружений предстоит спроектировать; они не утверждены. Нормативная модель: [PostgreSQL HA и отказовые домены](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md).

[К модели развёртывания](../README.md)
