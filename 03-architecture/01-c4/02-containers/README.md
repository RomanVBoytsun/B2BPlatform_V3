# C4 L2 — Container

**Статус:** Accepted — логическая базовая модель P1. VT-34-R4 (визуальная повторная проверка текущей редакции) остаётся Not Run; физическая декомпозиция и production topology не утверждаются.

## Диаграмма

Представление SVG/PNG публикуется после успешной генерации и визуальной проверки. [Порядок генерации](../README.md#генерация-и-проверка-c4).

## Сфокусированные представления

Помимо полного L2, в Structurizr DSL сформированы три представления:
- L2-Platform-Management — центральное управление платформой;
- L2-Owner-Business — хозяйственный контур Владельца;
- L2-Tenant-Business — хозяйственные контуры Пользователей.

Все четыре L2-представления и L1 проходили Structurizr validation/export и рендеринг для предыдущих редакций, включая workflow #17 для DSL SHA `f00f543587f5fde595ed24601a424068883b2eb9`. После этапа 3 канонический DSL обновлён в commit `ddd9181072c7645a78ec8a4eaf642b287f974f46` для уточнения DP-02/06/07 и P1/P2 scope. Проверка новой редакции ожидает GitHub Actions; VT-34-R4 остаётся Not Run. [Артефакт SVG/PNG](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47629858867/artifacts/15979098777). VT-34-R1 — Passed для предыдущей редакции; после уточнения IAM/Platform Management C4 workflow #14 и VT-34-R2 — Passed для DSL commit `b28d383ed3efb18f6dd3886cc63abb5082e24af0`; после включения CORE-02 Organization Registry C4 workflow #15 и VT-34-R3 — Passed для DSL commit `f505096e91517928e54738cfa553b04ffd8ecfdd` ([протокол](../../02-domain-model/01-ddd-foundations/39-vt-34-r3-c4-visual-consistency-result.md)). Логическая базовая модель C4 L2 принята для Prototype P1; VT-34-R4 (визуальная повторная проверка текущей редакции) остаётся Not Run.

## Компонентная детализация приложений\n\nСостав внутренних модулей и их распределение по трём прикладным контейнерам зафиксированы в [Architecture of Applications and Services P1](../../42-application-and-service-architecture-p1.md). Этот документ детализирует C4 L2 без добавления отдельных контейнеров для каждого BC/агрегата. L3 Component views могут быть сформированы отдельно; физическая декомпозиция не утверждается.\n\n## Описание контейнеров-кандидатов

| Контейнер | Ответственность |
|---|---|
| Edge | HTTPS и внешняя точка входа |
| Web SPA | Пользовательские интерфейсы |
| Gateway | Проверка токена на инфраструктурном уровне и маршрутизация |
| BFF | Агрегация разрешённых представлений |
| IAM | Внешний провайдер аутентификации (Keycloak); технические credentials и сессии. Не владеет Person, Account и Employment |
| Platform Management API | CORE-02 Organization Registry (organization_id/IdentityMatch), CORE-04 (Person/Account), CORE-03 (Employment), присоединение, жизненный цикл тенантов и центральные полномочия |
| Owner Business API | DP-08 Owner-local Contractor Directory; DP-09 CT-014 (ограниченная запись P1), CT-015 (P2); DP-10–13 как будущие модули полного исполнения CT-014; Block 51 (P2) |
| Tenant Business API | DP-08 Tenant-local Contractor Directory; DP-09 CT-002 (ограниченный сценарий P1), CT-003–013 (последующие этапы); остальные хозяйственные модули соответствующего Пользователя |
| Workflow Workers | Фоновые процессы, Saga, миграции, повторы и отзыв |
| Event Broker | Асинхронные события |
| Central Owner DB / Owner Business DB / IAM DB / Tenant DB | Раздельное логическое хранение |
| Document Storage | Документы с изоляцией owner-business и tenant scope |
| Audit Storage | Авторитетное неизменяемое хранение аудита и отдельная поисковая копия |
| Observability | Метрики, журналы и трассировка |
| Notification Adapter | Отправка уведомлений и получение подтверждений |

## Архитектурные ограничения

- Gateway и BFF не читают прикладные БД напрямую.
- Доменные сервисы выполняют окончательную проверку полномочий и области доступа.
- Owner Business DB отделена от Central Owner DB и Tenant DB. Contractor Directory использует Owner Business DB и каждую Tenant DB локально; общий центральный справочник контрагентов не создаётся.
- Межконтекстное взаимодействие выполняется через API и события.
- Общий физический экземпляр PostgreSQL в прототипе остаётся общим отказовым доменом.
- Три прикладные границы Platform Management API, Owner Business API и Tenant Business API приняты как логическая база P1 по ARCH-02. Внутренние DP/BC остаются модулями-кандидатами; наличие паспорта не создаёт отдельный микросервис.
- P1 scope: CT-001 в Control Plane; ограниченный CT-002 в Tenant Business; ограниченная договорная запись CT-014 в Owner Business. CT-003–013, CT-015, полный DP-10–13 для CT-014 и Block 51 не входят в P1.
- Физические процессы/контейнеры, production topology, независимые отказовые домены и выбор продуктов не утверждаются C4 L2.

[Единая модель DSL](../workspace.dsl) · [Архитектурное размещение Owner Business](../owner-business-delta.md) · [К C4](../README.md)
