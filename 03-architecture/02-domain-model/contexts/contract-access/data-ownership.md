# Contract Access — владение данными, транзакции и безопасность

## Владение данными

| Факт | Авторитетный владелец |
|---|---|
| EmployeeGrant, GrantScope, GrantVersion, GrantRevocation | Contract Access / DP-06 |
| Entitlement и договорные условия | Contract Management соответствующего Owner/Tenant Business |
| Authority Decision, МЧД, IAD | Authority & Access / DP-02 |
| Role/Permission | CORE-04 |
| Person/Account/Employment | Identity & Employment / DP-01 |
| GuestAccessRequest и Guest Access Decision | Cross-Tenant Access / DP-07 |
| TenantState/tenant_id/Placement | Tenant Lifecycle / Placement Registry |
| Фактический доступ к ресурсу | API владельца ресурса |
| Неизменяемое доказательство действий | Independent Audit |

## Транзакционные гарантии

1. Создание/изменение/отзыв Grant, grant_generation и Outbox intent фиксируются одной локальной транзакцией DP-06.
2. Конкурирующие операции над grant_id сериализуются с ожидаемой grant_generation.
3. Изменение Entitlement, Employment или Authority Decision не переписывает Grant молча: событие/проверка инициирует переоценку затронутых назначений.
4. Отзыв Grant сначала фиксируется авторитетно в DP-06; API владельца ресурса обязан отказать по актуальному состоянию в пределах SLO ≤5 минут.
5. При невозможности подтвердить актуальность Grant/Entitlement/Employment/Permission обязательная операция получает Deny.
6. Повторные и устаревшие события не восстанавливают Revoked/Expired Grant.
7. Для критической записи Grant и полномочия перепроверяются непосредственно перед commit; проверка только на старте запроса недостаточна.
8. Независимые Grant других Employment/организаций не отзываются каскадно без отдельного основания.
9. Неизвестный результат внешнего уведомления требует reconciliation; transport ACK не равен распространённому отзыву.

## One-Operation Grant Confirmation — кандидат CA-08

DP-06 может предоставлять короткоживущее однооперационное подтверждение собственного EmployeeGrant/GrantGeneration. Подтверждение связывается с сотрудником, действием, объектом, scope и версией; применяется не позднее 5 секунд до проверки под локальной блокировкой защищаемой записи согласно Приложению G.4. Оно не резервирует Grant и не гарантирует актуальность Employment или Authority Decision.

Отзыв Grant и защищённая запись должны блокировать одну и ту же локальную строку полномочия в каждой затронутой БД; порядок локальной фиксации определяет результат по G.1. Координатор много-БД отзыва ожидает все подтверждения по G.4. Состояния Consumed/Released/Expired для distributed lease не вводятся.

**Статус:** архитектурная специализация CA-08 по Приложению G; DP-06 пока не подтверждён как реализующий однооперационное подтверждение и локальную сериализацию. Employment DP-01 и Authority Decision DP-02 остаются отдельными основаниями. Для CT-014 Entitlement DP-09 находится в Owner Business DB и проверяется локально в транзакции DP-12. См. [DP-12 Authorization Commit Confirmation](../service-acceptance/authorization-commit-confirmation.md) и [Приложение G](../../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md).

## Безопасность

- Минимальный scope: субъект, employment_id, grantee organization, resource owner, tenant/resource, action, validity и basis references.
- Сотрудник не может выдать Grant сам себе, если это не разрешено отдельной политикой и подтверждением; CRIT/SOD применяется к критическим назначениям.
- Grant не является bearer credential и не заменяет аутентификацию.
- Запрещён прямой доступ к чужой Tenant DB.
- Скачивание защищённого документа повторно проверяет Grant перед первым байтом по действующей политике.
- Аудитирует инициатора, основание, версии, scope, изменение и результат; секреты и токены не записываются.

**Статус реализации:** Not Run. SLO ≤5 минут, конкурентные гонки и критические сценарии требуют PoC/VT.
