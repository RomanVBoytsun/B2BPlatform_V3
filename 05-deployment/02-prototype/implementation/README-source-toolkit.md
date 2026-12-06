# Инфраструктурный комплект прототипа

Этот подраздел содержит исполняемые файлы инфраструктуры Prototype: Docker Compose, конфигурационные шаблоны, PostgreSQL init script и PowerShell runner. Он не является местом хранения полной конфигурационной спецификации или описания технологического стека.

**Родительский раздел:** [Развертывания прототипа](../../docs/06-deployment/prototype/README.md).

## 1. Состав комплекта

| Файл | Назначение |
|---|---|
| compose.yaml | Базовые инфраструктурные сервисы, Docker networks, volumes, profiles и port mappings |
| compose.application.example.yaml | Пример overlay для YARP, BFF, Control Plane API, Tenant Domain API и audit projection; требует реальных OCI images |
| .env.example | Шаблон переменных окружения без готовых секретов |
| scripts/init-env.sh | Создание локального .env со случайными паролями |
| scripts/verify-spa-assets.sh | Проверка index.html и контрольных сумм доверенного релиза frontend; не заменяет проверку HTTPS |
| scripts/Test-PrototypeGateValidator.ps1 | Офлайн позитивные/негативные тесты локальных подтверждений Stage Gates |
| scripts/Invoke-PrototypeStage.ps1 | Пошаговый запуск и диагностика отдельных стадий через SSH из Windows; включая `-Stage NodeMap` для съёма фактической адресации |
| scripts/capture-node-map.sh | Сбор фактических IP/aliases контейнеров, Docker networks, портов и сетевых параметров VM в evidence snapshot без секретов; запускается runner-стадией `NodeMap` |
| Caddyfile | Reverse proxy, TLS, SPA, API и Keycloak routes |
| postgres/init/01-create-databases.sh | Первичное создание Owner DB, demo Tenant DB, Keycloak DB и Zabbix DB |
| otel-collector-config.yaml | Приём OTLP и экспорт traces в Jaeger |

Полные целевые параметры VM, сетей, портов и переменных окружения находятся в [Конфигурации прототипа](../../docs/06-deployment/prototype/01-prototype-configuration.md). Фактически выданные и обнаруженные IP/DNS, Docker network addresses и container aliases заносятся в [Карту узлов и сетевой адресации Prototype](../../docs/06-deployment/prototype/04-prototype-node-map.md); runtime snapshot собирает scripts/capture-node-map.sh. Версии образов и технологий — в [Технологическом стеке прототипа](../../docs/06-deployment/prototype/02-prototype-technology-stack.md). Схема размещения и потоков — в [Архитектуре контейнеров на VM](../../docs/06-deployment/prototype/03-container-architecture.md).

## 2. Требования к операторской рабочей станции

- Windows PowerShell 5.1+ или PowerShell 7+.
- Встроенный Windows OpenSSH Client: ssh.exe и scp.exe.
- Локальный клон репозитория B2BPlatform.
- Проверенный fingerprint VM в known_hosts. Отключать StrictHostKeyChecking запрещено.
- SSH-доступ административной учётной записи и sudo на Ubuntu Server 24.04 LTS.

## 3. Инициализация переменных

Из корня локального клона репозитория:

~~~powershell
$Target = 'prototype-admin@VM_IP'
$Script = '.\deploy\prototype\scripts\Invoke-PrototypeStage.ps1'
$GateRecord = '.\prototype-evidence\gate-approvals.json'
$DeploymentId = 'REPLACE_DEPLOYMENT_ID'
$ConfigRevision = 'REPLACE_CONFIG_REVISION' # локальные решения reviewer, не из Git
~~~

Секреты генерируются на VM; runner не читает `.env` и не записывает значения переменных напрямую. Однако failed evidence и Application stage содержат фрагменты логов контейнеров: если приложение само вывело секрет/токен/PII в лог, значение может попасть в локальный evidence. Перед передачей или публикацией evidence обязательно просмотреть и отредактировать чувствительные данные. Файл `.env` не коммитить и не отправлять в GitHub.

## 4. Порядок запуска — только по одному компоненту

