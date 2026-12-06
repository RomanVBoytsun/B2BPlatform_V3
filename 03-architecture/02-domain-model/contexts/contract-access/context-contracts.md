# Contract Access — межконтекстные контракты

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| CA-01 | Contract Management → Contract Access | Entitlement Evidence | Ссылка на договорную версию, ресурс, действия, scope, период и статус; карточка договора сама по себе не является Entitlement |
| CA-02 | Authority & Access / DP-02 → Contract Access | Authority Decision | Проверенное основание полномочий, субъект, организация, scope, действие, срок и версия |
| CA-03 | Identity & Employment → Contract Access | Person/Account/Employment Reference | Идентификаторы и актуальные статусы; Grant привязывается к employment_id |
| CA-04 | CORE-04 → Contract Access | System Permission / Role evaluation | Системное разрешение остаётся отдельным от хозяйственного Grant |
| CA-05 | Contract Access → Tenant Business API / Owner Business API | Grant Reference / Grant Evaluation | API проверяет актуальность Grant и все остальные Gate; событие/кэш не является самостоятельным разрешением |
| CA-06 | Cross-Tenant Access / DP-07 → Contract Access | Guest Access Decision Reference | Решение DP-07 может инициировать оценку, но не создаёт/не расширяет Grant автоматически |
| CA-07 | Contract Access → Independent Audit | Grant lifecycle evidence | Аудит выпуска, изменения, приостановки, отзыва и истечения; точная интеграция открыта |

## Принципы

1. Entitlement принадлежит Contract Management; DP-06 только потребляет подтверждённое основание.
2. Authority Decision принадлежит DP-02; DP-06 не создаёт юридические полномочия.
3. Employment принадлежит DP-01; DP-06 хранит устойчивую ссылку и проверяет актуальность.
4. DP-07 владеет гостевой заявкой/решением; DP-06 владеет индивидуальным Grant.
5. API владельца ресурса выполняет окончательную проверку перед чтением/записью, включая tenant scope и актуальность всех оснований.
6. Отзыв Grant не зависит только от JWT exp; действующая модель задаёт SLO ≤5 минут, техническое соблюдение требует PoC.

## Кандидат CA-08 — One-Operation Grant Confirmation (однооперационное подтверждение Grant)

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| CA-08 | Contract Access / DP-06 → защищённые операции Owner/Tenant Business API | One-Operation Grant Confirmation | Подтверждение конкретного EmployeeGrant/GrantGeneration для одного субъекта, действия, объекта, scope и версии; используется не позднее 5 секунд до проверки под локальной блокировкой по Приложению G.4; не является резервом или долгоживущим правом |

CA-08 — архитектурная специализация согласованного Приложения G.1–G.4, не подтверждённая реализация. DP-06 подтверждает только собственный EmployeeGrant/GrantGeneration и не удостоверяет самостоятельно актуальность Employment DP-01 или Authority Decision DP-02. DP-01/02 подтверждают свои основания отдельно, если они обязательны для конкретного действия. Отзыв и защищённая запись сериализуются на одной локальной строке в каждой затронутой БД; multi-DB coordinator завершает отзыв после всех подтверждений. Для CT-014 Entitlement DP-09 находится в Owner Business DB и защищается локальной версией/транзакцией DP-12. Каноническая специализация — [DP-12 Authorization Commit Confirmation](../service-acceptance/authorization-commit-confirmation.md) и [Приложение G](../../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md).
