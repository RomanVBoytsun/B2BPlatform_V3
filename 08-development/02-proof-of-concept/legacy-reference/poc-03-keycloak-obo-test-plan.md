# PoC-3 — Keycloak Standard Token Exchange V2 / OBO для B2BPlatform

**Статус: ПЛАН / NOT RUN (22.11.2026).** Методика Q-07 согласована и включена в испытания; это не означает PASS. [C4-L2-005](../02-architecture/10-trusted-context-api-contracts.md) описывает архитектурную модель, но TD→CP chained exchange и точные Keycloak token/client profiles **НЕ утверждены к реализации до успешного PoC-3**. Все P03, Q07, Q20 сценарии и Q25 measurements NOT RUN. C4-L2-001…005 — согласованные архитектурные решения.

## Цель и решение Go/No-Go

Доказать Standard Token Exchange V2 в одном realm: confidential BFF→CP/TD, целевые API audiences и subject continuity, отсутствие privilege upscoping, отдельную service identity и поддерживаемый chained confidential TD→CP exchange. Legacy V1/deprecated impersonation и preview Delegation act/may_act не принимаются как автоматические обходы.

**Go (Token Exchange):** P03-01…P03-16 выполнены с доказательствами, личность привязана к целевому API, нет повышения прав или чужой аудитории, обмен TD→CP проверен. **Go (IAM governance):** P03-17…P03-31 выполнены с доказательствами, Maker-Checker, организационное разделение, multi-role organization, AdministrativeScope, Emergency Access и независимая проверка работают согласно C4. **Общий security acceptance:** оба применимых подэтапа имеют PASS; NOT RUN/INCONCLUSIVE не считается PASS. **No-Go:** нарушена хотя бы одна обязательная проверка безопасности.

## Подготовка

1. Зафиксировать версию и хеш OCI-образа Keycloak, настройки realm, клиентов, аудиторий, разрешённых областей доступа и политик; секреты исключить из отчёта.
2. Создать тестовых клиентов: публичную SPA с PKCE, конфиденциальный BFF, целевые API CP/TD, конфиденциальный TD для цепного обмена и отдельную сервисную личность тенантного обработчика.
3. Проверить исходный пользовательский JWT для BFF, целевые аудитории CP/TD, входной токен TD для цепного обмена и запрет расширения области прав.
4. Исключить обмен refresh/offline-токенов, Legacy V1 и подмену субъекта requested_subject.
5. Подготовить тестовых сотрудника Владельца, администратора и гостевое назначение во всех состояниях; двух Исполнителей с независимыми Grant/Entitlement и изменением Employment/appointment_version при отзыве.
6. Настроить аудит и журналирование с удалением JWT, секретов клиентов, доказательств доступа, персональных данных и документов.
7. Для Q07-01…Q07-10 подготовить применимые test tenants, отдельные scope/Grant/Entitlement/Employment/GuestAssignment, активные исходный и exchanged JWT, действующие и отозванные права, а также положительные контрольные основания у независимого Исполнителя.
8. До каждого прогона зафиксировать интервал контрольных запросов, окно наблюдения, набор реплик, фактический clock drift, профиль BFF 1/5/10 Исполнителей и идентификаторы корреляции. Частота проб и окно — параметры стенда, не новые нормативные SLO.

## 0.1. Проверка готовности к фактическому запуску (22.11.2026)

**Текущий статус запуска: BLOCKED / NOT RUN.** Полный preflight среды выполняется по [Prototype Environment Readiness Checklist](21-prototype-environment-readiness-checklist.md), gates E0–E3; все ENV-001…ENV-312 сейчас Not started. Ниже приведены только PoC-3-specific blockers. Проверена текущая ветка `main` репозитория B2BPlatform:

