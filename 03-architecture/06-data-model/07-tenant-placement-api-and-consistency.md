# Tenant Placement Registry — API, модель данных и конкурентное управление

**Статус:** Architecture Design — Accepted (Архитектурная детализация согласована); OpenAPI / физическая ER-модель — Draft Pending (контракты и физическая схема предстоит оформить).  
**Область:** Tenant Lifecycle внутри Platform Management API; Prototype и последующие этапы.  
**Граница:** документ фиксирует логическую модель агрегата, команды/запросы API, согласованность, конкурентный контроль и события. Он не задаёт окончательные URL/JSON Schema, физические таблицы/индексы, продукт хранения, числовые SLO и не подтверждает реализацию.

Нормативные документы: [перенос Tenant DB и восстановление](08-tenant-db-migration-and-recovery.md), [Tenant Placement Registry](05-tenant-placement-registry.md), [Fencing и переключение Tenant DB](06-fencing-and-tenant-db-cutover.md), [Workload Identity](../07-security-model/21-workload-identity-and-service-authentication.md), [Tenant Lifecycle](../04-state-models/01-tenant-lifecycle-draft.md), [TD-05](../02-domain-model/joining-contract-traceability/technical-decisions/td-05-tenant-lifecycle.md), [контракты API и событий](../../06-technical-specification/03-api-and-event-contracts/README.md).

## 1. Архитектурное размещение и владелец

Tenant Placement Registry является модулем Tenant Lifecycle внутри **Platform Management API** и хранится в **Central Owner DB**. Отдельный физический микросервис или самостоятельная БД этим решением не вводятся.

- Platform Management API — единственный авторитетный владелец состояния и команд изменения placement.
- Tenant DB Resolver — потребитель read-only API; не читает Central Owner DB напрямую.
- Migration/Placement Coordinator — логическая ответственность Workflow Workers/Platform Management, выполняет только утверждённые команды перехода.
- Secrets Management/Credential Issuer получает placement context через защищённый контракт и не меняет реестр.
- Tenant Business API не может создавать, изменять или выбирать db_target_id.
- Инфраструктурный DB Target Catalog управляется доверенной платформенной/операционной процедурой; он не является пользовательским каталогом endpoints.

## 2. Логическая модель данных

### 2.1 TenantPlacement — агрегат размещения

Один агрегат на tenant_id. Все изменения текущего placement сериализуются в пределах этого агрегата.

| Атрибут | Типовой смысл | Правило |
|---|---|---|
| tenant_id | Идентификатор тенанта | PK/неизменяемый |
| placement_version | Версия текущего опубликованного размещения | Монотонная, увеличивается при публикации новой версии |
| fencing_epoch | Эпоха права записи | Монотонная, никогда не уменьшается и не переиспользуется |
| active_db_target_id | Единственный текущий авторитетный target | Не более одного |
| target_db_target_id | Целевой target текущей миграции | NULL вне операции переноса |
| placement_state | Состояние Placement Lifecycle | Только допустимые переходы |
| active_operation_id | Текущая операция миграции | Не более одной активной операции на tenant |
| concurrency_version | Токен оптимистической конкуренции | Изменяется при каждой записи агрегата, включая служебные checkpoints |

Семантика версий:
- placement_version увеличивается при любом изменении опубликованного состояния, влияющего на маршрутизацию или разрешённый режим доступа;
- fencing_epoch увеличивается только при смене/отзыве write authority;
- concurrency_version меняется при каждой мутации агрегата, даже если маршрутизация не изменилась.
| updated_at | Время последнего изменения | UTC |
| policy_version | Версия политики допуска | Фиксируется на переходе |

### 2.2 PlacementOperation — операция переноса

| Атрибут | Назначение |
|---|---|
| operation_id | Уникальный идентификатор операции |
| tenant_id | Тенант, для которого выполняется перенос |
| operation_type | PlacementMigration / Recovery; schema migration — отдельная операция другого владельца |
| source_db_target_id | Исходный target |
| target_db_target_id | Целевой target |
| expected_placement_version | Версия, на основании которой начата операция |
| expected_fencing_epoch | Эпоха, на основании которой начата операция |
| operation_state | Состояние процесса |
| idempotency_key | Ключ идемпотентности команды создания |
| initiated_by / approved_by | Инициатор и подтверждающие роли |
| reason_code | Основание операции |
| created_at / updated_at | UTC-время |
| checkpoint_reference | Ссылка на защищённые результаты шага/доказательства |
| migration_mode | OfflineConsistentCopy для Prototype; OnlineSnapshotCDC — только после отдельного допуска |
| backup_manifest_reference | Идентификатор/ссылка на backup manifest и контрольную точку |
| validation_reference | Ссылка на подтверждённые результаты проверки схемы и данных |

