# Contractor Directory — DDD-паспорт

**Статус:** Accepted — логическая модель DP-08 и разделение экземпляров; физическая реализация и PoC не подтверждены.

## Назначение и границы

Contractor Directory (справочник контрагентов) ведёт локальные хозяйственные карточки организаций и иных контрагентов конкретного хозяйственного контура. Одна общая доменная модель применяется в двух типах размещения:
- Owner Business — отдельный локальный каталог Владельца в Owner Business DB;
- Tenant Business — отдельный каталог каждого Пользователя в его Tenant DB.

Это не один общий каталог и не одна общая БД. Каждая карточка принадлежит ровно одному локальному владельцу/контексту.

DP-08 не владеет:
- глобальным organization_id, ExternalIdentifier и IdentityMatch — Organization Registry / DP-03;
- CT-001 и членством Пользователя — Joining Contracts;
- tenant_id и состоянием тенанта — Tenant Lifecycle;
- договорами и Entitlement — Contract Management соответствующего контура;
- EmployeeGrant — Contract Access / DP-06;
- гостевыми заявками — Cross-Tenant Access / DP-07;
- Person/Account/Employment и юридическими полномочиями.

## Комплект паспорта

- [Доменная модель](domain-model.md).
- [Команды и события](commands-events.md).
- [Контракты и зависимости](context-contracts.md).
- [Владение данными, транзакции и безопасность](data-ownership.md).
- [Оценка сервисной границы](service-boundary-assessment.md).

## Канонические источники

- [Организационная модель OM-01–09](../../02-contract-model/03-organizational-model.md).
- [Organization Registry / DP-03](../../01-ddd-foundations/25-organization-registry-model.md).
- [Матрица владения данными](../../01-ddd-foundations/17-data-ownership-source-of-truth.md).
- [C4 Container View](../../../01-c4/02-containers/README.md).

## Открытые вопросы

Минимальный набор полей P1, классификаторы, источники внешнего обогащения, правила локального поиска/дедупликации, аудит изменений, политики ПДн, схемы API и PoC требуют дальнейшей детализации. Испытания — Not Run.
