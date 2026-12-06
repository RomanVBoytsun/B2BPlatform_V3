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

## Безопасность

- Минимальный scope: субъект, employment_id, grantee organization, resource owner, tenant/resource, action, validity и basis references.
- Сотрудник не может выдать Grant сам себе, если это не разрешено отдельной политикой и подтверждением; CRIT/SOD применяется к критическим назначениям.
- Grant не является bearer credential и не заменяет аутентификацию.
- Запрещён прямой доступ к чужой Tenant DB.
- Скачивание защищённого документа повторно проверяет Grant перед первым байтом по действующей политике.
- Аудитирует инициатора, основание, версии, scope, изменение и результат; секреты и токены не записываются.

**Статус реализации:** Not Run. SLO ≤5 минут, конкурентные гонки и критические сценарии требуют PoC/VT.
