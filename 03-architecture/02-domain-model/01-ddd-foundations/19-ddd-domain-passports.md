# Комплексные паспорта доменных областей — CT-001–015

Паспорта DP-01–27 представляют концептуальную детализацию доменных областей. Отдельными Bounded Context определены только Identity & Employment и Authority & Access; остальные границы требуют проверки. CT-001 и CT-014 имеют подробные профильные паспорта. Имена новых команд, событий и агрегатов являются кандидатами, а не обязательными API. OB/TB означает раздельные экземпляры логики и данных; CP — Control Plane; Cross — сквозная область; Infra — инфраструктурные способности.

[Регламент DDD](00-ddd-design-standard.md) · [DM](18-ddd-context-decomposition.md) · [Шаблон](context-template.md) · [DS](17-data-ownership-source-of-truth.md)

![Карта паспортов](../../diagrams/domains-and-contracts/ddd-passport-scope.svg)

## Реестр

| ID | Область | Контур | Статус границы |
|---|---|---|---|
| DP-01 | Identity & Employment | CP | Bounded Context определён |
| DP-02 | Authority & Access | CP | Bounded Context определён; отдельные виды назначений требуют детализации |
| DP-03 | Organization Registry | CP | Доменная область; граница BC — кандидат |
| DP-04 | Joining Contracts | CP | Доменная область; граница BC — кандидат |
| DP-05 | Tenant Lifecycle | CP | Доменная область; граница BC — кандидат |
| DP-06 | Contract Access | CP | Доменная область; граница BC — кандидат |
| DP-07 | Cross-Tenant Access | CP | Доменная область; граница BC — кандидат |
| DP-08 | Contractor Directory | OB/TB | Локальные экземпляры по контурам; граница BC — кандидат |
| DP-09 | Contract Management | OB/TB | Раздельные модели OB/TB; граница BC — кандидат |
| DP-10 | Service Fulfilment | OB/TB | Раздельные модели OB/TB; граница BC — кандидат |
| DP-11 | SLA Management | OB/TB | Раздельные модели OB/TB; граница BC — кандидат |
| DP-12 | Service Acceptance | OB/TB | Раздельные модели OB/TB; граница BC — кандидат |
| DP-13 | Financial Settlement | OB/TB | Раздельные модели OB/TB; граница BC — кандидат |
| DP-14 | Wagon Identity | TB | Доменная область; граница BC — кандидат |
| DP-15 | Asset Rights | TB | Доменная область; граница BC — кандидат |
| DP-16 | Wagon Availability | TB | Доменная область; граница BC — кандидат |
| DP-17 | Transport Operations | TB | Доменная область; граница BC — кандидат |
| DP-18 | Wagon Maintenance | TB | Доменная область; граница BC — кандидат |
| DP-19 | Fleet Transactions | TB | Доменная область; граница BC — кандидат |
| DP-20 | Yard Operations | TB | Доменная область; граница BC — кандидат |
| DP-21 | Scrap & Disposal | TB | Доменная область; граница BC — кандидат |
| DP-22 | 1C Support Specialization | OB | Специализация Owner Business; граница BC — кандидат |
| DP-23 | Document Signing | Cross | Общая функциональная способность; BC не утверждён |
| DP-24 | Approval Workflow | Cross | Общая функциональная способность; BC не утверждён |
| DP-25 | Critical Operations Management | Cross | Общая функциональная способность; BC не утверждён |
| DP-26 | Independent Audit | Cross | Общая функциональная способность; BC не утверждён |
| DP-27 | External Integration / Observability | Infra | Инфраструктурные способности; BC не утверждён |

## DP-01 — Identity & Employment