Одновременно допускается только одна активная PlacementOperation для tenant_id. Операция не меняет tenant_id и не становится владельцем бизнес-данных.

### 2.3 PlacementOperationHistory — история переходов операции

Append-only журнал переходов PlacementOperation: operation_id, sequence_no, from_state, to_state, command_id, idempotency_key, actor_workload_id, reason_code, checkpoint_reference, occurred_at и результат проверки. Повторная доставка команды не создаёт повторный переход; конфликт фиксируется отдельным результатом. Секреты и хозяйственные данные не сохраняются.


### 2.4 TenantPlacementHistory — история версий

Append-only (только добавление) история. Каждая публикация новой версии создаёт неизменяемую запись:
- tenant_id;
- placement_version;
- fencing_epoch;
- active_db_target_id;
- placement_state;
- operation_id;
- event_id;
- effective_at;
- initiated_by / approved_by;
- reason_code;
- policy_version;
- reference на доказательства.

Запись истории нельзя обновлять или удалять обычными прикладными ролями. Текущий TenantPlacement является рабочей проекцией последней опубликованной версии; история — источник аудиторской трассировки изменений.

### 2.5 DbTargetCatalog — доверенный каталог размещения

| Атрибут | Назначение |
|---|---|
| db_target_id | Непубличный технический идентификатор target |
| environment | Среда |
| postgres_cluster_ref | Ссылка на зарегистрированный PostgreSQL cluster/instance |
| database_ref | Ссылка на логическую БД в доверенной конфигурации |
| region / zone | Регион/зона, если применимо |
| allowed_data_class / tenant_scope | Допустимый класс данных/область тенантов |
| target_state | Prepared / Active / Draining / Retired / Unavailable |
| config_version | Версия инфраструктурной конфигурации |

Каталог не хранит пароли, приватные ключи или полные connection strings. Resolver получает db_target_id и через доверенную конфигурацию/Secrets Management разрешает подключение. Сырые hostname, port и database name не принимаются из клиентских параметров и не возвращаются внешнему пользователю.

## 3. API-контракты — логический состав

API является внутренним, доступен только аутентифицированным Workload Identities с ограниченными scope. Окончательная спецификация OpenAPI 3.1 оформляется в разделе 06 после согласования контрактов.

### 3.1 Запрос актуального размещения

**GET** /internal/tenants/{tenant_id}/placement

Потребитель: Tenant DB Resolver и Credential Issuer в разрешённом контексте.

Успешный ответ содержит только минимально необходимое:
- tenant_id;
- placement_version;
- fencing_epoch;
- active_db_target_id;
- placement_state;
- access_mode: Denied / ReadOnly / ReadWrite;
- concurrency_version или ETag;
- issued_at и policy_version.

Ответ не содержит credentials, connection string, raw host/port или возможность выбрать другой target.

ReadWrite — разрешённый режим по состоянию Registry, но не замена DB-side WriteGuard. PostgreSQL самостоятельно проверяет active writer identity и fencing_epoch.

### 3.2 Создание операции переноса

**POST** /internal/tenants/{tenant_id}/placement-operations

Запрос содержит:
- target_db_target_id;
- expected_placement_version;
- expected_fencing_epoch;
- idempotency_key;
- reason_code;
- инициатора/основание в контексте аутентифицированного вызова, а не как доверенное поле клиента.

Создание разрешено только Placement Management/Coordinator с соответствующим scope и подтверждением критической операции, если оно требуется CRIT. Tenant Business API не имеет такого права.

Успешный ответ содержит operation_id, operation_state, source/target ids, ожидаемые версии и ссылки на дальнейший статус. Повтор с тем же idempotency_key и тем же содержанием возвращает ту же операцию; повтор с тем же ключом и другим содержанием отклоняется.

### 3.3 Получение состояния операции

**GET** /internal/placement-operations/{operation_id}

Возвращает состояние, текущий шаг, checkpoint references, ожидаемые версии и безопасные диагностические коды. Секреты и данные хозяйственных таблиц не возвращаются.

### 3.4 Команды перехода

Переходы являются явными командами, а не произвольным PATCH полей агрегата:
- PrepareTarget;
- StartCopy;
- ReportValidation;
- BeginCutover;
- ConfirmSourceFence;
- ActivateTarget;
- CompleteOperation;
- AbortBeforeFence;
- StartRecovery.

