# Production — топология Draft v0.1

![Production](../../03-architecture/diagrams/platform-and-deployment/production.svg)

ARCH-09: единая логическая архитектура. Целевые требования: балансировка Edge; независимое масштабирование Gateway/BFF, Platform API, Tenant API; распределение БД по отдельным отказовым доменам; выделение нагруженных модулей; отказоустойчивые IAM/брокер; отдельное документное/архивное хранилище; внешняя конфигурация и автоматизация. Для критичных PostgreSQL clusters предусматриваются primary + standby в независимых failure domains, quorum/consensus, failover controller и fencing старого primary. Backup/WAL archive размещаются в отдельном административном и отказовом домене. Конкретный HA manager, число узлов/зон, синхронная или асинхронная репликация и DR площадка не выбраны. Kubernetes — исторический кандидат, не утверждён для V2. Количество узлов, экземпляров, кластеров и механизм оркестрации открыты. Нормативные требования: [PostgreSQL HA и отказовые домены](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md).

[Вариант Б Owner Business](../../03-architecture/08-adr/02-owner-business-storage.md): отдельная логическая БД с возможностью переноса на выделенный кластер. Число кластеров и размещение остаются открытыми; схема выше предшествует уточнению.


> **Актуальность:** этот рисунок — Draft v0.1. Канонические логические зоны и ограничения Production определены в [Deployment Model P1](../01-deployment-overview/01-deployment-model-p1.md); физическое число узлов, HA products, orchestrator и DR site остаются открытыми.