[Основание](../02-contract-model/03-organizational-model.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Идентичность и трудовые отношения |
| 2 | Границы ответственности | Идентичность и трудовые отношения |
| 3 | Основные сущности | Person, Account, Employment |
| 4 | Агрегаты и инварианты | Employment: действующая подтверждённая связь лица и организации |
| 5 | Владение данными | CORE-04 владеет Person/Account и платформенной идентичностью; CORE-03 владеет employee_id, должностью и кадровым Employment (employment_id). CORE-03 и CORE-04 — функциональные модули одного BC Identity & Employment, а не отдельные BC/сервисы. Логический источник истины — Control Plane / Central Owner DB. IAM (Keycloak) подтверждает аутентификацию и хранит технические credentials/sessions в IAM DB, но не владеет Person, Account или Employment. |
| 6 | Команды | ConfirmEmployment; EndEmployment |
| 7 | События | EmploymentConfirmed; EmploymentEnded |
| 8 | Контракты | Identity/Employment Reference |
| 9 | Зависимости | Authority & Access, Tenant Lifecycle |
| 10 | Транзакции и согласованность | Версионное изменение и отзыв зависимых прав |
| 11 | Безопасность | Минимизация персональных данных; не выдаёт хозяйственные права |
| 12 | Оценка сервисной границы | Согласованный BC; физическая граница открыта |

Границы ответственности: Person и Account имеют независимые идентификаторы и жизненные циклы; Account ссылается на Person, но не заменяет его. Employment связывает Person с Organization и хранит кадровый контекст, включая employee_id, должность и период действия. Согласованное правило авторизации: у Person не более одной активной платформенной учётной записи; одновременно допускаются Employment в нескольких организациях, но не более одного действующего Employment на пару Person + Organization. IAM subject связывается с Account как технический идентификатор аутентификации; он не является person_id или employment_id.

Взаимодействие CORE-04 с IAM определено в [модели жизненного цикла Account и синхронизации с IAM](../../07-security-model/22-account-iam-lifecycle-and-synchronization.md): CORE-04 является источником истины платформенного статуса; IAM выполняет техническую аутентификацию, а синхронизация строится как идемпотентная асинхронная операция.

Открыто: точная граница агрегата, формальные отношения DDD, выбор протокола интеграции, проверка SLO отзыва, восстановление IAM и reconciliation, индивидуальная трассировка, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-02 — Authority & Access

[Основание](../../07-security-model/02-authority-delegation.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Проверка полномочий |
| 2 | Границы ответственности | Подтверждение и оценка юридических/внутренних полномочий; не аутентификация, не каталог системных Permission и не владение договорным Grant |
| 3 | Основные сущности | RootAuthorityRecord, PowerOfAttorneyRecord, IAD, AuthorityEvidence, AuthorityDecision |
| 4 | Агрегаты и инварианты | RootAuthority / PowerOfAttorney / IAD — отдельные кандидаты; независимые жизненные циклы, основание, scope, срок, статус и происхождение доказательства |
| 5 | Владение данными | Authority & Access владеет платформенными записями проверки Root Authority, МЧД и IAD. Юридическое основание возникает вне платформы; запись не создаёт и не заменяет его. CORE-04 владеет системными ролями/Permission; DP-06 — индивидуальными Grant; договорный владелец — Entitlement. |
| 6 | Команды | RegisterAuthorityEvidence; VerifyRootAuthority; RegisterPowerOfAttorney; CreateIAD; RevokeIAD; EvaluateAuthority |
| 7 | События | RootAuthorityVerified/Changed; PowerOfAttorneyRegistered/StatusChanged; IADCreated/Revoked; AuthorityDecisionIssued |
| 8 | Контракты | Authority Evidence / Authority Decision; Grant и Permission передаются как отдельные ссылки/результаты проверки |
| 9 | Зависимости | Identity & Employment, CORE-04, DP-06 Contract Access, Owner/Tenant Contract Management, CRIT, Independent Audit |
| 10 | Транзакции и согласованность | Версионность доказательств и решений; TOCTOU; сериализация отзыва IAD и производных назначений; независимость юридического прекращения МЧД от платформенной блокировки |
| 11 | Безопасность | CRIT/SOD; отказ по умолчанию; аудит |
| 12 | Оценка сервисной границы | Согласованный BC; не обязательно сервис |

Граница BC сохранена. CORE-05 является функциональным блоком для полномочий и делегирования; ограниченный TD-P10 входит в P1, полный CORE-05 — вне P1. CORE-04 не передаёт DP-02 владение системными Permission/Role; DP-06 не передаёт DP-02 владение Grant. DP-02 принимает их как входы для комплексной проверки полномочий.

Открыто: точные агрегаты и связи Root Authority / МЧД / IAD, владение отдельными Appointment по типам, юридические источники и сроки актуальности, формальные DDD-отношения, трассировка, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-03 — Organization Registry

[Основание](../02-contract-model/03-organizational-model.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Глобальная платформенная идентичность организаций и контролируемое сопоставление с внешними идентификаторами |
| 2 | Границы ответственности | organization_id, ExternalIdentifier, IdentityMatch и PlatformUserStatus; не локальная карточка контрагента, не юридический CT-001 и не Tenant Lifecycle state/provision |
| 3 | Основные сущности | Organization, ExternalIdentifier, IdentityMatch, OrganizationRelationship, PlatformUserStatus |
| 4 | Агрегаты и инварианты | OrganizationIdentity — кандидат; внутренний ID неизменяем; внешние идентификаторы типизированы namespace/source/jurisdiction; неоднозначность не объединяет записи автоматически |
| 5 | Владение данными | CORE-02 / Organization Registry в Control Plane владеет organization_id, подтверждёнными внешними сопоставлениями и отдельным фактом PlatformUserStatus. Contractor Directory владеет локальными карточками в OB/TB. Tenant Lifecycle владеет состоянием тенанта; Joining Contracts — CT-001 и непрерывностью договорного основания. |
| 6 | Команды | RegisterOrganization; AddExternalIdentifier; SubmitIdentityMatch; ConfirmIdentityMatch; RejectIdentityMatch; CorrectOrganizationData; RecordPlatformUserStatusGranted; RecordPlatformUserStatusRevoked |
| 7 | События | OrganizationRegistered; IdentityMatchSubmitted/Confirmed/Rejected; ExternalIdentifierRevoked; OrganizationDataCorrected; PlatformUserStatusGranted/Revoked |
| 8 | Контракты | Organization Reference; Identity Match Evidence |
| 9 | Зависимости | Identity & Employment, Joining Contracts, Tenant Lifecycle, Contractor Directory, Authority & Access |
| 10 | Транзакции и согласованность | Конкурирующая регистрация/сопоставление сериализуются; конфликт — на сверку; исправление не переписывает историю и не переносит договоры/тенанты/права автоматически |
| 11 | Безопасность | Минимальная публикация; проверка полномочий подтверждающего; аудит и защита доказательств |
| 12 | Оценка сервисной границы | Кандидат BC; на текущем этапе модуль CORE-02 в Platform Management API, отдельный сервис/БД не утверждены |

Подробная логическая модель — [Organization Registry](25-organization-registry-model.md). PlatformUserStatus является отдельным фактом CORE-02, предоставляемым по подтверждённому результату Tenant Lifecycle согласно JC-307/308 и правилам непрерывной замены CT-001; он не является ролью и не равен состоянию тенанта. Граница DP-03 остаётся кандидатом самостоятельного BC до проверки агрегата, API/event contracts, юридических источников и PoC. Испытания Not Run (Не выполнено).

## DP-04 — Joining Contracts

[Единственный профильный DDD-паспорт](../contexts/joining-contracts/README.md) · [Нормативная спецификация CT-001](../02-contract-model/05-joining-contract.md)

Назначение — юридическое основание присоединения организации и управление жизненным циклом CT-001: регистрация, проверка, признание Effective, изменения, замена, прекращение и корректировка. Joining Contracts владеет договором, его юридическими фактами, версиями и применимостью основания. Он не владеет organization_id/IdentityMatch (DP-03), PlatformUserStatus (CORE-02), tenant_id/состоянием/provision (DP-05), Person/Account/Employment (DP-01), полномочиями/Grant или документным хранилищем. Междоменные контракты CC-01–09 и транзакционные ограничения описаны в профильном паспорте. Граница Bounded Context остаётся кандидатом; для Prototype/MVP используется модуль Control Plane (S1), отдельный сервис не утверждён.

## DP-05 — Tenant Lifecycle

[Основание](../02-contract-model/05-joining-contract.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Provision, блокировка, миграция и прекращение тенанта |
| 2 | Границы ответственности | Provision, блокировка, миграция и прекращение тенанта; не заключение договора |
| 3 | Основные сущности | Tenant, ProvisioningOperation |
| 4 | Агрегаты и инварианты | Tenant: уникальность и последовательность provision |
| 5 | Владение данными | Центральные метаданные; результат подтверждает исполнитель |
| 6 | Команды | RequestProvisioning; ConfirmProvisioningOutcome |
| 7 | События | ProvisioningRequested; ProvisioningOutcomeRecorded |
| 8 | Контракты | Tenant Lifecycle Reference |
| 9 | Зависимости | Joining Contracts, IAM, инфраструктура |
| 10 | Транзакции и согласованность | Повторы, неопределённость, компенсация по CC |
| 11 | Безопасность | Служебная идентичность; изоляция |
| 12 | Оценка сервисной границы | Кандидат; сверить действующий C4 |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-06 — Contract Access

[Основание](17-data-ownership-source-of-truth.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Индивидуальные Grant и история |
| 2 | Границы ответственности | Индивидуальные Grant и история; не хозяйственное Entitlement |
| 3 | Основные сущности | EmployeeGrant, AccessBasis |
| 4 | Агрегаты и инварианты | Grant не шире основания; независимые права сохраняются |
| 5 | Владение данными | Центральный Grant; Entitlement у соответствующего договорного владельца |
| 6 | Команды | IssueGrant; RevokeGrant |
| 7 | События | GrantIssued; GrantRevoked |
| 8 | Контракты | Grant Reference / Entitlement Evidence |
| 9 | Зависимости | Authority, Owner/Tenant Contract Management |
| 10 | Транзакции и согласованность | Отзыв ≤5 минут по применимому правилу; защита критической записи |
| 11 | Безопасность | Субъект, организация, ресурс, действие, основание |
| 12 | Оценка сервисной границы | DP-06 остаётся кандидатом BC; контракт DP-02 Authority Decision → DP-06 Grant evaluation направлен логически, физическая граница и атомарность отзыва открыты |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-07 — Cross-Tenant Access

[Основание](../../03-business-processes/02-client-onboarding.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Гостевые заявки |
| 2 | Границы ответственности | Гостевые заявки; не прямой доступ к чужой БД |
| 3 | Основные сущности | GuestAccessRequest, AccessDecision |
| 4 | Агрегаты и инварианты | GuestAccessRequest: согласие полномочной стороны |
| 5 | Владение данными | Центральная история решения; хозяйственные данные у тенанта |
| 6 | Команды | SubmitGuestAccessRequest; DecideGuestAccessRequest |
| 7 | События | GuestAccessRequested; GuestAccessDecided |
| 8 | Контракты | Guest Access Decision |
| 9 | Зависимости | Authority, Contract Access, Tenant Business |
| 10 | Транзакции и согласованность | Повторы, отзыв, конфликт; нет автоматического Grant |
| 11 | Безопасность | Минимальный scope; независимые основания |
| 12 | Оценка сервисной границы | Граница с Contract Access открыта |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-08 — Contractor Directory

[Основание](../02-contract-model/03-organizational-model.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Локальные карточки контрагентов |
| 2 | Границы ответственности | Локальные карточки контрагентов; не глобальная идентичность |
| 3 | Основные сущности | ContractorCard, OrganizationReference |
| 4 | Агрегаты и инварианты | ContractorCard: локальная принадлежность и история |
| 5 | Владение данными | Отдельный локальный каталог в Owner Business DB либо соответствующей Tenant DB; центральный реестр предоставляет ссылку на глобальную идентичность |
| 6 | Команды | RegisterContractorCard; CorrectContractorCard |
| 7 | События | ContractorCardRegistered; ContractorCardCorrected |
| 8 | Контракты | Organization Reference |
| 9 | Зависимости | Organization Registry, Contract Management |
| 10 | Транзакции и согласованность | Конкурентная коррекция и сопоставление |
| 11 | Безопасность | Локальные данные и разрешённые публикации |
| 12 | Оценка сервисной границы | Кандидат модуля Contractor Directory в Owner Business и Tenant Business; отдельные экземпляры данных |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-09 — Contract Management

[Профильная доменная модель CT-014](../contexts/it-outsourcing/README.md) · [Нормативная спецификация CT-014](../02-contract-model/07-it-outsourcing-contract.md)

Логическая область отвечает за юридические условия хозяйственного договора, позиции и применимые версии. В CT-014 она представлена кандидатом агрегата ITServiceContract. Исполнение, SLA, приёмка и финансовые расчёты не присваивают себе владение юридическими условиями. Подробная модель и ограничения приведены в профильном паспорте CT-014. Граница отдельного Bounded Context и сервиса не утверждена.

## DP-10 — Service Fulfilment

[Профильная доменная модель CT-014](../contexts/it-outsourcing/README.md) · [Нормативная спецификация CT-014](../02-contract-model/07-it-outsourcing-contract.md)

Логическая область отвечает за обязательства, обращения, работы, задачи и результаты исполнения. В CT-014 её агрегаты-кандидаты включают ServiceRequest, Incident, Change, WorkItem и WorkResult. Подробные инварианты, команды, события и транзакционные ограничения описаны в профильных материалах CT-014. Граница отдельного Bounded Context и сервиса не утверждена.

## DP-11 — SLA Management

[Профильная доменная модель CT-014](../contexts/it-outsourcing/README.md) · [Нормативная спецификация CT-014](../02-contract-model/07-it-outsourcing-contract.md)

Логическая область отвечает за измерение SLA по договорным условиям, событиям исполнения и применимым версиям календарей и правил. Кандидат агрегата — SLAMeasurement. Юридические параметры принадлежат Contract Management, факты исполнения — Service Fulfilment. Детализация находится в профильных материалах CT-014. Отдельный Bounded Context или сервис не утверждён.

## DP-12 — Service Acceptance

[Профильная доменная модель CT-014](../contexts/it-outsourcing/README.md) · [Нормативная спецификация CT-014](../02-contract-model/07-it-outsourcing-contract.md)

Логическая область отвечает за решения о приёмке результатов и контроль совокупного принятого объёма. Кандидат агрегата — Acceptance; авторитетная граница контроля объёма и её физическая реализация требуют технической проверки по TX-06. Исполнение предоставляет результат и доказательства, финансовая область использует подтверждённый принятый объём. Отдельный Bounded Context или сервис не утверждён.

## DP-13 — Financial Settlement

[Профильная доменная модель CT-014](../contexts/it-outsourcing/README.md) · [Нормативная спецификация CT-014](../02-contract-model/07-it-outsourcing-contract.md)

Логическая область отвечает за расчётные факты, финансовые документы, корректировки и регистрацию оплаты. Кандидаты агрегатов — Settlement и FinancialDocument; агрегаты оплаты и распределения платежей не определены. Расчёт опирается на применимые договорные условия и подтверждённые объёмы приёмки, не изменяя исходные факты. Отдельный сервис остаётся кандидатом по ARCH-02.

## DP-14 — Wagon Identity

[Основание](../02-contract-model/10-transport-contract-group.md) · [Ремонт и обслуживание](../02-contract-model/11-wagon-maintenance-contract-group.md) · [Управление парком](../02-contract-model/12-wagon-fleet-contract-group.md) · [Отстой и выбытие](../02-contract-model/13-wagon-storage-disposal-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Идентичность вагона |
| 2 | Границы ответственности | Идентичность вагона; не титул или доступность |
| 3 | Основные сущности | WagonReference, ExternalWagonIdentifier, IdentifierNamespace, IdentityMatchEvidence |
| 4 | Агрегаты и инварианты | WagonIdentity: внутренний устойчивый ID; внешний номер уникален только в подтверждённом namespace/source scope; неоднозначное сопоставление не объединяет записи автоматически |
| 5 | Владение данными | Авторитетный внешний реестр и локальная модель открыты; ни один источник не назначен глобальным автоматически |
| 6 | Команды | RegisterWagonReference; ResolveWagonIdentity; RecordIdentityConflict |
| 7 | События | WagonReferenceRegistered; WagonIdentityResolved; WagonIdentityConflictRecorded |
| 8 | Контракты | Asset Identity: внутренний ID, внешний namespace/source, значение идентификатора, период действия, происхождение и уверенность сопоставления |
| 9 | Зависимости | Asset Rights, Availability, Transport, Maintenance, Fleet, Yard, Disposal |
| 10 | Транзакции и согласованность | Конкурентное сопоставление с версией; повтор внешнего сообщения идемпотентен; конфликт/неоднозначность отправляется на сверку без автоматического слияния |
| 11 | Безопасность | Не раскрывать чужой парк через ID |
| 12 | Оценка сервисной границы | Глобальный сервис не утверждён |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-15 — Asset Rights

[Управление парком](../02-contract-model/12-wagon-fleet-contract-group.md) · [Отстой и выбытие](../02-contract-model/13-wagon-storage-disposal-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Титул и право распоряжения |
| 2 | Границы ответственности | Титул и право распоряжения; не занятость |
| 3 | Основные сущности | AssetTitleEvidence, AssetRight, DispositionAuthority, EncumbranceReference |
| 4 | Агрегаты и инварианты | AssetRight: титул, право пользования и право распоряжения не взаимозаменяемы; несовместимые права/обременения проверяются в подтверждённом authority scope |
| 5 | Владение данными | Источники титула, полномочий распоряжения и обременений не назначены; договорная запись сама по себе не заменяет авторитетное доказательство |
| 6 | Команды | RecordAssetRight; RecordTitleEvidence; VerifyDispositionRight; RecordEncumbrance |
| 7 | События | AssetRightRecorded; AssetTitleEvidenceRecorded; DispositionRightVerified; EncumbranceRecorded |
| 8 | Контракты | Asset Authority Evidence: asset identity, право/вид действия, субъект, источник доказательства, scope, дата действия/истечения, версия и статус проверки |
| 9 | Зависимости | Wagon Identity, Fleet Transactions, Availability, Disposal |
| 10 | Транзакции и согласованность | Проверка актуальности и версии доказательств перед критической операцией; конкурентное отчуждение/отзыв блокируется до сверки; отсутствие/неактуальность доказательства не трактуется как право |
| 11 | Безопасность | Минимальные доказательства; нет глобального доступа |
| 12 | Оценка сервисной границы | Авторитетная логическая граница, физическая открыта |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-16 — Wagon Availability

[Перевозки и предоставление](../02-contract-model/10-transport-contract-group.md) · [Ремонт и обслуживание](../02-contract-model/11-wagon-maintenance-contract-group.md) · [Управление парком](../02-contract-model/12-wagon-fleet-contract-group.md) · [Отстой и выбытие](../02-contract-model/13-wagon-storage-disposal-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Совместимость интервалов |
| 2 | Границы ответственности | Совместимость интервалов; не титул или местоположение |
| 3 | Основные сущности | WagonAllocation, Reservation, OccupancyInterval, AvailabilityDecision |
| 4 | Агрегаты и инварианты | Reservation: нет несовместимых активных интервалов в пределах одного подтверждённого authority scope; резервирование не подтверждает титул или физическое местоположение |
| 5 | Владение данными | Источник и межтенантный охват открыты; глобальная доступность не заявляется |
| 6 | Команды | CheckWagonAvailability; ReserveWagon; ConfirmWagonAllocation; ReleaseWagonReservation; ResolveAvailabilityConflict |
| 7 | События | WagonAvailabilityChecked; WagonReserved; WagonAllocationConfirmed; WagonReservationReleased; WagonAvailabilityConflictRecorded |
| 8 | Контракты | Availability Decision: wagon_id, период, цель/тип назначения, authority scope, проверенные ограничения, версия и срок актуальности решения |
| 9 | Зависимости | Wagon Identity, Asset Rights, Transport, Maintenance, Fleet Transactions, Yard Operations |
| 10 | Транзакции и согласованность | Конкурентная резервация должна быть атомарной в подтверждённом scope; вне него — предварительная проверка с последующей сверкой, без обещания глобальной блокировки; неизвестность/конфликт не даёт положительного решения |
| 11 | Безопасность | Не раскрывать чужие назначения |
| 12 | Оценка сервисной границы | Кандидат общего механизма; PoC |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-17 — Transport Operations

[Основание](../02-contract-model/10-transport-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Заказы перевозки, экспедирование и транспортные факты |
| 2 | Границы ответственности | Заказы, экспедирование, участки и транспортные факты; не предоставление вагонов, титул или доступность парка |
| 3 | Основные сущности | TransportationOrder, ForwardingInstruction, TransportMilestone |
| 4 | Агрегаты и инварианты | Уникальность основания заказа; история фактов |
| 5 | Владение данными | Tenant DB; внешние факты с происхождением |
| 6 | Команды | RegisterTransportationOrder; RecordTransportMilestone |
| 7 | События | TransportationOrderRegistered; TransportMilestoneRecorded |
| 8 | Контракты | Transport Evidence / Availability Decision |
| 9 | Зависимости | Contract Management, Availability, Acceptance |
| 10 | Транзакции и согласованность | Повтор сообщения, смена маршрута, сверка |
| 11 | Безопасность | Разрешённые отправки и публикации |
| 12 | Оценка сервисной границы | Кандидат; Logistics Post-MVP не меняется |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-18 — Wagon Maintenance

[Основание](../02-contract-model/11-wagon-maintenance-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Ремонт и очистка |
| 2 | Границы ответственности | Ремонт и очистка; самостоятельные услуги |
| 3 | Основные сущности | RepairVisit, DefectReport, CleaningVisit, QualityCheck |
| 4 | Агрегаты и инварианты | Уникальность посещения; дополнительные работы по основанию |
| 5 | Владение данными | Tenant DB; авторитет выпуска и качества уточнить |
| 6 | Команды | ConfirmRepairIntake; RecordCleaningRelease |
| 7 | События | RepairIntakeConfirmed; CleaningReleaseRecorded |
| 8 | Контракты | Maintenance Evidence |
| 9 | Зависимости | Contract Management, Availability, Acceptance |
| 10 | Транзакции и согласованность | Повторы и несовместимые посещения; выпуск не равен приёмке |
| 11 | Безопасность | Технический допуск отдельно |
| 12 | Оценка сервисной границы | Разделение ремонта/очистки проверить |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-19 — Fleet Transactions

[Основание](../02-contract-model/12-wagon-fleet-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Предоставление, лизинг, аренда и продажа вагонов |
| 2 | Границы ответственности | Договорные и операционные транзакции предоставления/передачи, лизинга, аренды и продажи; не авторитетный титул и не глобальная доступность автоматически |
| 3 | Основные сущности | ProvisionOrder, ProvisionFact, ReleaseRecord, LeaseSchedule, RentPeriod, HandoverRecord, OwnershipTransferFact |
| 4 | Агрегаты и инварианты | Единичность заказа и факта предоставления/передачи; отсутствие двойного начисления; независимые даты титула и фактической передачи |
| 5 | Владение данными | Tenant DB; титул подтверждается по назначенному источнику |
| 6 | Команды | RegisterProvisionOrder; ConfirmProvision; RecordRelease; RecordAssetHandover; ExtendRentPeriod |
| 7 | События | ProvisionOrderRegistered; WagonProvisionConfirmed; WagonReleased; AssetHandoverRecorded; RentPeriodExtended |
| 8 | Контракты | Provision / Handover Evidence; Asset Authority; Availability Decision |
| 9 | Зависимости | Contract Management, Asset Rights, Availability, Transport, Finance |
| 10 | Транзакции и согласованность | Конкурирующее продление/отчуждение; повторы |
| 11 | Безопасность | Проверка права распоряжения; локальные роли |
| 12 | Оценка сервисной границы | Кандидат; CT-007/013 зеркальны по ролям; CT-012 использует общую capability транзакций парка без объединения юридических моделей договоров |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-20 — Yard Operations

[Основание](../02-contract-model/13-wagon-storage-disposal-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Вместимость и размещение |
| 2 | Границы ответственности | Вместимость и размещение; не титул |
| 3 | Основные сущности | Yard, YardZone, YardCapacity, StorageOrder, StoragePlacement, YardOccupancyFact |
| 4 | Агрегаты и инварианты | YardCapacity: не превышать подтверждённую вместимость конкретной площадки/зоны и периода; запись размещения не подтверждает право собственности на вагон |
| 5 | Владение данными | Tenant DB; авторитетный источник вместимости, конфигурации зон и фактического въезда/выезда открыт |
| 6 | Команды | RegisterYardCapacity; ReserveYardSpace; RecordPlacement; RecordPlacementMove; ConfirmYardExit |
| 7 | События | YardCapacityRegistered; YardSpaceReserved; PlacementRecorded; PlacementMoved; YardExitConfirmed |
| 8 | Контракты | Yard Occupancy Evidence: yard/zone, wagon_id, интервал, место, источник факта, время события и регистрации, версия вместимости |
| 9 | Зависимости | Wagon Identity, Wagon Availability, Asset Rights, Contract Management, Acceptance |
| 10 | Транзакции и согласованность | Конкурирующее резервирование места атомарно в пределах одной площадки/зоны и версии вместимости; повтор въезда/выезда идемпотентен; конфликт фактов требует сверки |
| 11 | Безопасность | Отдельный допуск площадки |
| 12 | Оценка сервисной границы | Кандидат модуля |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-21 — Scrap & Disposal

[Основание](../02-contract-model/13-wagon-storage-disposal-contract-group.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Лом и подряд — разные обязательства |
| 2 | Границы ответственности | Лом и подряд — разные обязательства |
| 3 | Основные сущности | ScrapBatch, WeighingRecord, DisposalOrder, DisposalStage |
| 4 | Агрегаты и инварианты | Уникальность массы и этапа; отдельный титул на лом |
| 5 | Владение данными | Tenant DB; источники метрологии и разрешений открыты |
| 6 | Команды | RecordWeighing; ConfirmDisposalCompletion |
| 7 | События | WeighingRecorded; DisposalCompletionConfirmed |
| 8 | Контракты | Material / Disposal Evidence |
| 9 | Зависимости | Asset Rights, Contract Management, Acceptance, Finance |
| 10 | Транзакции и согласованность | Повтор взвешивания/этапа; сверка внешнего эффекта |
| 11 | Безопасность | Полномочия, разрешения, допуск |
| 12 | Оценка сервисной границы | Самостоятельность CT-010/011; граница открыта |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-22 — 1C Support Specialization

[Нормативная и функциональная модель CT-015](../02-contract-model/08-onec-support-contract.md) · [Общие принципы Owner Business CT-014/015](../02-contract-model/09-owner-business-common-model.md) · [Логическая декомпозиция](18-ddd-context-decomposition.md)

Доменная специализация Owner Business для сопровождения продуктов 1С. Включает обслуживаемые продукты, конфигурации и информационные базы, Support Scope, лицензии и подписки, плановые и заявочные работы, обновления, проверку результата и откат.

CT-015 является единственным источником нормативных правил и специализированной детализации. Общие возможности договора, исполнения, SLA, приёмки и финансов используют модель Owner Business только при совпадении семантики и инвариантов. Подробные кандидаты сущностей, команды, события, ограничения и открытые вопросы закреплены в CT-015; этот реестр не дублирует их.

Граница отдельного Bounded Context или сервиса не утверждена. Объём MVP, авторитетные источники лицензий и технических объектов, интеграции, транзакционные гарантии и PoC требуют отдельного подтверждения.

## DP-23 — Document Signing

[Основание](../02-contract-model/06-contract-signing.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Подписание и доказательства |
| 2 | Границы ответственности | Подписание и доказательства; не автоматическое заключение |
| 3 | Основные сущности | SigningEvidence, DocumentReference |
| 4 | Агрегаты и инварианты | Привязка к версии, полномочию и результату проверки |
| 5 | Владение данными | Подписанный документ и доказательства SM/ES |
| 6 | Команды | RecordSigningEvidence |
| 7 | События | SigningEvidenceRecorded |
| 8 | Контракты | Signing Evidence |
| 9 | Зависимости | Joining/Contract Management, Authority, ЭДО |
| 10 | Транзакции и согласованность | Повтор и несовпадение версии |
| 11 | Безопасность | Юридическое представительство |
| 12 | Оценка сервисной границы | Функциональная область, не утверждённый BC |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-24 — Approval Workflow

[Основание](../../07-security-model/02-authority-delegation.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Согласование |
| 2 | Границы ответственности | Согласование; не выдача полномочий/подписание |
| 3 | Основные сущности | ApprovalRequest, ApprovalDecision |
| 4 | Агрегаты и инварианты | Решение по версии и полномочию |
| 5 | Владение данными | Владелец процесса; граница открыта |
| 6 | Команды | RequestApproval; RecordApprovalDecision |
| 7 | События | ApprovalRequested; ApprovalDecisionRecorded |
| 8 | Контракты | Approval Decision |
| 9 | Зависимости | Authority, Contract Management, CRIT |
| 10 | Транзакции и согласованность | Конкурентное решение, отзыв и версия |
| 11 | Безопасность | SOD и аудит |
| 12 | Оценка сервисной границы | Функциональная область |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-25 — Critical Operations Management

[Основание](../../07-security-model/06-critical-operations.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Координация критических операций |
| 2 | Границы ответственности | Координация критических операций; не владение чужим фактом |
| 3 | Основные сущности | CriticalOperation, AuthorizationEvidence |
| 4 | Агрегаты и инварианты | Контроль перед фиксацией критической записи |
| 5 | Владение данными | Владелец координации открыт; инвариант у домена |
| 6 | Команды | RequestCriticalOperation; RecordCriticalDecision |
| 7 | События | CriticalOperationRequested; CriticalDecisionRecorded |
| 8 | Контракты | Critical Decision Evidence |
| 9 | Зависимости | Authority, бизнес-владельцы, Audit |
| 10 | Транзакции и согласованность | TOCTOU, отзыв, отказ при недействительном основании |
| 11 | Безопасность | CRIT/SOD по правилам |
| 12 | Оценка сервисной границы | Функциональная область |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-26 — Independent Audit

[Основание](../../07-security-model/12-independent-audit.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Независимые доказательства |
| 2 | Границы ответственности | Независимые доказательства; не телеметрия |
| 3 | Основные сущности | AuditRecord, AuditExport, EvidenceReference |
| 4 | Агрегаты и инварианты | Целостность и происхождение доказательств |
| 5 | Владение данными | Отдельное авторитетное хранение и поисковая проекция |
| 6 | Команды | RecordAuditEvidence; RequestAuditExport |
| 7 | События | AuditEvidenceRecorded; AuditExportRequested |
| 8 | Контракты | Audit Evidence |
| 9 | Зависимости | Защищённые области |
| 10 | Транзакции и согласованность | Отказ доставки, повтор, восстановление |
| 11 | Безопасность | Раздельный доступ, исключение секретов |
| 12 | Оценка сервисной границы | Независимость хранения; физическая граница открыта |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## DP-27 — External Integration / Observability

[Основание](18-ddd-context-decomposition.md) · [DM](18-ddd-context-decomposition.md)

| № | Раздел | Концептуальная детализация |
|---:|---|---|
| 1 | Назначение | Раздельные инфраструктурные способности: адаптация и телеметрия |
| 2 | Границы ответственности | Раздельные инфраструктурные способности: адаптация и телеметрия; не бизнес-владельцы |
| 3 | Основные сущности | ExternalMessageReference, TelemetryReference |
| 4 | Агрегаты и инварианты | Идентичность сообщения; телеметрия не бизнес-агрегат |
| 5 | Владение данными | Внешний источник и профильный домен; телеметрия отдельно от аудита |
| 6 | Команды | ImportExternalFact — кандидат; метрики вне доменных команд |
| 7 | События | ExternalFactReceived — кандидат; метрики не доменные события |
| 8 | Контракты | Versioned external contract / ACL |
| 9 | Зависимости | Профильные домены, эксплуатация |
| 10 | Транзакции и согласованность | Повторы, ошибки схемы и сверка |
| 11 | Безопасность | Служебные права, секреты отдельно |
| 12 | Оценка сервисной границы | Не утверждать общий BC |

Открыто: индивидуальная трассировка, формальные отношения DDD, точная граница агрегата, TD/PoC и ответственные. Испытания Not Run (Не выполнено).

## Следующие проверки

Документальная сверка DP/BC/RC выполнена: [33-domain-boundary-contract-audit.md](33-domain-boundary-contract-audit.md). C4 DSL validation, экспорт и визуальная сверка выполнены; VT-33/34 Passed. Открыты подтверждение внешних источников идентичности, титула, занятости и вместимости; детализация AUTH/ROOT; формальные типы DDD-отношений и контрактные схемы; VT-35–61. Согласование паспортов не утверждает новые BC, физические сервисы, MVP или реализацию. Исходные 00/01 неизменны.

[Направленные межконтекстные контракты DR-01–15](20-ddd-directed-contracts.md) — правила и кандидаты контрактов.