Каждая команда содержит operation_id, idempotency_key, expected_placement_version, expected_fencing_epoch и checkpoint/evidence reference по применимости. Команда проверяет текущее состояние и разрешённый переход. Нельзя напрямую установить active_db_target_id, fencing_epoch или placement_state произвольным PATCH.

После source fence обычный AbortBeforeFence недоступен. Восстановление выполняется отдельной recovery-командой с новой эпохой и проверкой состояния.

## 4. Конкурентное управление и сильная согласованность

### 4.1 Граница согласованности

- Для одного tenant_id изменения TenantPlacement сериализуются в одной транзакции Central Owner DB.
- Команды, изменяющие placement, выполняются на primary database; read replica не используется как источник актуального разрешения на запись.
- Изменение текущей проекции, добавление TenantPlacementHistory и запись Outbox event выполняются атомарно в одной транзакции.
- События доставляются как минимум один раз; потребители дедуплицируют event_id и при необходимости перечитывают актуальное состояние через API.
- Брокер и локальный кэш не являются источником истины о текущем writer.

### 4.2 Optimistic concurrency и compare-and-swap

Каждая команда изменения передаёт ожидаемые placement_version, fencing_epoch и concurrency_version/ETag.

Команда фиксируется только если все ожидаемые версии совпадают с текущей записью. Если версия устарела, возвращается конфликт (HTTP 409 / PlacementVersionConflict) с актуальными безопасными версиями. Автоматическое повторение команды с подменой версии запрещено; вызывающая сторона должна перечитать состояние и принять новое решение.

Для коротких критических переходов применяется блокировка агрегата в транзакции (например, row-level lock) совместно с проверкой ожидаемых версий. Конкретная реализация и ограничения времени удержания блокировок проверяются при проектировании БД.

### 4.3 Запрет конкурирующих операций

- Уникальное ограничение/эквивалентный транзакционный механизм запрещает более одной активной PlacementOperation на tenant_id.
- Создание операции проверяет Tenant Lifecycle state, отсутствие Decommissioned, отсутствие конфликтующей реактивации/удаления и готовность target.
- Повтор запроса с тем же idempotency_key не создаёт дубликат.
- Конкурирующая команда получает Conflict и не изменяет историю.
- Lease/timeout координатора не даёт права активировать target автоматически; после истечения lease требуется сверить checkpoints и authoritative state.

### 4.4 Outbox и события

В одной транзакции с изменением placement создаётся событие Outbox:
- TenantPlacementChanged;
- PlacementOperationStateChanged;
- TenantPlacementWriteFrozen;
- TenantPlacementTargetActivated;
- TenantPlacementSourceFenceConfirmed — только после подтверждения фактического source DB fence и проверки старой writer identity.

Событие содержит event_id, tenant_id, placement_version, fencing_epoch, db_target_id по назначению, operation_id, state, occurred_at и reason_code. Оно не содержит секретов, connection strings или бизнес-данных Tenant DB. Событие TenantPlacementWriteFrozen отражает команду/состояние оркестрации и не доказывает, что source DB фактически fenced. TenantPlacementSourceFenceConfirmed публикуется только после прямой проверки source DB guard state и отказа старой LOGIN identity.

Повторная доставка не меняет порядок авторитетных версий. Потребитель игнорирует старые версии и дедуплицирует event_id; при пропуске версии перечитывает Registry API.

## 5. Read consistency, кэш и отказное поведение

1. Resolver получает актуальный placement через авторитетный API; решение о новой записи не принимается по устаревшему локальному кэшу.
2. Кэширование для ускорения чтения допускается только после отдельного решения о TTL/версии и механизме отзыва; оно не является разрешением на запись.
3. Если API недоступен, версия неоднозначна, state неизвестен или target unavailable, Resolver запрещает новую запись.
4. Если Tenant Lifecycle сообщает Suspended/Terminated/Decommissioned, доступ определяется Tenant Lifecycle и бизнес-основанием, а не только Placement Active.
5. Если Registry недоступен после source fence, ни source, ни target не активируются автоматически.
6. Если результат команды неизвестен из-за timeout, вызывающая сторона сначала запрашивает состояние operation_id и не повторяет переход вслепую.

## 6. Авторизация API и разделение полномочий

