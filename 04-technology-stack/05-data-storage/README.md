# Хранение данных

## Выбранный стек P1

- PostgreSQL 18.7 для Central Owner DB, Owner Business DB, каждой Tenant DB, IAM DB и отдельной технической Temporal Persistence DB.
- Npgsql EF Core provider 10.x / EF Core 10.x.
- S3-compatible Object Storage; MinIO AIStor Enterprise — preferred candidate, лицензия и PoC обязательны.
- Audit Storage: WORM Object Lock и отдельная поисковая копия OpenSearch.

PostgreSQL 19 не входит в стартовый baseline: major выпущен недавно; переход после проверки драйверов, расширений, миграций и backup/restore. MinIO OSS community edition не использовать — она больше не сопровождается.

Temporal Persistence DB хранит только техническую историю исполнения Temporal (workflow history, task queues, timers, visibility metadata); бизнес-определения и карточки ProcessInstance остаются в Owner/Tenant DB. Доступ к Temporal DB имеет только Temporal Server identity; бизнес-приложения не выполняют прямой SQL к ней.\n\n## Архитектурные требования

- Раздельные логические БД и отдельные service identities сохраняются.
- Межконтурные FK запрещены; только ID/version и API/events.
- Документные бинарные версии отделены от бизнес-метаданных.
- Document Storage и Audit WORM имеют раздельные credentials, retention и административные роли.
- WORM не считается подтверждённым до PoC; MinIO AIStor Free не считается заменой защищённому хранилищу без подтверждения шифрования и функций.
- Backup + WAL + PITR и tenant-level restore проверяются фактически.

[Data Architecture P1](../../03-architecture/43-data-architecture-p1-baseline.md) · [Technology Stack P1](../10-p1-technology-baseline.md)
