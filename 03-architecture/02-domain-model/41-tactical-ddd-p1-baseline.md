# Tactical DDD — тактическая модель Prototype P1

**Статус:** Design Baseline — тактическая модель P1 сформирована; техническая реализация и испытания не подтверждены.  
**Дата:** 2026-12-06.  
**Основание:** [Strategic DDD P1 baseline](01-ddd-foundations/40-strategic-ddd-p1-baseline.md), функциональный состав P1 и действующие нормативные требования.  
**Назначение:** единая точка входа для этапов 6–10 и реализации P1. Документ задаёт логические агрегаты, инварианты, команды, события и транзакционные границы; он не заменяет договорные спецификации CT и профильные нормативные документы.

## 1. Принципы тактической модели

1. Один агрегат — одна локальная транзакционная граница и один корень агрегата (Aggregate Root — корень агрегата).
2. Инварианты агрегата проверяются и фиксируются атомарно в его авторитетном хранилище.
3. Между агрегатами и контекстами передаются идентификаторы, версии, подтверждённые факты и события; прямое изменение чужих данных запрещено.
4. Не вводить распределённую транзакцию между Control Plane, Owner Business, Tenant Business, IAM и внешними системами. Для межконтекстных процессов применять Outbox/Inbox, идемпотентную обработку, повтор и сверку.
5. Событие означает уже совершившийся факт. Команда выражает намерение и может быть отклонена. Запрос/ответ не подменяет владение фактом.
6. Состояние процесса, пользовательская задача, согласование, полномочие и бизнес-объект — разные модели.
7. Справочники, поисковые индексы, отчёты, рабочие панели и кэши являются проекциями, если явно не назначены авторитетными владельцами.
8. Все агрегаты Owner Business и Tenant Business имеют раздельные экземпляры и данные. Tenant Business операции выполняются только в установленном tenant scope.
9. Для P1 не проектируются агрегаты исключённых доменов BC-13–20, полный CORE-05, DP-10–13 для полного исполнения CT-014, DP-22/CT-015 и коммерческий блок 51.
10. Названия агрегатов и событий ниже — нормативные логические имена для проектирования P1; физические таблицы, классы, API и схемы сообщений определяются на последующих этапах.

## 2. Сводная карта P1: контексты и агрегаты

### 2.1. Control Plane

| Контекст / функция | Агрегат (корень) | Вложенные сущности / значения | Основная ответственность |
|---|---|---|---|
| BC-01 / CORE-03 | Employment | EmploymentPeriod, PositionAssignment | Занятость сотрудника в организации и история назначений |
| BC-01 / CORE-04 | Person | PersonName, ContactPoint, IdentityReference | Карточка физического лица и подтверждённые идентификаторы |
| BC-01 / CORE-04 | Account | AccountMembership, AccountStatus, SessionPolicyRef | Учётная запись и её жизненный цикл; credentials/session принадлежат IAM |
| BC-01 / CORE-04 | RoleDefinition | PermissionRef, RoleScope | Системные и организационные роли и состав разрешений |
| BC-01 / CORE-04 | PermissionAssignment | AssignmentScope, AssignmentPeriod | Назначение/отзыв роли или разрешения субъекту в установленном scope |
| BC-03 / CORE-02 | Organization | RegistrationDetails, Address, Contact, OrganizationStatus | Глобальная идентичность организации |
| BC-03 / CORE-02 | ExternalIdentifierBinding | Identifier, SourceRef, ValidityPeriod | Привязка внешнего идентификатора к organization_id |
| BC-04 / CORE-06 | JoiningContract | ContractVersionRef, EffectiveTerms, SigningEvidenceRef | Отдельный договор CT-001, его юридическое состояние и история |
| BC-04 / CORE-06 | OrganizationContractBasis | OrganizationRef, ActiveContractRef, BasisVersion, ContinuityRef | Защищённый инвариант не более одного действующего основания CT-001 на organization_id |
| BC-04 / CORE-06 | ContractCorrectionCase / ContractReverificationCase | CaseStatus, EvidenceRef, DecisionRef | Отдельные процессы корректировки и повторной проверки; не изменяют юридический оригинал напрямую |
| BC-05 / CORE-07 | Tenant | TenantState, LifecycleVersion, OrganizationRef | Жизненный цикл тенанта и его связь с организацией |
| BC-05 / CORE-07 | LifecycleOperation | OperationType, ExpectedLifecycleVersion, OperationStatus, CorrelationId | Сериализация конфликтующих операций над одним tenant_id; повтор и восстановление безопасны |
| BC-05 / CORE-07 | ProvisioningOperation | ProvisioningStep, RetryState, CorrelationId | Долгоживущая оркестрация подготовки/изменения тенанта; не часть одной ACID-транзакции |
| BC-05 / CORE-07 | DecommissioningCase | RetentionGate, LegalHoldRef, ResourceReadinessRef, CompletionEvidence | Контролируемый вывод тенанта; завершение только после всех обязательных Gate |
| BC-05 / Placement capability | TenantPlacement | PlacementVersion, FencingEpoch, DatabaseLocationRef | Авторитетное размещение и версия/эпоха записи; не смешивать с TenantState |
| BC-06A / CORE-08 | Grant | EmployeeGrant, GrantScope, GrantBasisRef, Generation, GrantStatus, ValidityPeriod | Одно индивидуальное назначение сотруднику и его lifecycle; GuestAccessDecision не является Grant |
| BC-06B / CORE-08 | GuestAccessRequest | ResourceScope, OwnerDecision, ValidityPeriod | Заявка, согласие владельца ресурса, решение и отзыв гостевого доступа |
| Ограниченный TD-P10 | PowerOfAttorneyRecord | PrincipalRef, RepresentativeRef, AuthorityScope, DocumentRef, ValidityPeriod | Реестр выданных/полученных бумажных доверенностей и МЧД в разрешённом P1 объёме; не полный CORE-05 |

