# Prototype Environment Readiness Checklist — B2BPlatform

**Статус:** подготовлен; фактическая проверка среды **NOT RUN**, Prototype не развёрнут.
**Дата:** 22 ноября 2026 г.
**Назначение:** обязательный preflight и приёмка Prototype environment до PoC-1…8. Документ дополняет [раздел «Развертывания прототипа»](../06-deployment/prototype/README.md), [план установки Prototype](../02-architecture/03-prototype-installation-plan.md) и [PoC-3 readiness](04-poc-3-keycloak-obo-test-plan.md); он не заменяет тест-планы и не подтверждает Production readiness. До перехода к P1 заполняются [формы параметров VM и сети, план установки §4.1–§4.2](../02-architecture/03-prototype-installation-plan.md#4-этап-0-предварительные-условия), а фактически выданные параметры VM заносятся в [Карту узлов Prototype](../06-deployment/prototype/04-prototype-node-map.md). IP контейнеров добавляются в карту на этапах P5–P7 после их запуска. Целевые параметры VM, сети, порты и версии образов сверяются с [Конфигурацией прототипа](../06-deployment/prototype/01-prototype-configuration.md) и [Технологическим стеком прототипа](../06-deployment/prototype/02-prototype-technology-stack.md).

## 1. Принцип: четыре независимых gate

| Gate | Что подтверждается | Что НЕ подтверждается |
|---|---|---|
| E0 — Host readiness | VM/OS, CPU/RAM, disks, network, firewall, time sync, access and backup prerequisites | Docker/container readiness |
| E1 — Platform readiness | Docker Engine/Compose, storage mounts, networks, secrets, image pulls, base services and health checks | Application behavior |
| E2 — Application / PoC harness readiness | Product components where available or minimal disposable PoC components, configuration, migrations, identities, realm and synthetic fixtures | Acceptance of PoC scenarios |
| E3 — PoC readiness | Test harness, baselines, observability, controlled test data, repeatable steps and evidence capture | PASS until every relevant test is executed |

**Запрет:** не начинать функциональный PoC только потому, что Docker установлен или инфраструктурные контейнеры healthy. Каждый gate закрывается отдельным протоколом и ссылками на evidence. NOT RUN/INCONCLUSIVE нельзя трактовать как PASS.

## 2. Реестр проверки среды

Для каждой строки фиксировать: статус (Not started / PASS / FAIL / BLOCKED / INCONCLUSIVE), дату UTC, проверяющего, evidence reference, замечание и повторную проверку после исправления. Сейчас все строки — **Not started**, если явно не указано иное.

**Матрица зрелости ENV:** предварительное решение на P0 не означает фактический PASS будущих проверок. `P0 planned` подтверждает только наличие данных и согласованных ответственных; `PASS` присваивается после исполнения указанного этапа. E0 Gate может быть принят на P0 после подтверждения только исходной готовности хоста и согласования будущих проверок. Проверки mount/Docker/TLS/recovery относятся к соответствующим эксплуатационным Gate E1/P2–P5 и не являются prerequisite для E0→E1. Сохранённые ENV-ID используются повторно как traceability, но future-state статус не считается PASS на P0.\n\n| ENV | На P0 | Фактическое подтверждение |\n|---|---|---|\n| ENV-001…004, ENV-008…010, ENV-013 | Инвентаризация и назначение ответственных | P0/P1 |\n| ENV-005…006 | Проверка устройства/схемы и план монтирования | P2 после mount/reboot |\n| ENV-007 | План системной зависимости Docker от data mount | P3 после установки Docker/reboot |\n| ENV-011 | Согласование правил и владельца firewall | P1/P4; внешние проверки Docker published ports на P5/G-EDGE |\n| ENV-012 | Выбор режима DNS/TLS и владельца сертификатов | P5/G-EDGE после запуска Caddy, проверки доверия/renewal |\n| ENV-014 | План системного hardening | P1 после выполнения hardening |\n| ENV-015 | Выбран и согласован внешний механизм VM/config recovery | До G-P0 — evidence существующей VM backup/restore либо проверенный recovery plan площадки; итоговая проверка восстановления позже по согласованному scope |\n\n### E0 — Host / VM readiness

| ID | Проверка | Критерий приёмки / evidence | Статус |
|---|---|---|---|
| ENV-001 | Владелец VM и назначение | Указаны ответственный администратор, владелец стенда, контакт для аварийной остановки и окно работ | Not started |
| ENV-002 | ОС и поддержка | Ubuntu Server 24.04 LTS; зафиксированы kernel, architecture, package updates и reboot status | Not started |
| ENV-003 | Ресурсы VM | Сверены с плановым профилем 4 vCPU / 16 GiB RAM; фактические CPU/RAM и лимиты гипервизора приложены. Отклонение оформлено до установки | Not started |
| ENV-004 | Системный диск | Проверены размер/свободное место системного диска; базовый ориентир плана — 40 GB | Not started |
| ENV-005 | Диск данных | Проверены тип/размер/свободное место/IOPS если доступны; ориентир плана — SSD от 150 GB. Диск смонтирован по UUID, mount persists after reboot | Not started |
| ENV-006 | Файловая система и права | Подтверждены filesystem, mount options, ownership, permissions, capacity alerts; Docker data-root и persistent volumes будут размещены на диске данных | Not started |
| ENV-007 | Автозапуск после reboot | Проверено, что диск данных монтируется до Docker; нет риска старта Docker на системном диске при отсутствии data mount | Not started |
| ENV-008 | Время и синхронизация | UTC/timezone и NTP/chrony status проверены; измерен clock offset. Норматив допустимого drift не назначать без соответствующего NFR/PoC критерия | Not started |
| ENV-009 | DNS и hostname VM | Hostname/FQDN VM, внешний FQDN Prototype, DNS A/AAAA и resolver сверены с фактическими ответами; выбран режим public DNS или VPN-only; результаты и даты внесены в [Карту узлов Prototype](../06-deployment/prototype/04-prototype-node-map.md) | Not started |
| ENV-010 | Сетевая адресация | Фактические VM interface/MAC/IP/prefix, gateway, маршруты, VPN/management subnet, egress path и NAT/firewall ownership зафиксированы в [Карте узлов Prototype](../06-deployment/prototype/04-prototype-node-map.md) | Not started |
| ENV-011 | Firewall | Внешние порты ограничены утверждённым списком; административный SSH ограничен VPN/allowlist; provider/security-group firewall или проверенное Docker firewall rule ограничивает source CIDR для published ports (обычный UFW сам по себе не считается достаточным); DB, AMQP, OTLP, OpenSearch и admin UIs не публикуются наружу | Not started |
| ENV-012 | TLS | Определён режим (public TLS через Caddy или VPN-only); проверены DNS/HTTP challenge, certificate issuance/renewal и доверенная цепочка | Not started |
| ENV-013 | Доступ администраторов | Определены персональные SSH accounts, sudo, MFA/ключи, журналирование и break-glass procedure; Docker group treated as root-equivalent | Not started |
| ENV-014 | Системная защита | Установлены security updates, host firewall, минимальные сервисы; проверены unattended upgrades/reboot policy и endpoint protection согласно политике владельца | Not started |
| ENV-015 | Резервное копирование VM/config | Определено и проверено, что восстанавливается при потере VM; копии конфигурации отделены от секретов и размещены вне отказового домена VM. Это не заменяет Backup & Archive Storage для данных приложения по C4-L2-008 (P8) | Not started |

### E1 — Docker / platform readiness

| ID | Проверка | Критерий приёмки / evidence | Статус |
|---|---|---|---|
| ENV-101 | Docker Engine | Установлен из официального APT repository; зафиксированы версии Docker Engine, containerd, Buildx | Not started |
| ENV-102 | Compose plugin | Версия Docker Compose plugin зафиксирована; docker compose config --quiet проходит для base manifest | Not started |
| ENV-103 | Docker data-root | docker info подтверждает /srv/b2bplatform/docker либо утверждённый путь на data disk; systemd mount dependency проверена | Not started |
| ENV-104 | Storage capacity | Проверены свободное место, inode, volume locations, log rotation, рост данных и пороги предупреждения | Not started |
| ENV-105 | Container security | Проверены non-root, no-new-privileges, capabilities, read-only mounts, resource limits и отсутствие Docker socket mounts без отдельного review | Not started |
| ENV-106 | Network boundaries | Фактические Docker networks, subnet/gateway/internal flags, container membership, Compose service DNS names и aliases сверены с [Картой узлов Prototype](../06-deployment/prototype/04-prototype-node-map.md); отсутствие лишних путей подтверждено проверками | Not started |
| ENV-107 | Image provenance | Для каждого образа зафиксированы registry, repository, tag и immutable digest; mutable latest и непроверенные сторонние images не используются | Not started |
| ENV-108 | Image pull / registry | Подтверждены registry DNS/TLS, authentication, rate limits, egress proxy и возможность pull всех требуемых digests | Not started |
| ENV-109 | Secrets | Локальные secrets созданы вне Git, имеют ограниченные права и не публикуются в Git/evidence/CI/logs/выводе команд; обычный `docker compose config` после интерполяции может раскрыть secrets (использовать `--quiet`, не сохранять развёрнутый конфиг); проверены права `.env` и доступ к Docker API/inspect, rotation owner определён | Not started |
| ENV-110 | Compose base config | docker compose config --quiet проходит; список сервисов/профилей соответствует плану; host port bindings сверены с [Картой узлов Prototype](../06-deployment/prototype/04-prototype-node-map.md), отсутствуют случайные published ports | Not started |
| ENV-111 | Resource budget | Проверены суммарные container memory/CPU limits против реальных ресурсов VM; предусмотрен запас ОС и filesystem cache; профили monitoring/search включаются отдельно | Not started |
| ENV-112 | Reboot / restart | После контролируемого reboot volumes сохранены, сервисы стартуют в правильном порядке, health checks проходят, нет пустых/дублирующих data roots | Not started |

### E1 — Infrastructure service readiness

| ID | Сервис | Критерий приёмки / evidence | Статус |
|---|---|---|---|
| ENV-120 | Caddy | Hostname, reverse proxy routes, TLS, admin CIDR и health checks проверены; для `/auth/admin*` и `/auth/realms/master*` доказано соответствие `remote_ip` реальному клиенту при Docker NAT/прокси, выполнены тесты из разрешённого и запрещённого источников; без такого доказательства G-EDGE BLOCKED; web ports доступны из разрешённых source CIDR и блокируются из неразрешённых; наружу доступны только утверждённые web ports | Not started |
| ENV-121 | PostgreSQL | Версия/digest, database list, roles/grants, SCRAM, max_connections, logs, storage and health checks зафиксированы; superuser не используется приложениями | Not started |
| ENV-122 | Tenant DB fixtures | Есть минимум два синтетических tenant с разными БД и отдельными credentials; доступ A→B запрещён; sentinel identity проверяется и защищена от записи прикладной ролью | Not started |
| ENV-123 | Keycloak | Версия 26.8.2 и OCI digest зафиксированы; DB backend, hostname/proxy headers, health, admin access and realm backup checked | Not started |
| ENV-124 | RabbitMQ | Версия/digest, vhost, users/permissions, listeners, health, memory/disk alarms и management access проверены; host port только loopback если нужен | Not started |
| ENV-125 | OTel Collector / Jaeger | OTLP endpoints, pipeline, exporter, trace retention limitations and health verified; Jaeger in-memory storage is not treated as durable audit | Not started |
| ENV-126 | Zabbix | Если включён: server/web/agent connectivity, host metrics, disk/RAM/CPU alerts and credentials verified | Not started |
| ENV-127 | OpenSearch | Если включён: vm.max_map_count, heap, disk, auth, health and resource cost verified; search projection is not WORM | Not started |
| ENV-128 | Local admin endpoints | RabbitMQ/Jaeger/Zabbix admin UIs доступны только через loopback/SSH tunnel или утверждённую admin network; нет public exposure | Not started |
| ENV-129 | Base service recovery | Проверены restart, health recovery, disk-full behavior and log access; разрушительные volume cleanup команды исключены из runbook | Not started |

### E2 — Application / PoC harness / IAM readiness

| ID | Проверка | Критерий приёмки / evidence | Статус |
|---|---|---|---|
| ENV-130 | PostgreSQL application network overlay | После ApplicationNetwork: PostgreSQL healthy; named volume совпадает с исходным; Compose network keys data/cp_data/tenant_data присутствуют; 5432/TCP не опубликован; NodeMap и evidence сверены; изменение выполнено в согласованное окно после проверки recovery evidence | Not started |
| ENV-201 | Source/build availability | Определены scope, repository/owner и сборка минимального PoC harness; зафиксированы commit, SDK/runtime и dependencies. Полный продуктовый код не требуется | Not started |
| ENV-202 | Application images | Для используемых тестовых/прикладных компонентов опубликованы immutable OCI digests; тестовые образы не выдаются за продуктовые; SBOM/provenance/scanning and vulnerability review available | Not started |
| ENV-203 | Configuration contracts | Для каждого сервиса определены безопасные configuration keys, endpoints, health/readiness probes, timeouts and OTEL; no guessed appsettings | Not started |
| ENV-204 | Service identities and mTLS | Для BFF/CP/TD на проверяемых hops заданы отдельные workload identities и mTLS client certificates; receiver validates certificate and maps identity to allowed caller/route; headers не используются как service authentication | Not started |
| ENV-205 | Realm/client configuration | Есть экспортируемый reproducible test realm, public SPA client PKCE, confidential BFF/TD requesters, CP/TD audiences, scopes and client policies; secrets externalized | Not started |
| ENV-206 | Keycloak realm recovery | Realm/client config backup/export versioned without secrets; tested import/restore into clean realm | Not started |
| ENV-207 | OIDC/JWKS | Issuer, discovery, JWKS, TLS trust, key rotation and cache behavior verified by actual components under test (product or PoC harness); identity mechanism is not mocked | Not started |
| ENV-208 | Token exchange | Standard Token Exchange V2 tested against real Keycloak per hop BFF→CP, BFF→TD and, when in scope, TD→CP; requester identity independently authenticated; no privilege upscoping or silent Bearer downgrade | Not started |
| ENV-209 | Tenant routing configuration | Central Registry fixtures, locator lease, routing_generation, DB identity/sentinel and pool key semantics exercised against real PostgreSQL by component/harness under test; no URI from request/event | Not started |
| ENV-210 | Database migrations | Initial schema and migration runner available; migration role separated from runtime roles; migration and drift reports retained | Not started |
| ENV-211 | Application health | Readiness/liveness pass for product or PoC components in test scope; dependency outage behavior and safe failure tested | Not started |
| ENV-212 | Minimal vertical smoke | One synthetic end-to-end flow passes through real infrastructure and product/PoC components in scope, including intended Tenant DB; negative cross-tenant attempt denied | Not started |
| ENV-213 | Application logs/traces | Service names, correlation IDs and trace propagation verified across all hops; JWT, secrets, DB URI and PII are redacted | Not started |
| ENV-214 | mTLS certificate lifecycle | Certificate trust chain, workload identity mapping, missing/wrong/expired/revoked certificate rejection, rotation and no-Bearer-downgrade behavior are tested for BFF→CP, BFF→TD and TD→CP; CA/PKI implementation is documented | Not started |
| ENV-215 | Frontend SPA delivery | Artifact provenance, product commit, доверенный SHA256SUMS, dist/index.html, SPA Verify, trusted HTTPS, static assets, OIDC и API маршруты; G-SPA отдельно от G-EDGE | Not started |
| ENV-216 | Gate validator negative tests (до первой изменяющей стадии P1) | Выполнены офлайн-тесты: missing/malformed receipt, wrong target/revision, expired/future/rejected receipt; runner refuses changing stages, no SSH in test mode. Результат обязателен для начала P1, хотя итоговый evidence дополнительно включён в E2/P9 | Not started |

### E3 — PoC / test readiness

| ID | Проверка | Критерий приёмки / evidence | Статус |
|---|---|---|---|
| ENV-301 | Test tenant isolation | Два или более synthetic tenants with independent users/grants/data; fixtures reproducible and cleanup documented | Not started |
| ENV-302 | Test identities | Synthetic owner admin, tenant admin, employee, guest, client and separate service callers; no production identities/data | Not started |
| ENV-303 | Test harness | Scripts/collections/tests for PoC-3 and TR exist in a versioned test repo; test data, expected results, timeouts and cleanup reproducible | Not started |
| ENV-304 | Negative test cases | Invalid issuer/audience, wrong requester, replay, upscoping, stale route generation, wrong DB, stale grant, expired lease and service impersonation covered | Not started |
| ENV-305 | Clock and measurement | UTC timestamps, NTP offset and measurement uncertainty captured; request sampling cadence/window are documented test parameters, not new NFR values | Not started |
| ENV-306 | Observability coverage | All replicas and hops produce correlated traces/metrics/logs; test evidence distinguishes business Deny from infrastructure error | Not started |
| ENV-307 | Load isolation | CPU/RAM/IOPS, PostgreSQL backend count, pool waits, RabbitMQ queue depth, file descriptors and disk usage monitored during baseline | Not started |
| ENV-308 | Backup before destructive tests | Verified backup/snapshot of synthetic environment and documented restore path before migration/revoke/delete tests | Not started |
| ENV-309 | Evidence capture | Unified PoC report template, sanitized logs, config digest, image digest, test commit and result references prepared | Not started |
| ENV-310 | Reset and repeatability | Clean reset procedure for test realm, synthetic tenants, queues, DB fixtures and application state; no deletion of unapproved data | Not started |
| ENV-311 | Test isolation | PoC runs use a dedicated environment and synthetic data; no production credentials, live PII or shared user accounts | Not started |
| ENV-312 | Go/No-Go authority | Для каждого PoC определены ответственный за домен и порядок фиксации решения Go/No-Go; FAIL/INCONCLUSIVE/NOT RUN cannot be promoted to PASS | Not started |

## 3. Вопросы, требующие ответа до подготовки VM

Эти пункты нельзя угадывать по архитектуре. Ответы фиксируются в deployment decision record до настройки firewall/DNS/backup:

1. Где будет размещён Prototype host и кто администрирует гипервизор/VM?
2. Какой доступ предусмотрен: только VPN/private network или публичный DNS с TLS?
3. Кто и с каких IP/CIDR будет администрировать SSH и Keycloak Admin Console?
4. Кто владеет DNS, TLS certificates, firewall, outbound proxy и private registry?
5. Кто отвечает за сборку временного PoC harness, а также продуктовых YARP/BFF/CP/TD/Workers, когда они появятся?
6. Где будет храниться backup VM и тестовых баз вне отказового домена VM?
7. Какой период хранения тестовых данных и кто разрешает их очистку?
8. Как фиксируются версии, image digests, configuration revisions и изменения стенда?
9. Кто утверждает допуск к destructive test, миграциям, revoke и restore?
10. Какой канал используется для инцидентов/остановки стенда и кто подтверждает восстановление?

До получения ответов нельзя открывать публичные порты, выбирать DNS/TLS mode, настраивать внешнее хранилище или публиковать административные endpoints.

## 4. Порядок прохождения и критерии допуска

Решения по Gate регистрируются в [едином журнале приёмки Prototype](../06-deployment/prototype/05-stage-gate-register.md). Runner проверяет отдельный локальный receipt PASS/ALLOW по prerequisite Gate, но не аутентичность reviewer/evidence; фактическую приёмку подтверждают люди по журналу.

Этот readiness checklist задаёт контрольные ворота E0–E3, а [план установки Prototype, §16.4](../02-architecture/03-prototype-installation-plan.md#164-stage-gate-контроль-перехода-между-этапами) задаёт обязательные Stage Gates для каждого этапа развёртывания P0–P9. Эти два уровня контроля дополняют друг друга и не заменяют друг друга.

### 4.1. Stage Gates развёртывания P0–P9
До начала P1 заполнить форму сервера и сети и согласовать [реестр IP/DNS узлов на этапе P0, §4.1–§4.4 плана установки](../02-architecture/03-prototype-installation-plan.md#4-этап-0-предварительные-условия). Перед приёмкой инфраструктурных сервисов E1 выполнять компонентные инструкции и Gates по [плану установки §9.1–§9.7](../02-architecture/03-prototype-installation-plan.md#9-этап-5-порядок-запуска-инфраструктуры). PostgreSQL, RabbitMQ, Keycloak, Caddy, Jaeger, OpenTelemetry Collector, Zabbix Server/Web и OpenSearch запускаются и принимаются отдельно. Команда общего запуска стека запрещена; следующий зависимый компонент запускается только после принятия Gate предыдущего компонента.


1. **P0 / G-P0:** подтвердить только выполнимые preflight-критерии: ENV-001…004, 008…010, 013, исходное состояние 005/006 и согласованные планы ENV-007, 011/012, 014/015. Future-state пункты не получают PASS до соответствующих P1–P5; зафиксировать владельца, срок и зависимость, а не объявлять их закрытыми. Только затем P1.
2. **P1 / G-P1:** проверить защиту Ubuntu, SSH, Firewall и системные службы. Только затем P2.
3. **P2 / G-P2:** проверить data disk, UUID/fstab, mount и reboot persistence. Только затем P3.
4. **P3 / G-P3:** проверить Docker Engine/Compose, data-root, systemd dependency и restart. Только затем P4.
5. **P4 / G-P4:** проверить Compose, networks, ports, secrets, routes и конфигурацию. Только затем P5.
6. **P5 / G-P5:** проверить базовую инфраструктуру, persistence и recovery. Только затем P6/P7.
7. **P6 / G-P6:** проверить каждый включённый профиль Monitoring/Search отдельно. Отложенный профиль фиксируется N/A/Deferred с причиной; он не считается технически принятым и блокирует зависимые от него проверки. Только затем P7 в соответствующем scope.
8. **P7 / G-P7:** закрыть ENV-130 и применимые ENV-201…216 и подтвердить реальные service identities, IAM, tenant routing и negative smoke tests. Только затем P8 и/или независимые PoC, не зависящие от backup.
9. **P8 / G-P8:** закрыть backup/restore проверки для PoC-5/H.3 и тестов восстановления. Если внешний target отсутствует, P8 остаётся BLOCKED; это блокирует backup/archive PoC, но не обязательно независимые PoC.
10. **P9 / G-P9:** провести итоговую сверку E0–E3, архитектурного реестра, traceability, evidence и разрешённых PoC.

### 4.2. Статусы Gate и запрет перехода

Для каждого этапа и каждого обязательного пункта назначается один статус:

- **PASS** — критерий выполнен и доказательство сохранено.
- **FAIL** — критерий не выполнен; исправить на текущем этапе и повторить проверку.
- **BLOCKED** — отсутствует обязательная зависимость/доступ/решение; переход заблокирован.
- **INCONCLUSIVE** — доказательств недостаточно; переход заблокирован.
- **N/A** — действительно неприменимо; нужна причина и подтверждение reviewer/владельца. N/A не является способом обойти обязательную проверку.

**Нельзя переходить к следующему зависимому этапу**, если хотя бы один обязательный пункт текущего Gate имеет FAIL, BLOCKED, INCONCLUSIVE или не имеет результата. Исключение возможно только для явно независимой ветки работ/PoC, если её зависимости отдельно закрыты и это записано в Go/No-Go. Нельзя перескакивать через обязательные P0–P5 или подменять отсутствующий компонент заглушкой, если этот компонент является предметом теста.

### 4.3. E0–E3 — архитектурные и эксплуатационные ворота

- **E0:** закрыть ENV-001…015; host/network/security prerequisites подтверждены, нет риска потери данных или открытого admin access.
- **E1:** закрыть ENV-101…129; базовые services healthy, storage/reboot/network/secret boundaries verified.
- **E2:** закрыть ENV-130 и применимые ENV-201…216; реальные app components, service identities и tenant routing проверены smoke/negative tests.
- **E3:** закрыть применимые ENV-301…312; synthetic fixtures, повторяемый harness, мониторинг, backup prerequisites, report template и reviewer определены.

Отдельно провести PoC-3 readiness review. Только после него запускать P03-01…P03-16. После IAM PoC перейти к TR-01…TR-24; затем к другим PoC по согласованной последовательности.

Если любой обязательный пункт FAIL/BLOCKED/INCONCLUSIVE — соответствующий Gate и зависящий от него PoC не принимается. Не мокировать компонент, являющийся предметом проверки; заглушки вне scope явно отмечать. Health check не является функциональной проверкой.

## 5. Связанные документы

- [Развертывания прототипа](../06-deployment/prototype/README.md)
- [Конфигурация прототипа](../06-deployment/prototype/01-prototype-configuration.md)
- [Технологический стек прототипа](../06-deployment/prototype/02-prototype-technology-stack.md)
- [Архитектура контейнеров на VM](../06-deployment/prototype/03-container-architecture.md)
- [План установки Prototype](../02-architecture/03-prototype-installation-plan.md)
- [Инфраструктурный комплект Prototype](../../deploy/prototype/README.md)
- [PoC-3 Keycloak OBO](04-poc-3-keycloak-obo-test-plan.md)
- [План закрытия Tenant Isolation и IAM](20-tenant-isolation-iam-closure-plan.md)
- [Единый шаблон отчёта PoC](09-poc-execution-report-template.md)
- [C4 L2 completeness audit](../02-architecture/13-c4-l2-completeness-audit.md)

**Текущий вердикт:** Prototype environment не развёрнут; ENV-001…ENV-312 — NOT STARTED. Никакой PoC не считается запущенным или пройденным.
