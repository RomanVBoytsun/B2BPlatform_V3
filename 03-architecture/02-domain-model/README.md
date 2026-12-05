# Доменная модель

Доменная модель определяет бизнес-области, границы ответственности, владение фактами, инварианты и взаимодействия. Функциональный состав и приоритеты являются частью раздела [02 «Функциональные требования»](../../02-functional-requirements/functional-model/README.md).

## Strategic DDD

- [Стратегическая доменная модель](strategic-ddd.md) — каноническое сводное описание контуров, доменов и их ответственности.
- [Рабочая Context Map](01-context-map-draft.md) — логические области и кандидаты Bounded Context.
- [Логическая декомпозиция CT-001–015](18-ddd-context-decomposition.md).
- [Паспорта доменных областей DP-01–27](19-ddd-domain-passports.md).
- [Владение данными и источники истины](17-data-ownership-source-of-truth.md).
- [Направленные межконтекстные контракты](20-ddd-directed-contracts.md).
- [Оценка доменных границ](21-ddd-boundary-assessment.md).

Только Identity & Employment и Authority & Access определены как отдельные Bounded Context. Остальные области остаются кандидатами до завершения проверки.

## Договорная и организационная модель

- [Типы договоров CT-001–015](02-contract-types.md).
- [Организационная модель](03-organizational-model.md).
- [Терминология договорной модели](04-contract-terminology.md).
- [CT-001 — договор присоединения](05-joining-contract.md).
- [Способы подписания](06-contract-signing.md).
- [CT-014 — ИТ-аутсорсинг](07-it-outsourcing-contract.md).
- [CT-015 — сопровождение продуктов 1С](08-onec-support-contract.md).
- [Общая модель Owner Business](09-owner-business-common-model.md).
- [Группы хозяйственных договоров](10-transport-contract-group.md), [ремонт и обслуживание](11-wagon-maintenance-contract-group.md), [управление вагонным парком](12-wagon-fleet-contract-group.md), [отстой и выбытие](13-wagon-storage-disposal-contract-group.md).
- [Унифицированная модель договоров](14-unified-contract-model.md), [применимость](15-unified-model-applicability.md), [матрица доменов](16-cross-contract-domain-matrix.md).

## Tactical DDD и детализация

- [Стандарт DDD](00-ddd-design-standard.md) и [шаблон паспорта](context-template.md).
- [Команды, события и кандидаты межконтекстных контрактов](20-ddd-directed-contracts.md).
- [Решения по архитектурным блокерам](22-ddd-blocker-resolution.md).
- [Реестр проверок BT/VT](24-ddd-verification-register.md); [документальная сверка](23-ddd-blocker-verification.md).

## Трассируемость требований и сценариев

- [Сквозная трассировка CT-001–015](25-cross-contract-traceability.md).
- [Трассировка CT-001](joining-contract-traceability/README.md) и [CT-014](contexts/it-outsourcing/traceability.md).
- [Реестр и паспорта сценариев использования](28-requirement-uc-audit.md), [29](29-uc-registry-review.md), [30](30-uc-passports-original.md), [31](31-uc-passports-it-outsourcing.md), [32](32-uc-passports-specialized.md).

## Комплексная проверка и доказательства

- [Комплексная проверка доменной модели](35-comprehensive-review.md).
- [Критерии приёмки RV](36-rv-acceptance-criteria.md).
- [План доказательств EV](37-ev-evidence-plan.md).
- [Реестр выявленных несоответствий FND](38-fnd-register.md).
- [Первичные результаты EV](39-ev-initial-results.md).

Функциональная трассировка и её канонический источник находятся в [разделе 02](../../02-functional-requirements/functional-model/56-functional-domain-traceability.md).

## Связанные архитектурные области

- [Бизнес-процессы](../03-business-processes/README.md).
- [Модели состояний](../04-state-models/README.md).
- [Взаимодействия](../05-interactions/README.md).
- [Модель данных](../06-data-model/README.md).
- [Модель безопасности](../07-security-model/README.md).
- [Архитектурные решения](../08-adr/README.md).

[К архитектуре](../README.md)
