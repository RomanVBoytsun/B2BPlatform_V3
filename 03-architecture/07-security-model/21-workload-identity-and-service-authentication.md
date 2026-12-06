# Workload Identity и аутентификация служебных компонентов

**Статус:** Architecture Baseline — Accepted (Архитектурная основа согласована); Product Selection / Technology PoC — Pending (продукт и техническая пригодность не подтверждены).  
**Область:** Prototype как минимальный профиль; требования усиливаются для Production.  
**Граница:** документ определяет логическую модель идентификации экземпляров, bootstrap, аутентификацию service-to-service и доступ к Secrets Management. Он не выбирает конкретный продукт IAM/PKI/Secrets Manager, не задаёт TTL и не подтверждает реализацию.

Нормативные документы: [Service Identity SI-01–SI-20](10-service-identity.md), [Secrets Management SEC-01–SEC-20](08-secrets-management.md), [Technical Root of Trust TRUST-01–15](07-technical-root-of-trust.md), [Trusted Deployment TD-01–20](11-trusted-deployment.md), [жизненный цикл tenant-bound credentials](../06-data-model/04-tenant-bound-credential-lifecycle.md), [матрица Service Identity и PostgreSQL roles](../06-data-model/03-service-identities-and-postgresql-roles.md), [Threat Model TM-01–20](15-threat-model.md).

## 1. Решение и границы идентичности

Для B2BPlatform разделяются три сущности:

| Сущность | Область действия | Жизненный цикл |
|---|---|---|
| Service Identity | Логический компонент, например Tenant Business API или Platform Management API | Стабильная; создаётся и отзывается по управляемой процедуре |
| Workload Identity | Конкретный исполняемый экземпляр/реплика компонента в определённой среде | Временная; отдельная для каждого экземпляра, может быть независимо отозвана |
| Service Credential | Сертификат/ключ/токен, которым workload доказывает свою идентичность | Версионируется, ротируется и отзывается независимо от логической Service Identity |

Service Identity не является пользователем-человеком и не получает его Employment, Permission, МЧД, IAD или другие бизнес-полномочия. Workload Identity подтверждает, какой исполняемый экземпляр обращается к ресурсу; она не подтверждает право этого компонента изменять любой бизнес-факт или работать со всеми тенантами.

## 2. Базовый профиль аутентификации

Для внутренних HTTP API и доступа к Secrets Management принимается следующий логический профиль:

1. **mTLS (взаимная TLS-аутентификация)** — подтверждает Workload Identity на транспортном уровне с использованием отдельного краткоживущего сертификата экземпляра.
2. **OAuth 2.0 Client Credentials** — используется для получения access token, когда API требует прикладную авторизацию вызова. Токен ограничивается целевой аудиторией, scope и сроком действия; он связывается с mTLS-клиентом (certificate-bound token), чтобы его нельзя было свободно использовать с другой workload identity.
3. **Private Key JWT** — допустимый альтернативный способ аутентификации клиента там, где mTLS технически неприменим, но только по отдельной политике и с теми же требованиями к аудитории, scope, сроку и ротации ключа.
4. **Client Secret** — не является базовым способом для внутренних workloads; допускается только как временный bootstrap/совместимый механизм при обоснованной невозможности более сильного способа, с отдельным сроком и планом вывода.

mTLS является базовым доказательством идентичности экземпляра. OAuth 2.0 token добавляет ограниченное право вызова конкретного API; сам по себе bearer token не заменяет проверку сертификата, когда endpoint требует mTLS.

Для прямого подключения к PostgreSQL access token не используется как DB credential. Secrets Management/Credential Issuer выдаёт отдельную ограниченную PostgreSQL LOGIN identity/credential, привязанную к tenant_id, db_target_id, fencing_epoch, service identity и назначению.

