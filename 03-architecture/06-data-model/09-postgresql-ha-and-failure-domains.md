# PostgreSQL HA, отказовые домены и инфраструктурное восстановление

**Статус:** Architecture Design — Accepted (логическая модель отказоустойчивости согласована); Physical Topology / Technology Selection — Pending (физическая топология и продукты не выбраны); HA PoC — Not Run.  
**Область:** Production-профиль PostgreSQL, Tenant DB clusters, Central Owner DB, Owner Business DB и IAM DB.  
**Граница:** документ определяет требования к отказовым доменам, HA, резервным копиям, failover, DR и наблюдаемости. Он не утверждает число серверов, зоны доступности, конкретный HA manager, облачного провайдера, параметры синхронной репликации, числовые SLO или реализацию.

Нормативные документы: [изоляция БД и Tenant DB Resolver](../06-data-model/02-database-isolation-and-tenant-resolution.md), [Tenant Placement Registry](../06-data-model/05-tenant-placement-registry.md), [Fencing и переключение Tenant DB](../06-data-model/06-fencing-and-tenant-db-cutover.md), [перенос Tenant DB и Recovery Gate](../06-data-model/08-tenant-db-migration-and-recovery.md), [Workload Identity](../07-security-model/21-workload-identity-and-service-authentication.md), [Compromise Recovery](../07-security-model/14-compromise-recovery.md), [PoC-5](../../08-development/02-proof-of-concept/poc-scenarios-04-05.md).

## 1. Цели и термины

Разделяются четыре разных механизма:

| Механизм | Назначение | Не заменяет |
|---|---|---|
| High Availability (HA — высокая доступность) | Сохранение обслуживания при отказе узла/процесса в пределах предусмотренного отказового домена | Backup/PITR и защиту от логической порчи |
| Failover (переключение) | Назначение нового PostgreSQL primary после подтверждённого отказа прежнего | DR в другом отказовом домене |
| Backup / Point-in-Time Recovery (PITR — восстановление на момент времени) | Восстановление данных после удаления, повреждения, ошибочной операции или потери кластера | Автоматический HA failover |
| Disaster Recovery (DR — аварийное восстановление) | Восстановление после потери площадки/зоны/критической инфраструктуры | Восстановление доверия после компрометации |

**Ключевые инварианты:**
1. Для каждого PostgreSQL cluster существует не более одного writable primary.
2. Старый primary не может продолжить запись после подтверждённого failover; fencing старого узла обязателен до открытия нового writer.
3. Standby не обслуживает бизнес-запись и не становится writer по собственному решению.
4. Backup, WAL archive, ключи шифрования и учётные данные восстановления не должны зависеть только от исходного PostgreSQL cluster или той же инфраструктурной административной границы.
5. Восстановление Tenant DB не меняет tenant_id и не восстанавливает старые credentials/fencing_epoch.
6. При неизвестном состоянии quorum, primary или fencing применяется fail-closed: новый writer не открывается до разрешения неопределённости.

## 2. Отказовые домены

Отказовой домен — инфраструктурная область, отказ которой может одновременно вывести из строя несколько компонентов.

Для Production необходимо различать как минимум:

- процесс/контейнер;
- VM или физический сервер;
- rack/host group;
- зона доступности/ЦОД;
- площадка/регион;
- отдельный административный и backup security domain.

Расположение двух PostgreSQL узлов на одном физическом сервере или в одной зоне не обеспечивает независимость от отказа этой зоны. Два контейнера на одной VM не считаются HA.

### 2.1 Логические классы данных и кластеры

Логические БД остаются раздельными независимо от физической топологии:

| Логическая область | Production размещение — целевой принцип | Причина |
|---|---|---|
| Central Owner DB | Отдельный HA cluster или выделенная защищённая группа ресурсов | Авторитетные глобальные данные, Tenant Lifecycle и Placement Registry |
| IAM DB | Отдельная HA группа/cluster либо изолированный ресурс с самостоятельным восстановлением | IAM — общеплатформенная зависимость; отказ не должен смешиваться с хозяйственными данными |
| Owner Business DB | Отдельная HA группа/cluster или независимый пул ресурсов | Изоляция коммерческих и хозяйственных данных Владельца |
| Tenant DB | Группы кластеров по capacity, tenant scope, классу данных и отказовому домену; placement контролируется Registry | Масштабирование и перенос отдельного тенанта/группы без изменения владельца данных |

