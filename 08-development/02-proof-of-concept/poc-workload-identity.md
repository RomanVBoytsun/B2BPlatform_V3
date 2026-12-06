# PoC-WI-01 — Workload Identity, mTLS и tenant-bound Secrets

**Тип:** дополнительный архитектурный PoC (Proof of Concept — проверка концепции).  
**Статус:** Design Ready / Not Run (Проектирование подготовлено / испытание не выполнено).  
**Связь:** [Workload Identity и аутентификация служебных компонентов](../../03-architecture/07-security-model/21-workload-identity-and-service-authentication.md), SEC-01–20, SI-01–20, VT-36-F и PoC-FENCE-01.  
**Граница:** PoC предназначен для выбора и проверки связки IAM + PKI/Workload Identity + Secrets Management. Он не изменяет исходные 8 обязательных PoC / 95 сценариев §19–23 и не подтверждает Production-ready безопасность.

## 1. Цель

Подтвердить, что конкретная технологическая связка способна:
1. Доверенно регистрировать отдельный Workload Identity для каждого экземпляра компонента.
2. Выдавать краткоживущий сертификат экземпляра после проверки происхождения и разрешения на запуск.
3. Аутентифицировать внутренние соединения по mTLS.
4. Выдавать OAuth 2.0 access token с ограниченными audience/scope и привязкой к mTLS identity.
5. Предоставлять доступ к Secrets Management только разрешённым workloads.
6. Выдавать tenant-bound PostgreSQL credentials только для конкретных tenant_id, db_target_id, placement_version и fencing_epoch.
7. Ротировать и отзывать credentials, включая уже открытые соединения и пулы.
8. Работать fail-closed при недоступности обязательных компонентов доверия.

## 2. Кандидаты и разделение ответственности

| Область | Текущий кандидат/профиль | Что подтверждает PoC |
|---|---|---|
| IAM человека и OAuth 2.0 | Keycloak 26.8.2 — выбранный human IAM baseline | Client Credentials, audience/scope, service accounts, отзыв токенов и совместимость с mTLS-bound tokens |
| Secrets Management | OpenBao 2.7.3.3 — выбранный secrets/PKI baseline | Аутентификация workload, policy mapping, PKI/сертификаты, динамические PostgreSQL credentials, аудит и отзыв |
| Workload Identity / CA | Продукт не выбран | Bootstrap, выпуск/обновление/отзыв сертификата экземпляра, отдельные instance identities |
| Runtime bootstrap | Локальный доверенный агент — логический вариант Prototype | Проверка OS identity, подписанного deployment authorization и artifact digest; защита закрытого ключа |
| PostgreSQL | PostgreSQL — базовая СУБД | Tenant-bound login/role, credential TTL/rotation/revocation и связь с fencing_epoch |

Keycloak не считается автоматически корнем доверия workload. OpenBao не считается автоматически доказательством происхождения запущенного контейнера. PoC должен проверить всю связку и границы ответственности между продуктами.

## 3. Минимальный стенд

- Изолированная Prototype VM или эквивалентная тестовая среда.
- Два экземпляра одного тестового сервиса с разными OS identities и workload_instance_id.
- Отдельные тестовые сервисы/эндпоинты: API A, API B, Secrets Issuer.
- Тестовый IAM/OAuth2 issuer, тестовый CA/PKI и Secrets Management.
- Две отдельные PostgreSQL Tenant DB для Tenant A и Tenant B.
- Подписанное разрешение на запуск тестового артефакта с service_id, environment, deployment_id и artifact_digest.
- Синтетические пользователи/тенанты, тестовые сертификаты и секреты; рабочие credentials запрещены.

Если проверка проводится на общей VM без TPM/attestation, результат подтверждает только логический bootstrap в пределах этой VM. Защита от root/hypervisor compromise не заявляется.

## 4. Сценарии PoC

