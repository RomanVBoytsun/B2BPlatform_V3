# Единый шаблон отчёта PoC — B2BPlatform

**Назначение:** общий формат доказательного отчёта для PoC-3, PoC-8, Q-07, Q-20, Q-25 и отдельной приёмки H.3.  
**Статус:** шаблон; не является результатом испытания или утверждением PASS.  
**Правило:** один отчёт на один воспроизводимый прогон; для каждого тест-кейса — отдельная запись результата. Повторный прогон получает новый Run ID и не перезаписывает предыдущий.

## 1. Карточка прогона

| Поле | Заполняемое значение |
|---|---|
| Run ID | `<unique-run-id>` |
| PoC / Test Plan | `<PoC-3 / PoC-8 / Q-07 scenario>` |
| Test case IDs | `<P03-xx / Q07-xx / P08-xx>` |
| Дата и время запуска (UTC) | `<YYYY-MM-DDThh:mm:ssZ>` |
| Итоговый статус | `<PASS / FAIL / INCONCLUSIVE / NOT RUN / SKIP>` |
| Исполнитель / reviewer | `<role or pseudonymous id>` |
| Связанные требования | `<§13, §19, D.7, F.5, G.5, etc.>` |
| Связанные ADR / Q / C4 | `<ADR, Q-ID, C4-L2-00x, R-ID>` |
| Commit приложения / конфигурации | `<commit SHA / immutable config revision>` |
| Версия плана / шаблона | `<document revision / commit SHA>` |

## 2. Окружение и воспроизводимость

| Область | Фактическая конфигурация / доказательство |
|---|---|
| Environment / topology | `<Prototype / PoC / isolated lab; diagram reference>` |
| OCI image digests | `<CP, TD, BFF, workers, Keycloak, other components>` |
| Database engine / version | `<Central DB and Tenant DB versions>` |
| RabbitMQ / broker config | `<version, queues, retry/DLQ settings; no secrets>` |
| Keycloak / realm revision | `<version, realm/client profile revision; no secrets>` |
| Number of replicas | `<per service and worker>` |
| Tenant participant set | `<pseudonymous tenant IDs, expected count, source of completeness>` |
| Clock source / drift | `<NTP/chrony source, measured offset, uncertainty>` |
| Load profile | `<RPS, concurrency, fan-out, duration, warm-up>` |
| Fault injections | `<network partition, lost/delayed event, kill/restart, restore>` |
| Test data | `<synthetic/pseudonymized entities and authority states>` |

Не сохранять в Git сырые JWT, refresh/offline tokens, client secrets, приватные ключи, персональные данные, содержимое документов, production credentials или неретушированные сетевые дампы. Ссылаться только на очищенные артефакты с контролируемым доступом.

## 3. Запись результата одного тест-кейса

Скопировать блок для каждого тестового ID.

### `<TEST-ID>` — `<краткое название>`

| Поле | Значение |
|---|---|
| Статус | `<PASS / FAIL / INCONCLUSIVE / NOT RUN / SKIP>` |
| Цель / инвариант | `<что именно доказывается>` |
| Источник требования | `<точный пункт / приложение / C4 invariant>` |
| Preconditions | `<состояние tenant, subject, authority, contract, token>` |
| Replica / tenant / scope | `<pseudonymous identifiers>` |
| Шаги выполнения | `<воспроизводимая последовательность>` |
| Ожидаемый результат | `<точное ожидаемое поведение>` |
| Фактический результат | `<что произошло>` |
| Причина отклонения | `<если FAIL / INCONCLUSIVE / SKIP>` |
| Evidence references | `<trace IDs, CI job, sanitized logs, transaction evidence>` |
| Deviations | `<отклонения от плана; none если нет>` |
| Reviewer / date | `<role or pseudonymous id; UTC>` |

**Решение по тест-кейсу:** `<PASS / FAIL / INCONCLUSIVE / NOT RUN / SKIP>`.  
**Краткое обоснование:** `<почему evidence удовлетворяет или не удовлетворяет критерию>`.

## 4. Дополнительный раздел Q-07 — read revocation SLO

Заполнять для каждого применимого сочетания `scope × tenant × path × replica`. Не агрегировать разные пути в среднее.

### 4.1. Контекст отзыва

