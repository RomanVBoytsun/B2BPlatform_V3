# ADR-024 — Workload Identity и аутентификация служебных компонентов

**Статус:** Accepted — архитектурный профиль; продукт PKI/CA и PoC не выбраны/не выполнены.  
**Дата фиксации:** 2026-12-06.

## Контекст

Служебные компоненты и отдельные экземпляры приложений должны подтверждать собственную идентичность. Общий долгоживущий секрет в образе контейнера не обеспечивает независимый отзыв экземпляра и не связывает доступ с доверенным развёртыванием.

## Решение

1. Разделяются Service Identity (логическая идентичность компонента), Workload Identity (идентичность конкретного исполняемого экземпляра) и Service Credential (сертификат/ключ/токен).
2. Базовый транспортный профиль внутренних вызовов — mTLS (взаимная TLS-аутентификация) с отдельным краткоживущим сертификатом на workload instance.
3. OAuth 2.0 Client Credentials используется для прикладной авторизации с audience/scope и привязкой токена к mTLS identity, когда API требует token-based policy.
4. Private Key JWT допускается как контролируемая альтернатива; общий долгоживущий Client Secret не является базовым механизмом.
5. Bootstrap identity связан с доверенным deployment authorization, environment, service_id, deployment_id и artifact_digest. Атрибуты из клиентских headers не являются доказательством идентичности.
6. Tenant DB credential выдаётся отдельно, только после проверки Workload Identity, tenant scope и актуального placement; он связан с tenant_id, db_target_id и fencing_epoch.
7. Keycloak 26.8.2 выбран для IAM людей/OAuth 2.0; OpenBao 2.7.3.3 выбран как базовый Secrets Management/PKI-кандидат для P1. PoC-WI-01 проверяет связку; ни один продукт не считается автоматически корнем доверия Workload Identity. Ни один продукт автоматически не считается корнем доверия Workload Identity.

## Последствия

- Нужны отдельные процедуры bootstrap, ротации и отзыва сертификатов, токенов, DB credentials и открытых соединений.
- Prototype может использовать локальный доверенный агент на выделенной VM; защита от root/hypervisor compromise этим не доказывается.
- Конкретные PKI/CA, agent, TTL, SLO отзыва и интеграции проверяются в PoC-WI-01.

## Связанные документы

- [Workload Identity и аутентификация служебных компонентов](../07-security-model/21-workload-identity-and-service-authentication.md)
- [Service Identity](../07-security-model/10-service-identity.md)
- [Secrets Management](../07-security-model/08-secrets-management.md)
- [PoC-WI-01](../../08-development/02-proof-of-concept/poc-workload-identity.md)
