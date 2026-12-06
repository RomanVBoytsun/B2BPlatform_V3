# DDD Context Map — рабочая модель

## Назначение и статус

Документ фиксирует логические доменные области и их предполагаемую ответственность. Он не является утверждённой полной Context Map и не задаёт физическую декомпозицию микросервисов.

Утверждены как отдельные Bounded Context только **Identity & Employment** и **Authority & Access**. Остальные области ниже являются рабочими кандидатами, пока не определены их агрегаты, владельцы данных, Published Language, формальные отношения и границы транзакций.

## Логические контуры

1. **Control Plane** — глобальная идентичность организаций и людей, договор присоединения, жизненный цикл тенантов, основания доступа и полномочия.
2. **Owner Business** — хозяйственные операции Владельца, включая CT-014 и CT-015, в отдельной логической области данных.
3. **Tenant Business** — хозяйственная деятельность каждой организации-пользователя в её собственном тенанте.
4. **Shared Capabilities** — общие функции документов, согласования, уведомлений, аудита, интеграций и наблюдаемости. Общая функциональность не означает общего источника хозяйственных данных.

## Реестр доменных областей

| Область | Контур | Ответственность | Статус границы |
|---|---|---|---|
| Identity & Employment | Control Plane | Person, Account, Employment и организационная принадлежность; CORE-04 владеет Person/Account, CORE-03 — Employment | Bounded Context определён; оба функциональных модуля размещаются в Platform Management API, IAM/Keycloak является внешним провайдером аутентификации |
| Authority & Access | Control Plane | Проверка Root Authority, МЧД и IAD; оценка юридических/внутренних полномочий. Не владеет системными Role/Permission (CORE-04), договорными Entitlement или индивидуальными Grant (DP-06) | Bounded Context определён; владение платформенными записями полномочий закреплено, отдельные Appointment и юридические источники требуют детализации |
| Organization Registry | Control Plane | CORE-02 владеет organization_id, типизированными ExternalIdentifier/IdentityMatch и отдельным PlatformUserStatus; не владеет CT-001 или Tenant Lifecycle state | Кандидат BC; модуль CORE-02 в Platform Management API до проверки агрегатов/контрактов |
| Joining Contracts | Control Plane | CT-001, юридическое основание присоединения и его жизненный цикл | Кандидат |
| Tenant Lifecycle | Control Plane | DP-05 владеет tenant_id, TenantState, lifecycle_version, Provisioning/Reactivation/Decommissioning workflows; Tenant Placement Registry — отдельная capability размещения внутри этого контекста | Кандидат BC; модуль Platform Management API + Workflow Workers, не отдельный сервис по умолчанию |
| Contract Access | Control Plane | DP-06 владеет индивидуальными EmployeeGrant и историей; Entitlement остаётся у Contract Management, Permission — у CORE-04 | Самостоятельный кандидат BC; модуль Control Plane, отдельный сервис не утверждён |
| Cross-Tenant Access | Control Plane | DP-07 владеет GuestAccessRequest/Decision и согласием владельца ресурса; не создаёт Grant автоматически | Самостоятельный кандидат BC; отдельный модуль Control Plane, целевой API тенанта выполняет финальную авторизацию |
| Contractor Directory | Owner Business / Tenant Business | DP-08 владеет локальными ContractorCard в одном Owner Business каталоге и отдельно в каждом Tenant каталоге; необязательная ссылка organization_id приходит из DP-03 | Кандидат; общая модель, раздельные данные/права/история; модули в Owner Business API и Tenant Business API |
| Contract Management | Owner Business / Tenant Business | DP-09: общая модель ядра для Contract/Version/Position и типизированные модели CT-002–015; Entitlement Evidence остаётся у договорного владельца | Раздельные экземпляры: CT-014/015 в Owner Business DB; CT-002–013 в каждой Tenant DB; единый центральный реестр не создаётся |
| Service Fulfilment | Owner Business / Tenant Business | Обязательства, задания, исполнение и результаты услуг | Кандидатные раздельные экземпляры |
| SLA Management | Owner Business / Tenant Business | Сроки, приоритеты, измерение и последствия нарушения SLA | Кандидат |
| Service Acceptance | Owner Business / Tenant Business | Проверка и принятие результатов исполнения | Кандидат |
| Financial Settlement | Owner Business / Tenant Business | Начисления, расчётные основания и финансовые документы | Кандидат; не смешивать с коммерцией платформы |
| Wagon Identity | Tenant Business | Стабильная внутренняя идентичность вагона и сопоставление внешних идентификаторов | Кандидат; авторитетный источник и scope открыты |
| Asset Rights | Tenant Business | Собственность, владение, право пользования/распоряжения и обременения | Кандидат; источники доказательств и юридический scope открыты |
| Wagon Availability | Tenant Business | Совместимость интервалов, резервирование и назначение вагона | Кандидат; authority scope и межтенантные гарантии открыты |
| Transport Operations | Tenant Business | Заказы, поручения и факты перевозочного процесса | Кандидат |
| Wagon Maintenance | Tenant Business | Ремонт, очистка, дефектация, дополнительные работы и приёмка | Кандидат |
| Fleet Transactions | Tenant Business | Лизинг, аренда, купля-продажа и передача/возврат | Кандидат |
| Yard Operations | Tenant Business | Отстой, размещение и освобождение | Кандидат |
| Scrap & Disposal | Tenant Business | Образование лома, продажа, утилизация и разделка | Кандидат |
| 1C Support Specialization | Owner Business | Объекты сопровождения, лицензии, обновления и специализированные обязательства CT-015 | Кандидат |
| Document Signing | Shared Capabilities | Юридическое подписание и доказательства подписи | Функциональная область; BC не утверждён |
| Approval Workflow | Shared Capabilities | Внутреннее согласование и решение об утверждении | Функциональная область; BC не утверждён |
| Critical Operations Management | Shared Capabilities | Координация критических операций, разделение обязанностей и подтверждения | Функциональная область; BC не утверждён |
| Independent Audit | Shared Capabilities | Авторитетная фиксация действий и доказательств аудита | Функциональная область; не объединять с телеметрией |
| Observability / External Integration | Infrastructure | Телеметрия и адаптеры внешних систем | Инфраструктурные способности; не хозяйственные BC |

