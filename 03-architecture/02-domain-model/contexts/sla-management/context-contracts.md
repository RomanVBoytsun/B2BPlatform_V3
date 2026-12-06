# SLA Management — межконтекстные контракты

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| SLA-01 | DP-09 → DP-11 | Applicable SLA Terms | ContractVersion/Position, обязанная сторона, метрики с отдельными start/stop event types и qualifiers, цели, effective interval, Calendar Revision (режим 24x7/Business Hours, IANA timezone, недельное расписание, holiday/exception overrides, source/version, DST resolution policy), паузы/исключения, последствия и спор; юридический источник DP-09 |
| SLA-02 | DP-10 / профильный домен → DP-11 | Authoritative Execution Facts | Общий envelope + типоспецифичный payload, source revision, occurred_at/recorded_at, actor/authority, subject correlation, scope и evidence; DP-10 остаётся авторитетным владельцем. DP-11 проверяет source allowlist, confirmation mode, self-verification, evidence predicate и policy revision. См. [контракт событий](event-contracts.md) |
| SLA-03 | DP-11 → DP-12 | SLA Assessment Reference | Неизменяемая ссылка на measurement_id, calculation_revision, profile/contract version, metric, period, outcome, breach/dispute status и evidence refs. DP-12 использует её только если договорная acceptance policy прямо включает SLA-критерий; SLA breach сам по себе не отклоняет WorkResult, не меняет accepted quantity и не подменяет решение о приёмке. Исправление SLA передаётся новой revision, не перезаписывая прежнюю |
| SLA-04 | DP-11 → DP-13 | SLA Consequence Evidence | Неизменяемая ссылка на breach/calculation revision, contract version/position, period, metric, consequence eligibility, formula reference/inputs, cap/floor reference, dispute/finality status и evidence refs. DP-11 не передаёт денежную сумму и не создаёт начисление. DP-13 проверяет применимость условий, использует собственные тарифные/финансовые правила и самостоятельно рассчитывает сумму, валюту, округление и документ; спорная/нефинальная оценка не становится окончательным начислением без явного договорного правила |
| SLA-05 | DP-11 → DP-26 | SLA Decision Audit Reference | Актор, основание, версии, пауза/исключение, пересчёт, спор и эскалация; DP-26 владеет независимым аудитом |

## Правила
1. DP-11 не читает и не изменяет физические таблицы DP-09/DP-10; получает версионированные контракты и события.
2. При активации закрепляются точная договорная и Calendar Revision; DP-11 компилирует immutable UTC Calendar Snapshot с pinned tzdb/compiler versions. Критические операции проверяют актуальность основания.
3. DP-12 и DP-13 не принимают агрегаты DP-11 и не изменяют измерение; они получают версионированные ссылки/контракты и принимают собственные решения.
4. SLA breach не означает автоматический отказ в приёмке, уменьшение принятого объёма или создание финансового начисления.
5. DP-13 не получает от DP-11 готовую денежную сумму: только основание, eligibility и параметры/ссылки на договорную формулу; сумма и финансовый документ принадлежат DP-13.
6. Disputed/PendingConfirmation SLA result не является финальным основанием начисления, если только конкретная договорная версия явно не задаёт provisional accrual/hold procedure.
7. ClearedByRecalculation/Superseded assessment порождает корректирующий reference; DP-12/DP-13 сохраняют связь с исходным решением/документом и применяют собственную процедуру пересмотра.
8. DP-13 не трактует breach как сумму: денежная оценка выполняется только по договорной формуле и финансовым правилам.
9. Без активного профиля нет SLA Assessment; обычные договорные сроки остаются в профильном процессе.
10. Транспорт, свежесть проекций, API schemas и ACL требуют отдельной спецификации; exactly-once не предполагается.
