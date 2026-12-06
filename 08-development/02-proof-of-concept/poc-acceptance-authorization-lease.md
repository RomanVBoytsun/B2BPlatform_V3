# PoC-ACCEPT-AUTH-CONFIRM-01 — однооперационное подтверждение для DP-12

**Тип:** дополнительный архитектурный Proof of Concept (проверка концепции).  
**Статус:** Design Ready / Not Run.  
**Каноническое основание:** Приложение G.1–G.5 — однооперационное подтверждение, срок 5 секунд, локальная блокировка той же строки полномочия и координация отзыва в нескольких БД.  
**Связи:** DP-12 [Authorization Commit Confirmation](../../03-architecture/02-domain-model/contexts/service-acceptance/authorization-commit-confirmation.md), [TX-06](../../03-architecture/02-domain-model/contexts/service-acceptance/transaction-boundary.md), [Приложение G](../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md), DP-01/02/06, DP-09 local, VT-164–182.

## 1. Цель

Проверить применение Приложения G к фиксации Acceptance Decision в Owner Business DB. PoC не реализует распределённый lease reservation. Проверяется:
- подтверждение источника на одну операцию и одну версию;
- срок не более 5 секунд до проверки под локальной блокировкой;
- запись и отзыв блокируют одну и ту же локальную строку;
- при закрытии полномочия первым запись отклоняется целиком;
- при защищённой записи первой решение сохраняется, после чего отзыв закрывает основание;
- multi-DB coordinator завершает отзыв только после подтверждений всех затронутых БД;
- повтор, timeout и потеря подтверждения не восстанавливают закрытое полномочие.

## 2. Граница PoC

Две независимые логические PostgreSQL DB:
1. Authority/Grant DB — тестовые записи DP-01/02/06 и координатор отзыва/подтверждений.
2. Owner Business DB — DP-12 Acceptance Case, Decision, остаток, локальные authority guard rows, idempotency и Outbox.

Раздельные credentials, connection pools и DB roles. Один физический PostgreSQL instance с двумя отдельными database может использоваться только как ограниченный тест транзакционных границ, но не доказывает multi-cluster отказоустойчивость.

DP-09 ContractVersion/Position/Entitlement для CT-014 находится в Owner Business DB и проверяется локально в той же транзакции DP-12; удалённый issuer для DP-09 не создаётся.

DP-01, DP-02 и DP-06 моделируются отдельными авторитетными источниками/адаптерами, выдающими однооперационное подтверждение. Эти адаптеры в PoC — имитации; они не доказывают интеграцию реальных доменов. Для DP-02 внешний статус МЧД моделируется отдельной freshness/verification state; PoC не доказывает отсутствие неизвестного внешнего юридического события.

## 3. Логические записи стенда

- AuthorityBasis: source_context, basis_ref, source_generation/version, subject/person, scope, action, status.
- OneOperationConfirmation: confirmation_id, operation_id, subject, action, object/scope, source_version, issued_at, payload_hash.
- AcceptanceAuthorityGuard: guard_id, source_reference, source_generation, local_status, local_version, scope.
- AcceptanceCase: acceptance_case_id, acceptance_basis_id, aggregate_version, available_measure.
- AcceptanceDecision: decision_id, operation_id, scope, accepted_measure, authority_confirmation_refs.
- IdempotencyRecord: owner_scope, command_type, key, payload_hash, result_ref.
- Outbox: message_id, operation_id, event_type, payload_hash, delivery_status.
- RevocationTransition: revocation_id, prior_version, affected_db_list, per_db_command/ack/status.

Физические SQL-имена и ER продукта не утверждаются этим PoC.

## 4. Сценарии

