# Протокол VT-33 — Structurizr DSL validation и экспорт C4

**Статус: Passed**

## 1. Идентификация

| Поле | Значение |
|---|---|
| VT | VT-33 |
| BT | BT-09 — сервисные границы |
| Проверяемый критерий | DSL проходит Structurizr validation; в модели присутствуют Owner Business API и Owner Business DB |
| Дата/время | 2026-12-05 22:27 UTC |
| Git commit | 0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00 |
| Исходный workspace DSL | 03-architecture/01-c4/workspace.dsl |
| Среда | GitHub Actions, Ubuntu 26.04 |
| Исполнитель | GitHub Actions workflow C4 validation and export, run #11 |

## 2. Версии

- Structurizr: Docker image `structurizr/structurizr:2026.10.26`
- PlantUML: Docker image `plantuml/plantuml:1.2026.10`
- Graphviz: 14.1.2
- Java: OpenJDK 21 (runner runtime)

## 3. Выполнение

Команды:
- `structurizr validate -workspace 03-architecture/01-c4/workspace.dsl`
- `structurizr export -workspace 03-architecture/01-c4/workspace.dsl -format plantuml -output c4-output`
- PlantUML export to SVG and PNG for L1, L2 and their keys.

**Фактический результат:** обе команды Structurizr завершились с exit code 0; сформированы L1/L2 PlantUML; PlantUML успешно создал SVG и PNG для обоих представлений и ключей. Проверка количества SVG/PNG в workflow пройдена.

В workspace.dsl проверено наличие:
- Owner Business API;
- Owner Business DB;
- отдельного логического размещения Owner Business DB относительно Central Owner DB, IAM DB и Tenant DB.

## 4. Доказательства

| Артефакт | Идентификатор |
|---|---|
| GitHub Actions run | 47576952535 (C4 validation run #11) |
| Artifact ID | 15955494841 |
| Artifact SHA-256 | b2acb74cd672bf1b5df12d23d084942f22c9bb8e37e0ba4c047b6db9f1922337 |
| PlantUML image | plantuml/plantuml:1.2026.10 |
| Source commit in artifact | 0c0b88accf58b1dc9c2f44d3160a3ceb4f3ede00 |

[Артефакт C4 export](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47576952535/artifacts/15955494841) содержит Structurizr-L1/L2 .puml, .svg и .png, а также ключи представлений и source-commit.txt. Добавлены три сфокусированных L2 view: Platform Management, Owner Business и Tenant Business.

## 5. Ограничения результата

VT-33 подтверждает синтаксическую/модельную проверку Structurizr DSL, наличие требуемых Owner Business элементов и успешный экспорт. Он **не** подтверждает:
- корректность всех бизнес-маршрутов и авторизации в работающей системе;
- физическую независимость БД и отказовые домены;
- отсутствие прямого межконтурного доступа в исполняемой инфраструктуре;
- нагрузку, RPO/RTO, восстановление;
- полную визуальную согласованность C4 с ручными Markdown/PNG материалами.

Визуальный осмотр экспортов выполнен отдельно: L1 читаем; L2 экспортируется, но остаётся плотным из-за количества взаимодействий. Полная сверка всех визуальных и документальных представлений относится к VT-34 и не считается закрытой этим протоколом.

## 6. Повторная проверка актуальной редакции

После обновления имени системы на B2BPlatform_V3 выполнен C4 workflow #13 для source commit `201275ffbd1580ce46c6a596e64ed970d266aed4`.

- Structurizr validation — Success.
- Рендеринг L1, полного L2 и трёх сфокусированных L2 views в SVG/PNG — Success.
- [Артефакт workflow #13](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47629858867/artifacts/15979098777), artifact ID `15979098777`, SHA-256 `3c228a7966ab20401fe6bb694eb6e78adedda5ce7dc821a3bd3702082f926805`.

Повторный прогон подтверждает VT-33 для актуального DSL. Он не заменяет визуальную проверку VT-34-R1.

## 7. Итог

**VT-33 = Passed.** BT-09 остаётся Open до выполнения VT-34–38. Все остальные VT-01–32 и VT-34–61 остаются Not Run, если для них не оформлен отдельный протокол.
