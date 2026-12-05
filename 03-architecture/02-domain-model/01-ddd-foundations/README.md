# DDD foundations and domain boundaries

Методика DDD, стратегическая доменная модель, реестр областей, владение данными, направленные контракты и проверка границ. Документы пакета имеют разные роли и не заменяют друг друга.

## Архитектурная иерархия

| Артефакт | Назначение и статус |
|---|---|
| 00-ddd-design-standard.md | Нормативная методика проработки; не содержит предметных правил конкретного контекста |
| 01-context-map-draft.md | Рабочая карта доменных областей и предполагаемых связей; не финальная карта физических сервисов |
| 17-data-ownership-source-of-truth.md | Общие правила авторитетного владения фактами и источников истины |
| 18-ddd-context-decomposition.md | Логическая декомпозиция по типам договоров и специализациям |
| 19-ddd-domain-passports.md | Реестр DP-01–27; для CT-001 и CT-014 — навигационные записи на профильные паспорта |
| 20-ddd-directed-contracts.md | Общий каталог направленных межконтекстных контрактов и правила их проектирования |
| 21-ddd-boundary-assessment.md | Классификация кандидатных границ и блокирующие вопросы |
| 22-ddd-blocker-resolution.md | Согласованные концептуальные правила разрешения BT-01–09 |
| 23-ddd-blocker-verification.md | Документальная сверка правил и источников; не техническое испытание |
| 24-ddd-verification-register.md | Реестр VT-01–61 и требования к техническим доказательствам |
| 25–32 | Аудит профильных артефактов и SLA, покрытие инвариантов, сценарии VT, тестовые данные, шаблон доказательств и Gate допуска |
| 33–38 | Аудит доменных границ и C4, протоколы VT-33/34, спецификация VT-35 и подробная спецификация VT-36 |

Профильные контекстные паспорта и договорные спецификации являются источниками содержания в своих областях. Реестры и сводные документы ссылаются на них и не должны копировать их нормативные правила или детальные модели.

## Состав

- [00-ddd-design-standard.md](00-ddd-design-standard.md)
- [01-context-map-draft.md](01-context-map-draft.md)
- [17-data-ownership-source-of-truth.md](17-data-ownership-source-of-truth.md)
- [18-ddd-context-decomposition.md](18-ddd-context-decomposition.md)
- [19-ddd-domain-passports.md](19-ddd-domain-passports.md)
- [20-ddd-directed-contracts.md](20-ddd-directed-contracts.md)
- [21-ddd-boundary-assessment.md](21-ddd-boundary-assessment.md)
- [22-ddd-blocker-resolution.md](22-ddd-blocker-resolution.md)
- [23-ddd-blocker-verification.md](23-ddd-blocker-verification.md)
- [24-ddd-verification-register.md](24-ddd-verification-register.md)
- [25-profile-artifact-review.md](25-profile-artifact-review.md) — аудит 15 профильных DDD-артефактов CT-002–013.
- [26-conditional-sla-profile-review.md](26-conditional-sla-profile-review.md) — проверка шести условных SLA-профилей CT-002–013.
- [27-invariant-concurrency-evidence-review.md](27-invariant-concurrency-evidence-review.md) — аудит покрытия инвариантов и конкурентных операций.
- [28-profiled-vt-test-specifications.md](28-profiled-vt-test-specifications.md) — проект исполнимых сценариев VT-39–61 и минимальных тестовых данных.
- [29-core-vt-test-specifications.md](29-core-vt-test-specifications.md) — проект исполнимых сценариев VT-01–38.
- [30-vt-evidence-record-template.md](30-vt-evidence-record-template.md) — шаблон регистрации фактических результатов и доказательств VT.
- [31-vt-test-data-design.md](31-vt-test-data-design.md) — проект семи синтетических наборов тестовых данных D-01–D-07 для VT-01–61.
- [32-vt-execution-readiness-gate.md](32-vt-execution-readiness-gate.md) — условия допуска к фактическому исполнению VT-01–61.
- [33-domain-boundary-contract-audit.md](33-domain-boundary-contract-audit.md) — сверка 27 DP, 25 групп BC и 35 направленных контрактов RC.
- [34-c4-logical-boundary-review.md](34-c4-logical-boundary-review.md) — сопоставление DP/BC с контейнерами C4 L2 и проверка логических потоков.
- [35-vt-33-c4-dsl-validation-result.md](35-vt-33-c4-dsl-validation-result.md) — протокол Passed для VT-33.
- [36-vt-34-c4-visual-consistency-result.md](36-vt-34-c4-visual-consistency-result.md) — протокол Passed для VT-34.
- [37-vt-35-route-authorization-matrix.md](37-vt-35-route-authorization-matrix.md) — подробная матрица маршрутов и полномочий для VT-35.
- [38-vt-36-database-isolation-matrix.md](38-vt-36-database-isolation-matrix.md) — подробная спецификация изоляции БД, сетевых ограничений и запрета прямой записи в чужие контуры для VT-36.
- [39-vt-36-execution-readiness.md](39-vt-36-execution-readiness.md) — документальная оценка готовности стенда к VT-36; допуск Blocked, сама проверка Not Run.
- [strategic-ddd.md](strategic-ddd.md)
- [context-template.md](context-template.md)
- [contract-development-standard.md](contract-development-standard.md)

[К доменной модели](../README.md)
