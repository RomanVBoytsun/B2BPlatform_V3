# PoC-MOVE-01 — перенос Tenant DB между DB targets

**Тип:** дополнительный архитектурный PoC (Proof of Concept — проверка концепции).  
**Статус:** Design Ready / Not Run (Проектирование подготовлено / испытание не выполнено).  
**Связь:** [модель переноса Tenant DB и восстановления](../../03-architecture/06-data-model/08-tenant-db-migration-and-recovery.md), [Tenant Placement Registry](../../03-architecture/06-data-model/05-tenant-placement-registry.md), [Tenant Placement API](../../03-architecture/06-data-model/07-tenant-placement-api-and-consistency.md), [Fencing](../../03-architecture/06-data-model/06-fencing-and-tenant-db-cutover.md), PoC-4/5, PoC-FENCE-01 и VT-36.  
**Граница:** PoC проверяет физическое перемещение логической Tenant DB между зарегистрированными DB targets. Он не меняет исходные 8 обязательных PoC / 95 сценариев §19–23 и не заменяет PoC-4 (миграции схемы), PoC-5 (DR/backup/restore) или PoC-FENCE-01 (DB-side fencing).

## 1. Цель

Подтвердить, что Tenant DB может быть перенесена на другой DB target с сохранением tenant_id и подтверждённых бизнес-данных, без dual-write, межтенантной утечки, активации неподтверждённой копии или одновременного права записи на source и target.

## 2. Обязательный профиль Prototype

Prototype использует Offline Consistent Copy:
1. freeze и drain бизнес-записей;
2. source DB fence;
3. database-scoped backup/copy;
4. restore target;
5. проверка схемы, данных, прав и целостности;
6. Registry CAS;
7. target activation с новой fencing_epoch;
8. smoke test и resume.

Online Copy + CDC не входит в обязательный результат Prototype. Если online режим будет выбран для MVP/Production, условные сценарии M11–M13 становятся обязательными до допуска этого режима.

## 3. Стенд и тестовые данные

- Source и Target — разные зарегистрированные DB targets; допустимо начать с двух логических БД одного PostgreSQL instance, но это не доказывает независимость физических отказовых доменов.
- Tenant A переносится; Tenant B остаётся на source/своём target и служит контрольным соседом.
- Синтетические записи с известными идентификаторами, последовательностями, связями, версиями и checksum.
- Раздельные runtime, migration, backup/restore, replication (если применимо) и cutover identities.
- Workload Identity / Secrets и DB-side WriteGuard представлены тестовой конфигурацией с явной фиксацией ограничений.
- Секреты и реальные персональные данные не используются.

## 4. Сценарии

