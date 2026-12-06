# Contract Access — доменная модель

## Концептуальные объекты

| Объект | Назначение |
|---|---|
| EmployeeGrant | Индивидуальное право сотрудника на ресурс и действие |
| GrantScope | Организация, tenant/resource scope, ресурс и действие |
| GrantBasis | Ссылка на Entitlement, Authority Decision и другие применимые основания |
| GrantVersion | Версия и история изменений назначения |
| GrantRevocation | Индивидуальный отзыв с основанием и временем действия |
| GrantEvaluation | Результат проверки применимости Grant к запросу |

## Кандидат агрегата

**Grant aggregate (агрегат Grant)** — владеет одним индивидуальным назначением и его переходами. Кандидатные поля:
- grant_id;
- person_id, account_id и обязательный employment_id;
- grantee_organization_id;
- resource_owner_organization_id и tenant_id, если применимо;
- entitlement_reference/version;
- authority_decision_reference/version;
- resource_type/resource_id;
- permitted_action set;
- valid_from/valid_until;
- grant_generation;
- status (Pending, Active, Suspended, Revoked, Expired);
- issuer, reason, created_at, updated_at и audit references.

Физическая схема и окончательные поля не утверждены.

## Инварианты

1. Каждый EmployeeGrant привязан к одному конкретному действующему employment_id; person_id/account_id не заменяют Employment.
2. Grant не шире Entitlement, на который он ссылается: resource, action, scope и validity ограничены основанием.
3. Grant не шире применимого Authority Decision и системных Permission; МЧД/IAD не становятся Grant.
4. Административное назначение и PlatformUserStatus сами по себе не предоставляют хозяйственный Grant.
5. Grant действует только в заданном scope, периоде и при действующем основании.
6. Один Grant не распространяется на другие Employment того же Person.
7. Изменение/отзыв одного Employment или Grant не отзывает независимые назначения в других организациях.
8. Revoked и Expired Grant не реактивируются автоматически; требуется новое назначение с новым grant_id.
9. Grant не предоставляет доступ к Tenant DB напрямую; окончательную проверку выполняет серверный API владельца ресурса.
10. Для одного Grant конкурентные изменение/отзыв сериализуются по grant_generation; устаревшая команда не восстанавливает доступ.
11. Для критической записи обязательные проверки актуальности выполняются непосредственно перед commit по правилам CRIT/SOD.
12. Отзыв распространяется не более чем за 5 минут — целевой SLO действующей модели авторизации, подлежащий техническому подтверждению.

## Связь с DP-07

DP-07 может инициировать запрос на гостевой доступ и предоставить Guest Access Decision. Такое решение не является Grant. Если по результату процесса требуется индивидуальный EmployeeGrant, DP-06 выполняет самостоятельную проверку Entitlement, Authority Decision, Employment и Permission и создаёт собственный Grant.