| Workload / роль | Read placement | Create migration | Change placement state | Activate target |
|---|---:|---:|---:|---:|
| Tenant DB Resolver | Да, назначенный tenant scope | Нет | Нет | Нет |
| Credential Issuer | Только необходимый placement context | Нет | Нет | Нет |
| Tenant Business API | Через Resolver/контракт, без прямого DB доступа | Нет | Нет | Нет |
| Placement Coordinator | Да | Да, по политике | Только разрешённые переходы | Только после Gate |
| Platform Management operator | По назначенной роли | По назначенной роли | С подтверждением CRIT/SOD | С независимым подтверждением, если требуется |
| DBA | Нет штатного права менять Registry | Нет | Нет | Нет |
| Infrastructure operator | Управляет DB Target Catalog в своей зоне | Нет | Не меняет tenant placement | Нет |

Точные scope и CRIT-классы утверждаются по модели критических операций и конкретной процедуре. Администрирование PostgreSQL не даёт полномочий менять авторитетный Tenant Lifecycle.

## 7. Инварианты API и модели данных

1. tenant_id неизменяем.
2. На tenant_id существует одна текущая опубликованная версия.
3. placement_version и fencing_epoch монотонны и никогда не переиспользуются.
4. Не более одной активной PlacementOperation на tenant_id.
5. Только явные команды могут менять состояние; произвольный PATCH запрещён.
6. Одна транзакция фиксирует проекцию, историю и Outbox.
7. Событие не является источником истины и не может активировать DB target само по себе.
8. Неизвестная версия или конфликт состояния блокируют запись.
9. DB Target Catalog не содержит credentials и не принимает пользовательские endpoints.
10. После source fence старый target не включается обычной командой отмены; требуется отдельная recovery operation с новой эпохой.
11. Registry не открывает запись, пока DB-side fencing и target guard не подтверждены.
12. История placement неизменяема для штатных прикладных identities.

## 8. Ошибки и коды конфликтов — логические категории

| Код | Смысл | Поведение клиента |
|---|---|---|
| TenantPlacementNotFound | Placement отсутствует | Fail-closed; не выбирать target самостоятельно |
| TenantNotActive | Tenant Lifecycle не допускает операцию | Запретить доступ/запись |
| PlacementVersionConflict | Устаревшая версия | Перечитать Registry и пересмотреть команду |
| PlacementOperationInProgress | Уже есть активная операция | Получить её состояние; не создавать вторую |
| DbTargetNotAllowed | Target не зарегистрирован/не разрешён | Отклонить запрос |
| TargetUnavailable | Target недоступен | Запретить переключение/новую запись |
| InvalidPlacementTransition | Переход не разрешён | Не повторять без нового решения |
| SourceFenceNotConfirmed | Старый writer не подтверждённо заблокирован | Не активировать target |
| TargetGuardNotConfirmed | Целевой DB guard не активирован | Не переводить placement в Active |
| PlacementStateUnknown | Результат операции неизвестен | Сверить operation_id и authoritative state |

## 9. Связь с переносом и Fencing

Registry API управляет логическим состоянием и публикует ожидаемые версии. Он не может одной транзакцией изменить исходную Tenant DB, целевую Tenant DB и Central Owner DB.

Безопасность обеспечивается протоколом из [Fencing и переключение Tenant DB](06-fencing-and-tenant-db-cutover.md):
1. source fence подтверждается непосредственно в исходной БД;
2. Registry публикует target и новую версию через CAS;
3. target guard активируется на новой эпохе;
4. Registry переводится в Active только после подтверждения единственного writer;
5. при неопределённости обе стороны остаются закрытыми для записи.

Registry API не заменяет DB-side WriteGuard и не может объявлять source fenced только на основании команды от приложения.

## 10. Открытые решения перед OpenAPI и ER

1. Физическая схема агрегата и история: таблицы, индексы, ограничения и хранение Outbox.
2. Точные OpenAPI 3.1 paths, DTO, ETag/If-Match, коды ошибок и versioning.
3. Точный список placement states и допустимых переходов с согласованием Tenant Lifecycle.
4. CRIT/SOD для создания и выполнения операций переноса.
5. Read replica/cache policy, TTL и поведение при потере Registry API.
6. Конкретный механизм row locking/CAS и нагрузочные пределы.
7. Политика хранения истории, доказательств и событий.
8. Физическая топология DB Target Catalog и интеграция с Deployment/Secrets.

[Каноническая модель Tenant Placement](05-tenant-placement-registry.md) · [Fencing и cutover](06-fencing-and-tenant-db-cutover.md) · [Workload Identity](../07-security-model/21-workload-identity-and-service-authentication.md) · [API и event contracts](../../06-technical-specification/03-api-and-event-contracts/README.md)