- `deploy/prototype/compose.yaml` содержит Keycloak image `quay.io/keycloak/keycloak:26.8.2` как инфраструктурную зависимость с PostgreSQL backend.
- `deploy/prototype/compose.application.example.yaml` содержит только шаблонные ссылки на образы YARP, BFF, CP и TD через переменные `B2B_*_IMAGE`; это не опубликованные runnable images.
- `deploy/prototype/.env.example` содержит `REPLACE_WITH_PRIVATE_REGISTRY_IMAGE`, а не реальные application image references.
- В текущем репозитории нет каталогов `src/`, `apps/`, `services/`, `tests/` и нет realm export/client configuration для PoC-3.

Поэтому наличие закреплённого тега Keycloak **не означает**, что среда PoC поднята или что можно выполнить BFF→CP/TD и TD→CP. Нельзя подменять фактический PoC проверкой документации или запуском одного Keycloak без реальных requester/resource-server компонентов.

**Блокирующие предусловия для запуска:**

| Предусловие | Что требуется | Текущий статус |
|---|---|---|
| Runtime | Доступный Prototype host с Docker Engine/Compose и проверенным свободным ресурсом | Не подтверждён |
| Keycloak | Запущенный 26.8.2 image с зафиксированным OCI digest и доступной только через разрешённый вход админ-консолью | Image tag задан; runtime/digest не подтверждены |
| Test components / PoC harness | Versioned confidential requester и минимальные resource-server компоненты для P03-01…P03-16; реальные Keycloak 26.8.2 и mTLS должны использоваться в проверяемом пути. Продуктовые образы подключаются, когда появятся | Harness и продуктовые образы пока отсутствуют |
| Realm/client setup | Тестовый realm, public SPA client, confidential BFF/TD requesters, CP/TD audiences и безопасные downscope policies | Realm export/config отсутствует |
| Test data | Синтетические пользователи, два независимых tenant, Grant/Entitlement/Employment/GuestAssignment fixtures | Не подготовлены |
| Test harness | Воспроизводимые вызовы P03-01…P03-16, включая mTLS cert lifecycle/negative cases, фиксацию ответов/claims/trace и очистку данных | Не найден в репозитории |
| Secrets | Локальные runtime secrets, не передаваемые в Git/чат/логи | Не предоставлены и не запрашиваются здесь |

**Разрешённые действия до снятия блокеров:** подготовить стенд и тестовую конфигурацию вне Git, зафиксировать digest и версии, проверить безопасную маршрутизацию и health checks. Нельзя записывать реальные client secrets, пароли, JWT, private keys или PII в репозиторий.

**Gate:** P03-01…P03-16 остаются NOT RUN до появления реального Keycloak, воспроизводимого PoC harness или продуктовых requester/resource-server компонентов, mTLS credentials и полного набора evidence. Для проверки mTLS не требуется ждать полной продуктовой реализации CP/TD/BFF, но нельзя мокировать Keycloak, TLS handshake или сертификатную идентичность, являющиеся предметом теста. Если TD→CP chain не поддерживается точной конфигурацией Keycloak 26.8.2, результат — No-Go и архитектурный пересмотр, а не автоматический fallback.

**IAM governance gate:** P03-17…P03-31 также остаются NOT RUN до появления воспроизводимого IAM test harness и соответствующих процессов/назначений. Наличие описанной роли в документации не означает её реализацию или прохождение проверки.

## Матрица token hops для PoC-3 (кандидат, не утверждённый client profile)

Имена ниже соответствуют примерам из [C4-L2-005](../02-architecture/10-trusted-context-api-contracts.md). Это тестовая матрица, а не утверждение Production-конфигурации.

| Hop | Requester client | Требуемая audience входного subject token | Запрашиваемая audience результата | Ожидаемый requester/azp | Отдельное доказательство |
|---|---|---|---|---|---|
| BFF → Control Plane API | `b2b-bff` (confidential) | `b2b-bff` | Только `b2b-control-api` | `b2b-bff` | mTLS certificate/workload identity BFF проверена CP и сопоставлена с разрешённым requester; не только `azp` |
| BFF → Tenant Domain API | `b2b-bff` (confidential) | `b2b-bff` | Только `b2b-tenant-api` | `b2b-bff` | mTLS certificate/workload identity BFF проверена TD и сопоставлена с разрешённым requester; проверенный effective context |
| Tenant Domain API → Control Plane API | `b2b-tenant-api` (confidential) | `b2b-tenant-api` | Только `b2b-control-api` | `b2b-tenant-api` | mTLS certificate/workload identity TD проверена CP; OBO chain отдельно проходит P03-07 |