Это целевая логическая декомпозиция отказовых доменов, а не утверждение, что каждому tenant требуется отдельный физический кластер. Один кластер может содержать несколько Tenant DB, но его отказ затрагивает все размещённые в нём тенанты. Количество кластеров и стратегия sharding/placement определяются нагрузкой, стоимостью, классом данных и допустимым радиусом отказа.

### 2.2 Prototype

Согласованная топология Prototype — один PostgreSQL instance с отдельными logical databases. Это не HA и не независимые физические отказовые домены. Отказ instance/host может одновременно затронуть Central Owner, Owner Business, IAM и Tenant DB.

Для Prototype обязательны:
- автоматизированный backup и архив WAL за пределами локального диска/сервера;
- контроль завершения и целостности backup;
- документированное восстановление в изолированный PostgreSQL instance;
- отдельная проверка восстановления одной Tenant DB без подмены остальных logical DB;
- отсутствие обещания автоматического failover и нулевого RPO.

## 3. Целевая модель PostgreSQL HA для Production

Для каждого критичного PostgreSQL cluster предусматривается архитектурный паттерн:

1. **Primary** — единственный узел приёма бизнес-записи.
2. **Standby** — минимум один узел репликации в независимом failure domain; количество и география узлов определяются NFR и бюджетом.
3. **Quorum / Consensus component (кворумный компонент)** — независимое подтверждение права на promotion и предотвращение split-brain. Он не должен зависеть только от primary или standby.
4. **HA Manager / Failover Controller** — контролирует здоровье, допустимость promotion, fencing прежнего primary и изменение роли узлов.
5. **Stable DB endpoint** — управляемый endpoint/Service Discovery для клиентов; адрес primary не зашивается в приложения.
6. **Backup/WAL archive** — независимая система резервирования, не являющаяся standby.

Конкретная реализация может использовать Patroni и etcd/Consul либо другой проверенный PostgreSQL HA механизм. Это кандидаты, а не утверждённый стек. Обязательны тесты quorum loss, network partition, delayed standby, failed fencing и повторного присоединения старого primary.

### 3.1 Запрет split-brain

Promotion standby допускается только при однозначном подтверждении, что старый primary:
- остановлен или изолирован от клиентской записи;
- потерял возможность обслуживать write traffic;
- не может автоматически вернуться в роль primary при восстановлении сети.

Если fencing прежнего primary не подтверждён, promotion не выполняется. Предпочтительна временная недоступность записи, а не риск двух writable primary.

После восстановления старый primary присоединяется как standby только через контролируемую процедуру сверки timeline/LSN и при необходимости полного reseed. Простое включение узла в сеть не возвращает ему право записи.

### 3.2 Репликация и RPO

Синхронная/асинхронная репликация выбирается для каждого класса данных по измеренным требованиям к RPO, задержке и доступности.

- Synchronous replication (синхронная репликация) может уменьшить риск потери подтверждённых транзакций, но увеличивает зависимость доступности записи от standby и сетевой задержки.
- Asynchronous replication (асинхронная репликация) сохраняет доступность при большей задержке, но при failover возможна потеря последних подтверждённых primary commits.
- Promotion асинхронной standby допускается только если фактическая потеря данных укладывается в утверждённый RPO и зафиксирована ответственным решением.
- Нельзя называть RPO=0 гарантией без доказательства поведения при отказах, сетевом разделении и подтверждении commit.
- Для каждой группы кластеров фиксируются режим, число синхронных standby, допустимое отставание, правила promotion и поведение при потере quorum.

Пороговые значения не задаются этим документом: они должны быть выведены из NFR и измерены в PoC/нагрузочных испытаниях.

### 3.3 Ограничения read replicas

Read replica допускается только для явно разрешённых read-only сценариев с определённой допустимой stale-read семантикой. Проверки полномочий, Placement Registry и решения о новой записи не используют потенциально отстающую реплику как авторитетный источник. Resolver получает актуальное размещение через Platform Management API; операции изменения Registry выполняются на primary Central Owner DB.