| Поле | Значение |
|---|---|
| Q07 scenario ID | `<Q07-01…Q07-10>` |
| Authority type | `<Grant / Entitlement / Employment / appointment / Tenant State / GuestAssignment>` |
| Scope / tenant | `<pseudonymous scope and tenant>` |
| Path | `<TD read / BFF / view / download / range / guest>` |
| Replica | `<instance id>` |
| JWT state | `<original/exchanged token remains cryptographically valid: yes/no; never attach token>` |
| Probe interval / observation window | `<predeclared test parameters>` |

### 4.2. Timeline и метрики

| Метрика | UTC timestamp / value |
|---|---|
| `revoke_start_at` | `<authoritative commit or scheduled effective_at>` |
| `first_denied_new_request_at` | `<timestamp>` |
| `last_allowed_new_request_after_revoke` | `<timestamp or none>` |
| `revocation_exposure` | `<seconds>` |
| Measurement uncertainty | `<seconds; include clock drift and probe interval>` |
| Upper exposure bound | `<seconds>` |
| Last request after 300 seconds | `<none / Allow / Deny + evidence>` |
| Total probes / Allow / Deny | `<counts>` |
| Event age / delivery state | `<delay, lost, duplicate, out-of-order>` |
| Clock offset / drift | `<measured value and uncertainty>` |

**Q-07 PASS:** upper exposure bound ≤300 seconds; no new Allow after `revoke_start_at + 300 s`; Deny remains stable through the declared observation window; every applicable path and replica is covered.

**Q-07 FAIL:** exposure upper bound exceeds 300 seconds; any new request receives Allow after 300 seconds; stale Allow is reused after required freshness expires.

**Q-07 INCONCLUSIVE:** missing path/replica, incomplete trace, unknown authoritative timestamp, unbounded clock uncertainty or incomplete observation. A first Deny alone is not PASS.

### 4.3. Download boundary

- Existing stream started before revoke: `<continued / cancelled / not applicable>`.
- New GET after revoke: `<Allow / Deny + evidence>`.
- New range/resume/retry after revoke: `<Allow / Deny + evidence>`.
- First-byte authorization point: `<timestamp / trace reference>`.
- Interpretation against D.7: `<result>`.

Already-started stream completion is not a failure of the new-request SLO by itself. Every new GET/range/resume after revoke requires a new authorization decision.

## 5. Дополнительный раздел PoC-8 — write fencing и participant acknowledgements

### 5.1. Timeline одной гонки

| Событие | UTC timestamp | Durable evidence / ID |
|---|---|---|
| Central revoke requested / committed | `<timestamp>` | `<coordinator operation id, central tx id>` |
| Permit issued / rejected | `<timestamp>` | `<permit id pseudonym, authority scope, epoch>` |
| Write command received | `<timestamp>` | `<operation id, request digest reference>` |
| Local guard lock acquired | `<timestamp>` | `<tenant tx id, guard scope>` |
| Local write commit or Deny | `<timestamp>` | `<tenant tx id, result>` |
| Local fence commit | `<timestamp>` | `<tenant tx id, new epoch>` |
| Durable acknowledgement | `<timestamp>` | `<command id, applied epoch, outbox id>` |
| Coordinator state transition | `<timestamp>` | `<Revoking / Partial / CriticalFenced / Effective>` |

### 5.2. Participant ledger

| Tenant participant | Included before permit? | Revoke command ID | Fence commit | Applied epoch | Durable ack | Current state |
|---|---|---|---|---|---|---|
| `<tenant-A>` | `<yes/no>` | `<id>` | `<timestamp/none>` | `<epoch>` | `<timestamp/none>` | `<state>` |
| `<tenant-B>` | `<yes/no>` | `<id>` | `<timestamp/none>` | `<epoch>` | `<timestamp/none>` | `<state>` |

Указать источник participant set и доказательство его полноты. Недоступность участника, отсутствие ack или потерянный ответ не равны подтверждённому fence.

### 5.3. Proof matrix P1–P10