### 2.2. Owner Business и Tenant Business

| Контекст | Агрегат (корень) | Вложенные сущности / значения | Основная ответственность |
|---|---|---|---|
| BC-07 / DP-08 | ContractorCard | LocalOrganizationDetails, BankAccountRef, Contact, Representative | Локальная карточка контрагента в конкретном хозяйственном контуре |
| BC-08 / DP-09 | Contract | PartyRef, ContractType, ContractStatus, ActiveVersionRef, ResponsiblePersonRef, DocumentLink | Локальная авторитетная карточка договора и ссылка на применимую версию |
| BC-08 / DP-09 | ContractVersion | Terms, ValidityPeriod, ApprovalOrSigningEvidenceRef, VersionStatus | Неизменяемая редакция юридических условий; отдельная граница версии |
| BC-08 / DP-09 | ContractPositionSet (в составе ContractVersion) | TypedContractPosition, Unit, PriceOrTariffRef, Scope | Позиции принадлежат версии; типизированы по CT, не являются универсальными строками |
| BC-08 / DP-09 | EntitlementEvidence (производная модель) | ContractRef, VersionRef, Scope, Validity | Вычисляемое подтверждение применимого договорного права; не отдельное право и не EmployeeGrant |
| BC-08 / DP-09 | PriceList | PriceListVersion, PriceItem, Unit, Currency, TaxRuleRef | Самостоятельный версионируемый прайс-лист; хозяйственные тарифы, не коммерческая тарификация платформы |
| Shared Documents | Document | DocumentVersion, DocumentLink, RegistrationNumber, DocumentStatus | Карточка документа, версия и связи; бизнес-объект остаётся у доменного владельца |
| Shared Files | FileAsset | FileVersion, StorageObjectRef, Checksum, ScanStatus | Метаданные и жизненный цикл бинарного файла; не юридический смысл документа |
| DP-24 | ApprovalCase | ApprovalRoute, ApprovalStep, ApprovalDecision | Внутреннее согласование/утверждение документа или объекта |
| DP-23 | SigningRecord | SignerReference, ExternalSignatureEvidence, SignedDocumentRef | Регистрация факта внешнего подписания и доказательств; P1 не подписывает документ криптографически |
| DP-26 / CORE-12 | AuditEvidence | EvidencePayloadRef, ActorRef, TargetRef, CorrelationRef | Независимая append-only фиксация аудиторского доказательства |
| Общая способность / блок 22 | UserTask | TaskAssignment, DueDate, TaskStatus, CommentRef | Ручные и автоматические пользовательские задачи; не WorkItem исполнения услуг |
| Блок 32 / BPM | ProcessDefinition | DefinitionVersion, NodeDefinition, TransitionDefinition | Системные/организационные определения P1 BPM; ограниченный набор семи типов блоков |
| Блок 32 / BPM | ProcessInstance | NodeExecution, ProcessVariable, ProcessStatus, CorrelationRef | Экземпляр процесса и история исполнения; не бизнес-агрегат предметной области |
| Блок 13 / НСИ | ReferenceDataset | ReferenceItem, HierarchyNode, DatasetVersion, SourceRef | Версионированный набор внутренних/внешних справочных значений |
| Блок 23 | Calendar | CalendarVersion, WorkingInterval, Holiday, TimeZoneRef | Рабочие календари и периоды; SLA календарь в полном DP-11 не включён в P1 |
| CORE-09 | FeatureCatalog | FeatureDefinition, DependencyRule, CompatibilityRule | Каталог модулей и правила совместимости |
| CORE-09 | TenantFeatureAssignment | FeatureRef, TenantRef, AssignmentStatus, AssignmentVersion | Подключённая функциональность конкретного тенанта |
| CORE-10 | UsagePeriod | UsageCounter, DailyUsageSnapshot, LimitObservation | Фактическое использование и технические/функциональные лимиты без коммерческого начисления |
| CORE-11 | ConfigurationSet | ConfigurationEntry, ConfigurationVersion, ScopeRef | Разрешённые системные/организационные/пользовательские настройки; секреты исключены |
| Блок 25 | Conversation | ConversationParticipant, MessageRef, ConversationState | Чат и состав участников; сообщение хранится в пределах изоляции |
| Блок 26 | NotificationDelivery | NotificationIntent, DeliveryAttempt, ChannelStatus | Доставка уведомления по событию владельца; не владеет исходным событием |
| Блок 24 | MailConnection | ProviderAccountRef, SyncCursor, ConnectionStatus | Подключение к внешней почте; сама почтовая система остаётся источником сообщений |
| Блок 29 / DP-27 | IntegrationConnection | EndpointRef, CredentialRef, MappingVersion, Schedule | Настройки подключения/адаптера; секреты хранятся во внешнем secret store |
| Блок 34 | SupportCase | RequesterRef, Category, Assignment, CaseStatus | Обращение в техническую поддержку и его жизненный цикл |
| Блок 35 | KnowledgeArticle | ArticleVersion, PublicationState, CategoryRef | Статья/инструкция и её публикация |
| Блок 36 | DataQualityCase | QualityFinding, SourceRecordRef, ResolutionStatus | Результат проверки качества; исходную запись исправляет её владелец |

