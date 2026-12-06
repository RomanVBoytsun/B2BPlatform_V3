# Протокол VT-34 — визуальная и документальная согласованность C4 L1/L2

**Статус: Passed для source commit `0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00`; актуальная редакция требует VT-34-R1.**

## 1. Идентификация

| Поле | Значение |
|---|---|
| VT | VT-34 |
| BT | BT-09 — сервисные границы |
| Проверяемый критерий | L1/L2, Markdown-описания и экспорт SVG/PNG согласованы; диаграммы читаемы на обзорном и сфокусированном уровнях |
| Дата/время | 2026-12-05 22:27 UTC |
| Git commit | 0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00 |
| Среда | GitHub Actions, Ubuntu 26.04 |
| Исполнитель | C4 validation and export workflow, run #11 |

## 2. Версии

- Structurizr: structurizr/structurizr:2026.10.26
- PlantUML: plantuml/plantuml:1.2026.10

## 3. Выполнение и фактический результат

**L1 — System Context**
- На диаграмме представлены четыре участника: сотрудник Владельца, сотрудник Пользователя, сотрудник Клиента и Гость.
- Внешние системы: юридические реестры, каналы уведомлений и внешний ЭДО.
- Состав и назначение совпадают с README уровня 01-system-context.
- Визуально подписи и связи читаемы.

**L2 — Container**
- Полный обзор содержит контейнеры из README уровня 02-containers: Edge, Web SPA, Gateway, BFF, IAM, Platform Management API, Owner Business API, Tenant Business API, Workflow Workers, Event Broker, логические БД, Document Storage, Audit Storage, Observability и Notification Adapter.
- Добавлены сфокусированные представления:
  - L2-Platform-Management — центральное управление;
  - L2-Owner-Business — хозяйственный контур Владельца;
  - L2-Tenant-Business — хозяйственные контуры Пользователей.
- Состав контейнеров и основные связи совпадают с каноническим workspace.dsl и текстовым описанием L2.
- Полный L2 остаётся насыщенным связями, но не скрывает элементы; сфокусированные представления обеспечивают читаемую детализацию.

**Генерация**
- Structurizr validation/export прошли.
- PlantUML сформировал SVG и PNG для L1, полного L2, трёх сфокусированных L2 и ключей.
- Workflow проверил наличие выходных SVG/PNG и сохранил единый артефакт с source commit.

## 4. Доказательства

| Артефакт | Идентификатор |
|---|---|
| GitHub Actions run | 47576952535 (C4 validation run #11) |
| Artifact ID | 15955494841 |
| Artifact SHA-256 | b2acb74cd672bf1b5df12d23d084942f22c9bb8e37e0ba4c047b6db9f1922337 |
| Source commit | 0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00 |

[Артефакт C4 views](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47576952535/artifacts/15955494841) содержит исходные PlantUML, SVG/PNG и source-commit.txt.

## 5. Ограничения

VT-34 подтверждает документальную и визуальную согласованность текущих представлений, но не означает:
- согласование C4 L1/L2 владельцем проекта;
- подтверждение физических БД и независимых отказовых доменов;
- фактическую проверку маршрутизации, авторизации и tenant isolation;
- подтверждение нагрузки, RPO/RTO, резервирования и восстановления.

Эти вопросы остаются в VT-35–38 и отдельных архитектурных решениях.

## 6. Итог

**VT-34 = Passed для source commit `0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00`.** Это исторический результат визуальной и документальной сверки указанной редакции. После него C4 DSL был изменён (включая Tenant Placement Registry / Tenant DB Resolver и имя системы B2BPlatform_V3). Workflow #13 подтвердил validation/export для commit `201275ffbd1580ce46c6a596e64ed970d266aed4`, но не заменил повторный визуальный осмотр. Поэтому VT-34-R1 для актуальной редакции требуется повторить. BT-09 остаётся Open до VT-35–38 и согласования C4.