| Инвариант | Test case IDs | Evidence reference | Результат |
|---|---|---|---|
| P1 — old epoch cannot commit after durable fence | `<P08-IDs>` | `<reference>` | `<PASS/FAIL/INCONCLUSIVE/NOT RUN>` |
| P2 — no Effective before all participant acks | `<P08-IDs>` | `<reference>` | `<status>` |
| P3 — revoke serialized with permit issuance | `<P08-IDs>` | `<reference>` | `<status>` |
| P4 — duplicate/replay does not reopen authority | `<P08-IDs>` | `<reference>` | `<status>` |
| P5 — bounded ordinary read freshness | `<P08-IDs / Q07-IDs>` | `<reference>` | `<status>` |
| P6 — partial/outage is not Effective | `<P08-IDs>` | `<reference>` | `<status>` |
| P7 — old backup restore remains fenced | `<P08-IDs>` | `<reference>` | `<status>` |
| P8 — proof cannot be spoofed or reused | `<P08-IDs>` | `<reference>` | `<status>` |
| P9 — all replicas/workers use transaction guard | `<P08-IDs>` | `<reference>` | `<status>` |
| P10 — audit timeline is complete and safe | `<P08-IDs>` | `<reference>` | `<status>` |

### 5.4. Временные показатели, которые нельзя смешивать

- Возраст одноразового подтверждения до проверки под локальной блокировкой: `<seconds>`; условие G.4 для PoC-3/8 — не более 5 секунд.
- Время от запуска revoke до уведомления дежурного при missing ack: `<seconds>`; G.4 задаёт уведомление через 5 минут, повторы продолжаются.
- Время до запрета новых read/download/BFF requests: отдельный Q-07 exposure, нормативный предел 300 секунд.
- Время до CriticalFenced и Effective: `<timestamps>`; не выводить из двух предыдущих значений, требуется полный participant ledger.

## 6. Дополнительный раздел Q-20 — нагрузка и бюджет пулов

### 6.1. Нагрузочный профиль

| Поле | Значение |
|---|---|
| Q20 scenario ID | `<Q20-01…Q20-07>` |
| Нормативный профиль | `<50 RPS/tenant / 25 BFF + 25 background/tenant / 50 BFF peak / 50 users per tenant and 500 total / 10→100+ tenants>` |
| Активные тенанты / Исполнители | `<count and pseudonymous IDs>` |
| BFF RPS / tenant background RPS | `<actual values per tenant>` |
| Read/write mix | `<for E.7 background: 80/20>` |
| Concurrent users | `<per tenant / total>` |
| Page size / fan-out / pagination | `<values>` |
| Warm-up / measured duration | `<protocol values; E.7 main run: 30 min after warm-up>` |

### 6.2. Бюджет PostgreSQL

| Поле | Значение |
|---|---|
| PostgreSQL instance / cluster | `<id>` |
| `max_connections` | `<configured value>` |
| Process instances / replicas | `<CP, TD, Central/Tenant Workers, Migration Runner, Archive Processor, Keycloak, Zabbix, admin>` |
| Pool key dimensions | `<tenant, route generation, credential generation, service role>` |
| Pool count | `<actual count>` |
| Sum of configured MaxPoolSize | `<sum across all process instances and pool keys>` |
| Unpooled connections | `<count by client>` |
| Reserved connections | `<admin/emergency/system reserve>` |
| Total ceiling | `<pool sum + unpooled + reserved>` |
| Rolling deployment overlap | `<old/new replicas and peak connection ceiling>` |

### 6.3. Метрики пула и PostgreSQL

| Метрика | Фактическое значение / evidence |
|---|---|
| Active / idle / waiting connections | `<per pool and cluster>` |
| Checkout wait p50/p95/p99 | `<values>` |
| Pool timeout / acquisition errors | `<counts and rates>` |
| Connection hold duration p50/p95/p99 | `<values>` |
| PostgreSQL backend connections | `<by database/role/state>` |
| DB operation rate and latency p50/p95/p99 | `<values>` |
| Pool creation / eviction / churn | `<counts and evidence>` |
| Old-generation connections after rotation | `<count, drain time, remaining active operations>` |
| CPU / RAM / I/O / queue lag | `<values>` |

**Q-20 PASS:** нормативный профиль §17/E.7 выполнен; общий connection budget не превышен; измерения охватывают все process instances, реплики и инфраструктурных клиентов данного PostgreSQL instance; tenant/generation/credential isolation подтверждена.

**Q-20 FAIL:** нарушен нормативный порог, превышен DB budget, один tenant исчерпывает общий ресурс вне выделенной квоты, есть cross-tenant pool reuse или новое подключение старого поколения.

**Q-20 INCONCLUSIVE:** не учтён хотя бы один DB client/process/replica, отсутствует фактический pool wait/hold time, не измерен server connection count или не зафиксирована конфигурация.

## 7. Сводный результат прогона