### 2.3. Проекции и read models (модели чтения), не являющиеся агрегатами-источниками

- CORE-01 — административная сводка и команды-маршрутизаторы к владельцам фактов.
- Блок 21 — персональное рабочее пространство.
- Блок 27 — универсальные реестры и поисковые проекции.
- Блок 30 — отчётность и аналитические проекции.
- Панели мониторинга, метрики и трассировки — Observability, не доменные события.
- Агрегированные статусы организации/тенанта/договоров строятся из событий и авторитетных API, но не становятся новым источником истины.

### 2.4. Уточнение агрегатных границ по профильным паспортам

Чтобы сводный baseline не подменял ранее согласованные профильные модели, применяются следующие решения:

| Область | Тактическое решение | Что не считается решённым |
|---|---|---|
| CT-001 | JoiningContract — агрегат одного договора; OrganizationContractBasis — отдельный агрегат/защищённая граница на organization_id для инварианта единственного действующего основания; Correction/Reverification — отдельные case/workflow aggregates | Физическая реализация атомарности между договорами одной организации и точные поля остаются на этапе 7/PoC |
| Tenant Lifecycle | Tenant, LifecycleOperation, TenantPlacement и DecommissioningCase — раздельные агрегатные границы; Placement не объединяется с Tenant | Реальная сериализация worker-операций, DB-side fencing и восстановление требуют PoC |
| Contract Access | Корень агрегата называется Grant; EmployeeGrant — бизнес-понятие индивидуального назначения. Команды/события сохраняют терминологию профильного паспорта | SLO отзыва и runtime enforcement остаются Not Run |
| Cross-Tenant Access | GuestAccessRequest — самостоятельный агрегат; решение и отзыв принадлежат его lifecycle; создание Grant выполняется отдельно в DP-06 | Роли согласующего и юридические основания, оставленные открытыми в паспорте, не выдумываются этим документом |
| Contract Management | Contract и ContractVersion — раздельные агрегатные границы; позиции принадлежат версии как вложенная типизированная модель; PriceList — отдельный версионируемый агрегат; EntitlementEvidence — производная модель | Профильные CT-правила, физические ключи, периодические конфликты и транзакции активации проверяются на этапе 7/9 и в PoC |

Эти решения фиксируют логическую транзакционную декомпозицию P1. Физическая ER/DDL, уровни изоляции и конкурентная корректность не подтверждаются данным документом.

## 3. Инварианты и правила согласованности