Keycloak остаётся кандидатом для IAM людей и OAuth 2.0 authorization server; Vault остаётся кандидатом для Secrets Management. Ни один из этих кандидатов автоматически не считается Workload Identity Authority или доказательством доверенного bootstrap. Требуется проверить связку Keycloak + mTLS-bound token, PKI/CA + локальный агент и Vault auth/policy/PKI возможности.

Это выбор архитектурного профиля, а не выбор конкретного продукта или PKI реализации. Поддержка mTLS-bound tokens, bootstrap и отзыва должна быть подтверждена PoC.

## 3. Каноническая идентичность workload

Каждый экземпляр получает неизменяемую запись/идентификатор, содержащую:

| Атрибут | Назначение |
|---|---|
| trust_domain | Доверенная область платформы |
| service_id | Логическая Service Identity |
| workload_instance_id | Уникальный идентификатор конкретного экземпляра |
| environment | Prototype/Test/Production или утверждённая среда |
| deployment_id | Идентификатор разрешённого развёртывания |
| artifact_digest | Digest проверенного артефакта |
| audience | Ресурс/API, для которого запрашивается доступ |
| credential_version | Версия сертификата/учётных данных |
| issued_at / expires_at | Временные границы действия |
| policy_version | Версия политики допуска |

Идентификатор Workload Identity формируется из доверенных атрибутов регистрации, а не из произвольных HTTP headers, переменных запроса или имени контейнера, переданного самим клиентом. Пример логического пути: trust_domain / environment / service_id / workload_instance_id. Это схема идентификатора, не физический URL или обязательный формат сертификата.

Реплики одного компонента имеют один service_id, но разные workload_instance_id и отдельные credentials. Компрометация/отзыв одной реплики не требует автоматически отзывать все остальные, если не скомпрометированы общая Service Identity, ключ выпуска или корень доверия.

## 4. Bootstrap — первичное получение Workload Identity

Workload не должен содержать в образе, Git или конфигурации общий долгоживущий секрет, который позволяет любому скопированному контейнеру объявить себя доверенным.

Логическая последовательность:

1. Trusted Deployment допускает к развёртыванию артефакт с проверенными source commit, digest, подписью и результатами обязательных проверок.
2. Deployment Identity создаёт подписанное разрешение на запуск, связанное с service_id, environment, deployment_id и artifact_digest.
3. Исполняемая среда/локальный доверенный агент подтверждает свою инфраструктурную идентичность перед Workload Identity Authority.
4. Workload создаёт ключевую пару для собственного экземпляра; закрытый ключ не передаётся через обычный API и не помещается в образ.
5. Workload Identity Authority проверяет разрешение на запуск, среду, service_id, digest артефакта и инфраструктурное подтверждение.
6. Authority регистрирует workload_instance_id и выдаёт краткоживущий сертификат экземпляра либо разрешает работу через агент, не раскрывающий закрытый ключ приложению.
7. Workload использует сертификат для mTLS к разрешённым API; факт регистрации и выдачи аудируется.

Если инфраструктура не может подтвердить происхождение экземпляра и его связь с разрешённым deployment, выдача Workload Identity запрещается (fail-closed). Наличие правильного service_id в конфигурации контейнера само по себе не является доказательством.

### 4.1 Профиль Prototype

Для Prototype допускается bootstrap через локальный доверенный агент на выделенной VM:
- отдельные OS users для исполняемых компонентов;
- доступ к локальному агенту через защищённый Unix socket с проверкой OS identity;
- агент проверяет подписанное разрешение Deployment Identity и digest запущенного артефакта в пределах возможностей стенда;
- ключи и сертификаты не передаются между сервисами и не хранятся в Git/образах;
- права root/гипервизора и общей VM явно остаются в остаточной модели угроз.

Это обеспечивает проверяемое логическое разделение workloads, но не защищает от полного компрометирования root/гипервизора. Конкретный агент, способ attestation и хранилище ключей требуют выбора.

### 4.2 Усиленный профиль Production

