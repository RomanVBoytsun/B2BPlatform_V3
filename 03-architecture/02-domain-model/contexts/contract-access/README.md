# Contract Access — DDD-паспорт

**Статус:** Accepted — логическая граница DP-06; физический сервис и реализация не утверждены.

## Назначение и границы

Contract Access (договорный доступ) управляет индивидуальными хозяйственными Grant сотрудникам организаций в рамках подтверждённого договорного основания. Контекст владеет жизненным циклом Grant, его scope, версией, отзывом и историей.

Не входит:
- хозяйственное Entitlement и его договорные условия — Contract Management соответствующего Owner/Tenant Business контура;
- юридические полномочия Root Authority, МЧД и IAD — Authority & Access / DP-02;
- системные Role/Permission — CORE-04;
- гостевые заявки и согласия владельца ресурса — Cross-Tenant Access / DP-07;
- аутентификация и технические сессии — IAM;
- фактическое исполнение серверной авторизации — API владельца ресурса.

## Комплект паспорта

- [Доменная модель](domain-model.md).
- [Команды и события](commands-events.md).
- [Контракты и зависимости](context-contracts.md).
- [Владение данными, транзакции и безопасность](data-ownership.md).
- [Оценка сервисной границы](service-boundary-assessment.md).

## Канонические основания

- [Модель авторизации](../../../07-security-model/01-authorization-draft.md).
- [DP-02 Authority & Access](../../01-ddd-foundations/19-ddd-domain-passports.md).
- [DP-09 Contract Management](../../01-ddd-foundations/19-ddd-domain-passports.md).
- [CT-001](../../02-contract-model/05-joining-contract.md) — правила прекращения/замены и сохранения независимых отношений.
- [Матрица владения данными](../../01-ddd-foundations/17-data-ownership-source-of-truth.md).

## Открытые вопросы

Точная модель агрегата, уникальные ограничения, конкурентный отзыв, атомарность критической записи, схемы API/events, ACL, эксплуатационный SLO и PoC остаются открытыми. Испытания — Not Run.
