# Service Fulfilment — владение данными, транзакции и безопасность

## Владение данными

| Факт | Авторитетный владелец |
|---|---|
| ContractVersion, ContractPosition, Contract Terms | Contract Management / DP-09 |
| Entitlement Evidence | Contract Management соответствующего хозяйственного контура |
| EmployeeGrant | Contract Access / DP-06 |
| Person/Account/Employment | Identity & Employment / DP-01 |
| Authority Decision | Authority & Access / DP-02 |
| ServiceRequest, Incident, Change, WorkItem, Task, WorkAssignment, WorkResult | Service Fulfilment |
| SLA measurements and results | SLA Management |
| Acceptance decision and accepted quantity | Service Acceptance |
| Settlement and financial documents | Financial Settlement |
| Binary documents/evidence | Document Storage; Service Fulfilment хранит ссылки |
| Immutable audit evidence | Independent Audit |

## Транзакционные гарантии

1. Изменение агрегата исполнения, aggregate_version и Outbox intent фиксируются одной локальной транзакцией.
2. Конкурентные изменения WorkItem/WorkResult защищаются expected version/optimistic concurrency.
3. Уникальность WorkItem проверяется по устойчивому бизнес-основанию, позиции/объекту, периоду/триггеру и типу операции; повторный transport event не должен создавать второй бизнес-факт.
4. Для создания/запуска WorkItem актуальность Contract Basis проверяется и защищается от гонки с прекращением/заменой договора в точке принятия решения. Точный механизм — отдельный TD/PoC.
5. Завершение WorkItem и проверка обязательных Task выполняются атомарно в авторитетной границе WorkItem либо эквивалентной транзакционной границе.
6. WorkResult создаётся/корректируется с новой версией; исходные версии и evidence references сохраняются.
7. Передача WorkResult на приёмку идемпотентна по устойчивому submission/business operation ID.
8. Service Fulfilment не фиксирует Acceptance и Settlement; потребители подтверждают собственные факты.
9. Неопределённый результат внешнего вызова/публикации требует reconciliation, а не повторного создания работы вслепую.

## Безопасность и изоляция

- owner_scope — Owner Business либо конкретный tenant_id; определяется серверным контекстом.
- Инициатор/исполнитель должен иметь действующие Account/Employment, Permission, Grant/Authority scope, где применимо.
- Запросы Tenant A не могут читать/изменять WorkItem/WorkResult Tenant B.
- Owner Business не получает доступ к рабочим данным Tenant только из-за роли Владельца.
- Работа не даёт прямого доступа к Tenant DB; операции выполняются через API соответствующего контура.
- Документы и доказательства выдаются по отдельной проверке доступа; события содержат ссылки, не секреты.
- Критические операции защищаются CRIT/SOD и независимым аудитом.

**Статус реализации:** Not Run. Гонки с прекращением договора, уникальность обязательств, версии результатов и изоляция требуют PoC/VT.
