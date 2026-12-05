# Сверка логических доменных границ с C4 L2

**Статус:** Logical Mapping Review Complete (сверка логического размещения завершена). C4 L2 остаётся Draft; Structurizr DSL validation и экспорт подтверждены; полная визуальная сверка, физическая архитектура и VT-34–38 остаются открытыми.

Источники: [DP/BC/RC audit](33-domain-boundary-contract-audit.md), [оценка BC](21-ddd-boundary-assessment.md), [C4 L2](../../01-c4/02-containers/README.md), [workspace.dsl](../../01-c4/workspace.dsl), [Owner Business delta](../../01-c4/owner-business-delta.md), [ARCH-02](../../service-granularity.md).

## 1. Сопоставление доменных групп с контейнерами C4

| Доменная группа | Логическое размещение C4 L2 | Проверка |
|---|---|---|
| BC-01 Identity & Employment / DP-01 | IAM + Platform Management API | Идентичность/аутентификация отделены от хозяйственных полномочий |
| BC-02 Authority & Access / DP-02 | Platform Management API | Центральная проверка полномочий; Grant и Entitlement не превращаются в хозяйственные данные |
| BC-03 Organization Registry / DP-03 | Platform Management API | Центральная идентичность организации; локальные карточки остаются в OB/TB |
| BC-04 Joining Contracts / DP-04 | Platform Management API | Юридическое присоединение отдельно от provision |
| BC-05 Tenant Lifecycle / DP-05 | Platform Management API + Workflow Workers | Жизненный цикл/провижининг отделён от юридического договора |
| BC-06 Contract/Cross-Tenant Access / DP-06/07 | Platform Management API | Grant и гостевые решения — центральная capability; не прямой доступ к Tenant DB |
| BC-07 Contractor Directory / DP-08 | Owner Business API и Tenant Business API, локальные экземпляры | Глобальный Organization Registry не становится локальной карточкой контрагента |
| BC-08 Contract Management / DP-09 | Owner Business API и Tenant Business API | Раздельные OB/TB модели и логические хранилища |
| BC-09 Service Fulfilment / DP-10 | Owner Business API и Tenant Business API | Общая модель обязательств/работ в каждом контуре; предметные факты остаются профильными |
| BC-10 SLA / DP-11 | Модуль внутри Owner/Tenant Business API | Отдельный контейнер не обоснован; SLA активируется только по договорному основанию |
| BC-11 Service Acceptance / DP-12 | Модуль внутри Owner/Tenant Business API | Решение приёмки отдельно от технического результата |
| BC-12 Financial Settlement / DP-13 | Модуль внутри Owner/Tenant Business API | Расчёты и документы отдельно от приёмки/платежа/титула |
| BC-13–20 / DP-14–21 | Модули Tenant Business API | Wagon Identity, Asset Rights, Availability, Transport, Maintenance, Fleet, Yard и Scrap/Disposal не требуют по одному контейнеру в Prototype |
| BC-21 1C Support / DP-22 | Модуль Owner Business API | Соответствует CT-015; не отдельный tenant и пока не отдельный BC |
| BC-22 Signing / Document Access / DP-23 + CC-06 | Функциональные возможности Owner/Tenant APIs + Document Storage; внешний ЭДО — future | Подписание и выдача документа различны; Document Storage не выдаёт право доступа сам |
| BC-23 Approval/Critical Operations / DP-24/25 | Сквозные модули бизнес-API и Platform Management по владельцу операции | Не создавать универсальный сервис, присваивающий себе бизнес-инвариант |
| BC-24 Independent Audit / DP-26 | Audit Storage + запись через разрешённые API/Workers/Event Broker | Логическая независимость хранения указана; физическая и отказовая независимость не доказаны |
| BC-25 External Integration/Observability / DP-27 | Notification Adapter, внешние интеграции/ACL, Observability | Адаптация внешнего факта и телеметрия должны оставаться разными способностями |

## 2. Проверка основных C4 взаимодействий