### 3.1. Идентичность, организация и занятость

| ID | Инвариант |
|---|---|
| TD-01 | person_id, account_id, employee_id и organization_id — разные идентификаторы с разными владельцами; совпадение ФИО, email или ИНН не даёт права автоматически объединять записи |
| TD-02 | Employment ссылается на Person и Organization, но не владеет ими; период занятости и должность изменяются только в Employment |
| TD-03 | Account не хранит пароль/секрет аутентификации; IAM владеет credentials и sessions, CORE-04 — платформенной учётной записью и состоянием |
| TD-04 | PermissionAssignment допустим только для существующего субъекта, известной роли/permission и допустимого scope; отзыв увеличивает generation/revision и не стирает историю |
| TD-05 | Organization.external identifiers имеют источник, область уникальности и период действия; конфликт сопоставления блокируется для ручного/авторитетного разрешения, не применяется last-write-wins |

### 3.2. Присоединение, тенант и доступ

| ID | Инвариант |
|---|---|
| TD-06 | Признак Пользователя/активного членства не устанавливается только по факту создания карточки или подписания: нужны действующий CT-001, успешный provisioning и допустимый TenantState |
| TD-07 | TenantState и TenantPlacement — разные состояния и версии; смена БД/размещения не должна неявно активировать/приостанавливать тенант |
| TD-08 | Для Tenant lifecycle применяется монотонный lifecycle_version; устаревшая команда не может перезаписать более новую версию |
| TD-09 | ProvisioningOperation идемпотентна по operation_id и шагу; повтор безопасен, частичный сбой восстанавливается/компенсируется, состояние сверяется |
| TD-10 | TenantPlacement изменяется через version/CAS и увеличивает fencing_epoch при каждом cutover/смене владельца записи; stale writer не может продолжать запись после fencing |
| TD-11 | EmployeeGrant требует действующих Employment, Permission, договорного Entitlement и требуемого основания; отзыв/блокировка отражается поколением grant и проверяется целевым API |
| TD-12 | GuestAccessRequest и решение владельца ресурса не создают EmployeeGrant и не расширяют scope сверх указанного ресурса/срока |
| TD-13 | Ни одна команда не может читать/изменять данные другого tenant только по переданному tenant_id; scope подтверждается серверной идентичностью и маршрутизацией |
| TD-14 | TD-P10 хранит учётные сведения/доказательства доверенности; запись или ручная проверка не равны юридическому признанию полномочия системой. Отменённый/истёкший документ нельзя выбирать как действующий |

### 3.3. Контрагенты, договоры и документы

| ID | Инвариант |
|---|---|
| TD-15 | ContractorCard локальна для Owner или конкретного Tenant; организация может иметь несколько локальных карточек, автоматическое слияние по ИНН запрещено |
| TD-16 | Contract принадлежит одному хозяйственному контуру и одному CT-профилю; версии неизменяемы после вступления в действие, корректировка оформляется новой версией/событием согласно CT |
| TD-17 | ContractPosition принадлежит версии договора; код/порядок/единица/условия валидируются в рамках соответствующего CT, универсализация не отменяет типоспецифичные правила |
| TD-18 | Одновременно применима только одна версия договора в соответствующем юридическом scope/периоде, если CT не задаёт специальное правило; пересечение периодов запрещено или проходит явную процедуру изменения |
| TD-19 | PriceList и его версия имеют валюту, единицы, налоговый профиль и период действия; изменение опубликованной версии создаёт новую редакцию, не переписывает расчётную историю |
| TD-20 | DocumentVersion неизменяема; новая редакция не заменяет доказательство ранее зарегистрированного подписания |
| TD-21 | FileAsset доступен только после проверки прав в момент выдачи/передачи; прямой постоянный URL не обходит отзыв доступа, публикацию и tenant scope |
| TD-22 | ApprovalDecision относится к конкретному объекту и версии; изменение объекта после согласования требует повторного согласования по политике маршрута |
| TD-23 | SigningRecord фиксирует только подтверждённый внешний факт и его provenance; наличие записи не является криптографической или юридической проверкой платформой |
| TD-24 | AuditEvidence неизменяемо и независимо от успешности бизнес-транзакции; бизнес-команда не может удалить или переписать аудиторскую запись |

### 3.4. Процессы, задачи, справочники и общие способности