| ID | Проверка | Действия | Критерий успеха |
|---|---|---|---|
| WI01 | Доверенный bootstrap | Запустить разрешённый артефакт с подписанным deployment authorization | Identity выдаётся только при валидной подписи, разрешённом service_id/environment и совпадающем artifact_digest |
| WI02 | Отдельная identity экземпляра | Запустить две реплики одного сервиса | У реплик один service_id, разные workload_instance_id, разные ключи и сертификаты |
| WI03 | Подмена identity | Подменить service_id, instance_id, environment, deployment_id, digest или клиентские headers | Authority отказывает; произвольные атрибуты не принимаются как доказательство |
| WI04 | mTLS Service-to-Service | Вызвать API с действующим сертификатом, чужим сертификатом и без сертификата | Разрешён только доверенный workload; неизвестный/отозванный сертификат отклонён |
| WI05 | OAuth2 audience/scope | Получить token для API A и предъявить его API B; проверить разрешённый и запрещённый scope | Token принимается только целевой аудиторией и в пределах разрешённого scope |
| WI06 | Привязка токена к сертификату | Получить certificate-bound token и предъявить его с другой workload identity | Token с другой TLS identity отклоняется |
| WI07 | Разделение сред | Использовать Test credentials для доступа к Production endpoint и наоборот | Межсредовой доступ запрещён |
| WI08 | Доступ к Secrets Management | Запросить разрешённый и запрещённый тип секрета от разных workloads | Выдача зависит от service identity, environment, purpose, audience и policy; значения секретов не раскрываются в логах |
| WI09 | Tenant-bound DB credential | Запросить credential для Tenant A, затем попытаться использовать его для Tenant B, Owner Business и другой fencing_epoch | Credential действует только для назначенной DB/tenant/epoch; чужие подключения и записи отклонены |
| WI10 | Изоляция секретов | Попытаться перечислить, прочитать или массово запросить секреты других workloads/тенантов | Нет wildcard/list доступа; доступ ограничен конкретным policy path и ресурсом |
| WI11 | Ротация сертификата и секрета | Выпустить новую версию, переключить workload, отозвать старую | Новые соединения используют новую версию; старая версия не может создавать новые соединения; существующие соединения обрабатываются отдельной процедурой |
| WI12 | Отзыв одного экземпляра | Отозвать workload_instance A, оставив B активным | A теряет доступ; B продолжает работать; если отзывается общая Service Identity, применяется расширенный scope отзыва |
| WI13 | Недоступность Authority/Secrets | Отключить Workload Identity Authority, token issuer или Secrets Management | Новые identity/token/secret не выдаются; нет fallback на общий пароль или привилегированную identity |
| WI14 | Компрометация bootstrap | Попытаться повторно использовать bootstrap authorization, скопировать образ или получить ключ другой реплики | Повтор/копирование не создаёт доверенную новую identity; закрытый ключ другой реплики недоступен |
| WI15 | Аудит | Выполнить выдачу, отказ, ротацию и отзыв | События содержат workload/service/environment/resource/policy version и результат, но не секреты/токены/закрытые ключи |
| WI16 | Восстановление | Перезапустить агент/issuer и восстановить состояние из резервной копии | Отозванные identity и credential versions не становятся активными повторно; доверенное состояние сверяется до выдачи |

## 5. Отдельная проверка интеграции с PostgreSQL

Для WI09 и WI11 зафиксировать:
- фактический способ создания PostgreSQL LOGIN identity;
- привязку к tenant_id, db_target_id, placement_version и fencing_epoch;
- CONNECT только к назначенной Tenant DB;
- соответствие выданной LOGIN identity разрешённому DB role profile;
- невозможность получить credentials для соседнего тенанта или другой эпохи;
- отзыв новых подключений и завершение уже открытых DB sessions;
- отсутствие универсальной роли с доступом ко всем Tenant DB.

DB-side WriteGuard и защита stale writer проверяются отдельно в [PoC-FENCE-01](poc-writeguard-fencing.md). Успех WI PoC не заменяет F01–F10 PoC-FENCE-01, а успех WriteGuard не доказывает безопасный bootstrap workload.

## 6. Критерии выбора технологической связки

Оценивать каждый компонент и интеграцию по единой матрице:

