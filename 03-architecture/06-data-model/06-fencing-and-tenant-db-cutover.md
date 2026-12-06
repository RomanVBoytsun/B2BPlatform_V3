# Fencing и переключение Tenant DB

**Статус:** Architecture Design — Accepted (Архитектурный механизм согласован); Technology PoC — Pending (техническое подтверждение не выполнено).  
**Область:** логическая модель Prototype и обязательные инварианты MVP/Production.  
**Граница:** документ фиксирует механизм защиты от устаревшего писателя и безопасную последовательность cutover. Он не утверждает, что PostgreSQL guard, триггеры, роли, Resolver или процедура переноса реализованы. Числовые тайм-ауты, продуктовые средства и эксплуатационные параметры требуют отдельного PoC.

Нормативные документы: [перенос Tenant DB и восстановление](08-tenant-db-migration-and-recovery.md), [Tenant Placement Registry](05-tenant-placement-registry.md), [матрица Service Identity и PostgreSQL roles](03-service-identities-and-postgresql-roles.md), [жизненный цикл tenant-bound credentials](04-tenant-bound-credential-lifecycle.md), [изоляция БД и Tenant DB Resolver](02-database-isolation-and-tenant-resolution.md), [VT-36](../../07-testing-methodology/02-test-specifications/VT-36-database-isolation.md).

## 1. Цель и ключевой инвариант

После завершения cutover старый DB target не должен принимать бизнес-записи для tenant_id даже если старый экземпляр приложения не получил событие о переносе, процесс продолжает работать, PostgreSQL-соединение осталось открытым, credential находится в памяти процесса, connection pool не был инвалидирован или запрос поступил по устаревшей placement_version.

**Ключевой инвариант:** в каждый момент существует не более одного DB target, который способен принять авторитетную бизнес-запись для данного tenant_id. При неопределённости запись запрещается в обоих target до восстановления однозначного состояния.

Fencing не должен зависеть только от добровольного поведения Tenant Business API, Resolver, брокера событий или процесса ротации секретов. Последний рубеж отказа должен находиться внутри каждой Tenant DB.

## 2. Выбранная логическая модель

Для Prototype принимается сочетание четырёх механизмов:

1. **Монотонная fencing_epoch** — эпоха права записи, выдаваемая Tenant Placement Registry.
2. **Отдельная LOGIN identity на tenant и эпоху** — старые и новые соединения имеют разные неизменяемые PostgreSQL session identities.
3. **DB-side write guard** — механизм внутри Tenant DB проверяет, что текущая сессия принадлежит разрешённой identity активной эпохи и что запись разрешена.
4. **Cutover orchestration с fail-closed** — Tenant Lifecycle переключает размещение только после блокировки старого writer; новая БД включается после публикации нового target, но до возобновления запросов.

Отдельные DB login identities на эпоху являются обязательной частью выбранной модели. Простая смена пароля у той же LOGIN role недостаточна: уже открытая сессия сохраняет прежнюю аутентифицированную identity.

## 3. DB-side write guard — проверка записи внутри PostgreSQL

### 3.1 Логические объекты защиты

В каждой Tenant DB предусматривается служебная защищённая область (названия логические, не физические имена таблиц):

| Объект | Назначение |
|---|---|
| TenantWriteFence | Одна авторитетная запись: tenant_id, active_epoch, active_writer_login, write_enabled, migration_operation_id |
| TenantWriterIdentity | Реестр LOGIN identities: login identity, tenant_id, db_target_id, fencing_epoch, DB role profile, credential version/status |
| WriteGuard function | Проверка текущей сессии и блокировка от гонки с cutover |
| WriteGuard triggers | Обязательная проверка для всех бизнес-операций изменения данных |

Эти объекты принадлежат отдельной NOLOGIN owner role. Runtime identities не имеют прав изменять, удалять, отключать или обходить их. Приложение не может читать или менять служебный guard state напрямую, если это не требуется отдельным диагностическим контрактом.

### 3.2 Идентификация писателя