## 4. Backup, WAL archive и PITR

Для каждого PostgreSQL cluster необходимы:

- регулярные base backups;
- непрерывное архивирование WAL;
- контроль целостности backup и WAL chain;
- шифрование при передаче и хранении;
- независимые ключи/политики доступа;
- защищённое хранилище в отдельном административном и отказовом домене;
- retention по классу данных и юридическим требованиям;
- регулярные restore drills;
- инвентаризация backup sets, версии PostgreSQL, schema version, cluster/DB identity и временной точки.

Backup считается пригодным только после проверки manifest, checksum, полноты WAL chain и фактического тестового restore. Успешный exit code backup job сам по себе не подтверждает восстановимость.

### 4.1 Восстановление одной Tenant DB

Если несколько Tenant DB размещены в одном PostgreSQL cluster, PITR может требовать восстановления всего cluster в отдельную временную среду. Из неё извлекается только нужная Tenant DB после сверки tenant_id, данных и версии схемы. Нельзя выполнять PITR поверх работающего общего cluster для восстановления одного тенанта без отдельного доказанного механизма.

Восстановленная Tenant DB:
- изолирована от бизнес-трафика;
- проходит Recovery Gate из [модели переноса Tenant DB и восстановления](../06-data-model/08-tenant-db-migration-and-recovery.md);
- получает актуальную fencing_epoch и новую LOGIN identity;
- не восстанавливает старые credentials и не открывает доступ автоматически;
- публикуется через Tenant Placement Registry только после проверки целостности и единственного writer.

### 4.2 Backup security domain

Backup не должен быть доступен для изменения теми же runtime/DBA identities, которые администрируют production database. Требуются отдельные backup identities, отдельные полномочия удаления, аудит, защищённое хранение и защита от ransomware/массового удаления. Неизменяемость/WORM и конкретный объектный продукт остаются предметом технологического выбора и проверки.

## 5. DR и площадка восстановления

Для Production определяется отдельная recovery location, способная принять восстановленные критические сервисы и PostgreSQL data. География, количество площадок и active/passive модель остаются открытыми до NFR и cost analysis.

Базовый порядок:
1. объявить DR incident и определить область отказа;
2. выбрать доверенную backup/WAL recovery point;
3. восстановить PostgreSQL cluster в изолированной recovery environment;
4. проверить версии, WAL continuity, schema/data integrity и доверенность среды;
5. восстановить IAM/Secrets/Workload Identity и необходимые зависимости в правильном порядке;
6. проверить Placement Registry и fencing epochs; не допустить старый writer;
7. выполнить Recovery Gate и независимую проверку;
8. направить трафик на восстановленную среду и открыть запись только после подтверждения единственного writer;
9. зафиксировать фактические RTO/RPO, потерянные/повторённые операции и ограничения;
10. после восстановления основной площадки выполнить контролируемый failback как отдельную операцию, не как автоматическое переключение DNS.

Disaster Recovery после компрометации отличается от обычного восстановления доступности. При подозрении на компрометацию backup, ключей или административной среды применяется [Compromise Recovery](../07-security-model/14-compromise-recovery.md) и Trusted Recovery Point; более ранний backup не считается автоматически доверенным.

## 6. Fencing, Tenant Placement и HA — разные уровни

- Cluster HA fencing гарантирует единственный PostgreSQL primary внутри одного cluster.
- Tenant DB fencing гарантирует, что после placement migration старый DB target не принимает запись для tenant_id.
- Tenant Placement Registry определяет авторитетный DB target и версии.
- Application connection pools обновляются по placement_version, fencing_epoch, target и credential version.

Cluster-level fencing не заменяет tenant-level fencing при переносе Tenant DB между разными targets. Tenant-level fencing не заменяет HA quorum и fencing старого primary внутри кластера. Оба механизма должны быть проверены совместно.

## 7. Сеть и безопасность инфраструктуры

