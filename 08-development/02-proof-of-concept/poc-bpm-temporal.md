# PoC-BPM-01 — Temporal workflow runtime для Prototype P1

**Тип:** дополнительный архитектурный PoC.  
**Статус:** Design Ready / Not Run.  
**Связь:** этап 11, ADR-028, BPM Platform, Tactical DDD, Architecture of Applications and Services, Data Architecture.  
**Граница:** дополнительная проверка выбранного Temporal runtime; не меняет 8 обязательных PoC и 95 сценариев исходной программы.

## 1. Цель

Подтвердить пригодность Temporal Server 1.32.2 + Temporal .NET SDK 1.22.0 + .NET 10 + PostgreSQL 18.7 для блока BPM P1 и долгих Saga.

## 2. Архитектурный стенд

- Temporal Server 1.32.2, self-hosted.
- Temporal .NET SDK 1.22.0 и .NET 10 Worker.
- Отдельная Temporal Persistence DB на PostgreSQL 18.7.
- Отдельные бизнес-БД Owner/Tenant для ProcessDefinition, ProcessInstance, UserTask и ApprovalCase.
- RabbitMQ 4.4.1 для доменных событий; не использовать его как замену Temporal history.
- Синтетические Owner, Tenant A и Tenant B процессы.
- Workload Identity и mTLS согласно PoC-WI-01; до проверки — изолированные тестовые credentials.

Temporal Persistence DB хранит только техническую историю/состояние workflow. Бизнес-карточка процесса и доменные объекты остаются у соответствующего Owner/Tenant API.

## 3. Сценарии

| ID | Проверка | Действие | Ожидаемый результат |
|---|---|---|---|
| BPM-01 | Start/Complete | Создать, запустить и завершить workflow | Один ProcessInstance связан с одним workflow_id; бизнес-статус отражён в своей БД |
| BPM-02 | Worker restart | Остановить worker во время выполнения, затем поднять его снова | Workflow продолжается без потери состояния и повторного бизнес-эффекта |
| BPM-03 | Server restart | Перезапустить Temporal Server | История восстанавливается из Temporal Persistence DB |
| BPM-04 | Deterministic replay | Воспроизвести workflow history после новой версии worker | Нет nondeterminism; несовместимое изменение обрабатывается версионированием |
| BPM-05 | Activity idempotency | Повторить Activity после timeout/неопределённого результата | Один бизнес-эффект; повтор защищён operation_id/idempotency key |
| BPM-06 | Timers/retries | Применить timer и технический retry | Повторы ограничены; бизнес-отказы не повторяются автоматически |
| BPM-07 | Parallel approval | Запустить параллельное согласование AllOf | Решения фиксируются через DP-24; Temporal только оркестрирует |
| BPM-08 | Task integration | Создать/завершить UserTask через API владельца | Нет второй очереди задач; Temporal не пишет напрямую в Task DB |
| BPM-09 | Tenant isolation | Одновременно выполнить процессы Tenant A/B и попытаться подменить tenant scope | Worker/API отклоняет cross-tenant команды; UI/Visibility не раскрывает чужие payload |
| BPM-10 | Payload minimization | Проверить workflow inputs, history и visibility | Нет секретов, документов, полных ПДн и избыточных бизнес-payload; только ID/ref и минимальные метаданные |
| BPM-11 | Process version | Запустить процесс, затем опубликовать новую версию определения | Уже запущенный workflow остаётся привязан к исходной версии |
| BPM-12 | Audit | Выполнить критическое действие из workflow | Независимое AuditEvidence создаётся владельцем действия; Temporal history не заменяет аудит |
| BPM-13 | Persistence separation | Попытаться получить SQL-доступ к Temporal DB из Owner/Tenant API | Доступ запрещён; Temporal DB доступна только Temporal Server identity |
| BPM-14 | Backup/restore | Сделать backup Temporal DB и восстановить в тестовую среду | Восстанавливаемость подтверждена; процедура не подменяет бизнес DB restore |

## 4. Критерии Passed

- Все BPM-01–14 завершены и имеют воспроизводимые логи/артефакты.
- Нет потери workflow history после restart/restore.
- Нет дублирования бизнес-эффекта при retry/replay.
- ProcessInstance/Definition/Task/Approval остаются в авторитетных Owner/Tenant БД.
- Temporal Persistence DB недоступна прикладным API и пользователям напрямую.
- Cross-tenant тесты и минимизация payload проходят.
- Workflow versioning и upgrade/rollback worker проверены.
- Никакая техническая история Temporal не подменяет Independent Audit.

## 5. Ограничения

PoC не подтверждает Production HA, multi-region, целевые RTO/RPO, нагрузку полного масштаба и окончательную политику retention. Эти проверки относятся к этапам 12/15 и PoC-HA-01. Любой провал критерия требует пересмотра Temporal selection или ограничения BPM scope до устранения причины.

[Technology Stack P1](../../04-technology-stack/10-p1-technology-baseline.md) · [BPM Platform](../../03-architecture/03-business-processes/03-bpm-platform.md)