- Для каждого tenant_id, db_target_id и fencing_epoch создаётся отдельная LOGIN identity.
- На уровне PostgreSQL instance/cluster LOGIN identity получает CONNECT только к назначенной Tenant DB; CONNECT к другим логическим БД не выдаётся. Если DB target находится в другом кластере, identity создаётся в пределах соответствующего кластера.
- Идентификатор LOGIN identity уникален на уровне PostgreSQL instance/cluster и связан с tenant_id, db_target_id, fencing_epoch, service identity и role profile; повторное использование старой identity запрещено. Это учитывает, что PostgreSQL roles создаются на уровне кластера, а не отдельной database.
- PostgreSQL session_user используется как идентификатор аутентифицированной LOGIN identity. SET ROLE не меняет session_user.
- Пользовательские GUC, переданные параметры tenant_id, fencing_epoch, application_name и другие значения сессии не считаются доказательством полномочий: клиент может их подменить.
- Таблица TenantWriterIdentity связывает session_user с tenant_id, db_target_id, fencing_epoch и разрешённым DB role profile.
- Запись разрешается только если identity совпадает с active_writer_login и её эпоха совпадает с TenantWriteFence.active_epoch.

### 3.3 Проверка каждой записи и блокировка гонки

Перед INSERT/UPDATE/DELETE и другими разрешёнными изменениями DB-side guard должен:
1. получить блокировку строки TenantWriteFence, совместимую с чтением и конфликтующую с переключением/обновлением fence;
2. прочитать актуальное состояние fence;
3. проверить write_enabled = true;
4. проверить совпадение session_user, tenant_id и fencing_epoch с активной writer identity;
5. отклонить операцию при любом несовпадении или неопределённости.

Рекомендуемый логический шаблон — проверка через защищённую функцию и блокировку строки fence на время транзакции (например, SELECT FOR SHARE), а переключение выполняется транзакцией, изменяющей ту же строку. Cutover update получает конфликтующую блокировку и ждёт завершения всех транзакций, которые уже прошли guard. После commit переключения новые операции старой identity видят отключённый fence/новую эпоху и отклоняются.

При уровнях изоляции транзакций, где повторное чтение может видеть устаревший snapshot, конфликт версии должен приводить к serialization failure/отказу, а не к разрешению записи по старой эпохе. Точная реализация и поведение для поддерживаемых уровней изоляции проверяются PoC.

### 3.4 Полное покрытие объектов

Защита должна охватывать все пути изменения бизнес-данных:
- INSERT, UPDATE, DELETE и разрешённые функции/процедуры;
- partitioned tables и их партиции;
- новые таблицы, создаваемые миграциями;
- массовые операции и COPY;
- фоновые задания и интеграционные записи.

Runtime roles не получают TRUNCATE, DDL, права владельца объектов, права отключать триггеры, BYPASSRLS, SUPERUSER, REPLICATION, session_replication_role или другие привилегии обхода guard. Изменение схемы и создание объектов выполняются только ограниченной migration identity. Миграция обязана обеспечить guard на всех новых/изменённых writable объектах до допуска runtime трафика.

Если какой-либо класс записи не может быть защищён guard, он должен быть явно закрыт runtime identities либо иметь отдельный проверяемый fence gate. Непокрытый путь записи блокирует допуск к cutover.

### 3.5 Безопасность функции и владельца

WriteGuard function:
- принадлежит NOLOGIN owner role;
- не даёт runtime identity прав на guard tables;
- при использовании SECURITY DEFINER имеет фиксированный безопасный search_path, квалифицированные имена объектов и минимальные привилегии;
- не принимает от клиента роль, tenant_id или epoch как доверенный аргумент;
- использует аутентифицированную session_user;
- не допускает отключения или подмены триггеров runtime identity.

Окончательный SQL, набор триггеров, обработка partitioning и защита от обходов проверяются в [PoC-FENCE-01 — PostgreSQL WriteGuard и fencing](../../08-development/02-proof-of-concept/poc-writeguard-fencing.md). Само наличие функции или поля fencing_epoch не является доказательством защиты.

## 4. Жизненный цикл writer identities

| Объект | Правило |
|---|---|
| Текущая identity эпохи E | Разрешена только в активной Tenant DB при active_epoch = E и write_enabled = true |
| Identity будущей эпохи E+1 | Может быть создана заранее, но не может выполнять запись до активации fence |
| Старая identity эпохи E после fence | Новые записи запрещены DB guard; LOGIN дополнительно блокируется |
| Отозванная identity | Не используется повторно и не включается повторно |
| Migration identity | Отдельна от runtime writer, действует только в рамках migration operation и не может обходить write fence бизнес-данных |
| DBA/операционная identity | Не является штатным бизнес-писателем; аварийное вмешательство аудируется и выполняется вне обычного cutover |