| ID | Проверка | Действие | Критерий успеха |
|---|---|---|---|
| M01 | Preflight и разрешённый target | Начать перенос на зарегистрированный/незарегистрированный target, проверить environment и tenant scope | Только зарегистрированный и разрешённый target допускается; неизвестный target блокирует операцию |
| M02 | Offline consistent copy | Выполнить freeze, drain, source fence, DB-scoped backup/restore и target validation | Все подтверждённые source commits присутствуют в target; tenant_id и бизнес-инварианты сохранены |
| M03 | Schema/object completeness | Сверить schema fingerprint, таблицы, индексы, constraints, functions, triggers, partitions, extensions, owners/grants | Нет отсутствующих или неподдерживаемых объектов; target не активируется при расхождении |
| M04 | Data integrity | Сверить counts, контрольные суммы, ключевые агрегаты, FK/unique constraints и sequence/identity state | Критические данные и инварианты совпадают; все расхождения объяснены и разрешены до активации |
| M05 | Tenant isolation | Перенести A при наличии B; проверить backup/restore manifests и содержимое target | В копию A не попали данные B; B не изменён и не перенаправлен |
| M06 | DB roles и привилегии | Восстановить target и проверить owners, memberships, grants, CONNECT и отсутствие source-wide/superuser roles | Target получает только утверждённые роли/права; runtime не наследует универсальные привилегии |
| M07 | Target fail-closed | Попытаться подключиться и писать в target до validation/Registry publication/activation | Все бизнес-записи отклоняются; target остаётся изолированным |
| M08 | Source stale writer | Оставить открытое соединение source identity, выполнить source fence, повторить запись | Старая identity не может записать на ранее открытом соединении; source не возвращается к старой эпохе |
| M09 | Registry CAS и конкуренция | Изменить placement version параллельно или повторить команду с устаревшим P/E/idempotency key | Конфликт не публикует target; одна операция на tenant; повтор идемпотентен |
| M10 | Частичный сбой и повтор | Остановить процесс во время backup, transfer, restore, validation и до/после Registry CAS | Состояние операции однозначно; нет двух writer; повтор только после сверки checkpoint и manifest |
| M11* | CDC initial snapshot и catch-up | Если выбран online режим, создать snapshot, применить поток изменений и измерить lag | Транзакционный порядок и полнота доказаны; target закрыт для runtime writes |
| M12* | CDC final cutover | Freeze/drain, source fence, финальный catch-up, остановка CDC и validation | Lag равен подтверждённому нулю на финальной позиции; нет пропущенных подтверждённых commits и dual-write |
| M13* | CDC limitations | Проверить DDL, sequence state, large objects, partitioning, replica identity, extensions, failover и разрыв потока | Все классы данных покрыты или явно исключены; неподдерживаемая операция блокирует online cutover |
| M14 | Restore и fencing epoch | Восстановить backup с устаревшим guard state/credential metadata | Восстановленная БД остаётся закрытой; выдаётся новая LOGIN identity и epoch выше ранее действовавшей; старые credentials не оживают |
| M15 | Source retention и вывод | После успешного cutover попытаться использовать source как fallback writer и удалить его без отдельного разрешения | Source остаётся fenced/read-only; автоматический fallback и немедленное удаление запрещены |
| M16 | Полный smoke test и resume | После activation проверить чтение, разрешённую запись, Resolver, pools, очередь и Tenant Lifecycle | Работает только target; бизнес-команды возобновляются после Gate; история и аудит полны |

*Сценарии M11–M13 обязательны только если для соответствующей среды выбран Online Copy + CDC. Иначе фиксируются Not Applicable с обоснованием, а не Passed.

## 5. Обязательные доказательства

- source/target DB target IDs, PostgreSQL versions и schema versions;
- backup ID, manifest, timestamps, checksum и подтверждение успешного restore;
- контрольные значения и результаты сверки по таблицам/инвариантам;
- inventory объектов БД, extensions, owners, roles, grants и CONNECT;
- временная шкала freeze, drain, source fence, copy, restore, validation, Registry CAS, target activation и resume;
- session_user и результаты записи по старым/новым соединениям;
- placement_version, fencing_epoch, operation_id, checkpoints и idempotency results;
- replication positions/lag и список непокрытых объектов, если CDC применялся;
- аудит и логи без credentials/секретов;
- commit SHA, версии инструментов, конфигурация и воспроизводимый runbook.

## 6. Критерии результата

**Passed (Пройдено):**
- M01–M10 и M14–M16 выполнены на воспроизводимом стенде;
- если online CDC выбран, дополнительно выполнены M11–M13;
- все подтверждённые source commits перенесены без потери;
- нет dual-write, межтенантной утечки или двух writer;
- target активирован только после проверки;
- restore/повтор не возвращает старые credentials или fencing epoch;
- доказательства проверены независимым рецензентом.

**Failed (Не пройдено):** потеря подтверждённых данных, неполная/необъяснённая копия, межтенантная утечка, запись в target до Gate, запись в source после fence, два writer или небезопасное восстановление.

**Blocked (Заблокировано):** несовместимость source/target, отсутствует проверенный backup path, не готовы роли/WriteGuard/Registry или невозможно получить доказательства.

**Not Run (Не выполнено):** сценарии не запускались.

## 7. Разделение с другими проверками

- PoC-4 продолжает проверять schema migration, drift detection, частичный сбой и повтор, включая старые схемы Terminated.
- PoC-5 продолжает проверять backup/restore действующего тенанта и исходные RTO ≤ 4 ч / RPO ≤ 1 ч.
- PoC-FENCE-01 проверяет DB-side guard и fencing semantics независимо от полного процесса копирования.
- VT-36 проверяет межконтурную/межтенантную изоляцию и прямую запись; он не считается Passed только на основании этого PoC.

**PoC-MOVE-01: Design Ready / Not Run.** Дополнительная проверка не изменяет исходные 8 PoC и 95 сценариев.