Для Production требуется независимая инфраструктурная граница доверия: облачная workload identity/attestation или отдельный агент/узел с защищённым ключевым хранилищем; аппаратная защита TPM/HSM применяется по модели угроз. Одна общая VM с root-доступом к ключам всех workloads не считается эквивалентом независимой идентификации и изоляции Production.

## 5. Service-to-Service и доступ к API

Каждый вызов между внутренними компонентами проверяется получателем:

1. mTLS-сертификат действителен, выдан доверенным CA и не отозван.
2. trust_domain, environment, service_id и workload_instance_id разрешены политикой.
3. При наличии OAuth 2.0 access token проверяются подпись/issuer, audience, scope, срок действия и привязка к сертификату.
4. Разрешён конкретный маршрут и операция; общая аутентификация не даёт wildcard-доступ.
5. Получатель самостоятельно проверяет бизнес-контекст и актуальность полномочий, если операция выполняется от имени пользователя.
6. Событие доступа аудируется без секретов и закрытых ключей.

Gateway/BFF не получают DB credentials. Worker использует собственную Workload Identity и подтверждённое основание фоновой команды; исходный пользовательский JWT не сохраняется как долгоживущая служебная учётная запись.

## 6. Доступ к Secrets Management и tenant-bound credentials

Secrets Management принимает запрос только от аутентифицированной Workload Identity и проверяет:
- service_id и workload_instance_id;
- environment;
- целевую аудиторию/ресурс;
- разрешённый тип секрета и role profile;
- purpose (назначение);
- policy_version;
- статус workload и deployment;
- наличие tenant-bound разрешения, если запрашивается Tenant DB credential.

Для Tenant DB Credential Issuer дополнительно проверяет подтверждённое сервером tenant scope и авторитетное размещение. Tenant ID не принимается только из клиентского запроса или произвольного claim вызывающего сервиса. Разрешение связывается с tenant_id, placement_version, db_target_id, fencing_epoch, db_role_profile и Workload Identity. Не допускается перечисление или массовое получение секретов всех тенантов.

Выдача секрета — отдельная операция от проверки права на бизнес-действие. DB credential остаётся ограниченным конкретной Tenant DB и эпохой. Полный жизненный цикл описан в [модели tenant-bound credentials](../06-data-model/04-tenant-bound-credential-lifecycle.md).

## 7. Ротация, отзыв и компрометация

- Сертификаты и access tokens имеют ограниченный срок действия; конкретные TTL не задаются до PoC и анализа задержек отзыва.
- Ротация создаёт новую credential version; закрытый ключ старой версии не копируется в новую.
- Сначала подтверждается работа новой версии, затем старая переводится в Retiring/Revoked.
- Отзыв экземпляра блокирует новые mTLS-соединения и выдачу токенов/секретов для workload_instance_id.
- Для уже открытых API-соединений и DB sessions применяются отдельные процедуры прекращения; истечение сертификата не гарантирует автоматическое закрытие существующего TCP/DB соединения.
- Отзыв Service Identity или корня доверия имеет больший scope и требует отдельной критической процедуры.
- При недоступности Workload Identity Authority/Secrets Management не выдаются новые credentials и не ослабляются проверки. Уже выданные credentials могут использоваться только в пределах подтверждённого срока и политики, если они не отозваны.
- Скомпрометированный workload изолируется; его сертификат, токены, DB credentials и связанные пулы отзываются в согласованном порядке.

## 8. Разделение полномочий

| Субъект | Разрешено | Запрещено |
|---|---|---|
| Build Identity | Сборка и тестирование артефакта | Выпуск runtime Workload Identity, подпись релиза и Production deploy |
| Signing Identity | Подписание утверждённого артефакта | Изменение исходного кода и выдача DB credentials |
| Deployment Identity | Развёртывание разрешённого артефакта и подписанное разрешение запуска | Получение бизнес-данных и универсальных DB credentials |
| Workload Identity Authority | Регистрация экземпляра и выпуск/отзыв workload credentials | Изменение бизнес-данных и самостоятельное разрешение tenant access |
| Secrets Management / Credential Issuer | Выдача ограниченных credentials по политике | Выдача универсальной DB identity или обход tenant placement |
| DBA / Infrastructure Admin | Ограниченные эксплуатационные операции по SOD/CRIT | Штатное использование workload identities и незаметное изменение аудита |