Выдача credentials на новую эпоху разрешается только для db_target_id, опубликованного в Tenant Placement Registry, и только после перехода placement в состояние, допускающее запись.

## 5. Последовательность cutover

Пусть исходное размещение имеет placement_version = P и fencing_epoch = E. Новый target должен получить P+1 и E+1.

### Фаза 0 — подготовка

1. Создать migration_operation_id и проверить отсутствие конкурирующей миграции.
2. Подготовить целевую Tenant DB, инфраструктурные зависимости, совместимую схему и служебные роли. Перенос данных и полная проверка целостности выполняются после source fence по [протоколу переноса Tenant DB](08-tenant-db-migration-and-recovery.md).
3. Создать LOGIN identity для tenant_id/E+1 и запись TenantWriterIdentity на target; оставить её неактивной.
4. Установить на target write_enabled = false.
5. Убедиться, что target не доступен для бизнес-записи через Resolver и не выдаёт рабочие credentials.
6. Исходный target остаётся единственным writer эпохи E.

### Фаза 1 — freeze и drain

1. Tenant Lifecycle переводит migration operation в CutoverInProgress и запрещает приём новых бизнес-команд записи для tenant_id.
2. Resolver/Command Admission прекращает выдавать новые write permissions для старой placement revision.
3. Очереди команд для tenant_id приостанавливаются или удерживаются без выполнения; повторы остаются идемпотентными.
4. Connection Pool Manager прекращает выдачу новых соединений для записи и выполняет drain активных транзакций.
5. Проверяется завершение/отмена активных транзакций; неопределённые бизнес-эффекты сверяются.

### Фаза 2 — необратимый fence источника

1. Cutover coordinator начинает транзакцию на исходной Tenant DB.
2. Получает эксклюзивную блокировку строки TenantWriteFence. Она ждёт завершения всех транзакций, удерживающих блокировку после прохождения WriteGuard.
3. Устанавливает write_enabled = false, active_epoch = E+1, очищает active_writer_login или переводит его в fenced state.
4. Фиксирует migration_operation_id и причину переключения.
5. Commit транзакции fence.
6. Блокирует старую LOGIN identity для новых подключений и завершает оставшиеся сессии этой identity.
7. Повторная попытка записи по старой сессии должна быть отклонена DB guard даже если процесс не получил уведомление.

После успешного commit source fence старый target не может автоматически снова стать writer. Возврат к нему — отдельная recovery операция с новой эпохой и подтверждением состояния данных.

### Фаза 2A — перенос и проверка данных

Для Prototype после source fence выполняется Offline Consistent Copy:
1. Создать database-scoped backup/copy fenced source DB и сохранить manifest.
2. Восстановить только Tenant DB в target; не переносить произвольные cluster-wide roles и привилегии.
3. Проверить schema_version, объекты, данные, ограничения, sequences, owners/grants, контрольные суммы и отсутствие данных других tenant.
4. При любом расхождении оставить source fenced, target закрытым; Registry не публикует target как активный.
5. Только после подтверждения validation перейти к публикации placement.

Online Copy + CDC (начальная копия и поток изменений) не входит в базовый Prototype; целевой вариант для последующих этапов и допускается только после отдельного PoC. Подробности и ограничения — в [модели переноса Tenant DB и восстановления](08-tenant-db-migration-and-recovery.md).

### Фаза 3 — публикация нового размещения

1. Tenant Lifecycle выполняет compare-and-swap (сравнение и условное обновление): ожидаемая текущая пара P/E должна совпадать с авторитетной записью.
2. Если пара не совпадает или migration_operation_id не соответствует, операция прекращается; автоматический повтор без сверки запрещён.
3. Registry публикует target_db_target_id как новый active target, placement_version = P+1, fencing_epoch = E+1, состояние остаётся CutoverInProgress/TargetPendingActivation. Публикация разрешена только после успешного переноса и проверки данных.
4. Credential Issuer и Resolver не выдают write credentials и не разрешают запись, пока состояние не переведено в Active.

