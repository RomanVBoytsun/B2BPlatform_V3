# Протокол VT-34-R5 — визуальная проверка C4 после выбора Temporal для P1

**Статус: Passed для source commit `c38d67c9a5da935181f40d8a24b4be86c52982d3`; формальное согласование владельцем проекта остаётся отдельным действием.**

## 1. Идентификация

| Поле | Значение |
|---|---|
| Проверка | VT-34-R5 |
| Объект | C4 L1, полный C4 L2 и три сфокусированных L2 views |
| Дата | 2026-12-06 |
| Ветка | main |
| Source commit | `c38d67c9a5da935181f40d8a24b4be86c52982d3` |
| C4 workflow | [Run #26](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47678709884) — Success |
| Artifact | [c4-diagrams, ID 16000365389](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47678709884/artifacts/16000365389) |
| Artifact SHA-256 | `88e5e4df2e11f0b6d8b0bc5780a7bc62daa6251e2ad9e7c9246501e83c36e67b` |
| source-commit.txt | Совпадает с source commit выше |

## 2. Объём проверки

Проверены фактические PNG-экспорты из артефакта workflow #26:

- L1 — System Context, 1867×1054;
- полный L2 — Container View, 4096×3357;
- L2-Platform-Management, 3365×3302;
- L2-Owner-Business, 3334×3117;
- L2-Tenant-Business, 4096×3229.

## 3. Результаты визуального осмотра

### C4 L1

Системный контекст, четыре пользовательские роли и внешние системы читаемы. Добавление Temporal на L2 не изменяет системный контекст. Критического наложения/обрезания не обнаружено. Результат: **Passed**.

### Полный C4 L2

- Три прикладных API, Edge/Gateway/BFF, IAM, Event Broker, Workflow Workers, Temporal Server, Temporal Persistence DB, хозяйственные БД, Document Storage и Audit Storage различимы.
- Полный L2 остаётся плотной обзорной схемой; часть связей пересекается, но критические контейнеры и границы хранения не скрыты.
- Результат: **Passed с замечанием о высокой плотности обзорного представления**.

### Сфокусированные L2

- **Platform Management:** Keycloak 26.8.2 показан как выбранный human IAM baseline; Temporal Server и его техническая persistence DB видны как общая инфраструктура, при этом не изображено владение бизнес-агрегатами платформенным API.
- **Owner Business:** Owner Business API запускает/сигнализирует Owner workflows; Workflow Workers взаимодействуют с Temporal Server; Temporal Persistence DB связана только с Temporal Server. Бизнес-данные остаются в Owner Business DB.
- **Tenant Business:** Tenant Business API запускает/сигнализирует Tenant workflows; Temporal Server и Temporal Persistence DB показаны отдельно от Tenant A/N DB. Tenant DB не смешиваются с технической БД workflow runtime.
- Во всех views различимы отдельные границы IAM DB, Central Owner DB, Owner Business DB, Tenant DB и Temporal Persistence DB.
- Ключевые узлы и направления связей читаемы; критического наложения, меняющего смысл взаимодействия, не выявлено.
- Результат по каждому представлению: **Passed**.

## 4. Архитектурные ограничения, подтверждённые схемами

1. Temporal Server — инфраструктурный runtime, не владелец Contract, Grant, Tenant, Document, UserTask или Approval.
2. Temporal Persistence DB — отдельная техническая БД; доступ к ней имеет только Temporal Server.
3. ProcessDefinition/ProcessInstance бизнес-карточки остаются в Owner/Tenant DB; техническая execution history хранится в Temporal Persistence DB.
4. RabbitMQ остаётся транспортом доменных событий; Temporal — runtime длительных процессов. Функции не дублируются.
5. Workload Workers вызывают API владельцев; прямой SQL в бизнес-БД другого контура не вводится.

## 5. Замечания и ограничения

- Полный L2 — плотное обзорное представление; для детального анализа используются сфокусированные views.
- Проверка подтверждает визуальное соответствие экспорта указанному DSL, но не проверяет runtime Temporal, фактическую изоляцию workflow, production topology или backup/restore.
- PoC-BPM-01 остаётся Not Run; выбор Temporal для P1 gated PoC.
- Temporal Persistence DB и бизнес-БД используют отдельные identities и migration paths; реальная конфигурация подтверждается на этапе 12/PoC.
- Формальное согласование C4 владельцем проекта и VT-35–38 остаются отдельными действиями/проверками.

## 6. Итог

**VT-34-R5 = Passed** для source commit `c38d67c9a5da935181f40d8a24b4be86c52982d3`. C4 workflow #26 подтвердил Structurizr validation/export и генерацию SVG/PNG; L1, полного L2 и трёх сфокусированных L2 views визуально проверены. Архитектурные границы Temporal Server и Temporal Persistence DB отражены без смешения с бизнес-данными. BT-09 остаётся Open до VT-35–38 и остальных относящихся технических доказательств.