## Основные межконтекстные правила

- Identity & Employment предоставляет подтверждённую идентичность и трудовую принадлежность; Authority & Access проверяет юридические и внутренние полномочия. CORE-04 владеет системными Role/Permission; Contract Management — договорными Entitlement; DP-06 — индивидуальными Grant. Authority & Access потребляет эти результаты, но не присваивает их владение. Эти обязанности не объединяются в один жизненный цикл.
- Joining Contracts формирует юридическое основание членства; Tenant Lifecycle владеет tenant_id, TenantState и процессами Provisioning/Reactivation/Decommissioning; Tenant Placement Registry владеет db_target_id/placement_version/fencing_epoch. Tenant Lifecycle публикует подтверждённый результат активации/реактивации/прекращения; Organization Registry фиксирует отдельный PlatformUserStatus по этому результату согласно JC-307/308 и правилам непрерывной замены. Юридическое состояние договора, статус Пользователя, TenantState и Placement state не объединяются.
- Organization Registry (CORE-02) отвечает за глобальную идентичность организации и отдельный PlatformUserStatus; Contractor Directory — за локальные карточки контрагентов. Одна общая модель DP-08 развёртывается отдельными экземплярами в Owner Business и каждом Tenant Business; owner_scope, данные, права и история не пересекаются. Локальная карточка может ссылаться на organization_id только после подтверждённого сопоставления; её хозяйственные поля остаются локальными.
- Contract Management / DP-09 владеет договорными условиями, версиями и позициями в локальном хозяйственном контуре. Service Fulfilment / DP-10 создаёт обязательства/работы только по применимому основанию и не изменяет юридические условия. SLA Management, Service Acceptance и Financial Settlement владеют собственными измерениями, решениями и расчётами. CT-014 — детализированный профиль исполнения; его модель не распространяется автоматически на все CT-002–015.
- Owner Business и Tenant Business используют сопоставимые функциональные возможности, но не общие хозяйственные записи или автоматические права доступа.
- Contract Access владеет индивидуальными Grant; Cross-Tenant Access владеет гостевыми заявками/решениями. Одобрение DP-07 не является Grant и при необходимости передаётся в DP-06 как основание для независимой оценки. Ни один из контекстов не расширяет Entitlement и не обходит серверную авторизацию владельца ресурса.
- Independent Audit является источником доказательств; Observability предназначена для мониторинга и диагностики. Поисковая копия аудита не является авторитетным хранилищем.
- Document Signing и Approval Workflow могут использовать общие технические компоненты, но юридические факты, внутренние согласования и системные разрешения остаются различными понятиями.

## CT-014 и CT-015

Для CT-014 логически выделяются Contract Management, Service Fulfilment, SLA Management, Service Acceptance и Financial Settlement. Плановые обязательства и заявочное исполнение имеют разные инициирующие события. Договорная позиция является источником состава услуг и условий. Финансовый контур получает подтверждённые результаты через явный межконтекстный контракт.

CT-015 использует общие возможности договорного управления и исполнения там, где семантика совпадает, и отдельную специализацию сопровождения продуктов 1С. Это не означает автоматической интеграции с 1С.

## Типы договоров и доменные области

[Реестр CT-001–015](../02-contract-model/02-contract-types.md) классифицирует договоры по юридическому предмету и ролям сторон. Тип договора не является самостоятельным Bounded Context. Один контекст может обслуживать несколько типов договоров, а один договорный процесс может взаимодействовать с несколькими контекстами.

## Прототип P1

Прототип проверяет ограниченный набор функций и логических границ. Его три прикладные границы — Control Plane, Owner Business и Tenant Business — не равны полному набору Bounded Context. Функциональный охват определён в [границах прототипа](../40-prototype-scope.md) и [функциональном составе P1](../54-prototype-functional-scope.md).

## Открытые вопросы DDD

- Формальные отношения Upstream/Downstream и типы интеграции между контекстами.
- Авторитетные владельцы Entitlement, Grant, Appointment и подтверждений полномочий.
- Агрегаты, инварианты, транзакционные границы и правила конкурентного изменения.
- Published Language, версии схем, владельцы API и событий, ACL для внешних систем.
- Разделение и взаимосвязь Contract Management, Service Fulfilment, Service Acceptance и Financial Settlement.
- Точная граница между общими функциональными способностями и самостоятельными Bounded Context.
- Проверка доменных границ на сценариях P1 и результатах PoC до утверждения C4 L2.

[Регламент DDD](00-ddd-design-standard.md) · [Паспорта доменных областей](19-ddd-domain-passports.md) · [Оценка границ](21-ddd-boundary-assessment.md) · [К архитектуре](../../README.md)