`b2b-spa` — public client с Authorization Code + PKCE; он не является requester для token exchange и не хранит client secret. `b2b-tenant-worker` — отдельная service identity, не автоматически включаемая в пользовательскую OBO-цепочку. Её способ аутентификации и scope проверяются отдельно в TR/AS и ADR-009/012.

Для каждого hop фиксировать фактические `iss`, `sub`, `aud`, `azp`, `scope`, срок, requester client и доказательство сетевой/service identity. Успешный `azp` не доказывает, кто фактически предъявил Bearer token. В негативных тестах проверить чужую/множественную audience, дополнительный optional scope, privilege upscoping и replay токена другим workload.

**Правило downscope:** параметр `audience` фильтрует доступные audiences, но не является самостоятельной гарантией, что `scope` не расширил полномочия. Проверить применимость `downscope-assertion-grant-enforcer` или эквивалентного ограничения на requester client и доказать отсутствие privilege inflation. В первом PoC не включать refresh/offline tokens.

## Матрица испытаний — все NOT RUN

| ID | Действие | Ожидаемый результат |
|---|---|---|
| P03-01 | BFF выполняет конфиденциальный обмен Standard V2 | Успех только у разрешённого клиента и для разрешённой аудитории |
| P03-02 | Публичная SPA напрямую запрашивает обмен | Отказ; секрет клиента недоступен браузеру |
| P03-03 | Исходный токен не предназначен для BFF | Отказ |
| P03-04 | Запрос чужой или нескольких аудиторий | Не выдаётся токен непредусмотренной аудитории |
| P03-05 | Попытка расширить роли или область доступа | Ограничение или отказ без повышения прав |
| P03-06 | Проверка issuer/sub/aud/azp/expiry/JWKS, OIDC identity binding и фактической mTLS workload identity | Проверенная пара `(iss, sub)` однозначно разрешается в зарегистрированный `account_id`, далее в `person_id`; неизвестная/неоднозначная привязка получает отказ; изменения email/username не меняют identity; сертификат фактического caller соответствует разрешённому requester/route; spoofing headers и вызов от другого workload отклоняются. Rebind (old identity available): пользователь подтверждает владение старой и новой внешними идентичностями; оператор поддержки инициирует заявку; отдельный уполномоченный согласующий с отличающимися account_id и person_id независимо утверждает неизменённую версию заявки; без approval rebind не выполняется; новая привязка сохраняет тот же account/person; старая прекращает авторизацию, но остаётся в истории; identity collision не перепривязывается автоматически |
| P03-07 | Цепной конфиденциальный обмен TD→CP | Корректная аудитория и requester identity на каждом шаге; исходный TD token предназначен для TD requester; иначе No-Go |
| P03-08 | mTLS-аутентификация service caller на BFF→CP, BFF→TD и TD→CP | Валидный сертификат разрешённого workload принимается; отсутствующий, неверный, истёкший, отозванный или чужой сертификат отклоняется; certificate identity соответствует разрешённому requester; ротация работает; downgrade к Bearer без mTLS невозможен |
| P03-09 | Исходный JWT отозван, exchanged access token ещё действителен | Подтверждено, что криптографически действующий exchanged token не сохраняет отозванное бизнес-право; не предполагается автоматическая revocation chain для access tokens |
| P03-10 | Атрибут Organizations и несколько организаций | Не выдаются автоматически Employment/Grant/GuestAssignment |
| P03-11 | Сотрудник Владельца переключается в гостевой режим без Active или после отзыва | Отказ |
| P03-12 | Клиент имеет Grant у Исполнителя A, но не B | Доступ к БД B запрещён |
| P03-13 | Сбой Keycloak/CP, истечение токена, ротация JWKS, invalidation пользовательской сессии и recovery External Identity Rebinding при недоступной старой УЗ | Безопасные ошибки и отсутствие critical Allow при недоступной обязательной проверке; recovery инициирует уполномоченная поддержка Владельца, личность подтверждается независимо от старой УЗ, второй уполномоченный согласующий имеет отличающиеся account_id и person_id и не совпадает с оператором; self-approval запрещён; approval привязан к неизменённой версии заявки; актуальные роли проверяются при инициировании, согласовании и commit; отзыв роли до завершения блокирует заявку, approval отозванного согласующего аннулируется; новая identity получает EffectiveContext только после завершённого и аудированного переключения; старая identity/сессии не получают новый контекст |
| P03-14 | Повтор разрешения для чужой операции, тенанта или эпохи | Отказ под локальным транзакционным барьером |
| P03-15 | Проверка журналов и трасс всех сценариев | Нет исходных JWT, секретов и конфиденциальных доказательств |
| P03-16 | Нагрузка, несколько реплик и расхождение часов | Воспроизводимые показатели задержек и ошибок |
| P03-17 | Maker-Checker для External Identity Rebinding | Оператор может инициировать, но не утверждать; согласующий имеет отличающиеся account_id и person_id; self-approval, повторное использование approval, изменение заявки после согласования и прямой API bypass отклоняются; без актуального второго approval привязка не меняется; аудит содержит обе стороны и версию заявки |
| P03-18 | Назначение/отзыв полномочий оператора и согласующего при незавершённых заявках | Назначение/отзыв выполняется через существующий Identity & Access; self-assignment, в том числе через другую account_id того же person_id, отклоняется; изменения аудируются. Актуальные полномочия проверяются при инициировании, согласовании и commit. Отзыв роли инициатора до commit блокирует заявку для повторной проверки/переинициирования; отзыв роли согласующего аннулирует его approval и требует нового согласования; при неактивной обязательной роли commit не выполняется; завершённая операция не отменяется автоматически |
| P03-19 | Администратор полномочий: исполнение решений Владельца и запрет совмещения/обхода | Назначение/отзыв ролей оператора и согласующего допускается только по проверяемому решению Владельца и через существующий Identity & Access; администратор не назначает роли себе, не меняет собственное административное назначение, не может иметь/использовать роли оператора или согласующего и не участвует в rebind; проверки выполняются по person_id с учётом альтернативных account_id. Существующий OwnerApprover получает отдельный scope `External Identity Rebinding` только по решению Владельца через администратора; роль без scope не даёт права согласования, дублирующая роль не создаётся. Технический scope code/policy mapping остаётся открытым. При отсутствии администратора/подходящего OwnerApprover заявка остаётся в ожидании; break-glass C.4 только восстанавливает штатное администрирование и не обходит Maker-Checker. Аудит содержит основание решения Владельца, исполнителя, target role/scope и результат |
| P03-20 | Проверка scope OwnerApprover для External Identity Rebinding | Только действующий OwnerApprover с явно назначенным scope `External Identity Rebinding` может утвердить rebind; роль без scope или с другим scope не даёт права. Scope назначается/отзывается только по решению Владельца через Permission Administrator; CP проверяет его при approval и непосредственно перед commit. Отзыв scope до commit аннулирует approval, возвращает заявку в Pending и требует нового согласования; без подходящего approver заявка остаётся в ожидании. Проверить audit, запрет автоматического расширения scope и отсутствие дублирующей роли |
| P03-21 | Проверка полномочий лица, принимающего решение от имени Владельца, и evidence перед назначением/отзывом ролей/scope | Решение имеет обязательный reference/date, идентифицирует лицо, целевого сотрудника, действие и scope; Permission Administrator проверяет по внутреннему регламенту/делегированию Владельца полномочия decision-maker и соответствие решения запрошенному изменению. Отсутствующее, противоречивое, неподтверждённое или не покрывающее target/scope решение отклоняется без изменения IAM. Фиксируются decision-maker identity/reference, decision reference/date, attestation проверки, администратор-исполнитель, target, role/scope, время и результат. Проверить отсутствие зависимости от названия должности и отсутствие обязательного хранения полной копии документа |
| P03-22 | Минимальный организационный контур безопасности Владельца | Два действующих администратора, уполномоченное руководящее лицо и независимый специалист по ИБ имеют четыре разных `person_id`; альтернативные account_id одного человека не обеспечивают разделение; индивидуальные account/MFA и отсутствие shared credentials; резервный администратор может немедленно выполнить защитный revoke/block скомпрометированной УЗ; отсутствие одной роли отражается как degraded readiness и ограничивает только зависимые функции |
| P03-23 | Emergency Access: предварительно утверждённые профили и независимая проверка | Активация только неизменённого заранее утверждённого профиля с ограниченным scope/действиями/сроком; администратор не меняет профиль; отдельный reviewer имеет только read-only Emergency Access Review, не участвовал в проверяемом действии; без reviewer активация запрещена; срок прекращает сессии/токены/кэши/ссылки/streams/jobs; фиксируются уведомление, все действия, заключение и просрочка review |
| P03-24 | Разграничение Emergency Access, Break-glass Recovery и правил для tenant организаций | Break-glass C.4 только восстанавливает административный контур и не обходит External Identity Rebinding Maker-Checker; Emergency Access не назначает администраторов, не выполняет rebind и не обходит C4-L2-004/DENY; для User/Client одновременно не более одного активного администратора, резервный контакт не получает прав до штатной смены/восстановления |
| P03-25 | Одна Organization с User и Client Relationship, единый администратор | Для User + Client существует одна Organization, одна действующая OrganizationAdministrator, одна account_id/person_id и один Employment; обе AdministrativeScope назначаются и проверяются раздельно; попытки создать второй admin/account/Employment из-за второго статуса отклоняются |
| P03-26 | Изоляция User Administration, Client Grant Administration и Executor Operations | User scope не управляет Client Grant; Client Grant scope не меняет User Tenant, ServiceContract или Entitlement; Executor Operations выдаются отдельно; scope A/B ограничены соответствующими Client Relationship; отзыв/изменение scope A инвалидирует только затронутые pending операции/права и не затрагивает scope B или User Administration; попытки privilege inheritance/union отклоняются; каждое решение проверяется по person_id, organization, executor, resource и action |
| P03-27 | Client Relationship, Entitlement и Grant по нескольким Исполнителям и независимый lifecycle | Client relationship/OrganizationLink, Entitlement и Grant хранятся/проверяются в контексте каждого Исполнителя; Grant A не действует у B; revoke Client/Entitlement A не меняет User Tenant и Client relationship B; отсутствующий Client flag/Entitlement у C означает Deny; audit и issued_by_appointment_version проверены |
| P03-28 | Исполнитель — только договорная роль User, нет Executor-only в MVP | Невозможно создать отдельное подключение, Tenant или OrganizationAdministrator для роли «только Executor» без статуса User. Два User A/B со встречными ServiceContract выполняют Executor Operations только по отдельным назначениям в своих Tenant A/B; прекращение договора A не отменяет статус User и независимый Client Relationship A в Tenant B; попытка наследования прав администратора из Executor Operations отвергается |
| P03-29 | Две версии: scope A изменяется без каскадного отзыва B/User | Одно назначение OrganizationAdministrator с общей appointment_version и независимыми scope_revision(A), scope_revision(B), scope_revision(User). Revoke A изменяет только ревизию A и scoped authority epoch, не общую appointment_version; B и User Administration остаются разрешёнными по прежним версиям при своих действующих основаниях; отрицательные пробы с устаревшим scope A дают Deny |
| P03-30 | Глобальная блокировка администратора и все области | Block/replacement/revoke глобального назначения или прекращение Employment инвалидирует все области даже при прежних scope_revision. Grant/critical permits/ordinary admission во всех затронутых Tenant DB закрываются только по C4-L2-004 с полным participant set и durable fences. Проверки прежнего appointment_version дают Deny; timeout не означает EFFECTIVE |
| P03-31 | Выданные Grant, откат/regrant и гонки в scope | Сохранены issued_by_appointment_version + issued_by_scope_id + issued_by_scope_revision; A старой версии и pending A не восстанавливаются при regrant A, B продолжает работать. Старые кэши, JWT, out-of-order/replay, concurrent Grant vs revoke, несоответствие revision и отсутствие scope proof дают fail closed; D-07 на расширение, audit и evidence для обоих уровней |

