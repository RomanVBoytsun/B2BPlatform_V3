# PoC-ACCEPT-LEASE-01 — Authorization Commit Lease для DP-12

**Тип:** дополнительный архитектурный Proof of Concept (проверка концепции).  
**Статус:** Design Ready / Not Run (Проектирование подготовлено / испытание не выполнено).  
**Связи:** DP-12 [Authorization Commit Lease](../../03-architecture/02-domain-model/contexts/service-acceptance/authorization-lease-protocol.md), [TX-06 boundary](../../03-architecture/02-domain-model/contexts/service-acceptance/transaction-boundary.md), Contract Access CA-08, DP-01/02/06, VT-164–174.

## 1. Цель

Проверить, что отзыв полномочия и фиксация Acceptance Decision имеют однозначную точку линеаризации без общей распределённой ACID-транзакции между авторитетным владельцем полномочия и Owner Business DB.

PoC должен показать:
- lease выдаётся только для активного основания, конкретного operation_id, subject, scope и payload hash;
- выдача lease и начало отзыва сериализуются у владельца полномочия;
- после перехода RevocationPending новые leases не выдаются;
- отзыв не финализируется, пока действуют ранее выданные leases;
- DP-12 может commit только с полным действующим набором leases;
- потеря ACK/Release не создаёт двойного эффекта и разрешается reconciliation/expiry;
- после финализации отзыва старое полномочие не позволяет новой Acceptance Decision пройти.

## 2. Граница PoC

Использовать две независимые логические PostgreSQL DB:
1. Authority Owner DB — имитация владельца Grant/Authority/Employment lease reservation.
2. Owner Business DB — имитация DP-12 Acceptance Case, Decision, остатка, idempotency и Outbox.

Если тестовый стенд располагает только одним PostgreSQL instance, DB должны быть отдельными database с раздельными credentials и pools. Это проверяет отсутствие общей транзакции, но не физическую отказоустойчивость независимых кластеров.

DP-01/02/06 в PoC могут быть представлены независимыми lease issuers/adapters с разными generation и локальными журналами. DP-09 для CT-014 не является удалённым issuer: ContractVersion/Position/Entitlement проверяются локально в Owner Business DB в одной транзакции с DP-12. Такая имитация проверяет протокол координации, но не является проверкой реальной интеграции этих доменов. Не использовать реальные пользовательские данные, действующие Grant или юридические документы.

## 3. Объекты стенда

Минимальные логические объекты:
- AuthorityBasis: basis_ref, owner_context, generation, status, scope_hash;
- AuthorizationLease: lease_id, operation_id, basis_ref, generation, scope_hash, payload_hash, issued_at, expires_at, status;
- AcceptanceCase: acceptance_case_id, acceptance_basis_id, aggregate_version, available_measure;
- AcceptanceDecision: decision_id, operation_id, scope_hash, accepted_measure, authority_lease_set_hash;
- IdempotencyRecord: owner_scope, command_type, key, payload_hash, result_ref;
- Outbox: message_id, operation_id, event_type, payload_hash, delivery_status;
- LeaseReconciliation: lease_id, operation_id, observed DP-12 outcome, resolution status.

Физические SQL-имена, типы, индексы и ограничения фиксируются в протоколе испытания; этот документ не утверждает готовую ER-модель продукта.

## 4. Сценарии PoC