| ID | Сценарий | Ожидаемый результат |
|---|---|---|
| G-AC-01 | Защищённая запись получает локальную блокировку и commit раньше отзыва | Decision фиксируется; отзыв после этого закрывает полномочие |
| G-AC-02 | Отзыв получает ту же локальную блокировку и закрывает полномочие раньше записи | DP-12 отклоняет команду целиком, даже если предварительная проверка прошла |
| G-AC-03 | Подтверждение получено, но прошло более 5 секунд до локальной проверки | Запись отклоняется; для повтора требуется новое подтверждение |
| G-AC-04 | Авторитетный источник недоступен до подтверждения | Fail closed; Decision/остаток/Outbox не меняются |
| G-AC-05 | Связь с источником теряется после подтверждения, но до локальной блокировки | Результат определяется локальным порядком фиксации по G.1; stale confirmation за пределами 5 секунд отклоняется |
| G-AC-06 | Один обязательный source version изменён до проверки под блокировкой | Несовпадение версии; команда отклоняется |
| G-AC-07 | Одна из затронутых БД недоступна при multi-DB отзыве | Отзыв остаётся In Progress; отсутствие ACK не считается подтверждением |
| G-AC-08 | Подтверждение отзыва потеряно после локальной фиксации | Повтор с теми же ID возвращает сохранённый результат; закрытое полномочие не открывается |
| G-AC-09 | Две команды приёмки одновременно блокируют один guard и Acceptance Case | Сериализация по локальным строкам и aggregate_version; инвариант объёма сохраняется |
| G-AC-10 | Повтор operation_id/idempotency key с тем же payload | Возвращается исходный результат без второй Decision/Outbox |
| G-AC-11 | Тот же idempotency key с иным payload | Конфликт; ранее зафиксированное решение не меняется |
| G-AC-12 | DP-02 сообщает Outdated/Unknown/Disputed по обязательной МЧД | Действие блокируется; confirmation не превращает неизвестный внешний статус в Verified |
| G-AC-13 | Revocation coordinator не получил подтверждение одной БД за 5 минут | Эскалация дежурному; отзыв не объявляется завершённым |
| G-AC-14 | DP-09 ContractVersion меняется конкурентно с приёмкой в Owner Business DB | Локальная версия/блокировка определяет порядок; устаревшая версия не принимается |
| G-AC-15 | Новая версия полномочия пытается открыться до подтверждения закрытия прежней в затронутых БД | Новое основание не активируется до полного подтверждения и проверки |

## 5. Тестовая процедура

1. Зафиксировать PostgreSQL version, конфигурацию, schema, DB roles, isolation levels и синхронизацию времени.
2. Создать две независимые логические БД с раздельными owner/runtime/test identities.
3. Реализовать тестовые однооперационные confirmations, привязанные к субъекту, действию, объекту, версии и operation_id.
4. Реализовать локальную guard row в Owner Business DB и запись DP-12 с блокировкой этой же строки до commit.
5. Запустить G-AC-01/02 с управляемыми барьерами и конкурентными транзакциями; сохранить точный порядок блокировок и commit timestamps.
6. Проверить предел 5 секунд от получения confirmation до проверки под блокировкой, включая timeout, clock skew и retry.
7. Проверить multi-DB revocation coordinator: полный список DB, потерю ACK, повтор с теми же ID, недоступность DB и эскалацию через 5 минут.
8. Проверить локальную транзакцию DP-12: Decision, остаток, idempotency, audit и Outbox фиксируются атомарно.
9. Проверить DP-09 local version concurrency и обязательную/условную проверку DP-02 external legal freshness.
10. Сохранить SQL, schema, grants, логи, временную шкалу, результаты, checksum и commit SHA.

## 6. Критерии результата

**Passed:** оба порядка G.1 воспроизведены; confirmation старше 5 секунд не принимается; закрытая строка не допускает запись; запись, зафиксированная первой, не теряется; multi-DB revoke не завершается без всех подтверждений; retry не создаёт второй бизнес-эффект; Unknown/Outdated обязательного основания блокирует действие.

**Failed:** DP-12 принимает решение при закрытой/устаревшей guard version; запись обходит локальную блокировку; confirmation используется после 5 секунд; отсутствие ACK считается завершением отзыва; повтор создаёт второй эффект.

**Blocked:** не согласован список затронутых БД/источников; нет механизма локального guard row в Owner Business DB; не определены freshness rules для внешней МЧД; стенд не позволяет управлять порядком транзакций.

## 7. Ограничения

PoC не доказывает юридическую актуальность внешнего реестра сверх подтверждённого источника/времени, интеграцию production DP-01/02/06, multi-cluster HA, производительность, фактический SLO распространения запрета новых запросов или все варианты CRIT/SOD.

**Итоговый статус:** Design Ready / Not Run. VT-164–181 не переводятся в Passed на основании проектирования PoC.