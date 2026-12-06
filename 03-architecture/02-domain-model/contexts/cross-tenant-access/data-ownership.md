# Cross-Tenant Access — владение данными, транзакции и безопасность

## Владение

| Данные | Авторитетный владелец |
|---|---|
| GuestAccessRequest, GuestAccessDecision, ConsentEvidence, request_version | Cross-Tenant Access / DP-07 |
| EmployeeGrant | Contract Access / DP-06 |
| Entitlement | Contract Management |
| Authority Decision | Authority & Access / DP-02 |
| Permission | CORE-04 |
| Person/Account/Employment | Identity & Employment |
| TenantState | Tenant Lifecycle |
| Фактическое разрешение на запрос | API владельца ресурса |

## Транзакции и безопасность

1. Изменение GuestAccessRequest/Decision, request_version и Outbox intent фиксируются одной локальной транзакцией DP-07.
2. Конкурирующие решения сериализуются по request_id и ожидаемой request_version.
3. Approved/Rejected/Revoked/Expired не могут быть перезаписаны устаревшим результатом.
4. Внешнее уведомление/публикация не является частью локальной транзакции; применяются Outbox/Inbox и reconciliation.
5. Approved не предоставляет доступ до успешной проверки Target Tenant API.
6. Запрос требует согласия полномочной стороны и проверки scope; согласующий не может расширять права за пределы собственного полномочия.
7. Отзыв решения немедленно становится авторитетным в DP-07; целевой API должен учитывать актуальность по согласованной политике кэширования и отзыву.
8. Никакого прямого чтения/записи чужой Tenant DB; обращение только через разрешённые API.
9. Аудитирует запрос, решение, полномочия согласующего, scope, версии, отзыв и фактические результаты.

**Статус реализации:** Not Run. Срок распространения отзыва гостевого решения и механизмы проверки API требуют отдельного SLO/PoC.