Один физический продукт может реализовывать несколько логических функций, но полномочия и аудит остаются разделёнными. Техническое совмещение ролей не должно превращаться в универсальную учётную запись.

## 9. Аудит

Фиксируются:
- регистрация, выдача, обновление, ротация, отзыв и удаление workload;
- service_id, workload_instance_id, environment, deployment_id и artifact_digest;
- issuer, audience, scope и policy_version;
- выдача/отказ в выдаче access token и секретов;
- ошибки проверки сертификата, токена, среды и tenant scope;
- административные изменения доверенных CA, политик и реестра workloads.

Секреты, закрытые ключи, пароли, bearer tokens и полные connection strings не записываются. Аудит не зависит от прикладного workload, который проверяется.

## 10. Отказное поведение

| Событие | Поведение |
|---|---|
| Нет доказательства происхождения workload | Не выдавать identity |
| Неверный/отозванный сертификат | Отказать в mTLS |
| Не совпадает environment или artifact digest | Отказать в регистрации/обновлении |
| Неверная audience/scope | Отказать в API вызове |
| Токен не привязан к ожидаемой workload identity | Отказать |
| Secrets Management недоступен | Не выдавать новый секрет; без fallback на общий секрет |
| Tenant placement неизвестен/конфликтует | Не выдавать Tenant DB credential |
| Workload instance отозван | Запретить новые соединения/токены/секреты и инициировать закрытие действующих соединений |
| Workload Identity Authority недоступен | Не создавать новую identity; уже выданные credentials действуют только в подтверждённых границах валидности и отзыва |

## 11. Открытые технологические решения

1. Конкретный продукт/служба PKI и Workload Identity Authority.
2. Способ инфраструктурного подтверждения: OS identity/local agent, cloud workload identity, TPM/attestation или сочетание.
3. Поддержка mTLS и certificate-bound OAuth 2.0 tokens в выбранном IAM/API Gateway.
4. Выбор OAuth2 token format, issuer, audience model и механизма отзыва.
5. Механизм локальной генерации и хранения закрытого ключа workload.
6. TTL сертификатов/токенов, период ротации, grace period и измеримый SLO отзыва.
7. Интеграция с Secrets Management и динамическим созданием PostgreSQL LOGIN identities.
8. Отзыв активных API connections, DB sessions и connection pools.
9. Разделение trust domain и инфраструктурных контуров Prototype/Production.
10. Независимое резервирование CA/Workload Identity Authority и процедура восстановления корня доверия.

## 12. Связь с PoC и VT

- SI-S1 — Service-to-Service: mTLS, audience, scope и независимая проверка получателем.
- SI-S2 — On Behalf Of: служебная идентичность не подменяет пользовательский контекст.
- SI-S3 — Background Processing: собственная identity Worker и актуальное основание команды.
- VT-36-F — tenant-bound выдача, ротация и отзыв credentials.
- PoC-FENCE-01 — DB-side WriteGuard и fencing; использует Workload Identity как предпосылку, но не доказывает её безопасность.
- Проверки bootstrap, изоляции экземпляров, mTLS, audience/scope, tenant-bound Secrets и отзыва спроектированы в [PoC-WI-01](../../08-development/02-proof-of-concept/poc-workload-identity.md). Его статус Design Ready / Not Run.

**Статус технической реализации и эффективности:** Not Verified (Не подтверждено). Архитектурный профиль согласован; продукт и PoC не выбраны/не выполнены.

[Service Identity](10-service-identity.md) · [Secrets Management](08-secrets-management.md) · [Trusted Deployment](11-trusted-deployment.md) · [Technical Root of Trust](07-technical-root-of-trust.md)
