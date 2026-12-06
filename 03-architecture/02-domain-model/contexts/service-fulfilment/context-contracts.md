# Service Fulfilment — межконтекстные контракты

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| SF-01 | Contract Management / DP-09 → Service Fulfilment | Contract Terms / Obligation Basis | Версия договора/позиции, период/триггер, объём, условия возникновения обязательства и evidence; проверка актуальности для критической записи |
| SF-02 | Service Fulfilment → SLA Management | Execution Facts / Milestone Events | ServiceRequestRegistered, IncidentRegistered, WorkItemStarted и типизированные события acknowledgement/workaround/restoration/verified resolution; source revision, occurred_at, recorded_at, subject correlation, scope и evidence. DP-10 остаётся источником фактов; DP-11 применяет только явно разрешённый metric mapping |
| SF-03 | Service Fulfilment → Service Acceptance | WorkResult / Execution Evidence | Конкретная версия результата, объём, единица, период, основание и доказательства |
| SF-04 | Service Fulfilment → Contract Management | Fulfilment Status Reference | Информационный статус исполнения; не изменяет юридические условия и версии договора |
| SF-05 | Service Fulfilment → Independent Audit | Work Lifecycle Evidence | Инициатор, основание, назначения, переходы, версии, коррекция и ссылки на доказательства |
| SF-06 | Identity & Employment / Authority & Access → Service Fulfilment | Actor/Employment/Authority Reference | Актуальный субъект, Employment, полномочия и scope исполнителя/инициатора |
| SF-07 | Service Fulfilment → Document Storage | Execution Evidence Reference | Ссылка на материалы результата; бинарное содержимое принадлежит Document Storage |

Подробный состав envelope, типоспецифичных payload, доказательств и временных атрибутов SF-02: [контракт контрольных событий SLA](../sla-management/event-contracts.md).

Для передачи WorkResult в DP-12 контракт SF-03 должен включать стабильный work_result_lineage_id и явную семантику новой revision (замена непринятого остатка, корректировка принятого факта через отдельное решение либо независимый дополнительный результат). DP-10 остаётся владельцем этой семантики; DP-12 не выводит её из совпадения договора, позиции или периода.

## Правила

1. Contract Management остаётся владельцем договорных условий и позиции.
2. Service Fulfilment создаёт обязательство/работу только по допустимому источнику и не выводит юридические условия самостоятельно.
3. SLA, Acceptance и Settlement владеют собственными решениями и данными.
4. Контракт SF-03 не передаёт Service Fulfilment право самостоятельно принимать результат.
5. Получатель не изменяет авторитетный агрегат поставщика.
6. Конкретный транспорт, свежесть проекций и ACL остаются открытыми; для критических операций требуется авторитетная проверка.
