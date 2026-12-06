// DP/BC/RC logical boundary review: see ../02-domain-model/01-ddd-foundations/33-domain-boundary-contract-audit.md and 34-c4-logical-boundary-review.md.
workspace "B2BPlatform_V3" "Logical architecture model for Prototype and Production; C4 L1-L2 remain draft pending full visual review and acceptance" {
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
            iam = container "IAM" "Внешняя аутентификация; технические credentials и сессии" "Keycloak (кандидат)"
            management = container "Platform Management API" "CORE-02 Organization Registry, CORE-04 Person/Account, CORE-03 Employment, Joining Contracts, Tenant Lifecycle incl. Tenant Placement Registry, CORE-09 Feature Management, CORE-10 Platform User & Usage, Contract Access" "Модульное приложение"
            business = container "Tenant Business API" "Tenant-local Contractor Directory; Contract Management CT-002–013; Documents; Field Access; Tenant DB Resolver" "Модульное приложение"
            ownerBusiness = container "Owner Business API" "Owner-local Contractor Directory; Contract Management CT-014/015; Block 51: коммерческие тарифы, подписки и расчеты платформы; кандидат" "Модульное приложение"
            workers = container "Workflow Workers" "Saga, provisioning, migrations, revocation" "Background workers"
            broker = container "Event Broker" "Асинхронные события" "RabbitMQ (кандидат)"
            ownerDb = container "Central Owner DB" "Центральные данные Владельца" "PostgreSQL logical DB" {
                tags "Database"
            }
            ownerBusinessDb = container "Owner Business DB" "CT-014/015, Block 51 commercial data, Owner-local Contractor Directory и Entitlement; отдельная логическая БД" "PostgreSQL logical DB" {
                tags "Database"
            }
            iamDb = container "IAM DB" "Технические данные аутентификации и сессий; не источник Person/Account/Employment" "PostgreSQL logical DB" {
                tags "Database"
            }
            tenantA = container "Tenant A DB" "Данные тенанта A" "PostgreSQL logical DB" {
                tags "Database"
            }
            tenantN = container "Tenant N DB" "Данные тенанта N; шаблон масштабирования" "PostgreSQL logical DB" {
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
        management -> ownerBusiness "CORE-10: метрики использования"
        ownerBusiness -> management "CORE-09: подписки и коммерческие условия"
        iam -> iamDb "Данные IAM"
        business -> tenantA "Данные Tenant A"
        business -> tenantN "Данные Tenant N"
        business -> documents "Документы Tenant scope"
        management -> broker "События (Outbox)"
        business -> broker "События (Outbox)"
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
            include owner edge spa gateway bff iam management ownerDb iamDb broker workers audit notifications observability registry channels edo
            autolayout tb 450 500
        }
        container platform "L2-Owner-Business" "Хозяйственный контур Владельца" {
            include owner client edge spa gateway bff iam management ownerBusiness ownerBusinessDb ownerDb iamDb documents
            autolayout tb 450 500
        }
        container platform "L2-Tenant-Business" "Хозяйственные контуры Пользователей" {
            include user client guest edge spa gateway bff iam business tenantA tenantN documents management iamDb ownerDb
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
