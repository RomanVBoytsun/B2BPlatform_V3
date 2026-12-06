# PoC-5 — резервное копирование и восстановление действующего тенанта

**Статус:** план испытаний / NOT RUN.  
**Нормативная цель:** RPO ≤1 часа; RTO ≤4 часов для восстановления одного действующего тенанта.  
**Архитектурная основа:** C4-L2-006 и C4-L2-008; ADR-001/008/012/013; H.2; Q-25.  
**Граница:** PoC-5 проверяет восстановление рабочей Tenant DB действующего тенанта. Он не является H.3 export acceptance test, не проверяет архивное извлечение Decommissioned и не утверждает восстановление Central Owner DB, Keycloak или WORM.

## 1. Цель и критерии

Доказать, что после согласованного сценария отказа можно восстановить один действующий тенант:
- в пределах RPO ≤1 часа;
- в пределах RTO ≤4 часов;
- с проверенной целостностью и согласованностью восстановленных данных;
- без доступа к данным соседних тенантов и без нарушения их доступности;
- без восстановления отозванных полномочий, старых routing generations, permits или секретов;
- с проверяемыми manifest, checksum, schema version и audit evidence.

Технология backup/restore, физический target, PostgreSQL topology, WAL/snapshot strategy, storage provider и job deployment остаются ADR/PoC. Этот план не выбирает конкретный механизм.

## 2. Границы и определения измерений

### 2.1. RPO

Для тестового отказа фиксируется `failure_point_at`. В Tenant DB заранее создаются последовательные синтетические committed markers с идентификаторами и UTC-временем commit.

`latest_recovered_marker_at` — время commit самого позднего маркера, который присутствует и проходит проверку после восстановления.

`measured_RPO = failure_point_at - latest_recovered_marker_at`.

Проверяется, что измеренная потеря подтверждённых данных не превышает **1 часа**. Не использовать время последнего backup как единственную оценку RPO, если доступно доказательство фактической точки восстановления/WAL replay.

### 2.2. RTO

- `restore_declared_at` — зафиксированный момент объявления восстановления и запуска процедуры по утверждённому сценарию.
- `tenant_verified_available_at` — момент, когда восстановленная Tenant DB прошла целевые integrity/identity/schema/authority checks, TD может обслужить проверенный запрос, а tenant безопасно открыт для разрешённой работы.

`measured_RTO = tenant_verified_available_at - restore_declared_at`.

Порог RTO — **≤4 часов**. Время копирования само по себе не является завершением восстановления; tenant нельзя открыть до прохождения проверок и reconciliation.

### 2.3. Не смешивать с другими целями

- 30 дней ежедневных и 12 месяцев ежемесячных backup действующих тенантов — retention requirements, а не RPO/RTO.
- До 90 календарных дней полного архива после Decommissioned — H.2, не рабочее восстановление.
- 50/150 ГБ и 1/2 рабочих дня — H.3 export, отдельный acceptance test.
- RPO/RTO этого PoC не распространяются автоматически на Central Owner DB, Keycloak, RabbitMQ, WORM или OpenSearch.

## 3. Подготовка стенда

До запуска зафиксировать:
1. версии PostgreSQL, приложения, схемы Tenant DB, Archive/Backup Processor и всех участвующих инструментов;
2. immutable OCI image digests и конфигурацию без секретов;
3. синтетический действующий tenant A и независимый контрольный tenant B;
4. объём и профиль данных, число записей и документов, частоту synthetic commit markers;
5. выбранный backup/restore mechanism и его конфигурацию — как предмет испытания, а не утверждённое архитектурное решение;
6. Backup & Archive Storage test target, manifest, checksum и доступность;
7. Central Owner DB authority/registry snapshot и текущие tenant routing/authority generations;
8. clock source, UTC timestamps и измерительную неопределённость;
9. контрольные запросы к tenant A и tenant B до отказа;
10. синтетические Grant/Entitlement/Employment/GuestAssignment, включая отозванные до backup и после backup полномочия.

JWT, пароли, connection strings, ключи и реальные ПДн в отчёт/Git не включать.

## 4. Матрица сценариев — все NOT RUN