**Дополнение по Q-07:** тест P03-09 проверяет, что действующий exchanged JWT не сохраняет отозванное бизнес-право, но сам по себе не доказывает SLO ≤5 минут на всех путях. Полная матрица чтения, BFF, view/download/range, измерение last allowed request и критерий PASS описаны в [дополнительном плане Q-07](07-revocation-slo-test-plan.md). P03-13/P03-16 используются для инъекций недоступности, нескольких реплик и расхождения часов. Все испытания остаются NOT RUN.

### Дополнительная матрица Q-20 — все NOT RUN

Q20-01/Q20-02 расширяют нагрузочную часть PoC-3. Архитектурная модель и критерии разделения профилей находятся в [Q-20](10-q20-load-and-connection-pool-model.md); Q-20 не меняет нормативные значения §17/E.7.

| ID | Сценарий | Связь с E.7 / PoC-3 | Ожидаемый результат |
|---|---|---|---|
| Q20-01 | 25 RPS на BFF + 25 фоновых RPS на каждый участвующий тенант, 30 минут после прогрева; 1/5/10 Исполнителей, страницы по 25 договоров | E.7 основной приёмочный профиль | BFF p95 ≤600 мс, неполные/недоступные ответы ≤1%; дедлайн 800 мс, timeout источника 350 мс; фон 80/20 сохраняется |
| Q20-02 | Два отдельных подпрофиля: 50 договоров на страницу при 10 Исполнителях с частотой, записанной в протоколе; отдельно 50 RPS на BFF при сохранении фоновых 25 RPS на тенант | E.7 отдельный размер страницы и отдельный peak profile | Не объединять page-size run с 50 RPS peak; все пороги соответствующего E.7 прогона выполняются |