| ID | Сценарий | Ожидаемый результат |
|---|---|---|
| AL-01 | Lease issue выигрывает гонку до revoke | Lease действителен; revoke переходит RevocationPending и ждёт завершения/expiry |
| AL-02 | Revoke выигрывает гонку до lease issue | Основание RevocationPending; новый lease не выдаётся |
| AL-03 | DP-12 commit с полным действующим lease set | Decision, остаток, idempotency и Outbox фиксируются одной локальной транзакцией |
| AL-04 | Один обязательный lease отсутствует/истёк/не совпадает по hash | DP-12 rollback; нет Decision и изменения остатка |
| AL-05 | DP-12 crash до commit | Нет Decision; lease освобождается либо истекает |
| AL-06 | DP-12 crash после commit до Consumed ACK | Decision остаётся; owner удерживает reservation до expiry и сверяет operation_id |
| AL-07 | Потерян Release после rollback | Lease истекает; revoke затем завершается |
| AL-08 | Попытка финализировать revoke при активном lease | Revoked не фиксируется до Consumed/Released/Expired |
| AL-09 | Lease истёк непосредственно до commit | Commit отклоняется независимо от предварительного успешного чтения |
| AL-10 | Повтор operation_id/idempotency key | Возвращается прежний результат; повторного Decision/Outbox нет |
| AL-11 | Один из четырёх issuer недоступен | Fail closed; DP-12 не принимает решение |
| AL-12 | Clock skew/неопределённость времени | Lease не принимается; фиксируется отказ по времени |
| AL-13 | Два параллельных operation_id на один Grant | Отзыв ждёт все leases; операции имеют отдельные reservations |
| AL-14 | Lease payload hash отличается от команды DP-12 | Отказ; lease нельзя переиспользовать для другой команды |
| AL-15 | Старый generation предъявлен после новой версии основания | Отказ и reconciliation; старый lease не восстанавливает полномочие |
| AL-16 | DP-09 Entitlement меняется в той же Owner Business DB до DP-12 commit | Локальная version check/transaction не допускает приёмку на устаревшем ContractVersion/Position; удалённый DP-09 lease не используется |
| AL-17 | RevocationPending установлен, пока ранее выданный lease ещё активен | Новые операции/leases запрещены в пределах SLO; in-flight lease обрабатывается только по явно согласованной политике |
| AL-18 | Политика требует запретить commit in-flight операции после RevocationPending | DP-12 commit блокируется подтверждённым cancellation/fencing mechanism; обычный event invalidation не считается доказательством

## 5. Тестовая процедура

1. Зафиксировать PostgreSQL version, конфигурацию, schema, DB roles, isolation levels и синхронизацию часов.
2. Создать две независимые логические БД и отдельные owner/runtime/test identities.
3. Реализовать минимальный lease issuer с сериализацией issue-vs-revoke на одной authority basis.
4. Реализовать DP-12 transaction с aggregate_version compare-and-swap, остатком, idempotency и Outbox.
5. Запустить AL-01/02 с управляемыми барьерами и конкурентными транзакциями.
11. Проверить, что RevocationPending блокирует новые операции в пределах целевого SLO ≤5 минут, независимо от drain уже выданных leases.
12. Проверить допустимость завершения in-flight операции, lease которой выдан до RevocationPending; при политике немедленного запрета commit должен быть отклонён.
6. Повторить сценарии на уровнях изоляции, выбранных для продукта; зафиксировать serialization failures, lock waits и retry policy.
7. Внести crash points до/после каждого commit и ACK.
8. Проверить expiry, clock skew, потерю Release/Consumed и reconciliation.
9. Повторить конкурентные тесты с lease issuers, имитирующими DP-01/02/06, и локальной версией DP-09 в Owner Business DB.
10. Сохранить SQL, schema, grants, логи, временную шкалу, результаты, checksum и commit SHA.

## 6. Критерии результата

**Passed:** нет Acceptance Decision без полного действующего lease set; после финализации revoke никакая операция со старой generation не фиксируется; нет двух финальных состояний revoke/lease, противоречащих протоколу; crash/retry/reconciliation не создают повторный бизнес-эффект; все ограничения доступа соблюдены.

**Failed:** DP-12 фиксирует решение с истёкшим/отозванным lease; revoke завершается при действующем lease; повтор создаёт второй эффект; clock uncertainty разрешает commit; любой issuer может быть обойдён.

**Blocked:** отсутствует юридическое решение о точке вступления отзыва в силу, владельцы DP-01/02/06 не согласовали lease protocol или локальная защита версии DP-09 не подтверждена, не определён NFR для lease TTL/SLO, либо стенд не позволяет проверить независимые транзакционные границы.

## 7. Ограничения

PoC не доказывает юридическую допустимость отложенного вступления отзыва в силу, реальную интеграцию DP-01/02/06 и локальную транзакционную защиту DP-09, Production-ready security, отказоустойчивость multi-cluster, NFR производительность или фактический SLO ≤5 минут. Эти выводы требуют отдельных решений и испытаний.

**Итоговый статус:** Design Ready / Not Run. Никакие VT-164–174 не переводятся в Passed на основании проектирования PoC.