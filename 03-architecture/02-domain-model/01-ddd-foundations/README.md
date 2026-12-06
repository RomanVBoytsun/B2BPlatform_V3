# DDD foundations and domain boundaries

Методика DDD, стратегическая доменная модель, реестр областей, владение данными, направленные контракты и проверка границ. Документы пакета имеют разные роли и не заменяют друг друга.

## Архитектурная иерархия

| Артефакт | Назначение и статус |
|---|---|
| 00-ddd-design-standard.md | Нормативная методика проработки; не содержит предметных правил конкретного контекста |
| 01-context-map-draft.md | Принятая стратегическая Context Map BC-01–20; не карта физических сервисов |
| 17-data-ownership-source-of-truth.md | Общие правила авторитетного владения фактами и источников истины |
| 18-ddd-context-decomposition.md | Логическая декомпозиция по типам договоров и специализациям |
| 19-ddd-domain-passports.md | Реестр DP-01–27; для CT-001 и CT-014 — навигационные записи на профильные паспорта |
| 20-ddd-directed-contracts.md | Общий каталог направленных межконтекстных контрактов и правила их проектирования |
| 21-ddd-boundary-assessment.md | Историческая оценка границ; актуальное решение BC-01–20 закреплено в Strategic DDD и Context Map |
| 22-ddd-blocker-resolution.md | Согласованные концептуальные правила разрешения BT-01–09 |
| 23-ddd-blocker-verification.md | Документальная сверка правил и источников; не техническое испытание |
| 24-ddd-verification-register.md | Реестр VT-01–61 и требования к техническим доказательствам |
| 25–32 | Аудит профильных артефактов и SLA, покрытие инвариантов, сценарии VT, тестовые данные, шаблон доказательств и Gate допуска |
| 33–36 | Аудит доменных границ и C4, протоколы VT-33/34 |
| 37–41 | Протоколы визуальной проверки C4 VT-34-R1–R5; VT-34-R5 подтверждает редакцию P1 с Temporal Server/Temporal Persistence DB |
| [40-strategic-ddd-p1-baseline.md](40-strategic-ddd-p1-baseline.md) | Итоговый baseline этапа 4: классификация функциональных областей, окончательная доменная карта P1 и границы включения |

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
- [25-profile-artifact-review.md](25-profile-artifact-review.md)
- [26-conditional-sla-profile-review.md](26-conditional-sla-profile-review.md)
- [27-invariant-concurrency-evidence-review.md](27-invariant-concurrency-evidence-review.md)
- [28-profiled-vt-test-specifications.md](28-profiled-vt-test-specifications.md)
- [29-core-vt-test-specifications.md](29-core-vt-test-specifications.md)
- [30-vt-evidence-record-template.md](30-vt-evidence-record-template.md)
- [31-vt-test-data-design.md](31-vt-test-data-design.md)
- [32-vt-execution-readiness-gate.md](32-vt-execution-readiness-gate.md)
- [33-domain-boundary-contract-audit.md](33-domain-boundary-contract-audit.md)
- [34-c4-logical-boundary-review.md](34-c4-logical-boundary-review.md)
- [35-vt-33-c4-dsl-validation-result.md](35-vt-33-c4-dsl-validation-result.md)
- [36-vt-34-c4-visual-consistency-result.md](36-vt-34-c4-visual-consistency-result.md)
- [40-strategic-ddd-p1-baseline.md](40-strategic-ddd-p1-baseline.md) — итог этапа 4, обязательная точка входа для этапа 5.
- [40-vt-34-r4-c4-visual-consistency-result.md](40-vt-34-r4-c4-visual-consistency-result.md) — VT-34-R4 Passed для редакции после этапа 10, source commit `2269119bd7a912a2b37050271af5fd4e37b21741`.
- [41-vt-34-r5-c4-visual-consistency-result.md](41-vt-34-r5-c4-visual-consistency-result.md) — VT-34-R5 Passed для редакции с Temporal Server и Temporal Persistence DB, source commit `c38d67c9a5da935181f40d8a24b4be86c52982d3`.
- [strategic-ddd.md](strategic-ddd.md)
- [context-template.md](context-template.md)
- [contract-development-standard.md](contract-development-standard.md)

[К доменной модели](../README.md)