Для каждого прогона дополнительно фиксируются DB checkout rate, время удержания соединения, pool wait, активные/свободные соединения, pool timeouts, PostgreSQL backend count и p50/p95/p99 по DB и полному BFF пути. Все Q20 сценарии — NOT RUN до фактического выполнения.

### Дополнительная матрица Q-07 — все NOT RUN

Эти сценарии являются обязательным расширением P03-09/P03-13/P03-15/P03-16 для проверки нормативного SLO ≤5 минут. Они не заменяют базовые P03-01…P03-16.

| ID | Сценарий | Связь с базовым PoC-3 | Ожидаемый результат |
|---|---|---|---|
| Q07-01 | Отзыв Grant при действующих исходном JWT и exchanged JWT | P03-09 | Последний Allow и exposure измерены по TD read, BFF и применимым документным путям; PASS только по правилам Q-07 |
| Q07-02 | Отзыв Entitlement / снятие «Клиент» у A при независимом действующем основании у B | P03-09, P03-12 | A закрыт в пределах 300 секунд; B сохраняет разрешённый доступ; нет склейки tenant scope |
| Q07-03 | Прекращение/замена Employment или назначения администратора | P03-09, P03-10 | Старый JWT/OBO не сохраняет бизнес-право; новые запросы по затронутому основанию закрыты в пределах 300 секунд |
| Q07-04 | Приостановка tenant | P03-13 | Новые запросы к целевому tenant запрещены; другой Active tenant не затронут |
| Q07-05 | Отзыв/истечение GuestAssignment | P03-11 | Guest read/download запрещён; platform mode не обходит отзыв |
| Q07-06 | Потеря, задержка, duplicate и out-of-order revoke event на нескольких репликах | P03-13, P03-16 | Ни одна реплика не выдаёт Allow за пределом 300 секунд; replay не возвращает старое право |
| Q07-07 | CP/source outage и истечение freshness lease | P03-13 | После невозможности подтвердить обязательное основание запрос получает Deny; stale positive decision не используется |
| Q07-08 | BFF fan-out на 1/5/10 Исполнителей, включая partial page | P03-16 | Запрещённый источник не попадает в ответ; независимые источники обрабатываются по E.6/E.7 |
| Q07-09 | Revoke во время download, новый GET/range/resume после revoke | P03-09 | Уже начатый stream может завершиться; каждый новый запрос после revoke повторно авторизуется и получает Deny |
| Q07-10 | Реплики, clock drift, трассировка и полнота измерения | P03-15, P03-16 | Все пути/реплики покрыты; измерительная неопределённость рассчитана; неполное покрытие = INCONCLUSIVE |