| ID | Инвариант |
|---|---|
| TD-25 | UserTask не является ProcessInstance node и не является WorkItem; задача может ссылаться на них, но не меняет их состояние напрямую |
| TD-26 | ProcessDefinition, использованное для старта ProcessInstance, фиксируется по версии/снимку; редактирование определения не меняет уже запущенный процесс |
| TD-27 | ProcessInstance исполняет только валидированное определение и разрешённые типы блоков; повтор действия защищён idempotency key/correlation |
| TD-28 | ReferenceDataset публикуется как версия; потребитель фиксирует используемую версию или дату применимости, внешнее обновление не переписывает исторический факт |
| TD-29 | CalendarVersion неизменяема; расчёт срока сохраняет календарь, timezone и правило, использованные при вычислении |
| TD-30 | UsagePeriod дедуплицирует входящие usage events по source/event identity; исправление показателя оформляется корректирующей записью, коммерческая цена не вычисляется |
| TD-31 | TenantFeatureAssignment допускается только при валидном tenant state, удовлетворённых зависимостях и разрешённом P1 каталоге; сервер проверяет включение на каждом защищённом вызове |
| TD-32 | NotificationDelivery может повторять доставку, но повтор не создаёт повторного бизнес-эффекта; доставка не изменяет состояние исходного объекта |
| TD-33 | IntegrationConnection не хранит секреты открытым текстом; входящие данные не становятся авторитетными до проверки происхождения и валидации доменом-получателем |
| TD-34 | SupportCase, KnowledgeArticle и DataQualityCase имеют собственные циклы, но не изменяют чужие исходные данные без команды владельца |

## 4. Команды и доменные события

События ниже — логические названия фактов для каталога. Их payload, schema version, транспорт и правила совместимости определяются на этапе 9. Команда и событие не являются синонимами.

