# C4 L2 — Container

**Статус:** Draft (Черновик).

## Диаграмма

Представление SVG/PNG публикуется после успешной генерации и визуальной проверки. [Порядок генерации](../README.md#генерация-и-проверка-c4).

## Сфокусированные представления

Помимо полного L2, в Structurizr DSL сформированы три представления:
- L2-Platform-Management — центральное управление платформой;
- L2-Owner-Business — хозяйственный контур Владельца;
- L2-Tenant-Business — хозяйственные контуры Пользователей.

Все четыре L2-представления и L1 прошли Structurizr validation/export и рендеринг в C4 workflow #13–15 для соответствующих редакций DSL. После уточнения DP-09 описаний Owner/Tenant API DSL обновлён в commit `d84a94f881f061c86285b2a947ae9de7aafe88a8`; повторный validation/export и VT-34-R4 ещё не выполнены. [Артефакт SVG/PNG](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47629858867/artifacts/15979098777). VT-34-R1 — Passed для предыдущей редакции; после уточнения IAM/Platform Management C4 workflow #14 и VT-34-R2 — Passed для DSL commit `b28d383ed3efb18f6dd3886cc63abb5082e24af0`; после включения CORE-02 Organization Registry C4 workflow #15 и VT-34-R3 — Passed для DSL commit `f505096e91517928e54738cfa553b04ffd8ecfdd` ([протокол](../../02-domain-model/01-ddd-foundations/39-vt-34-r3-c4-visual-consistency-result.md)). Формальное согласование C4 L2 владельцем остаётся открытым.

## Описание контейнеров-кандидатов

| Контейнер | Ответственность |
|---|---|
| Edge | HTTPS и внешняя точка входа |
| Web SPA | Пользовательские интерфейсы |
| Gateway | Проверка токена на инфраструктурном уровне и маршрутизация |
| BFF | Агрегация разрешённых представлений |
| IAM | Внешний провайдер аутентификации (Keycloak); технические credentials и сессии. Не владеет Person, Account и Employment |
| Platform Management API | CORE-02 Organization Registry (organization_id/IdentityMatch), CORE-04 (Person/Account), CORE-03 (Employment), присоединение, жизненный цикл тенантов и центральные полномочия |
| Owner Business API | Contract Management / DP-09 для CT-014/015, Contractor Directory / DP-08 и коммерческое управление платформой (Block 51) |
| Tenant Business API | Contract Management / DP-09 для CT-002–013, Contractor Directory / DP-08 и хозяйственные операции соответствующего Пользователя |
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
- Контейнеры являются кандидатами до завершения DDD, проверки сервисных границ, валидации DSL и согласования C4 L2.

[Единая модель DSL](../workspace.dsl) · [Архитектурное размещение Owner Business](../owner-business-delta.md) · [К C4](../README.md)
