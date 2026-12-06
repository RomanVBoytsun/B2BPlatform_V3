# Архитектурная модель C4

Единая модель в Structurizr DSL. Представления: L1 — System Context, L2 — Container, L3 — Component, L4 — Code (по необходимости на этапе реализации). Физическое развёртывание описывается в [05. Модель развёртывания](../../05-deployment/README.md).

Текущее состояние: L1–L2 — Accepted как логическая базовая модель Prototype P1. После сквозной консолидации DSL прошёл C4 workflow #22 и VT-34-R4 для source commit этапа 10. В рамках этапа 11 в C4 добавлены Temporal Server и Temporal Persistence DB; текущая редакция прошла C4 workflow #26 и VT-34-R5. Физическая топология и реализация не утверждаются. L3 — компонентные представления по необходимости после логической консолидации; L4 — на этапе реализации.

[Стандарт описания архитектуры](../00-architecture-description-standard.md) · [К разделу архитектуры](../README.md)

## Уровни C4

1. [L1 — System Context](01-system-context/README.md) — Accepted logical baseline P1.
2. [L2 — Container](02-containers/README.md) — Accepted logical baseline P1.
3. [L3 — Component](03-components/README.md) — предстоит разработать.
4. [L4 — Code](04-code/README.md) — по необходимости.

[Единая модель Structurizr DSL](workspace.dsl). Tenant Placement Registry включён в контейнер Platform Management API (Tenant Lifecycle); Tenant DB Resolver отражён в Tenant Business API. Подробная логическая модель: [реестр размещения тенантов](../06-data-model/05-tenant-placement-registry.md).

## Последовательность проектирования

1. Анализ исходных требований и ARCH-01–ARCH-09.
2. Проектирование C4 L1.
3. Генерация и визуальная проверка L1.
4. Согласование L1 владельцем проекта.
5. Проектирование DDD Context Map, проработка значимых контекстов и оценка сервисных границ по [регламенту DDD](../02-domain-model/01-ddd-foundations/00-ddd-design-standard.md).
6. Проектирование C4 L2.
7. Проверка согласованности L1 и L2, генерация и визуальная проверка L2.
8. Согласование L2 владельцем проекта после проверки критериев готовности DDD и обоснования группировки контекстов в контейнеры.

Возвраты и уточнения выполняются по ADID. Решения предыдущей версии платформы автоматически не наследуются.

## Генерация и проверка C4

[Локальный workflow — C4 validation and export](../../.github/workflows/c4.yml) выполняет валидацию DSL, экспорт представлений в PlantUML и преобразование в SVG и PNG. Результаты публикуются как артефакт запуска с привязкой к SHA коммита. Выберите успешный запуск для нужной редакции модели и скачайте артефакт c4-diagrams. Сгенерированные изображения не редактируются вручную. До успешного запуска и визуальной проверки публикация представлений не подтверждена.

Последний подтверждённый export текущей редакции — [C4 workflow #26](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47678709884), source commit `c38d67c9a5da935181f40d8a24b4be86c52982d3`; [артефакт #16000365389](https://github.com/RomanVBoytsun/B2BPlatform_V3/actions/runs/47678709884/artifacts/16000365389). Structurizr validation и генерация SVG/PNG для L1, полного L2 и трёх сфокусированных views завершились Success. [VT-34-R5](../02-domain-model/01-ddd-foundations/41-vt-34-r5-c4-visual-consistency-result.md) — Passed. Temporal Server и Temporal Persistence DB показаны как отдельные инфраструктурные границы; полный L2 плотный, сфокусированные views читаемы.

[Обзорные схемы](../diagrams/README.md) не являются нормативными C4-представлениями.

Редакция этапа 11 экспортирована и визуально проверена по VT-34-R5. Публикация отдельных SVG/PNG в каталогах уровней выполняется отдельно; файлы-заглушки не создаются.

## Сверка с доменной моделью

Логическое сопоставление доменных областей с контейнерами C4 L2 зафиксировано в [аудите DP/BC/RC](../02-domain-model/01-ddd-foundations/33-domain-boundary-contract-audit.md) и [проверке C4 L2](../02-domain-model/01-ddd-foundations/34-c4-logical-boundary-review.md). Эти документы не заменяют Structurizr DSL validation и визуальную проверку экспортов.

## Актуализация Owner Business

Логическая область Owner Business и отдельная Owner Business DB отражены в [каноническом DSL](workspace.dsl). Основание и ограничения хранения определены в [ADR Owner Business](../08-adr/02-owner-business-storage.md). Логическая C4-модель L1/L2 принята как baseline P1; повторная генерация/визуальная проверка текущей редакции и согласование владельцем остаются отдельными контрольными действиями.