1. **Edge → Gateway → API:** внешняя маршрутизация идёт через Gateway; Gateway/BFF не читают прикладные БД напрямую. Доменные API выполняют окончательную проверку полномочий и scope.
2. **BFF:** формирует только разрешённые представления через Platform Management, Owner Business и Tenant Business API; не является владельцем доменной модели.
3. **Platform Management ↔ Owner Business:** два направления имеют разный смысл: CORE-10 передаёт агрегированные метрики использования; Owner Business передаёт коммерческие условия/подписки для проверки CORE-09. Это не единый общий объект и не распределённая транзакция.
4. **Owner Business ↔ Tenant Business:** прямой межконтурный доступ к БД отсутствует; публикации документов/данных выполняются через разрешённые API/события и Grant.
5. **Document Storage:** один логический контейнер может обслуживать несколько scope только при строгом owner-business/tenant разделении, проверке перед выдачей и отсутствии прямых публичных ссылок без авторизации.
6. **Event Broker / Workflow Workers:** асинхронная доставка и фоновые процессы; бизнес-факт фиксируется владельцем до публикации, повторы идемпотентны, неизвестный внешний эффект ведёт к сверке.
7. **Audit Storage:** отдельное авторитетное хранение доказательств; поисковая копия и Observability не становятся источниками аудита.
8. **Notification Adapter:** транспорт уведомлений и подтверждений не становится источником юридического факта или бизнес-состояния.

## 3. Выявленные архитектурные оговорки

| Оговорка | Решение |
|---|---|
| C4 L2 не показывает каждый DP как отдельный контейнер | Сохранить container-level модель; домены DP-14–21 детализировать на component/module view только после проверки границ и ARCH-02 |
| DP-22 не отдельный BC | Оставить модулем Owner Business API; RC-29/33 — внутренние модульные контракты |
| DP-23/24/25 не отдельные BC | Оставить сквозными функциями; не добавлять контейнеры только по наличию паспорта |
| DP-27 совмещает в паспорте адаптацию и Observability | В реализации и схемах ответственности разделить ACL/адаптер внешних фактов и телеметрию |
| Document Storage общий на схеме | Подтвердить namespace, encryption/access scope, проверку публикации и отзыв до первого байта; физическое разделение не предполагать |
| Audit Storage логически отдельный | Подтвердить права записи/чтения, WORM/immutability, восстановление и отдельный отказовый домен |
| Owner Business DB отдельная логически | В Prototype допускается общий физический PostgreSQL только как явно признанный общий отказовый домен |
| Внешний реестр вагонов/титула/вместимости не подтверждён | Не вводить автоматический внешний master; интеграции остаются ручными/заглушечными до юридического и технического основания |

## 4. Что подтверждено и что остаётся открытым

**Подтверждено документально:**
- состав контейнеров-кандидатов C4 L2 и основные маршруты соответствуют выбранной гипотезе A;
- Owner Business API/DB представлены в DSL и Owner Business delta;
- логические контуры Owner Business, Tenant Business и Platform Management различаются;
- доменные области DP-14–21 размещаются как модули Tenant Business API без необоснованного увеличения числа контейнеров;
- сквозные способности не требуют отдельного сервиса автоматически.

**Не подтверждено:**
- полная сверка всех L1/L2/MD представлений и визуальная оценка читаемости; VT-33 выполнен отдельно;
- фактическая маршрутизация, серверная авторизация и отсутствие прямого доступа к чужой БД;
- Outbox/Inbox, аудит и отказ/восстановление;
- физическая независимость БД, RPO/RTO, нагрузка и отказовые домены;
- реальные внешние источники и юридическая применимость обмена.

CI Architecture audit run #374 завершился успешно. Отдельный C4 workflow run #11 успешно выполнил Structurizr 2026.10.26 validation/export и PlantUML image 1.2026.10 rendering L1, полного L2 и трёх сфокусированных L2 views в SVG/PNG. VT-33 и VT-34 — Passed ([VT-33](35-vt-33-c4-dsl-validation-result.md), [VT-34](36-vt-34-c4-visual-consistency-result.md)). Визуальный осмотр: L1 читаем; полный L2 плотный, но сфокусированные Platform Management, Owner Business и Tenant Business views читаемы. Публикация экспортов в каталоги уровней и согласование C4 владельцем остаются открытыми.

## 5. Решение

**Результат:** логическое сопоставление DP/BC с текущим C4 L2 непротиворечиво при перечисленных оговорках. Новые контейнеры не добавлять; базовую гипотезу A сохранить. C4 L2 остаётся Draft, BT-09 — Open; VT-33/34 — Passed, VT-35–38 — Not Run. Следующий архитектурный шаг — формальная проверка DSL/экспортов и тестирование маршрутизации/изоляции после прохождения Execution Gate.
