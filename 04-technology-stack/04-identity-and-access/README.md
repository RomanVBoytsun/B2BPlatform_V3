# IAM и управление доступом

## Выбранный стек P1

- Keycloak 26.8.2 — human IAM, OIDC/OAuth 2.0, login и sessions.
- OpenBao 2.7.3.3 — preferred secrets/PKI manager; фактическая интеграция требует PoC-WI-01.
- Workload Identity: mTLS с отдельным краткоживущим сертификатом экземпляра; OAuth 2.0 Client Credentials с audience/scope и привязкой к mTLS identity.

Keycloak не является корнем доверия Workload Identity. OpenBao не подтверждает происхождение workload без доверенного deployment bootstrap.

## Архитектурные требования

- Account авторитетен в CORE-04; IAM владеет credentials и sessions.
- JWT не является бизнес-разрешением; сервер проверяет Account, Employment, Tenant, Entitlement, Permission, Grant и Authority.
- Служебные identity отделены от пользовательских.
- Секреты/DB credentials не хранятся в конфигурации, Git или логах.
- Отзыв Account/Grant и сессий идёт по согласованным generation/reconciliation правилам.

## Проверки

PoC-3: Organizations, единая Account, session revoke. PoC-WI-01: OpenBao auth/PKI, mTLS-bound tokens, tenant-bound PostgreSQL credentials, ротация и отзыв действующих соединений.

[Technology Stack P1](../10-p1-technology-baseline.md) · [PoC-WI-01](../../08-development/02-proof-of-concept/poc-workload-identity.md)