- PostgreSQL не публикуется в публичный интернет.
- Подключения разрешены только от утверждённых API/Worker/операционных подсетей и через заданные service identities.
- Между app и DB применяется TLS; для служебных соединений — взаимная аутентификация по согласованному профилю.
- Репликационный трафик разрешён только между зарегистрированными узлами и отдельными replication identities.
- Backup traffic идёт в отдельный защищённый endpoint; runtime application identities не имеют права удалять backup.
- Административный доступ — через отдельный management network/VPN, bastion или эквивалент, с MFA, персональными identities и аудитом.
- Test и Production имеют отдельные trust domains, secrets, certificates, network policies и backup namespaces.
- Network partition и потеря quorum не должны приводить к разрешению второго writer.

CIDR, порты, security groups, правила egress и сетевые маршруты фиксируются в deployment/network specification после выбора инфраструктуры.

## 8. Мониторинг, alerting и операционные сигналы

Минимально наблюдаются:
- состояние primary/standby, timeline, replication lag и WAL archive lag;
- quorum/consensus health и результаты fencing;
- количество переключений, неуспешных promotion и split-brain protection events;
- длительность и результат backup, полнота WAL chain, checksum и возраст последнего проверенного restore;
- заполнение дисков, IOPS, latency, CPU, RAM, connections, locks, deadlocks и transaction age;
- состояние Tenant Placement operations, source/target validation, fence state и длительность cutover;
- возраст credentials, выдача/отзыв, активные старые сессии и connection pools;
- фактические RTO/RPO по каждому restore drill.

Сигнал «backup job completed» не эквивалентен «restore tested». Метрики/логи/трейсы не заменяют независимый аудит и доказательства операций.

## 9. Runbooks и обязательные процедуры

Должны существовать и регулярно проверяться:
1. отказ PostgreSQL primary и controlled failover;
2. потеря quorum / network partition;
3. fencing старого primary и безопасное возвращение standby;
4. потеря standby и восстановление репликации;
5. backup failure / WAL archive gap;
6. PITR всего cluster и извлечение одной Tenant DB;
7. восстановление отдельной Tenant DB по Recovery Gate;
8. потеря площадки и DR;
9. компрометация DBA/backup/ключей и Trusted Recovery Point;
10. failback после DR;
11. смена сертификатов, секретов и replication credentials;
12. восстановление Tenant Placement Registry и согласование placement_version/fencing_epoch с фактическими DB guard states.

Ни одна процедура не должна автоматически открывать запись при неизвестном состоянии primary, placement или fencing.

## 10. Открытые решения

1. Физическая топология: количество узлов, зон, площадок и failure domains.
2. HA manager, consensus/quorum store и способ hardware/cloud fencing.
3. Синхронная/асинхронная репликация по классам данных и допустимый RPO.
4. RTO/RPO для HA, отдельного tenant restore и полного DR; существующие PoC-5 RTO ≤ 4 ч / RPO ≤ 1 ч — критерии испытания, не подтверждённые SLA.
5. Backup tool, WAL archive, object storage, WORM/immutability, encryption/KMS и retention.
6. Нужны ли отдельные PostgreSQL clusters для Central Owner, IAM, Owner Business и Tenant DB groups в первой Production итерации.
7. Read replica policy и допустимые stale reads.
8. Мониторинг, alert thresholds, on-call, escalation и тестовая периодичность.
9. DR location, failback, DNS/service discovery и порядок восстановления зависимостей.
10. Совместимость с PostgreSQL extensions, major upgrades и rolling maintenance.

## 11. Связь с проверками

- PoC-5: backup/restore действующего tenant, независимость данных, RTO/RPO и влияние на соседние tenant.
- PoC-FENCE-01: tenant-level DB-side WriteGuard и stale writer.
- PoC-MOVE-01: перенос Tenant DB между DB targets.
- **PoC-HA-01:** отдельная проверка PostgreSQL quorum, primary fencing, failover, backup/WAL/PITR, tenant restore и DR.
- VT-36: межконтурная и межтенантная изоляция, tenant fencing; не заменяет HA/DR испытания.

[PoC-HA-01](../../08-development/02-proof-of-concept/poc-postgresql-ha.md) · [PoC-5](../../08-development/02-proof-of-concept/poc-scenarios-04-05.md) · [Tenant DB Recovery](08-tenant-db-migration-and-recovery.md)