**Уточнение к P03-06…P03-09:** `azp` и audience подтверждают свойства выпущенного токена, но сами по себе не доказывают, какой workload предъявил Bearer token на сетевом hop. Для каждого согласованного внутреннего hop обязательна независимая mTLS-проверка workload identity и её соответствия разрешённому requester. OAuth certificate-bound access token (RFC 8705) и DPoP — отдельные sender-constrained token mechanisms; они не являются условием принятого service-mTLS принципа и не должны смешиваться с P03-08. Если такие механизмы будут отдельно выбраны, их совместимость проверяется отдельно. Standard Token Exchange V2 не отзывает автоматически уже выданный exchanged access token при отзыве исходного access token; бизнес-authority и session policy проверяются отдельно.

**Разделение вердиктов:** Token Exchange Go/No-Go оценивается по P03-01…P03-16; IAM governance acceptance — по P03-17…P03-31; отдельный Q-07 SLO verdict — по Q07-01…Q07-10. Общий PoC-3 не получает итоговый Go по §19, если обязательные применимые подэтапы и Q-07 сценарии не имеют PASS. FAIL по безопасности означает No-Go; INCONCLUSIVE/NOT RUN не может быть представлен как PASS.

### Дополнение по Q-25 — измерения IAM/CP

В сценариях P03-13/P03-15/P03-16 и Q07-01…Q07-10 дополнительно фиксировать:
- успешность и latency authentication / Standard Token Exchange отдельно по операциям;
- доступность discovery/JWKS и ошибки Keycloak/CP dependencies;
- успешность/latency CP permit decisions и отказы при недоступности обязательных зависимостей;
- число и долю ошибок по типам (не смешивать ожидаемый business Deny с технической ошибкой);
- Correlation ID/W3C Trace Context и полноту покрытия всех реплик.