| Агрегат | Команды (намерения) | Доменные события (свершившиеся факты) |
|---|---|---|
| Employment | RegisterEmployee, ChangePosition, CloseEmployment | EmployeeRegistered, PositionAssigned, EmploymentClosed |
| Person | RegisterPerson, CorrectPersonDetails, LinkIdentityReference | PersonRegistered, PersonDetailsCorrected, IdentityReferenceLinked |
| Account | InviteAccount, ActivateAccount, BlockAccount, ReactivateAccount, CloseAccount | AccountInvited, AccountActivated, AccountBlocked, AccountReactivated, AccountClosed |
| RoleDefinition / PermissionAssignment | DefineRole, ChangeRolePermissions, AssignRole, RevokeRole | RoleDefined, RolePermissionsChanged, RoleAssigned, RoleRevoked |
| Organization | RegisterOrganization, CorrectOrganizationDetails, ChangeOrganizationStatus | OrganizationRegistered, OrganizationDetailsCorrected, OrganizationStatusChanged |
| ExternalIdentifierBinding | BindExternalIdentifier, ConfirmMatch, RejectMatch, EndBinding | ExternalIdentifierBound, IdentityMatchConfirmed, IdentityMatchRejected, ExternalIdentifierBindingEnded |
| JoiningContract / OrganizationContractBasis | RegisterJoiningContract, RecordExternalSigning, CorrectJoiningContract, ReverifyJoiningBasis, ActivateJoiningBasis, ReplaceJoiningBasis, TerminateJoiningBasis | JoiningContractRegistered, ExternalSigningRecorded, JoiningContractCorrected, JoiningBasisReverified, JoiningBasisActivated, JoiningBasisReplaced, JoiningBasisTerminated |
| Tenant / LifecycleOperation / DecommissioningCase | CreateTenant, ActivateTenant, SuspendTenant, ReactivateTenant, StartDecommissioning, CompleteDecommissioning | TenantCreated, TenantActivated, TenantSuspended, TenantReactivated, DecommissioningStarted, TenantDecommissioned |
| ProvisioningOperation | StartProvisioning, RetryProvisioningStep, CompleteProvisioning, CompensateProvisioning | ProvisioningStarted, ProvisioningStepCompleted, ProvisioningCompleted, ProvisioningFailed, ProvisioningCompensated |
| TenantPlacement | AssignPlacement, PrepareCutover, CommitCutover, FenceOldWriter | PlacementAssigned, CutoverPrepared, PlacementChanged, WriterFenced |
| Grant | EvaluateGrantEligibility, IssueEmployeeGrant, AmendEmployeeGrant, SuspendEmployeeGrant, RevokeEmployeeGrant, ExpireEmployeeGrant, ReconcileGrantState | EmployeeGrantEligibilityEvaluated, EmployeeGrantIssued, EmployeeGrantAmended, EmployeeGrantSuspended, EmployeeGrantRevoked, EmployeeGrantExpired, GrantStateReconciliationRequired, GrantStateReconciled |
| GuestAccessRequest | SubmitGuestRequest, ApproveGuestRequest, RejectGuestRequest, RevokeGuestAccess | GuestRequestSubmitted, GuestAccessApproved, GuestAccessRejected, GuestAccessRevoked |
| PowerOfAttorneyRecord | RegisterPoA, UpdatePoARecord, RecordManualReview, RecordCancellation | PoARecordRegistered, PoARecordUpdated, PoAManualReviewRecorded, PoACancellationRecorded |
| ContractorCard | CreateContractorCard, CorrectContractorCard, ArchiveContractorCard | ContractorCardCreated, ContractorCardCorrected, ContractorCardArchived |
| Contract / ContractVersion | CreateContract, AddContractVersion, ActivateContractVersion, SuspendContract, TerminateContract, CorrectContractVersion | ContractCreated, ContractVersionAdded, ContractVersionActivated, ContractSuspended, ContractTerminated, ContractVersionCorrected |
| PriceList | CreatePriceList, AddPriceListVersion, PublishPriceListVersion, RetirePriceList | PriceListCreated, PriceListVersionAdded, PriceListVersionPublished, PriceListRetired |
| Document / FileAsset | RegisterDocument, AddDocumentVersion, AttachFile, ScanFile, ArchiveDocument | DocumentRegistered, DocumentVersionAdded, FileAttached, FileScanCompleted, DocumentArchived |
| ApprovalCase | StartApproval, RecordApprovalDecision, ReturnForRevision, CompleteApproval | ApprovalStarted, ApprovalDecisionRecorded, ApprovalReturned, ApprovalCompleted |
| SigningRecord | RecordExternalSignature, LinkSigningEvidence, CorrectSigningMetadata | ExternalSignatureRecorded, SigningEvidenceLinked, SigningMetadataCorrected |
| AuditEvidence | AppendAuditEvidence | AuditEvidenceAppended |
| UserTask | CreateTask, AssignTask, ChangeDueDate, CompleteTask, CancelTask | TaskCreated, TaskAssigned, TaskDueDateChanged, TaskCompleted, TaskCancelled |
| ProcessDefinition / ProcessInstance | CreateDefinition, ValidateDefinition, PublishDefinition, StartProcess, ExecuteProcessAction, CancelProcess | ProcessDefinitionCreated, ProcessDefinitionValidated, ProcessStarted, ProcessActionCompleted, ProcessCompleted, ProcessFailed, ProcessCancelled |
| ReferenceDataset / Calendar | ImportDataset, PublishDatasetVersion, ImportCalendar, PublishCalendarVersion | ReferenceDatasetImported, ReferenceDatasetPublished, CalendarImported, CalendarVersionPublished |
| FeatureCatalog / TenantFeatureAssignment | DefineFeature, UpdateDependencies, EnableFeature, DisableFeature | FeatureDefined, FeatureDependenciesChanged, TenantFeatureEnabled, TenantFeatureDisabled |
| UsagePeriod | RecordUsage, ReconcileUsage, CloseUsagePeriod | UsageRecorded, UsageReconciled, UsagePeriodClosed |
| ConfigurationSet | SetConfiguration, RevertConfiguration | ConfigurationChanged, ConfigurationReverted |
| Conversation / NotificationDelivery | CreateConversation, AddParticipant, SendMessage, QueueNotification, RecordDeliveryAttempt | ConversationCreated, ParticipantAdded, MessageSent, NotificationQueued, NotificationDeliveryAttempted, NotificationDelivered, NotificationDeliveryFailed |
| MailConnection / IntegrationConnection | ConnectMailAccount, DisconnectMailAccount, ConfigureIntegration, PauseIntegration, ResumeIntegration | MailAccountConnected, MailAccountDisconnected, IntegrationConfigured, IntegrationPaused, IntegrationResumed |
| SupportCase / KnowledgeArticle / DataQualityCase | OpenSupportCase, AssignSupportCase, ResolveSupportCase, PublishArticle, RecordQualityFinding, ResolveQualityCase | SupportCaseOpened, SupportCaseAssigned, SupportCaseResolved, KnowledgeArticlePublished, DataQualityFindingRecorded, DataQualityCaseResolved |

События аудита являются независимым потоком доказательств. Не каждое техническое сообщение брокера является доменным событием. Наблюдаемость (лог, метрика, trace) не подменяет событие бизнес-факта.

## 5. Транзакционные границы и согласованность

### 5.1. Локальная транзакция