| Критерий | Итог |
|---|---|
| Обязательные test cases | `<count>` |
| PASS | `<count>` |
| FAIL | `<count>` |
| INCONCLUSIVE | `<count>` |
| NOT RUN | `<count>` |
| SKIP with rationale | `<count>` |
| Security blockers | `<list / none>` |
| Open deviations | `<list / none>` |
| Overall Go / No-Go | `<decision and rationale>` |

### Evidence index

| Ref | Type | Description | Sanitized location / checksum |
|---|---|---|---|
| `EV-001` | Trace | `<description>` | `<link/hash>` |
| `EV-002` | DB transaction | `<description>` | `<link/hash>` |
| `EV-003` | CI / automation | `<description>` | `<link/hash>` |

## 8. Дополнительный раздел Q-25 — компонентные SLI и recovery evidence

| Компонент / процесс | Измеряемые значения | Evidence reference |
|---|---|---|
| Control Plane / Registry | `<availability outcomes, latency, permit/route results, freshness>` | `<trace/metrics refs>` |
| Keycloak / IAM | `<auth/token exchange success, latency, JWKS/discovery status>` | `<metrics/event refs>` |
| Tenant Domain API / Tenant DB | `<availability, latency, SQL errors, pool wait, tenant/generation mismatch>` | `<API/DB/Npgsql refs>` |
| Outbox/Inbox / Workers | `<oldest pending age, publish-to-Inbox lag, retries, duplicates, backlog>` | `<DB/worker refs>` |
| RabbitMQ | `<publish confirms/returns, queue depth/age, unacked, redelivery, DLQ>` | `<broker refs>` |
| Audit Pipeline / WORM | `<audit intent-to-SEALED lag, pending age, durable receipts, integrity>` | `<WORM/audit refs>` |
| OpenSearch | `<projection lag, completeness, rebuild duration>` | `<WORM/OpenSearch refs>` |
| Archive Processor / Storage | `<job outcomes, backup freshness, checksum, restore/delete evidence>` | `<job/storage refs>` |

### RPO/RTO recovery record

| Поле | Значение |
|---|---|
| Authoritative store | `<Tenant DB / Central Owner DB / Keycloak DB / WORM / other>` |
| Approved RPO/RTO scope | `<requirement reference; do not infer>` |
| Failure point / declaration (UTC) | `<timestamps>` |
| Latest committed marker recovered | `<timestamp / marker id>` |
| Measured RPO | `<duration>` |
| Verified service availability (UTC) | `<timestamp>` |
| Measured RTO | `<duration>` |
| Reconciliation / integrity evidence | `<refs>` |
| Neighbour tenant isolation | `<result and refs>` |

**Q-25 rule:** фактические SLI фиксируются без выдуманных численных целей. RPO ≤1 часа / RTO ≤4 часов применяются к восстановлению действующего Tenant DB по PoC-5. Для Central Owner DB, Keycloak, RabbitMQ, WORM и Backup Storage численные RPO/RTO не выводятся автоматически.

## 10. Дополнительный раздел H.3 — выгрузка и архивное извлечение

Заполнять для каждого применимого сценария H3-01…H3-13. Один отчёт не должен объединять разные объёмы или разные lifecycle paths без отдельных записей.

### 10.1. Контекст прогона

| Поле | Значение |
|---|---|
| H3 scenario ID | <H3-01…H3-13> |
| Lifecycle path | <active tenant export / Decommissioned archive retrieval / deletion gate / physical Tenant DB deletion> |
| Deletion operation ID | <one-time operation/job ID; idempotency reference> |
| Target DB identity | <pseudonymous DB identity/fingerprint; no raw connection string> |
| Tenant routing generation | <expected generation from approved deletion intent> |
| Destructive credential scope | <short-lived credential reference and exact DB scope; never store secret> |
| UC / requirement | <UC-19 / UC-20 / H.2 / H.3 / NFR-EXP-01 / NFR-EXP-02> |
| Request / tenant | <pseudonymous IDs> |
| Requester class / authority evidence | <former company representative / Client via Executor / court or authority; evidence ref> |
| Legal basis / approved scope | <sanitized decision ref and scope manifest ref> |
| Environment / storage replica | <isolated environment, object/store revision, replica path> |
| Business calendar | <official organization calendar ID/revision, timezone, working days, holidays, working intervals and exceptions> |
| Logical source size | <exact bytes> |
| Backup/archive object size | <exact bytes> |
| Physical export package size | <exact bytes> |
| Normative volume basis decision | <decision reference; logical source or physical final package; pending / approved> |