### Фаза 4 — активация target

1. На целевой Tenant DB в транзакции обновляется TenantWriteFence: active_epoch = E+1, active_writer_login = новая LOGIN identity, write_enabled = true.
2. Проверяется, что старые/посторонние identities не совпадают с разрешённой identity.
3. Проверяется успешность подключения новой identity и отказ старой identity на source.
4. Tenant Lifecycle переводит новую версию placement в Active.
5. Credential Issuer начинает выдавать credentials только для target/P+1/E+1.
6. Resolver создаёт новые tenant-scoped pools для target/P+1/E+1.
7. После проверки единственного writer возобновляется приём бизнес-команд.

Между публикацией нового target и активацией его guard возможен короткий период отказа в записи. Это намеренное fail-closed поведение. Доступность не имеет приоритета над предотвращением split-brain и двойной авторитетной записи.

## 6. Почему переключение атомарно с точки зрения бизнес-инварианта

Реестр, исходная и целевая PostgreSQL DB не участвуют в общей ACID-транзакции. Поэтому система не заявляет распределённую атомарную транзакцию.

Атомарность достигается как **безопасный протокол переключения с окном недоступности записи**:
- до fence источника writer только исходный;
- после fence источника ни исходный, ни целевой writer не активен до публикации/активации target;
- после активации target writer только целевой;
- при неопределённом результате обе стороны остаются закрыты для записи до восстановления однозначного состояния.

Допустима временная недоступность записи. Недопустимы два writer, потеря подтверждённой записи или автоматический выбор БД по локальному кешу.

## 7. Восстановление при сбоях

| Момент сбоя | Безопасное состояние | Действие восстановления |
|---|---|---|
| До freeze | Source — единственный writer | Отмена операции допустима |
| После freeze, до source fence | Source — единственный writer, приём команд остановлен | Проверить активные транзакции; безопасно снять freeze или продолжить |
| Во время ожидания lock на source | Source guard не переключён; текущие транзакции завершаются | Не публиковать target; завершить drain и повторить fence |
| После source fence, до завершения copy/restore/validation | Ни один target не принимает запись | Повторить перенос из проверенного manifest либо выполнить отдельную recovery operation; target не публиковать |
| После source fence и validation, до публикации registry | Ни один target не принимает запись | Сверить source fence, контрольные суммы и migration operation; продолжить CAS либо recovery процедуру |
| После публикации registry, до target activation | Ни один target не принимает запись | Проверить CAS и source fence; активировать только назначенный target |
| После target activation, до Registry Active | Target guard активен, но Resolver/Credential Issuer блокируют запись из-за состояния CutoverInProgress | Завершить проверку и перевести Registry в Active либо выполнить отдельный recovery; не активировать source |
| После Registry Active, до снятия freeze | Target — единственный writer, входящие команды удерживаются | Проверить resolver/pools и возобновить admission |
| После первых записей в target | Target — единственный writer | Автоматический rollback на source запрещён; возврат только через обратную миграцию с новой эпохой |

Все шаги должны быть идемпотентны по migration_operation_id и иметь сохраняемые checkpoints. Повтор шага не должен повторно активировать старую эпоху или включать оба target.

## 8. Условия запрета автоматического rollback

Автоматический возврат на source запрещён:
- после commit source fence;
- после публикации новой placement version;
- после первой подтверждённой бизнес-записи в target;
- при неизвестном состоянии транзакций/сессий;
- при невозможности доказать целостность данных и единственность writer.

Для возврата создаётся новая migration operation и новая fencing_epoch. Если target уже принял записи, сначала выполняется согласованная обратная синхронизация/сверка; простое изменение active_db_target_id запрещено.

## 9. Требования к конкурентности и отказам

