// DP/BC/RC logical boundary review: see ../02-domain-model/01-ddd-foundations/33-domain-boundary-contract-audit.md and 34-c4-logical-boundary-review.md.
workspace "B2BPlatform_V3" "Accepted logical architecture baseline for Prototype P1 and future Production evolution; physical topology and implementation evidence remain separate" {
    model {
        owner = person "Сотрудник Владельца" "Управление платформой, СТП, аудит; собственные ИТ-услуги по отдельным полномочиям"
        user = person "Сотрудник Пользователя" "Работа в собственном тенанте"
        client = person "Сотрудник Клиента" "Доступ к разрешенным договорам, включая ИТ-услуги Владельца при наличии основания"
        guest = person "Гость" "Временный доступ к ограниченным ресурсам по отдельному основанию"
        registry = softwareSystem "Юридические реестры" "Ручная проверка в MVP; автоматизация не утверждена" {
            tags "External"
        }
        channels = softwareSystem "Каналы уведомлений" "Отправка и подтверждение доставки" {
            tags "External"
        }
        edo = softwareSystem "Внешний ЭДО" "Будущая интеграция, вне MVP" {
            tags "External"
        }
        platform = softwareSystem "B2BPlatform_V3" "Управление организациями, договорами, тенантами и доступом" {
            edge = container "Edge / Reverse Proxy" "HTTPS, внешняя точка входа" "Reverse proxy"
            spa = container "Web SPA" "Пользовательские интерфейсы" "React (кандидат)"
            gateway = container "API Gateway" "JWT, маршрутизация и технические политики" "HTTP API"
            bff = container "BFF" "Агрегация разрешенных данных" "HTTP API"
            iam = container "IAM" "Внешняя аутентификация; технические credentials и сессии" "Keycloak 26.8.2 (human IAM; PoC-3 gate)"
            management = container "Platform Management API" "CORE-02 Organization Registry, CORE-04 Account/Permission, CORE-03 Employment, limited TD-P10 Power of Attorney Register (full DP-02/CORE-05 deferred), DP-04 Joining Contracts, DP-05 Tenant Lifecycle and Tenant Placement Registry, DP-06 Contract Access, DP-07 Cross-Tenant Access, CORE-09 Feature Management, CORE-10 Usage Accounting" "Модульное приложение"
            business = container "Tenant Business API" "Tenant-local DP-08 Contractor Directory; DP-09 Contract Management CT-002–013 (P1: limited CT-002; remaining contract types P2); DP-10–13 fulfilment/SLA/acceptance/settlement modules for future contract scope (outside P1); Documents; Field Access; Tenant DB Resolver" "Модульное приложение"
            ownerBusiness = container "Owner Business API" "Owner-local DP-08 Contractor Directory; DP-09 Contract Management CT-014 (P1: limited contract record) and CT-015 (P2); DP-10/11/12/13 modules for future full CT-014 execution; Block 51 commercial tariffs, subscriptions and platform billing (P2)" "Модульное приложение"
            workers = container "Workflow Workers" "Temporal workers: Activities, workflow tasks, provisioning, retries and reconciliation" "Background workers"
            temporal = container "Temporal Server" "Durable workflow runtime for BPM and long-running Saga; no business aggregates; PoC-BPM-01 gate" "Temporal 1.32.2 self-hosted"
            broker = container "Event Broker" "Асинхронные события" "RabbitMQ (базовый выбор P1; эксплуатационная конфигурация pending)"
            temporalDb = container "Temporal Persistence DB" "Technical workflow histories, task queues, timers and visibility metadata only; accessible only to Temporal Server" "PostgreSQL logical DB" {
                tags "Database"
            }
            ownerDb = container "Central Owner DB" "Центральные данные Владельца" "PostgreSQL logical DB" {
                tags "Database"
            }
            ownerBusinessDb = container "Owner Business DB" "Limited CT-014 P1 record; CT-015 and Block 51 P2 data; Owner-local Contractor Directory and contract-owned Entitlement; separate logical DB" "PostgreSQL logical DB" {
                tags "Database"
            }
            iamDb = container "IAM DB" "Технические данные аутентификации и сессий; не источник Person/Account/Employment" "PostgreSQL logical DB" {
                tags "Database"
            }
            tenantA = container "Tenant A DB" "Tenant A business data; P1 includes limited CT-002 and selected common capabilities; CT-003–013 are later scope" "PostgreSQL logical DB" {
                tags "Database"
            }
            tenantN = container "Tenant N DB" "Tenant N business data; same logical isolation and P1/P2 boundaries as Tenant A" "PostgreSQL logical DB" {
                tags "Database"
            }
            documents = container "Document Storage" "Документы в раздельных tenant / owner-business scope; кандидат" "TBD" {
                tags "Database"
            }
            audit = container "Audit Storage" "WORM и поисковая проекция" "TBD" {
                tags "Database"
            }
            observability = container "Observability" "Метрики, логи, трассы" "TBD"
            notifications = container "Notification Adapter" "Отправка и подтверждения" "TBD"
        }
        owner -> platform "Управляет платформой"
        user -> platform "Выполняет хозяйственные операции"
        client -> platform "Просматривает разрешенные договоры"
        guest -> platform "Временный доступ по приглашению"
        platform -> registry "Реквизиты (вручную в MVP)"
        platform -> channels "Уведомления"
        platform -> edo "Будущая интеграция ЭДО"
        owner -> edge "HTTPS"
        user -> edge "HTTPS"
        client -> edge "HTTPS"
        guest -> edge "HTTPS"
        edge -> spa "Доставляет интерфейс"
        edge -> gateway "Маршрутизация API"
        edge -> iam "Вход"
        spa -> edge "API / вход" "HTTPS"
        gateway -> iam "Проверка идентичности"
        gateway -> bff "Клиентский API"
        gateway -> management "Административный API"
        gateway -> business "Хозяйственный API"
        bff -> management "Разрешенные данные и полномочия"
        bff -> business "Разрешенные страницы"
        management -> iam "Проверка идентичности"
        business -> iam "Проверка идентичности"
        business -> management "Проверка центральных полномочий и получение tenant placement через Tenant Lifecycle API"
        management -> ownerDb "Центральные данные"
        iam -> iamDb "Данные IAM"
        business -> tenantA "Данные Tenant A"
        business -> tenantN "Данные Tenant N"
        business -> documents "Документы Tenant scope"
        management -> broker "События (Outbox)"
        business -> broker "События (Outbox)"
        ownerBusiness -> temporal "Start/signal authorized Owner workflows"
        business -> temporal "Start/signal authorized Tenant workflows"
        workers -> temporal "Poll workflow tasks and report Activity results"
        temporal -> temporalDb "Persist workflow history and execution state"
        broker -> management "Usage facts и другие разрешённые события через подписки"
        broker -> workers "Доставляет события"
        workers -> management "Команды lifecycle"
        workers -> business "Команды исполнения"
        workers -> audit "Запись аудита"
        workers -> notifications "Отправка уведомлений"
        notifications -> channels "Доставка уведомлений"
        gateway -> observability "Метрики и логи"
        business -> observability "Метрики и логи"
        management -> observability "Метрики и логи"
        gateway -> ownerBusiness "API Owner Business"
        bff -> ownerBusiness "Разрешенные страницы CT-014/015"
        ownerBusiness -> iam "Проверка идентичности"
        ownerBusiness -> management "Проверка Grant"
        ownerBusiness -> ownerBusinessDb "Данные Owner Business"
        ownerBusiness -> documents "Документы Owner scope"
        ownerBusiness -> broker "События (Outbox)"
        workers -> ownerBusiness "Команды Owner Business"
        ownerBusiness -> observability "Телеметрия без секретов"
    }
    views {
        systemContext platform "L1" {
            include *
            autolayout tb 450 500
        }
        container platform "L2" {
            include *
            autolayout tb
        }
        container platform "L2-Platform-Management" "Центральное управление платформой" {
            include owner edge spa gateway bff iam management ownerDb iamDb broker workers temporal temporalDb audit notifications observability registry channels edo
            autolayout tb 450 500
        }
        container platform "L2-Owner-Business" "Хозяйственный контур Владельца" {
            include owner client edge spa gateway bff iam management ownerBusiness ownerBusinessDb ownerDb iamDb documents workers temporal temporalDb
            autolayout tb 450 500
        }
        container platform "L2-Tenant-Business" "Хозяйственные контуры Пользователей" {
            include user client guest edge spa gateway bff iam business tenantA tenantN documents management iamDb ownerDb workers temporal temporalDb
            autolayout tb 450 500
        }
        styles {
            element "Person" {
                shape Person
                background #174b83
                color #ffffff
            }
            element "Software System" {
                background #2471b9
                color #ffffff
            }
            element "Container" {
                background #2471b9
                color #ffffff
            }
            element "Database" {
                shape Cylinder
                background #26866a
                color #ffffff
            }
            element "External" {
                background #737e8c
                color #ffffff
            }
        }
    }
}