### 10.2. Объём и временные отметки

| Метрика | Фактическое значение / evidence |
|---|---|
| Logical source size | <exact bytes> |
| Backup/archive object size | <exact bytes> |
| Physical export package size | <exact bytes> |
| scope_approved_at | <UTC timestamp> |
| export_job_started_at | <UTC timestamp> |
| verified_package_ready_at | <UTC timestamp> |
| Export elapsed business time | <duration against declared calendar> |
| secure_delivery_at / receipt | <UTC timestamp / evidence ref; outside NFR-EXP window> |
| archive_open_started_at | <UTC timestamp> |
| archive_workspace_ready_at | <UTC timestamp> |
| Archive open duration | <duration; no normative threshold in H.3> |
| document_extraction_started_at | <UTC timestamp> |
| document_extraction_completed_at | <UTC timestamp> |
| Document extraction duration | <duration; no normative threshold in H.3> |
| temporary_copy_deleted_at | <UTC timestamp / deletion evidence> |
| db_delete_started_at | <UTC timestamp / job ID> |
| db_delete_verified_at | <UTC timestamp / proof that target DB is absent and related sessions are closed> |
| tenant_decommissioned_at | <UTC timestamp; only after verified deletion proof> |

### 10.3. Полнота, целостность и безопасность

| Проверка | Результат / evidence |
|---|---|
| Approved scope vs export manifest | <match / mismatch> |
| Counts by document / record type | <expected vs actual> |
| Checksums / readability | <result and refs> |
| Interrupted job / retry result | <result; partial package not marked complete> |
| Storage outage / replica path | <result and object version> |
| Temporary workspace isolation | <network/access proof> |
| New tenant access attempt | <Deny evidence> |
| No tenant reactivation / no restored grants | <lifecycle and authority evidence> |
| Temporary copy deletion | <storage-side proof and audit ref> |
| Full copy inventory / expired copy deletion | <inventory and per-copy evidence> |
| Notification / deletion gates | <delivery, deadlines, approvals and blockers> |
| Route/lease revoked and participants fenced | <generation, acknowledgement/evidence refs> |
| Target DB identity matched approved intent | <match / mismatch; evidence ref> |
| Scoped destructive credential | <credential reference, exact database scope, validity window; no secret> |
| Physical DB deletion | <success/failure, target identity, job/operation ID> |
| DB absence and active-session verification | <result and independent evidence> |
| R31 deletion proof | <processor result, checksum/signature/reference> |
| Central/WORM audit evidence | <Central Owner DB event, Outbox ID, WORM receipt> |

**H.3 acceptance rule:** 50 ГБ — не более 1 рабочего дня, 150 ГБ — не более 2 рабочих дней от согласования состава до готовности полностью проверенного пакета. В каждом прогоне фиксируются оба размера: логический объём источника и физический размер готового пакета; размер backup/archive object записывается отдельно. Сравнивать нормативные пороги можно только с размером, определённым отдельным решением о нормативном базисе. Рабочее время рассчитывается по зафиксированной редакции официального рабочего календаря организации. Пока решение о нормативном базисе не принято, временной критерий не получает PASS (INCONCLUSIVE). Открытие архивной копии и извлечение документов измеряются отдельно; численные пороги для них не добавляются. PASS также требует полного manifest/checksum/readability evidence и выполнения всех применимых authorization, isolation, lifecycle и deletion gates. Для H3-12 физическое удаление Tenant DB считается успешным только при совпадении target identity, одноразовом разрешении CP, отсутствии целевой БД/активных соединений и сохранённом R31 proof; секреты в отчёт не включаются.

## 9. Правила вердикта

- **PASS:** все заранее определённые критерии теста выполнены и подтверждены воспроизводимыми доказательствами.
- **FAIL:** наблюдалось нарушение требования/инварианта или security boundary.
- **INCONCLUSIVE:** данных недостаточно для доказательства; нельзя превращать в PASS.
- **NOT RUN:** испытание не запускалось.
- **SKIP:** тест неприменим; обязательна причина и подтверждение, что область не затронута.

**Общее правило:** PoC получает Go только по своему плану и при выполнении обязательных критериев. Успешный отдельный сценарий, уведомление дежурного или первый Deny не заменяют полного доказательства. Архитектурное согласование и техническая валидация всегда фиксируются раздельно.