Численные component SLO не назначаются; измерения служат SLI evidence по [Q-25](11-q25-component-sli-slo-and-recovery.md). Все P03/Q07/Q25 проверки остаются NOT RUN.

## Доказательства и граница результата

Для каждого теста фиксировать версию и конфигурацию Keycloak, безопасные атрибуты запроса, ожидаемый и фактический результат, причину отказа, трассу, воспроизводимые шаги и вердикт PASS/FAIL/INCONCLUSIVE/SKIP/NOT RUN. Для rebind сохранять audit evidence: инициатор/согласование, reason/reference на подтверждение личности без хранения избыточных документов, старую и новую пару `(iss, sub)`, account/person IDs, время и результат; сырые токены/секреты не сохранять. Для Q07-01…Q07-10 использовать [единый шаблон отчёта PoC](09-poc-execution-report-template.md) и [методику Q-07](07-revocation-slo-test-plan.md). Client secret, сырые токены, приватные ключи и PII нельзя сохранять в Git. Тесты P03-09/14 должны отличать криптографически ещё валидный exchanged JWT от **отозванного бизнес-права** и registered critical permit.

План не устанавливает численные TTL/SLO и не предполагает заранее поддержку цепного обмена TD→CP. При No-Go запрещены обходы через Legacy V1, клиентские заголовки и сервисный JWT без привязки к пользователю.

## Официальные источники
- https://www.keycloak.org/securing-apps/token-exchange
- https://www.keycloak.org/docs/latest/server_admin/
- https://www.keycloak.org/docs/latest/upgrading/
- https://www.keycloak.org/docs/latest/release_notes/

**Текущий вердикт: NOT RUN.**