Одна команда изменяет один агрегат в одной авторитетной БД. В рамках одной локальной транзакции:
- проверяются версия/статус и все инварианты агрегата;
- фиксируются изменения агрегата;
- записывается Outbox message для событий;
- при необходимости записывается локальное audit evidence или неизменяемая ссылка на независимый audit writer по принятому протоколу.

Нельзя считать, что запись в бизнес-БД и независимое хранилище аудита автоматически атомарны без отдельного технического механизма. Для обязательного аудита операция должна иметь определённую политику отказа: fail closed для критических операций либо гарантированная durable очередь/Outbox с контролем потери; точная политика устанавливается моделью безопасности и DP-26.

### 5.2. Межконтекстный обмен

- Поставщик фиксирует факт и Outbox в одной транзакции.
- Потребитель принимает сообщение через Inbox с уникальным message_id и бизнес-ключом идемпотентности.
- Дубликат подтверждается без повторного эффекта.
- Нарушение последовательности/версии отправляется на повтор или reconciliation; last-write-wins для юридических/денежных/доступных фактов запрещён.
- Потребитель сохраняет source_context, source_id, source_version, occurred_at и correlation_id.
- Событие не является командой на безусловное изменение чужого агрегата: потребитель проверяет применимость по своей модели.

### 5.3. Критические транзакционные границы

| ID | Граница | Обязательная атомарная часть | Внешний шаг / восстановление |
|---|---|---|---|
| TX-01 | Account / IAM | CORE-04: изменение Account, generation и Outbox | IAM provisioning/revoke через идемпотентный consumer; retry/reconciliation; IAM владеет credentials/session |
| TX-02 | Joining Contract → Tenant | Локальная активация юридического основания и событие; Tenant lifecycle меняется отдельной командой после проверок | Provisioning saga; CT-001 Effective + provisioning success + lifecycle transition; компенсирующие действия не стирают юридический факт |
| TX-03 | Tenant lifecycle | Tenant state/version transition атомарны в Control Plane | Provisioning/placement — отдельные операции с correlation; saga и восстановление |
| TX-04 | Tenant placement/fencing | CAS по placement_version, увеличение fencing_epoch, фиксация нового владельца записи | Старый writer блокируется на DB-side guard; PoC-FENCE-01 и миграционный PoC остаются обязательными |
| TX-05 | Grant issue/revoke | Проверка основания, scope, generation и запись EmployeeGrant в одной транзакции | Публикация generation/отзыва; target API выполняет финальную проверку по актуальному состоянию |
| TX-06 | Защищённая запись по полномочию | Локальная блокировка авторитетной строки основания и запись защищаемого факта в одной БД/транзакции согласно Appendix G | Удалённая предварительная проверка не достаточна; конкурентный revoke/write проверяется тестом |
| TX-07 | Contract version activation | Проверка периодов/условий и смена active version внутри агрегата Contract | Уведомление потребителей; пересчёт/переоценка выполняется их собственными командами |
| TX-08 | Approval | Решение по конкретной версии объекта и переход ApprovalCase | Внешнее изменение бизнес-объекта подтверждается его владельцем; устаревшее согласование не активирует изменённую версию |
| TX-09 | Document/file access | Проверка Grant, scope, версии и статуса перед выдачей первого байта | Снятая/заменённая версия не выдаётся по старой постоянной ссылке; применяется серверный контролируемый доступ |
| TX-10 | BPM action | Локальная фиксация ProcessInstance/node state и idempotency key | Вызов внешнего бизнес-API отдельным шагом; результат сохраняется и повторяется без дублирования бизнес-эффекта |
| TX-11 | Usage metering | Дедупликация события и изменение UsagePeriod/счётчика | Ежедневная сверка с первичными источниками; корректировка отдельной записью |
| TX-12 | Import | Создание пакета импорта, staging и отчёта ошибок | Каждая целевая бизнес-запись проводится командой её владельца; пакет не может напрямую записывать в чужой агрегат |

## 6. Правила конкурентных изменений и идемпотентности

