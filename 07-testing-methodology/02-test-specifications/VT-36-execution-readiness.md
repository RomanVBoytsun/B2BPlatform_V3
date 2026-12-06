# VT-36 — оценка готовности к исполнению

**Дата проверки репозитория:** 2026-12-06  
**Ветка:** main  
**Статус проверки VT-36:** Not Run (Не выполнено)  
**Статус допуска к исполнению:** Deferred (Отложен до этапа реализации и развёртывания; текущая работа ведётся на стадии проектирования)

## 1. Результат документальной проверки

Проверка выполнена по текущему содержимому репозитория. Она подтверждает состояние документации, но не состояние серверов, облачных ресурсов или локального окружения. Поскольку проект находится на стадии проектирования, отсутствие результатов технического исполнения ожидаемо и не является дефектом архитектурного этапа.

| Предпосылка | Подтверждённое состояние | Вывод |
|---|---|---|
| Логическое разделение Central Owner DB, Owner Business DB и Tenant DB | Закреплено в ADR OB-01–10 и модели владения данными | Architecture: Defined |
| Отдельные credentials, pools, миграции и backup/restore | Закреплены как требования к Prototype | Architecture: Defined; Implementation: Not Verified |
| Общий PostgreSQL instance в Prototype | Допускается ADR OB-05 и топологией Prototype | Согласованная архитектурная возможность, не факт развёртывания |
| Фактическая конфигурация Prototype | В README Prototype прямо указано, что фактическая конфигурация не проверена | Not Confirmed |
| Сетевая сегментация и ACL | Раздел 05-deployment/04-network-and-configuration содержит только статус подготовки; конкретные решения не утверждены | Not Defined |
| Эксплуатация БД, миграции, backup/restore | Раздел 05-deployment/05-data-operations содержит только статус подготовки | Not Defined |
| Реализация приложения и runtime identities | Раздел 08-development/03-source-code сообщает, что структура и содержание исходного кода предстоит разработать | Not Implemented / Not Confirmed |
| Реальные БД, тестовые роли и фикстуры | В репозитории нет подтверждённых результатов создания стенда; PoC-1–8 и VT-01–61 зарегистрированы как Not Run | Not Confirmed |
| CI/CD проверки документации | Последний подтверждённый Architecture audit #451 завершился Success для commit 6c91c82; проверка структуры и ссылок прошла. Это не является исполнением VT-36 и не подтверждает безопасность БД | Documentation CI: Passed; VT-36: Not Run |

## 2. Дополнительная архитектурная детализация

Согласованы и зафиксированы:
- [изоляция БД и Tenant DB Resolver](../../03-architecture/06-data-model/02-database-isolation-and-tenant-resolution.md);
- [матрица Service Identity и PostgreSQL roles](../../03-architecture/06-data-model/03-service-identities-and-postgresql-roles.md);
- [Workload Identity и аутентификация служебных компонентов](../../03-architecture/07-security-model/21-workload-identity-and-service-authentication.md): базовый профиль mTLS, OAuth 2.0 audience/scope и bootstrap экземпляров;
- [PoC-WI-01](../../08-development/02-proof-of-concept/poc-workload-identity.md): проверка bootstrap, mTLS, tenant-bound Secrets и отзыва workload credentials;
- [жизненный цикл tenant-bound credentials](../../03-architecture/06-data-model/04-tenant-bound-credential-lifecycle.md);
- [Tenant Placement Registry](../../03-architecture/06-data-model/05-tenant-placement-registry.md);
- [Tenant Placement API и конкурентная согласованность](../../03-architecture/06-data-model/07-tenant-placement-api-and-consistency.md): агрегат, версии, команды, идемпотентность, CAS, Outbox и запрет конкурирующих операций;
- [Fencing и переключение Tenant DB](../../03-architecture/06-data-model/06-fencing-and-tenant-db-cutover.md): DB-side WriteGuard, отдельная LOGIN identity на tenant/epoch, блокировка конкурентных транзакций и fail-closed cutover.

