# Legacy Prototype implementation toolkit

Материалы перенесены из предыдущей редакции B2BPlatform для повторного использования при реализации B2BPlatform_V3.

**Важно:** файлы с суффиксом `legacy` или из этого каталога не являются утверждённой конфигурацией P1. Перед применением необходимо сверить их с:
- [Deployment Model P1](../../01-deployment-overview/01-deployment-model-p1.md);
- [Technology Stack P1](../../../04-technology-stack/10-p1-technology-baseline.md);
- [Application and Service Architecture P1](../../../03-architecture/42-application-and-service-architecture-p1.md);
- [Data Architecture P1](../../../03-architecture/43-data-architecture-p1-baseline.md);
- [Security Architecture P1](../../../03-architecture/44-security-architecture-p1-baseline.md).

## Состав комплекта

- `compose.legacy-template.yaml` — инфраструктурный Compose старой редакции.
- `compose.application.legacy-template.yaml` — пример приложения старой редакции.
- `Caddyfile.legacy-template` — конфигурация Edge.
- `.env.example` — переменные среды без реальных секретов.
- `otel-collector-config.legacy.yaml` — конфигурация telemetry.
- `01-create-databases.legacy.sh` — инициализация PostgreSQL старой схемы.
- `scripts/init-env.sh` — генерация локального .env.
- `scripts/capture-node-map.sh` — сбор фактической адресации VM и Docker.
- `scripts/verify-spa-assets.sh` — проверка frontend artifact.
- `scripts/Test-PrototypeGateValidator.ps1` — тесты валидатора Stage Gates.
- `scripts/Invoke-PrototypeStage.legacy.ps1` — операторский runner старого процесса.

## Правила использования

1. Не запускать legacy Compose как готовый P1 deployment.
2. Не переносить старые DB names, роли, секреты, endpoints и сетевые диапазоны без сверки.
3. Сохранить проверку host/provider firewall: Docker published ports могут обходить ожидаемые UFW правила.
4. Использовать фактические service names и immutable image digests.
5. Секреты генерировать локально; не коммитить .env и не помещать секреты в evidence.
6. PowerShell runner имеет старую последовательность Gate и требует адаптации к V3.
7. После адаптации актуальные исполняемые файлы должны находиться в каноническом deployment package V3, а этот каталог можно будет удалить.
