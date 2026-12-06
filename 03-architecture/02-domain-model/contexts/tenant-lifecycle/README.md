# Tenant Lifecycle — DDD-паспорт

**Статус:** Accepted — логическая граница и владение; физическая реализация и PoC не подтверждены.

## Назначение и границы

Tenant Lifecycle (жизненный цикл тенанта) управляет созданием экземпляра тенанта, его технической готовностью, активацией, приостановкой, возобновлением, реактивацией, прекращением и контролируемым выводом из эксплуатации. Контекст владеет tenant_id, авторитетным состоянием тенанта, версиями жизненного цикла и процессными операциями.

Не входит:
- юридическое основание присоединения и его юридический жизненный цикл — Joining Contracts / CT-001;
- глобальная идентичность организации и PlatformUserStatus — Organization Registry / CORE-02;
- Person, Account и Employment — Identity & Employment;
- аутентификационные credentials и сессии — IAM;
- физическая топология, управление PostgreSQL и инфраструктурное исполнение как самостоятельные технические обязанности;
- хозяйственные данные и договоры CT-002–015.

Tenant Placement Registry — внутренняя capability Tenant Lifecycle для авторитетного соответствия tenant_id → DB target/version/epoch. Placement state не является Tenant Lifecycle state. Placement migration, schema migration и disaster recovery — разные технические операции; ни одна из них сама по себе не активирует, не приостанавливает и не прекращает Tenant.

Termination и Decommissioning — разные этапы: Terminated прекращает рабочую эксплуатацию tenant, но может сохранять ресурсы и данные для реактивации/выгрузки; Decommissioned фиксируется только после отдельного Decommissioning Gate и подтверждённого вывода ресурсов. После Decommissioned прежний tenant_id не реактивируется.

## Комплект паспорта

- [Доменная модель](domain-model.md) — агрегаты, состояния и инварианты.
- [Команды и события](commands-events.md) — команды и факты жизненного цикла.
- [Контракты и зависимости](context-contracts.md) — CC-04/05/09 и взаимодействия.
- [Владение данными, транзакции и безопасность](data-ownership.md).
- [Оценка сервисной границы](service-boundary-assessment.md).

## Канонические источники

- [CT-001](../../02-contract-model/05-joining-contract.md) — единственный источник юридических правил присоединения.
- [Tenant Lifecycle state model](../../../04-state-models/01-tenant-lifecycle-draft.md) — нормативные состояния.
- [Tenant Placement Registry](../../../06-data-model/05-tenant-placement-registry.md) — placement и его версии.
- [Перенос Tenant DB и восстановление](../../../06-data-model/08-tenant-db-migration-and-recovery.md) — отдельные технические операции.
- [DDD Context Map](../../01-ddd-foundations/01-context-map-draft.md).
- [матрица владения данными](../../01-ddd-foundations/17-data-ownership-source-of-truth.md).

Паспорт не дублирует CT-001 и state model. Он фиксирует границы ответственности и доменные взаимодействия.

## Открытые вопросы

Окончательные агрегаты и их транзакционные границы, точные API/event schemas, эксплуатационные роли, физические механизмы Operation Guard, дедупликация/сверка, TD/PoC и ответственность исполнителей остаются открытыми. Статус реализации и испытаний — Not Run.
