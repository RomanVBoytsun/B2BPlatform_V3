# Production

Второй этап — перенос платформы с одномашинного прототипа на полноценную IT-инфраструктуру.

Промышленная топология, ресурсы, масштабирование и физические отказовые домены подлежат детализации на основании требований, архитектуры, технологического стека и результатов проверок прототипа. Логическая модель PostgreSQL HA, quorum, backup/WAL/PITR и DR закреплена в [архитектуре PostgreSQL HA](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md); физические узлы и продукты не выбраны.

Статус: логическая модель Production и требования к отказовым доменам определены в [Deployment Model P1](../01-deployment-overview/01-deployment-model-p1.md); этап 12 закрыт. Физические узлы, HA manager, orchestrator, сетевые CIDR/ports, sizing и DR site не выбраны и требуют последующей детализации.

[Переход между окружениями](../07-environment-transition/README.md) · [К модели развёртывания](../README.md)

[Топология Production — Draft](01-topology-draft.md) · [Архитектура PostgreSQL HA и отказовых доменов](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md)