Логическая модель fencing согласована. Точный SQL, покрытие всех writable объектов, поддерживаемые уровни изоляции, HA/restore и производительность требуют технологического PoC. Документы не подтверждают реализацию DB roles, Credential Issuer, Tenant DB Resolver, Tenant Placement Registry, WriteGuard, fencing, connection pools или сетевых ACL.

## 3. Значение для VT-36

Согласование логической архитектуры изоляции БД и Tenant DB Resolver является проектным результатом, но не меняет статус реализации или технического испытания. Фактические DB roles/grants, пулы, сетевые ACL и механизмы секретов по-прежнему не подтверждены.



Документальная модель и критерии проверки подготовлены. Однако прямые SQL-попытки, проверка сетевой достижимости, DB grants, секретов, ротации credentials и фактического отсутствия чужой записи требуют работающего стенда и реализованных компонентов.

Наличие архитектурного решения OB-05 не подтверждает, что отдельные логические БД и роли уже созданы. Отсутствие кода/стенда в репозитории также не доказывает, что их нет вне репозитория; состояние внешней инфраструктуры не проверялось.

Поэтому:
- VT-36 сохраняет статус **Not Run**;
- исполнение VT-36 **отложено до этапа реализации и развёртывания**; текущий статус не является Blocked, поскольку технический прогон ещё не входит в текущую фазу проекта;
- Failed не присваивается: негативное испытание не проводилось;
- Passed не присваивается: фактических доказательств изоляции нет.

## 4. Условия допуска к будущему исполнению

1. После завершения реализации подтвердить доступный тестовый Prototype и его фактическую топологию.
2. Предоставить безопасный перечень логических БД, DB endpoints, ролей и служебных identities без раскрытия секретов.
3. Подтвердить сетевые ACL/firewall rules и механизм хранения/ротации credentials.
4. Подготовить минимум два тестовых Tenant DB и контрольные синтетические записи.
5. Согласовать безопасный план негативных проверок SQL и сети.
6. Назначить исполнителя и независимого проверяющего; зафиксировать версии и SHA всех проверяемых компонентов.

После реализации DB-side WriteGuard и протокола cutover, а также выполнения технологического PoC, VT-36 запускается по сценариям A–J из [спецификации VT-36](VT-36-database-isolation.md). Сценарий J проверяет fencing/stale writer и обязателен для подтверждения безопасности переноса Tenant DB. Частичный прогон фиксируется по каждому сценарию и не позволяет присвоить Passed всей проверке до покрытия всех применимых сценариев.

## 5. Источники

- [ADR Owner Business OB-01–10](../../03-architecture/08-adr/02-owner-business-storage.md)
- [Модель владения данными](../../03-architecture/06-data-model/01-data-ownership-draft.md)
- [Топология Prototype](../../05-deployment/02-prototype/01-topology-draft.md)
- [Сеть и конфигурация](../../05-deployment/04-network-and-configuration/README.md)
- [Эксплуатация данных](../../05-deployment/05-data-operations/README.md)
- [Исходный код](../../08-development/03-source-code/README.md)
- [PoC-1–8: матрица и статусы](../../08-development/02-proof-of-concept/poc-audit.md)
- [PoC-FENCE-01: PostgreSQL WriteGuard и fencing](../../08-development/02-proof-of-concept/poc-writeguard-fencing.md) — дополнительный PoC, не входящий в исходные 8 PoC / 95 сценариев.
- [Спецификация VT-36](VT-36-database-isolation.md)
- [Матрица служебных идентичностей и ролей PostgreSQL](../../03-architecture/06-data-model/03-service-identities-and-postgresql-roles.md)
- [Жизненный цикл tenant-bound credentials](../../03-architecture/06-data-model/04-tenant-bound-credential-lifecycle.md)

**Итог:** архитектурная и тестовая документация VT-36 подготовлена. Фактический прогон не относится к текущему этапу проектирования и будет назначен после реализации и развёртывания Prototype.