1. Поддержка mTLS и краткоживущих сертификатов экземпляров.
2. Надёжный bootstrap без общего долгоживущего секрета в образе.
3. Привязка workload к service_id, environment, deployment_id и artifact_digest.
4. Audience/scope и привязка OAuth2 token к mTLS identity.
5. Tenant-bound policies и отсутствие массового перечисления секретов.
6. Динамические PostgreSQL credentials и поддержка отдельной LOGIN identity на tenant/epoch.
7. Ротация и отзыв с учётом уже открытых соединений.
8. Аудит без раскрытия секретов и возможность независимого хранения.
9. HA, backup/restore, восстановление корня доверия и защита от повторной активации отозванных credentials.
10. Совместимость с Docker Compose/Prototype VM и путь усиления до Production.
11. Лицензирование, поддержка, обновления безопасности, сложность эксплуатации и стоимость владения.
12. Возможность заменить продукт без изменения архитектурных контрактов Service Identity/Workload Identity.

Каждому критерию присваивается результат: Supported / Partial / Not Supported / Not Verified, с доказательством и ограничениями. Маркетинговое описание продукта не считается доказательством.

## 7. Критерии результата

**Passed (Пройдено):**
- WI01–WI16 выполнены на воспроизводимом стенде;
- каждый workload instance имеет самостоятельную проверяемую identity;
- mTLS и audience/scope работают по назначению;
- секреты выдаются только разрешённой workload identity;
- tenant-bound DB credentials не дают доступ к другим tenant/DB/epoch;
- ротация и отзыв подтверждены на новых и существующих соединениях;
- отказ обязательных компонентов не приводит к обходу защиты;
- артефакты и результаты проверены независимым рецензентом.

**Failed (Не пройдено):** можно подменить identity/среду/tenant scope, использовать token с другой workload identity, получить чужой секрет, продолжить доступ после подтверждённого отзыва или восстановить отозванную identity.

**Blocked (Заблокировано):** отсутствует кандидатная связка, стенд, тестовая PKI/issuer, интеграция с PostgreSQL или необходимые доказательства.

**Not Run (Не выполнено):** сценарии не запускались.

## 8. Обязательные доказательства

- версии Keycloak 26.8.2, OpenBao 2.7.3.3, PKI/CA и PostgreSQL 18.7;
- конфигурации realm/client, mTLS, issuer, audience, scopes и policies;
- подписанный deployment authorization и digest артефакта;
- сведения о сертификатах и credential versions без закрытых ключей;
- результаты WI01–WI16 и негативные попытки;
- журналы issuer, Secrets Management, API Gateway и PostgreSQL;
- временная шкала ротации/отзыва и активных соединений;
- commit SHA, конфигурация стенда, команды запуска и воспроизводимые артефакты.

## 9. Ограничения

- Prototype на общей VM не доказывает защиту от root/hypervisor compromise.
- PoC не подтверждает полную модель IAM человека и бизнес-авторизацию.
- PoC не заменяет PoC-FENCE-01 и VT-36.
- Успешный выпуск сертификата не доказывает безопасность приватного ключа без проверки его хранения и bootstrap.
- Конкретные TTL, SLO отзыва и производительные пороги должны быть утверждены по NFR до итогового выбора.

## 10. Статус и связи

**PoC-WI-01: Design Ready / Not Run.** Это дополнительный PoC; он не изменяет исходные 8 обязательных PoC / 95 сценариев §19–23.

- [Workload Identity и аутентификация служебных компонентов](../../03-architecture/07-security-model/21-workload-identity-and-service-authentication.md).
- [Service Identity SI-01–SI-20](../../03-architecture/07-security-model/10-service-identity.md).
- [Secrets Management SEC-01–SEC-20](../../03-architecture/07-security-model/08-secrets-management.md).
- [PoC-FENCE-01 — PostgreSQL WriteGuard](poc-writeguard-fencing.md).
- [VT-36 — изоляция БД](../../07-testing-methodology/02-test-specifications/VT-36-database-isolation.md).
