# Prototype — топология Draft v0.1

![Prototype](../../03-architecture/diagrams/platform-and-deployment/prototype.svg)

[Согласованный профиль](README.md): Ubuntu 24.04 LTS, 4 vCPU, 16 GiB, SSD 40 GB + отдельный SSD от 150 GB, /srv/b2bplatform/docker, UTC, SSH из административной сети/VPN. Предлагается Docker Engine + Compose, один физический сервер, один кластер PostgreSQL как вариант. Edge, SPA, Gateway, BFF, IAM, Management, Business API, Workers, RabbitMQ, PostgreSQL, аудит, наблюдаемость, документы. Внешний backup вне отказового домена — предложение.

## Расчётная гипотеза RAM

![Бюджет памяти](../../03-architecture/diagrams/platform-and-deployment/ram-budget.svg)

| Компонент | GiB |
|---|---:|
| Ubuntu / Docker | 2 |
| PostgreSQL | 3 |
| IAM | 1.5 |
| Backend / BFF / Workers | 3.5 |
| RabbitMQ | 0.75 |
| Audit / Observability | 2.5 |
| Edge / Frontend | 0.25 |
| Резерв | 2.5 |
| Всего | 16 |

Не замеры и не лимиты контейнеров. 4 vCPU — конкуренция ресурсов; один сервер/кластер — общий отказовый домен. При росте 50 ГБ/год × 10 тенантов до 500 ГБ/год без накладных расходов; 150 GB не гарантируют полный MVP. SLO 99,9% не подтверждён. Нагрузочные испытания необходимы.

Согласован [вариант Б](../../03-architecture/08-adr/02-owner-business-storage.md): общий экземпляр PostgreSQL, отдельные Central Owner DB, Owner Business DB и Tenant DB. Раздельные подключения, миграции, резервное копирование и восстановление; общий отказовый домен. Ресурсный бюджет выше не пересчитан и требует проверки. Схема выше предшествует уточнению.


> **Актуальность:** этот рисунок и расчёт RAM — исторический Draft v0.1, не каноническая deployment topology после этапа 11. Использовать [Deployment Model P1](../01-deployment-overview/01-deployment-model-p1.md); ресурсный бюджет требует пересчёта и не является подтверждённым лимитом.