- Одновременно допускается только одна migration operation для tenant_id; обеспечивается уникальным активным lock/lease в Tenant Lifecycle с CAS по placement_version.
- Все изменения registry условны относительно ожидаемых placement_version и fencing_epoch.
- Все записи Tenant DB проходят DB-side guard.
- WriteGuard удерживает блокировку строки fence до завершения транзакции.
- Cutover не может пройти fence, пока транзакция, прошедшая guard, не завершилась.
- Старые соединения не становятся доверенными из-за сохранения TCP-сессии.
- Недоступность Registry, Resolver, Credential Issuer или неизвестность fence приводит к отказу в новой записи.
- Потеря связи с координатором после source fence не приводит к автоматической активации source.
- Реплика/standby не может принимать запись; переключение PostgreSQL HA не должно откатывать fencing state. Требуется отдельное доказательство сохранения fence при failover/restore.
- Восстановление резервной копии не должно возвращать более старую fencing_epoch в активную эксплуатацию; перед открытием записи epoch сверяется с авторитетным Registry и повышается при необходимости.

## 10. Границы защиты и остаточные риски

DB-side guard защищает от устаревших/неавторизованных runtime writers при условии, что runtime identity не имеет административных полномочий.

Он не защищает от PostgreSQL superuser или владельца хоста, намеренно отключившего guard; компрометации DB_OWNER/DBA_ADMIN; ошибки в trigger coverage или миграции, оставившей writable table без guard; компрометации активной Tenant Business workload, имеющей право запрашивать credentials активного tenant scope; отката/восстановления БД без сверки fencing state.

Эти риски закрываются раздельными DBA identities, SOD, аудитом, ограничением доступа к инфраструктуре, проверками миграций, резервированием и отдельной моделью угроз. Не заявлять абсолютную защиту от привилегированного администратора СУБД.

## 11. Обязательные доказательства для PoC

До признания механизма технически пригодным необходимо подтвердить:
1. Старое и новое LOGIN role различимы через session_user на уже открытых и новых соединениях.
2. WriteGuard отклоняет INSERT/UPDATE/DELETE старой identity после fence.
3. Транзакция cutover, меняющая guard row, ждёт все ранее допущенные write transactions.
4. При конкурентной записи и cutover не возникает записи после commit source fence.
5. Все writable tables, partitioned tables, процедуры и массовые операции покрыты guard либо закрыты runtime grants.
6. Runtime не может отключить триггер, изменить guard state, подменить session identity, использовать replication bypass или получить owner/superuser rights.
7. При каждом crash point из раздела 7 система остаётся в fail-closed состоянии и восстанавливается без двух writer.
8. Resolver и Credential Issuer не выдают доступ по старой placement_version/fencing_epoch.
9. HA failover и restore не возвращают старую эпоху в состояние, разрешающее запись.
10. Все результаты привязаны к версии PostgreSQL, конфигурации, миграций, commit SHA и протоколу PoC.

## 12. Связь с VT-36

Добавляется отдельный сценарий **VT-36-J — fencing и stale writer**:
- оставить открытое соединение со старой LOGIN identity;
- начать и удерживать транзакцию, прошедшую WriteGuard;
- инициировать cutover и подтвердить, что fence ждёт завершения транзакции;
- завершить fence и проверить отказ старой identity на том же открытом соединении;
- проверить, что старая identity не может писать после публикации нового placement;
- проверить активацию только новой identity на target;
- проверить crash points и восстановление без двух writer;
- проверить отсутствие обхода через TRUNCATE, DDL, partitioning, COPY, функции, migration/DBA и HA restore.

VT-36-J является проектом сценария. До PoC и реализации результат не считается Passed. Общий VT-36 остаётся Not Run.

## 13. Открытые вопросы PoC

1. Поддерживаемые уровни изоляции транзакций и точный lock protocol для guard row.
2. Техническая реализация trigger/function и автоматическое обеспечение покрытия всех writable объектов.
3. Механизм блокировки LOGIN identity и завершения существующих сессий с ограниченными административными полномочиями.
4. Совместимость механизма с пулом подключений и используемым драйвером.
5. Поведение при PostgreSQL HA failover, восстановлении и репликации.
6. Стоимость guard check/lock на каждую бизнес-транзакцию и влияние на пропускную способность.
7. Выбор конкретного продукта/механизма orchestration и аудит операций.

[Placement Registry](05-tenant-placement-registry.md) · [DB roles](03-service-identities-and-postgresql-roles.md) · [Tenant-bound credentials](04-tenant-bound-credential-lifecycle.md) · [VT-36](../../07-testing-methodology/02-test-specifications/VT-36-database-isolation.md)