**Запрещено поднимать весь стек одной командой.** Каждый компонент запускается отдельной стадией runner. Между командами заполняется чек-лист и принимается соответствующий Gate из [плана установки, §9](../../docs/02-architecture/03-prototype-installation-plan.md#9-этап-5-порядок-запуска-инфраструктуры).

Первичная диагностика и подготовка:

~~~powershell
& $Script -Target $Target -Stage Preflight
& $Script -Target $Target -Stage Host -GateApprovalFile $GateRecord -AdminCidr 'ADMIN_CIDR' -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage Storage -GateApprovalFile $GateRecord -DataDevice '/dev/DEVICE' -ConfirmDataDiskErase -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage Docker -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage Deploy -GateApprovalFile $GateRecord -SiteAddress 'https://prototype.example.internal' -KeycloakHostname 'https://prototype.example.internal/auth' -AdminAllowedCidrs '10.20.0.0/16' -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
~~~

Не выполнять Storage до ручной идентификации data disk и подтверждения отсутствия нужных данных.

Инфраструктурные компоненты запускаются по одному:

~~~powershell
& $Script -Target $Target -Stage Postgres -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-PG, затем:
& $Script -Target $Target -Stage RabbitMQ -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-RMQ, затем:
& $Script -Target $Target -Stage Keycloak -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-IAM, затем:
& $Script -Target $Target -Stage Caddy -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-EDGE, затем:
& $Script -Target $Target -Stage Jaeger -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
& $Script -Target $Target -Stage OtelCollector -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
~~~

Дополнительные профили — отдельные подэтапы после проверки свободных ресурсов:

~~~powershell
& $Script -Target $Target -Stage ZabbixServer -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-ZBX-SERVER:
& $Script -Target $Target -Stage ZabbixWeb -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-ZBX-WEB.

# OpenSearch — отдельное решение после оценки RAM и диска:
& $Script -Target $Target -Stage Search -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять G-SEARCH.
~~~

Прикладные контейнеры запускаются по одному только после появления реальных OCI images и configuration contracts.

**Подготовка application overlay на VM (один раз перед P7):**

PowerShell runner намеренно не переносит локальный `compose.application.yaml` на VM. Пример overlay входит в пакет, а рабочий файл создаётся и настраивается на целевой VM отдельно. Это предотвращает случайную отправку локального файла и позволяет проверить его состав до запуска приложений.

~~~bash
cd /opt/b2bplatform/prototype
sudo install -o root -g root -m 644 compose.application.example.yaml compose.application.yaml
sudoedit compose.application.yaml
sudoedit .env
~~~

В `compose.application.yaml` проверить согласованные сервисы и их сетевые подключения. В `.env` заменять placeholder на immutable OCI reference (предпочтительно digest `@sha256:...`) только для того сервиса, который входит в текущий scope запуска. Для ещё не готовых сервисов placeholders можно оставить; такие сервисы нельзя запускать до появления их реального образа и contracts. Перед запуском каждого сервиса его собственный image reference должен быть подтверждён по provenance и vulnerability review. Не помещать пароли/токены в Compose-файл или image reference; секреты остаются в защищённом `.env`/secret store.

Проверить overlay до запуска контейнеров:

~~~bash
cd /opt/b2bplatform/prototype
sudo docker compose -f compose.yaml -f compose.application.yaml --profile application config --quiet
~~~

Если проверка не проходит, P7 не начинать. Файл `.env` должен оставаться root-owned с правами 600. Не выводить его содержимое в терминал/evidence и не коммитить.

**Применение сетей БД — отдельная контролируемая операция:** overlay добавляет PostgreSQL сети `cp_data` и `tenant_data`. Compose может пересоздать/перезапустить контейнер PostgreSQL, сохранив named volume. Выполнять в согласованное окно после проверки актуального backup/recovery evidence, не во время миграций или активных PoC.

~~~powershell
& $Script -Target $Target -Stage ApplicationNetwork -GateApprovalFile $GateRecord -ConfirmPostgresRecoveryReady -ConfirmMaintenanceWindow -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
~~~

Принять G-P7-NET только если PostgreSQL healthy, named volume не изменился, Compose network keys `data`, `cp_data`, `tenant_data` присутствуют, порт 5432 не опубликован, а карта узлов обновлена. До этого прикладные сервисы не запускать.

**Запуск прикладных контейнеров — по одному, только после G-P7-NET:** CP → TD → BFF → YARP. После каждого BOOT Gate подтверждается только запуск и техническое состояние. Полная функциональная проверка относится к G-P7.

~~~powershell
& $Script -Target $Target -Stage Application -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision -ApplicationService 'control-plane-api'
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять Gate CP-BOOT:
& $Script -Target $Target -Stage Application -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision -ApplicationService 'tenant-domain-api'
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять Gate TD-BOOT:
& $Script -Target $Target -Stage Application -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision -ApplicationService 'bff'
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять Gate BFF-BOOT:
& $Script -Target $Target -Stage Application -GateApprovalFile $GateRecord -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision -ApplicationService 'api-gateway'
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять Gate GATEWAY-BOOT.

# Только после принятия G-RMQ/G-SEARCH, готовности реального образа Audit Projection и согласования event contract:
& $Script -Target $Target -Stage Application -GateApprovalFile $GateRecord -ApplicationService 'audit-projection' -DeploymentId $DeploymentId -ConfigurationRevision $ConfigRevision
& $Script -Target $Target -Stage NodeMap
# Сверить карту и принять отдельный Gate Audit Projection.
~~~

Audit projection, Relay/Worker и Archive/Backup Processor не считать готовыми сервисами до появления их реальных образов и утверждённых contracts.

Агрегированный запуск application profile запрещён: всегда указывать ровно один сервис. Для проверки Compose использовать `docker compose config --quiet`; не сохранять раскрытый вывод `docker compose config` в evidence из-за риска интерполированных паролей.

Стадии Start и Monitoring намеренно отключены, чтобы исключить агрегированный запуск нескольких сервисов. Не использовать docker compose up -d без указания одного выбранного сервиса в рамках отдельной ручной диагностики.

**Подготовка разрешений:** после принятия Gate создать локальный `prototype-evidence/gate-approvals.json` согласно [схеме и таблице зависимостей](../../docs/06-deployment/prototype/05-stage-gate-register.md#4-локальные-подтверждения-для-runner). Не создавать фиктивный PASS и не коммитить файл. Для read-only стадий Preflight, NodeMap и Verify файл не нужен.

**Проверка frontend после доставки утверждённой сборки (P7):** `& $Script -Target $Target -Stage SpaVerify`. Требуются `frontend/dist/index.html`, проверенный `SHA256SUMS` и отдельная проверка по HTTPS. См. [доставку SPA](../../docs/06-deployment/prototype/06-spa-delivery.md). Успешный запуск Caddy не является G-SPA PASS.

**Локальные тесты валидатора Gate:** `& '.\\deploy\\prototype\\scripts\\Test-PrototypeGateValidator.ps1'` (без SSH). Набор содержит положительный и отрицательные сценарии; результаты остаются NOT RUN до фактического исполнения. `-ValidateGateOnly` на runner проверяет receipt без удалённых команд.

## 5. Проверки и доказательства

- Каждый вызов runner сохраняет evidence в локальный каталог `prototype-evidence/`; корневой `.gitignore` исключает этот каталог из Git, поскольку в снимках могут присутствовать внутренние IP, MAC и DNS-имена. Evidence содержит также фрагменты диагностических логов; перед отправкой третьим лицам их нужно проверить и отредактировать на предмет секретов, токенов и персональных данных.
- При ошибке удалённой стадии runner сохраняет failed evidence и возвращает ненулевой код.
- Запуск процесса или Compose health check не является доказательством tenant isolation, mTLS, OBO, Outbox/Inbox, WORM или PoC PASS.
- После каждой стадии выполнить инфраструктурный и архитектурный чек-листы, зафиксировать результат в Readiness Checklist и реестре архитектурных проверок.
- Следующий зависимый компонент не запускать до принятия текущего Gate и регистрации решения в [журнале Stage Gates](../../docs/06-deployment/prototype/05-stage-gate-register.md).
- При G-EDGE испытать `/auth/admin*` и `/auth/realms/master*` из разрешённой и запрещённой внешних сетей: Caddy `remote_ip` может быть изменён Docker NAT/прокси; без доказанного исходного IP и блокировки запрещённого клиента G-EDGE не принимается.
- **Ограничение автоматизации:** PowerShell runner перед изменяющими стадиями требует локальный `-GateApprovalFile` и наличие записи PASS/ALLOW для обязательного предыдущего Gate; без неё стадия блокируется. **Файл не является подписанным или независимым доказательством**: оператор и reviewer обязаны вручную проверить checklist/evidence и зарегистрировать решение в журнале. Подтверждения `-ConfirmPostgresRecoveryReady` и `-ConfirmMaintenanceWindow` — явные заверения оператора, а не автоматическое доказательство backup или согласования окна. Не запускать весь блок команд без остановок на Gate.

## 6. Безопасность и ограничения

- Не публиковать PostgreSQL 5432, RabbitMQ AMQP 5672, OTLP 4317/4318, OpenSearch 9200 и внутренние API.
- RabbitMQ Management, Jaeger UI и Zabbix Web/Server доступны только на loopback VM и через SSH tunnel.
- Не выполнять docker compose down -v на стенде с нужными данными.
- PostgreSQL init script выполняется только при первой инициализации пустого volume.
- OpenSearch — поисковая проекция аудита, не первичное WORM-хранилище.
- Локальный Docker volume не является внешним Backup & Archive Storage.
- Скрипты ещё требуют полного тестового прогона на чистой VM; успешное сохранение в GitHub не подтверждает эксплуатационную готовность.

## 7. Связанные подразделы

- [Развертывания прототипа](../../docs/06-deployment/prototype/README.md)
- [Конфигурация прототипа](../../docs/06-deployment/prototype/01-prototype-configuration.md)
- [Технологический стек прототипа](../../docs/06-deployment/prototype/02-prototype-technology-stack.md)
- [Архитектура контейнеров на VM](../../docs/06-deployment/prototype/03-container-architecture.md)
- [Модель развёртывания](../../docs/06-deployment/README.md)
- [План установки прототипа](../../docs/02-architecture/03-prototype-installation-plan.md)
- [Readiness Checklist](../../docs/04-analysis/21-prototype-environment-readiness-checklist.md)

