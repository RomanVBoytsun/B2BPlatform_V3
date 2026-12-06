# Журнал приёмки Stage Gates Prototype

**Статус:** шаблон подготовлен; фактических принятых Gate нет, VM не развёрнута. Не заполнять PASS до проверки на реальной среде.

**Назначение:** единое место регистрации решений о переходах P0–P9 и приёмки каждого компонента. Нормативный порядок и обязательные поля задаёт [план установки §16.4](../../02-architecture/03-prototype-installation-plan.md#164-stage-gate-контроль-перехода-между-этапами). Проверки компонентов задаёт [§9 плана](../../02-architecture/03-prototype-installation-plan.md#9-этап-5-порядок-запуска-инфраструктуры), ENV — [Readiness Checklist](../../04-analysis/21-prototype-environment-readiness-checklist.md). Фактические адреса — [Карта узлов](04-prototype-node-map.md).

## 1. Правила

1. Один Gate — одна отдельная запись с уникальным ID и ссылками на проверенные evidence. Повторная приёмка создаёт новую запись, не переписывает историю.
2. Допустимые статусы: NOT RUN, PASS, FAIL, BLOCKED, INCONCLUSIVE; для неприменимого пункта N/A только с документированной причиной. N/A для целого обязательного Gate не означает разрешение пропустить этап.
3. Решение о переходе имеет отдельные поля «разрешён/запрещён», ФИО/роль принимающего и время UTC. Без явного PASS обязательных проверок и положительного решения переход запрещён.
4. Оператор и reviewer сверяют evidence вручную. Runner проверяет наличие локального машиночитаемого подтверждения prerequisite Gate перед изменяющей стадией; **не проверяет подлинность подписи, полноту evidence и не читает этот Markdown как источник автоматического PASS**. При отсутствии корректного подтверждения выполнение блокируется.
5. Evidence со внутренними IP, MAC, именами, диагностическими логами хранить с ограниченным доступом. Секреты, токены, частные ключи и интерполированный вывод `docker compose config` не публиковать. Для синтаксической проверки использовать `docker compose config --quiet`.
6. Архитектурные отклонения регистрируются в [реестре зрелости](../../04-analysis/22-architecture-verification-register.md) и требуют согласования в C4/ADR, а не неявного изменения критерия PASS.
7. Для G-EDGE обязательны внешние разрешённый/запрещённый клиенты и подтверждение видимого Caddy peer IP после Docker NAT/прокси; локальный `curl -k` не является доказательством.

## 2. Реестр статусов

| Gate | Scope | Статус | Последняя запись / evidence |
|---|---|---|---|
| G-P0 | Preflight ENV + офлайн ENV-216 до P1, без future-state PASS для P1–P5 | NOT RUN | TBD |
| G-P1 | Host security | NOT RUN | TBD |
| G-P2 | Data disk / mount | NOT RUN | TBD |
| G-P3 | Docker / data-root | NOT RUN | TBD |
| G-P4 | Compose / secrets / ports | NOT RUN | TBD |
| G-PG | PostgreSQL | NOT RUN | TBD |
| G-RMQ | RabbitMQ | NOT RUN | TBD |
| G-IAM | Keycloak | NOT RUN | TBD |
| G-EDGE | Caddy / TLS / administrative access | NOT RUN | TBD |
| G-JAEGER | Jaeger | NOT RUN | TBD |
| G-OTEL | OpenTelemetry Collector | NOT RUN | TBD |
| G-P5 | Базовая инфраструктура | NOT RUN | TBD |
| G-ZBX-SERVER | Zabbix Server (optional) | NOT RUN | TBD |
| G-ZBX-WEB | Zabbix Web (optional) | NOT RUN | TBD |
| G-SEARCH | OpenSearch (optional) | NOT RUN | TBD |
| G-P6 | Дополнительные профили | NOT RUN | TBD |
| G-P7-NET | PostgreSQL application overlay | NOT RUN | TBD |
| G-CP-BOOT | CP process/bootstrap only | NOT RUN | TBD |
| G-TD-BOOT | TD process/bootstrap only | NOT RUN | TBD |
| G-BFF-BOOT | BFF process/bootstrap only | NOT RUN | TBD |
| G-GATEWAY-BOOT | YARP process/bootstrap only | NOT RUN | TBD |
| G-GATEWAY | YARP API Gateway | NOT RUN | TBD |
| G-BFF | BFF | NOT RUN | TBD |
| G-CP | Control Plane API | NOT RUN | TBD |
| G-TD | Tenant Domain API | NOT RUN | TBD |
| G-AUDIT-PROJECTION | Audit Projection (optional) | NOT RUN | TBD |
| G-SPA | Frontend release/asset integrity and trusted HTTPS (after application bootstrap) | NOT RUN | TBD |
| G-P7 | Прикладные компоненты в согласованном scope | NOT RUN | TBD |
| G-P8 | Backup/restore | NOT RUN | TBD |
| G-P9 | Итоговая готовность / PoC admission | NOT RUN | TBD |

## 3. Шаблон отдельной записи решения

| Поле | Значение |
|---|---|
| ID записи / Stage / Gate | TBD |
| Дата и время UTC | TBD |
| Исполнитель и проверяющий (разные лица, если требуется по политике) | TBD |
| Scope, применимые/отложенные компоненты | TBD |
| Git commit плана, Compose и C4 | TBD |
| Checklist / ENV IDs и статусы | TBD |
| Evidence references (санитизированные) | TBD |
| Снимок карты узлов / дата UTC | TBD |
| Отклонения, риск и владелец исправления | TBD |
| Статус Gate: PASS / FAIL / BLOCKED / INCONCLUSIVE | NOT RUN |
| Принятое решение о переходе: разрешён / запрещён | Запрещён до PASS |
| Кто утвердил и когда (UTC) | TBD |
| Ссылка на предыдущую/повторную проверку | TBD |

**Защита от устаревших разрешений:** локальный receipt относится к одной конфигурации и deployment ID; любые изменения VM, Compose, image digest, сети, сертификата или доказательства требуют нового независимого review. Отзыв старых записей — обязательная процедура; сам JSON не является доказательством подписи reviewer.\n\n## 4. Локальные подтверждения для runner

До первого изменяющего действия P1 пройти [офлайн-тесты валидатора](../../../deploy/prototype/scripts/Test-PrototypeGateValidator.ps1) и приложить evidence к ENV-216/G-P0.\n\nПосле проверки evidence и принятия Gate уполномоченный reviewer оформляет запись в защищённом локальном файле `prototype-evidence/gate-approvals.json`, который исключён из Git. Оператор передаёт `-GateApprovalFile $GateRecord` при **каждой изменяющей стадии**. Read-only стадии `Preflight`, `NodeMap`, `Verify`, `SpaVerify` не требуют файла. `-WhatIf` проверяет план действия без выполнения и не означает разрешение реального запуска.

Пример **схемы записи, а не готового разрешения** (не копировать как реальный PASS):

~~~json
{
  "records": [
    {
      "gate_id": "G-P0",
      "target": "prototype-admin@REPLACE_WITH_REAL_VM",
      "status": "NOT RUN",
      "decision": "DENY",
      "reviewer": "",
      "reviewed_at_utc": "",
      "evidence_ref": "",\n      "deployment_id": "",\n      "configuration_revision": "",\n      "valid_until_utc": ""
    }
  ]
}
~~~

Только реальная запись со значениями `PASS`, `ALLOW`, совпадающим `target`, непустыми reviewer, UTC-временем, deployment_id, configuration_revision, временем окончания действия и ссылкой на evidence может подтвердить prerequisite. Для сценариев с несколькими Gate требуются записи по каждому из них. Файл должен быть заново сформирован после любой смены deployment ID или configuration revision. Нельзя повторно использовать истёкший receipt. Файл нельзя размещать в репозитории или передавать на VM вместе с Compose. Он не является доказательством криптографической подлинности решения; доступ к файлу ограничивает операторская ОС, а ручная сверка с журналом обязательна.

| Следующая стадия | Требуемые принятые Gate |
|---|---|
| Host → Storage → Docker → Deploy → Postgres | G-P0 → G-P1 → G-P2 → G-P3 → G-P4 соответственно |
| RabbitMQ → Keycloak → Caddy → Jaeger → OtelCollector | G-PG → G-RMQ → G-IAM → G-EDGE → G-JAEGER |
| ZabbixServer / Search | G-P5 |
| ZabbixWeb | G-ZBX-SERVER |
| ApplicationNetwork | G-P6 (включая явно утверждённый scope с отложенными необязательными профилями) |
| Application: control-plane-api → tenant-domain-api → bff → api-gateway | G-P7-NET → G-CP-BOOT → G-TD-BOOT → G-BFF-BOOT; functional G-P7 only after all four BOOT Gates |
| Application: audit-projection | G-P7-NET, G-RMQ и G-SEARCH |

Наличие записи PASS не означает, что другие применимые условия (например, G-TD для полной приёмки P7) можно пропустить. Повторный запуск после изменения зависимостей требует актуализации evidence и повторного решения Gate.

**Тесты валидатора:** [Test-PrototypeGateValidator.ps1](../../../deploy/prototype/scripts/Test-PrototypeGateValidator.ps1) содержит офлайн позитивный сценарий и отказы для missing/malformed receipt, wrong target/revision, expired/future/rejected receipt. Пока тесты не запущены, статус NOT RUN. `-ValidateGateOnly` предназначен только для локальной проверки входных подтверждений, не для утверждения Gate.

## 5. Процедура применения

Перед запуском следующей стадии: проверить checklist, сохранённые доказательства и актуальность Карты узлов; внести запись в этот журнал; получить решение принимающего; только после PASS и разрешения выполнить **одну** команду runner. После изменения конфигурации, DNS, сети, сертификата, образа или перезапуска, влияющего на критерий Gate, выполнить повторную проверку и добавить запись с новым ID. Не утверждать готовность VM/PoC на основании одного существования документа или Compose-файлов.

[К разделу «Развертывания прототипа»](README.md).

**Проверка допуска:** runner принимает обязательные `-DeploymentId` и `-ConfigurationRevision`; значение revision должно соответствовать фактическому manifest/image/network/config snapshot, подтверждённому reviewer, а не произвольно выбранной оператором строке. Проверяются даты `reviewed_at_utc`/`valid_until_utc`. После изменения среды все предшествующие разрешения необходимо отозвать. Это локальный организационный барьер, не аппаратная аттестация состояния или криптографическая подпись.
