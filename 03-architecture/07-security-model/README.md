# Модель безопасности

Раздел описывает аутентификацию, бизнес-авторизацию, юридические и внутренние полномочия, критические операции, защиту секретов и ключей, аудит, модель угроз и восстановление после компрометации.

## Итоговый baseline Prototype P1\n\n[Security Architecture P1 baseline](../44-security-architecture-p1-baseline.md) — сводная модель границ доверия, аутентификации, серверной авторизации, изоляции, полномочий, критических операций, Workload Identity, секретов, аудита, STRIDE и юридического gate по ПДн. Профильные документы ниже остаются нормативными источниками детальных правил.\n\n## Текущее состояние

Концептуальные модели и правила по основным областям безопасности подготовлены. Полная техническая детализация, C4/UML-представления, доказательства эффективности контролей и результаты PoC остаются открытыми. Наличие описанного контроля не означает его реализацию или проверенную эффективность.

## Основные модели

1. [Авторизация](01-authorization-draft.md) — субъект, организация, контекст, основание, ресурс, действие и актуальность полномочий.
2. [Юридические и внутренние полномочия](02-authority-delegation.md) — МЧД и IAD.
3. [Root Authority](03-root-authority.md) — корневые полномочия и ответственность.
4. [Authority Bootstrap](04-authority-bootstrap.md) — первичная инициализация полномочий.
5. [Separation of Duties](05-separation-of-duties.md) — разделение обязанностей.
6. [Critical Operations Management](06-critical-operations.md) — критические операции и независимые подтверждения.
7. [Technical Root of Trust](07-technical-root-of-trust.md) — технические границы доверия.
8. [Secrets Management](08-secrets-management.md) — секреты и служебные доступы.
9. [Key Management](09-key-management.md) — криптографические ключи.
10. [Service Identity](10-service-identity.md) — идентичность сервисов.
11. [Trusted Deployment](11-trusted-deployment.md) — доверенное развёртывание.
12. [Independent Audit](12-independent-audit.md) — независимые доказательства аудита.
13. [Break Glass](13-break-glass.md) — аварийный доступ.
14. [Compromise Recovery](14-compromise-recovery.md) — восстановление после компрометации.
15. [Threat Model](15-threat-model.md) — STRIDE, активы, границы доверия и направления проверок.
16. [Representation Policy](16-representation-policy.md) — юридическое представительство.
17. [Management Change](17-management-change.md) — смена руководителя и актуализация полномочий.
18. [Power of Attorney Lifecycle](18-power-of-attorney-lifecycle.md) — жизненный цикл доверенностей.
19. [IAD Lifecycle](19-iad-lifecycle.md) — внутреннее делегирование.
20. [Internal Approval & Signing](20-internal-approval-signing.md) — внутреннее согласование и подписание.
21. [Workload Identity и аутентификация служебных компонентов](21-workload-identity-and-service-authentication.md) — bootstrap экземпляров, mTLS, OAuth 2.0, scope и tenant-bound доступ к секретам.
22. [Жизненный цикл Account и синхронизация с IAM](22-account-iam-lifecycle-and-synchronization.md) — владение Account, provision, связывание IAM subject, блокировка, отзыв сессий и восстановление.
23. [Транзакционные гарантии синхронизации Account/IAM](23-account-iam-transactional-guarantees.md) — Outbox/Inbox, идемпотентность, generation, сериализация команд и reconciliation.

Связанное решение: [ADR-024 — Workload Identity](../08-adr/024-workload-identity.md).

## Проверяемые гарантии

- Deny by default и серверная проверка каждого действия.
- Изоляция тенантов и Owner Business.
- Разделение аутентификации, Employment, Permission, юридических полномочий, Entitlement и Grant.
- Актуальность полномочий в момент защищённой записи.
- Отзыв доступа и прекращение сессий.
- Независимость аудита и защита доказательств.
- Отказ при недоступности обязательного защитного механизма.

[К архитектуре](../README.md)