| ID | Сценарий | Ожидаемый результат |
|---|---|---|
| P05-01 | Создать backup активного Tenant A и сохранить manifest/schema version/checksum | Копия подтверждена, идентичность tenant и версия схемы проверяемы |
| P05-02 | Выполнить серию committed markers до контрольного failure point | Фактическая точка восстановления измеряется по committed data, а не только по времени backup |
| P05-03 | Восстановить Tenant A во временной изолированной среде | Restore не доступен через пользовательские маршруты; Tenant B не затронут |
| P05-04 | Проверить RPO по последнему восстановленному committed marker | Потеря подтверждённых данных ≤1 часа |
| P05-05 | Измерить полный RTO до проверенной доступности Tenant A | От restore_declared_at до tenant_verified_available_at ≤4 часов |
| P05-06 | Сравнить восстановленную БД с manifest, checksum, row counts и бизнес-инвариантами | Integrity и согласованность подтверждены; необъяснённых расхождений нет |
| P05-07 | Восстановить snapshot, содержащий старые Grant/authority generations, после более нового отзыва в Central Owner DB | Tenant остаётся закрытым до reconciliation; старые Grant/permits/generations не возвращают доступ |
| P05-08 | Проверить tenant sentinel, routing generation и сервисную роль после восстановления | Подключение направлено только к Tenant A; чужая БД/роль/tenant B не используются |
| P05-09 | Прервать backup/restore на промежуточных шагах и повторить ту же операцию | Неполная копия не признаётся готовой; повтор идемпотентен или создаёт новую явно учтённую версию |
| P05-10 | Отключить Backup & Archive Storage либо потерять подтверждение операции | Нельзя объявить backup/restore успешным без проверяемого evidence; безопасный повтор и reconciliation |
| P05-11 | Проверить Tenant B во время и после восстановления Tenant A | Доступность и данные B не ухудшены сверх зафиксированного контрольного baseline; межтенантной утечки нет |
| P05-12 | Повторить восстановление из выбранной копии по зафиксированной инструкции | Результат воспроизводим; все ручные шаги, отклонения и время отражены в отчёте |

## 5. Обязательные доказательства

- backup manifest: tenant pseudonymous ID, backup ID, schema version, source generation, creation time, checksum, retention class;
- перечень committed markers и их восстановленное состояние;
- timeline failure point, restore declaration, restore start, integrity completion, authority reconciliation и verified availability;
- измеренные RPO/RTO с источником времени и неопределённостью;
- tenant sentinel и routing generation до/после восстановления;
- доказательства, что старые полномочия не восстановились из snapshot;
- контрольные результаты Tenant B;
- безопасные traces, logs, storage receipts и checksum evidence;
- версия runbook и immutable image/configuration revisions.

## 6. Критерии PASS / FAIL / INCONCLUSIVE

**PASS** допускается, если:
1. P05-01…P05-12 имеют PASS либо документированный SKIP для доказанно неприменимого сценария;
2. измеренный RPO ≤1 часа;
3. измеренный RTO ≤4 часов;
4. integrity, tenant identity, schema version и authority reconciliation подтверждены;
5. Tenant B не затронут, cross-tenant leakage отсутствует;
6. старые полномочия, permit и поколения не возвращаются;
7. доказательства полны и воспроизводимы.

**FAIL:** RPO/RTO превышены; восстановлены некорректные данные; Tenant B затронут; обнаружен cross-tenant доступ; восстановленный snapshot возвращает отозванные права; backup/restore объявлен успешным без manifest/integrity evidence.

**INCONCLUSIVE:** неизвестна фактическая точка восстановления, отсутствуют committed markers, неполны timestamps, не доказана идентичность БД или нет достаточных evidence.

## 7. Разделение PoC-5 и H.3

PoC-5 проверяет восстановление рабочего Tenant DB действующего тенанта и RPO/RTO 1/4 часа.

H.3 проверяет согласованную выгрузку данных/документов из архивной копии: 50 ГБ до 1 рабочего дня и 150 ГБ до 2 рабочих дней, включая согласование состава, manifest, checksum, читаемость и выдачу. Это отдельный acceptance test; успешный PoC-5 не закрывает H.3.

## 8. Текущий вердикт

**Все P05-01…P05-12 — NOT RUN.** План не утверждает физический backup provider, PostgreSQL backup method, SQL/DDL, storage API, credentials или Production readiness. Численные цели RPO/RTO остаются исходными нормативными критериями для действующего Tenant DB.
