# SLA Management — владение данными, транзакции и безопасность

## Владение данными

| Факт | Авторитетный владелец |
|---|---|
| Contract/Version/Position, юридические SLA-условия и календарная версия | DP-09 |
| Активированный SLA Profile и его редакции | DP-11 |
| Юридическая SLA Calendar Revision, timezone, недельный график, исключения и версия праздничного набора | DP-09 |
| SLA Calendar Snapshot (UTC intervals), snapshot hash, coverage и compiler/tzdb versions | DP-11 как неизменяемая производная DP-09 |
| Исходные события исполнения и исправления | DP-10 / профильный домен |
| SLAMeasurement, Inbox событий, Pause/Exception, Calculation, Breach, Escalation | DP-11 |
| WorkResult / Execution Evidence | DP-10 |
| Acceptance decision / accepted quantity | DP-12 |
| Settlement / financial amount / document / payment | DP-13 |
| Независимые аудиторские доказательства | DP-26 |
| Бинарные документы | Document Storage; DP-11 хранит ссылки |

## Транзакционные гарантии
1. Изменение Profile/Measurement, aggregate_version и Outbox intent фиксируются одной локальной транзакцией.
2. Входящее событие дедуплицируется через Inbox по source_system/source_event_id/source_revision.
3. Конкурентные изменения профиля, измерения, паузы, исключения и эскалации защищаются expected_version/optimistic concurrency.
4. Активация закрепляет contract_version, position, calendar_version и profile_revision; изменение договора не переписывает прошлые измерения.
5. Для открытого измерения новая договорная версия применяется только по явному effective-date/transition rule.
6. Расчёт использует неизменяемый набор версий событий и правил; фиксация результата и Outbox event атомарны локально.
7. Позднее/исправленное событие создаёт новую calculation_revision; предыдущая редакция и причина supersede сохраняются.
8. Повтор operation_id/business key идемпотентен; неопределённая публикация требует reconciliation.
9. Межконтекстная доставка — at-least-once с Outbox/Inbox; distributed transaction и exactly-once не заявляются.
10. DP-11 не выполняет транзакции записи в DP-09/10/12/13.
11. Компиляция Calendar Snapshot фиксирует calendar_revision, timezone ID, tzdb/compiler versions, coverage interval и checksum; расчёт запрещён при недостаточном покрытии.
12. Изменение calendar revision или tzdb не меняет существующий snapshot и завершённый расчёт; новая версия применяется только для новых снимков по effective interval.
13. Calendar Snapshot содержит нормализованные полуоткрытые UTC-интервалы [start,end); компиляция должна детерминированно разрешить переходы DST либо отклонить некорректную редакцию.
14. Длительность Business Time вычисляется по пересечению интервала измерения с рабочими интервалами за вычетом union подтверждённых пауз; перекрытия пауз вычитаются один раз.

## Безопасность и изоляция
- owner_scope — Owner Business либо конкретный tenant_id; задаётся серверным контекстом.
- Все ссылки на contract/profile/measurement/source/evidence проверяются в пределах scope.
- Tenant A не читает данные Tenant B; Owner Business не получает рабочие данные Tenant только из-за роли Владельца.
- Изменение условий, подтверждение паузы/исключения, ручной пересчёт и спор требуют полномочий, CRIT/SOD где применимо, и аудита.
- События содержат только необходимые идентификаторы и ссылки; секреты и избыточные персональные данные запрещены.

**Сценарии проверки:** [VT-62–68](../../01-ddd-foundations/28-profiled-vt-test-specifications.md).

**Статус реализации:** Not Run. Гарантии требуют VT/PoC.