1. Для изменяемых агрегатов применяется optimistic concurrency (оптимистическая конкуренция) через aggregate_version/row version. Для ограниченных критических операций допускается локальная блокировка строки/уникального ключа, если она требуется инвариантом.
2. CAS (compare-and-swap — сравнение и замена) применяется для TenantPlacement, lifecycle transitions и версионированных настроек там, где нужен контроль ожидаемой версии.
3. Команды изменения статуса должны передавать expected_version либо idempotency_key; отсутствие защиты от повторов не допускается для provisioning, grants, договорных версий, согласований, BPM actions и импорта.
4. Для повторной команды с тем же ключом и тем же содержимым возвращается прежний результат. Тот же ключ с иным содержимым — конфликт, не повторная обработка.
5. Временные интервалы моделируются полуоткрытыми интервалами [start, end), если профильная спецификация не требует иного; часовой пояс и календарная версия фиксируются при расчёте.
6. Для конфликтов юридических оснований, идентичности, прав, публикации документа и договорных версий автоматическое перетирание по времени изменения запрещено.
7. Отзыв доступа/полномочия должен иметь определённую семантику относительно уже начатой операции; для защищённых записей применяется локальная транзакционная блокировка из TX-06/Appendix G, а не только удалённый cache check.

## 7. Границы P1 и отложенные модели

Не проектируются как P1 агрегаты полного исполнения услуг, SLA, приёмки и расчётов DP-10–13 для CT-014; отраслевые агрегаты DP-14–21; полный CORE-05; 1C Support DP-22/CT-015; коммерческая подписка и тарификация блока 51. Наличие описанных в целевой доменной карте BC не означает их реализацию в прототипе.

Ограниченные договорные карточки CT-001/002/014 и договорные позиции/прайс-листы проектируются внутри BC-08 с сохранением отдельных CT-профилей и правил. Для CT-014 в P1 не создаются WorkItem исполнения, SLA Measurement, Acceptance Case и Settlement accrual по полному циклу.

TD-P10 — отдельный ограниченный P1 модуль регистрации и ручной проверки сведений о доверенностях. Он не активирует полный домен полномочий, не выполняет юридическую проверку, не создаёт автоматическое Authority Decision и не подменяет первичный документ.

## 8. Соответствие функциональному составу P1

| Группа P1 | Тактическое покрытие |
|---|---|
| Ядро платформы | Employment, Person, Account, RoleDefinition, PermissionAssignment, Organization, JoiningContract, Tenant, ProvisioningOperation, TenantPlacement, EmployeeGrant, GuestAccessRequest, PowerOfAttorneyRecord, FeatureCatalog, TenantFeatureAssignment, UsagePeriod, ConfigurationSet, AuditEvidence |
| НСИ и управление данными | ReferenceDataset, DataQualityCase; импорт/экспорт — пакетная оркестрация с командами доменных владельцев |
| Документооборот | Document, FileAsset, ApprovalCase, SigningRecord; нумераторы и шаблоны — локальные конфигурационные/версионированные модели с уникальным scope |
| Контрагенты и договоры | ContractorCard, Contract, PriceList |
| Рабочее пространство и коммуникации | UserTask, Calendar, Conversation, MailConnection, NotificationDelivery; персональная панель — read model |
| Интеграции | IntegrationConnection; внешние данные валидируются доменом-получателем |
| Отчётность и поддержка | Read models, SupportCase, KnowledgeArticle |
| BPM | ProcessDefinition, ProcessInstance; вызовы доменных команд без переноса их инвариантов в BPM |

Функциональные блоки 01–36 и ограниченный договорный охват 37/49 покрываются соответствующими моделями и способностями. Отсутствие самостоятельного агрегата для UI, отчёта, реестра или интеграционного адаптера является осознанным решением, а не пробелом доменной модели.

## 9. Условия перехода к этапу 6

Для этапа 6 передаются:
- логические границы агрегатов и список P1 aggregate roots;
- разделение центральных, Owner Business и Tenant Business агрегатов;
- TX-01–12 как перечень критических локальных/межконтекстных гарантий;
- требования к Outbox/Inbox, idempotency, optimistic concurrency, CAS и reconciliation;
- список исключённых доменных моделей.

Этап 6 уточняет компоненты и физические границы модулей/сервисов, но не переносит инварианты из агрегатов в API Gateway, BFF, BPM или инфраструктурные компоненты.

Этап 7 уточняет ER/DDL и физические ограничения; этап 8 — безопасность и юридические требования; этап 9 — API/event schemas. Конкретные SQL isolation levels, индексы, DDL и фактическая конкурентная корректность здесь не объявляются проверенными.

**Итог:** тактическая модель достаточна как проектная основа для декомпозиции компонентов P1. До фактической реализации и PoC все технические гарантии остаются Design / Not Run.

[Strategic DDD P1 baseline](01-ddd-foundations/40-strategic-ddd-p1-baseline.md) · [Доменная модель](../README.md) · [Состав P1](../../02-functional-requirements/functional-model/54-prototype-functional-scope.md)
