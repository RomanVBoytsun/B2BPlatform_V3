# Проект тестовых данных для VT-01–108

**Статус:** Test Data Design Draft (Проект набора тестовых данных). Наборы синтетические; реальные документы, внешние реестры и персональные данные не используются. Создание и исполнение фикстур не выполнено.

Связанные документы: [реестр VT](24-ddd-verification-register.md), [базовые сценарии](29-core-vt-test-specifications.md), [профильные сценарии](28-profiled-vt-test-specifications.md), [шаблон протокола](30-vt-evidence-record-template.md).

## 1. Принципы формирования

1. Все идентификаторы тестовые, непрозрачные и не совпадают с реальными идентификаторами организаций/вагонов/договоров.
2. Для каждого набора фиксируется fixture_id, версия, контрольная сумма, дата генерации и сценарий очистки/восстановления.
3. Время задаётся в UTC; локальная зона добавляется только если это предмет теста. Интервалы полуоткрытые [start,end).
4. Каждая фикстура содержит исходное состояние, ожидаемые переходы, уникальные бизнес-ключи, ключи доставки и связи между объектами.
5. Для повторов обязательно иметь: одинаковый command_id; новый command_id при том же business_operation_id; одинаковый внешний event_id; тот же внешний ID с изменённым payload.
6. Для гонок заранее определяются барьеры и ожидаемые два порядка commit. Случайный параллелизм без управляемой синхронизации не считается воспроизводимым тестом.
7. Никакие численные SLA, юридические полномочия, права собственности, вместимость реального оператора или реестровые сведения не выдумываются. Значения ниже — только тестовые параметры.

## 2. Базовые фикстуры

### D-01 — договор и юридическое основание

| Поле | Синтетическое значение / правило |
|---|---|
| tenant_id | TENANT-A |
| organization_id | ORG-A |
| counterparty_id | ORG-B |
| contract_id | CONTRACT-TEST-001 |
| contract_type | CT-002–013 по сценарию |
| contract_version | 1 |
| position_id | POSITION-001 |
| legal_status | Effective (тестовое состояние) |
| effective_from | 2026-01-01T00:00:00Z |
| effective_to | 2027-01-01T00:00:00Z |
| role mapping | Явно задать для конкретного CT; не использовать универсальную пару заказчик/исполнитель |

Создавать отдельные варианты: действующий договор; истёкший договор; приостановленный; прекращённый с остаточным обязательством; изменённая версия; конфликт двух локальных записей.

### D-02 — субъект, полномочие и Grant

| Поле | Синтетическое значение / правило |
|---|---|
| principal_id | USER-A |
| employment_id | EMP-A |
| authority_id | AUTH-A |
| entitlement_id | ENT-A |
| grant_id | GRANT-A |
| resource_scope | CONTRACT-TEST-001 / RESOURCE-TEST-001 |
| actions | Только действия, нужные конкретному VT |
| valid_from/to | Явный тестовый период |
| state variants | Active, Expired, Revoked, Missing, Ambiguous |

Создавать независимый Grant на втором договоре, чтобы проверить отсутствие каскадного отзыва независимого основания.

### D-03 — документ и публикация

| Поле | Синтетическое значение / правило |
|---|---|
| document_id | DOC-TEST-001 |
| version | V1, V2 |
| publication_id | PUB-TEST-001 |
| grant_id | Ссылка на D-02 |
| state | Draft, Published, Replaced, Withdrawn |
| checksum | Стабильная тестовая контрольная сумма |
| transfer_id | TRANSFER-001 |

Не использовать реальные подписанные документы. Для VT-05–08 подготовить ссылку с действующим доступом, снятую публикацию, заменённую версию, чужой документ и активную передачу.

### D-04 — актив и идентичность вагона

| Поле | Синтетическое значение / правило |
|---|---|
| wagon_id | WAGON-TEST-001 |
| external_id | EXT-WAGON-A-001 |
| namespace/source | SOURCE-A |
| identity_version | 1 |
| valid_from/to | Период действия внешнего номера |
| state variants | Unique, Duplicate, Renumbered, Conflicting |

Для конфликтов использовать два разных WagonId с совпадающим external_id либо две версии/источника с несовместимыми характеристиками. Не объединять их фикстурой заранее.

### D-05 — интервалы, резерв и площадка

| Поле | Синтетическое значение / правило |
|---|---|
| resource_id | WAGON-TEST-001 или YARD-ZONE-001 |
| interval A | [2026-06-01T00:00Z, 2026-06-05T00:00Z) |
| interval B adjacent | [2026-06-05T00:00Z, 2026-06-08T00:00Z) |
| interval C overlap | [2026-06-04T23:00Z, 2026-06-06T00:00Z) |
| operation_type | Provision, Rent, Repair, Cleaning, Transport, Storage |
| compatibility | Внешняя тестовая матрица, утверждённая для теста |
| authority_scope | Явно указать локальный scope; не моделировать глобальный scope без решения |

Для площадки создать capacity=100, occupancy=65, active reservations=20; две конкурентные заявки по 10. При переходе резерв→факт один и тот же объём не должен учитываться дважды.

### D-06 — право, титул и обременение

| Поле | Синтетическое значение / правило |
|---|---|
| right_id | RIGHT-TEST-001 |
| resource_id | WAGON-TEST-001 |
| right_type | Ownership / Use / Disposition |
| evidence_id | EVIDENCE-TEST-001 |
| source_id | SYNTHETIC-SOURCE-A |
| version | 1 |
| valid_from/to | Явный тестовый период |
| encumbrance | None / Active / Expired |
| verification_state | Confirmed / Revoked / Unknown / Conflict |

Synthetic source не имитирует реальную юридическую силу. Внешний источник, его юридический статус и полномочия доступа должны быть отдельным условием допуска.

### D-07 — профильная операция, результат и финансовый эффект

| CT | Тестовые объекты |
|---|---|
| CT-002 | TransportationOrder, ShipmentReference, TransportMilestone, ServiceResult |
| CT-003 | ForwardingInstruction, ForeignLeg, ForwardingEvidence, ServiceResult |
| CT-012 | ProvisionOrder, ProvisionFact, ReleaseRecord, ReservationRef |
| CT-004 | RepairOrder, RepairVisit, DefectReport, RepairWorkLine, RepairResult |
| CT-008 | CleaningOrder, CleaningVisit, TreatmentOperation, QualityCheck, CleaningResult |
| CT-006 | LeasingContract, LeaseSchedule, AssetHandover, OwnershipTransferFact |
| CT-007 | WagonRentInContract, RentPeriod, HandoverRecord, ReturnRecord, RentCharge |
| CT-013 | WagonRentOutContract, AvailabilityReservation, HandoverRecord, ReturnRecord, RentReceivable |
| CT-009 | WagonSaleContract, SaleLot, AssetTitleEvidence, HandoverRecord, OwnershipTransferFact |
| CT-005 | StorageOrder, StoragePlacement, YardOccupancyFact, PlacementMove, ReleaseFact, StorageCharge |
| CT-010 | ScrapSaleContract, ScrapBatch, WeighingRecord, QualityAssessment, ScrapHandover, ScrapSettlement |
| CT-011 | DisposalOrder, DisposalPermitReference, DisposalStage, RecoveredMaterialBatch, WasteTransferRecord, DisposalResult |

Для каждого объекта задавать business_operation_id, command_id, event_id, source_event_id, aggregate_version, occurred_at, recorded_at, payload_hash. Финансовый бизнес-ключ составлять по договорному основанию, виду начисления и периоду/единице; не использовать message_id как единственный ключ.

### D-08 — SLA профиль, измерение и временная воспроизводимость

| Поле | Синтетическое значение / правило |
|---|---|
| sla_profile_id / revision | SLA-PROFILE-TEST-001 / 1 |
| measurement_id | SLA-MEASUREMENT-TEST-001 |
| contract_id / version / position_id | CONTRACT-TEST-014 / V1 / POSITION-SLA-001 |
| calendar_id / version | CALENDAR-TEST-001 / V1 |
| rule_set_version / algorithm_version | RULESET-1 / ALGORITHM-1 |
| timezone_id / tzdb_version | Явно заданные тестовые значения; системная зона не подставляется молча |
| source_system / source_event_id / source_revision | SOURCE-TEST / EVENT-001 / 1; варианты duplicate, late, corrected |
| occurred_at / recorded_at | Разные UTC значения для позднего события; оба сохраняются |
| aggregate_version / calculation_revision | Начальная версия и последовательные редакции расчёта |
| pause_id / reason / interval | PAUSE-001, договорно допустимая причина, полуоткрытый интервал |
| breach_id / escalation_policy_revision / level | BREACH-001 / POLICY-1 / L1 |
| operation_id / business_key / payload_hash | Устойчивые ключи операции и содержимого; тот же ключ с иным hash — конфликт |

Варианты фикстуры: повтор с тем же payload; тот же внешний ключ с изменённым payload; позднее событие; исправление с новой source_revision; два пересчёта; пауза против завершения; новая договорная/календарная версия; breach, снимаемый следующим расчётом; сбой после commit до публикации. Значения искусственные и не имеют юридического смысла.

### D-09 — SLA Calendar и воспроизводимость календарной арифметики

| Поле | Синтетическое значение / правило |
|---|---|
| calendar_id / revision | CALENDAR-TEST-001 / REV-1 |
| mode | Business Hours либо явно выбранный 24x7 |
| timezone_id | IANA zone ID; фиксированный UTC offset не заменяет его |
| weekly_schedule | Дни недели и локальные интервалы; overnight и соседние окна |
| exception_set_id / revision | HOLIDAY-TEST-001 / REV-1 |
| date_override | Closed либо SpecialHours, заменяющие недельное расписание даты |
| dst_policy | Явный fold/offset для неоднозначного времени; несуществующее локальное время отклоняется |
| tzdb_version / compiler_version | Зафиксированные версии для конкретного snapshot |
| snapshot_id / hash / coverage | Устойчивый ID, checksum и покрываемый UTC период |
| pause_intervals | Несколько подтверждённых интервалов, включая overlap и интервал вне рабочих часов |
| measurement_start/end | UTC instants; интервалы [start,end) |
| calculation_precision / rounding | Без промежуточного округления; финальное правило отображения закреплено отдельно |

Варианты D-09: обычная рабочая неделя; overnight; 24x7; Closed; SpecialHours; конфликт исключений; DST fold/gap; перекрывающиеся паузы; обновлённая tzdb после snapshot. Все данные синтетические.

### D-10 — SLA Metric, исходные события и циклы

| Поле | Синтетическое значение / правило |
|---|---|
| contract_id / version / position_id | CONTRACT-TEST-014 / V1 / POSITION-SLA-001 |
| sla_profile_id / revision | SLA-PROFILE-TEST-001 / REV-1 |
| incident_id / service_request_id | INCIDENT-TEST-001 / REQUEST-TEST-001 |
| work_item_id / task_id | WORKITEM-TEST-001 / TASK-TEST-001 |
| metric_code | REACTION / WORK_START / RESTORATION / WORKAROUND / RESOLUTION |
| source_event_id / revision | EVENT-001..N / source revision |
| occurred_at / recorded_at | Отдельные UTC instants, включая позднюю доставку |
| actor_id / authority_ref | Синтетический субъект и подтверждение полномочий |
| subject_correlation | Связь Incident/Request → WorkItem → metric measurement |
| cycle_no | 1, 2 для договорно разрешённого reopen |
| priority / target_revision | Приоритет на старте и последующая версия цели, если договор разрешает |
| evidence_ref | Синтетическая ссылка на подтверждение acknowledgement/workaround/restoration/resolution |

Варианты: acceptance без acknowledgement; назначение без начала работы; Task started без WorkItemStarted; workaround без ServiceRestored; IncidentResolved без IncidentResolutionVerified; один restoration event с несколькими похожими incident IDs; reopen после закрытия; merge двух инцидентов; изменение приоритета. Все данные синтетические.

### D-11 — SLA Event Contract: авторитетность, доказательства и время

| Поле | Синтетическое значение / правило |
|---|---|
| event_id / event_type / schema_version | EVENT-TEST-001 / ServiceRestored / 1 |
| source_system / source_event_id / source_revision | DP10-TEST / SOURCE-EVENT-001 / 1 |
| aggregate_type/id/version | Incident / INCIDENT-TEST-001 / 4 |
| owner_scope / tenant_id | Явный Owner scope либо один тестовый tenant; смешение запрещено |
| contract_id/version/position_id | CONTRACT-TEST-014 / V1 / POSITION-SLA-001 |
| subject_type/id / linked_work_item_id | Incident / INCIDENT-TEST-001 / WORKITEM-TEST-001 |
| occurred_at / recorded_at / received_at | Разные UTC instants; варианты missing, future, late |
| actor_ref / authority_decision_ref | Синтетический актор и подтверждение полномочий |
| evidence_ref / version / checksum / ACL | EVIDENCE-TEST-001 / REV-1 / HASH-1 / ACL-TEST-1 |
| supersedes_event_id/revision / reason_code | Ссылка на исходную редакцию и код исправления |
| metric_mapping_revision | Явная редакция mapping; default fan-out отсутствует |

Варианты D-11: чужой tenant; неизвестный source; нет authority; отсутствующее/недоступное evidence; изменённый checksum; отсутствующее/будущее время; поздняя доставка; correction revision; повтор с тем же hash; конфликт payload; ложная корреляция; одно событие на несколько метрик без явного mapping. Все данные синтетические.
### D-12 — SLA Source Authority и confirmation policy

| Поле | Синтетическое значение / правило |
|---|---|
| source_class | PERFORMER / TRUSTED_MONITORING / CUSTOMER / INDEPENDENT_VERIFIER |
| source_system / connector_id | Зарегистрированный либо неизвестный тестовый connector |
| probe_id / rule_revision / observation_window | MONITOR-TEST-01 / RULE-REV-1 / согласованное окно |
| metric_mapping_revision / confirmation_mode | METRIC-MAP-REV-1 / single_authoritative, dual_confirmation, monitoring_window или manual_verification |
| allowed_source_classes | Явный набор разрешённых классов для тестовой метрики |
| actor_ref / authority_decision_ref | Разные/одинаковые субъекты, действующее/отозванное полномочие |
| separation_of_duties | Исполнитель не может подтвердить собственную независимую проверку |
| evidence_ref / checksum / evidence_type | Доступное, отсутствующее, изменённое и отозванное доказательство |
| decision_state / reason_code | AcceptedForMeasurement / PendingConfirmation / RejectedForSLA / QuarantinedForReview |

Варианты D-12: исполнитель и проверяющий одно лицо; неизвестный connector; неподходящая probe revision; доступность без доказательства устранения первопричины; двойное подтверждение одним субъектом; подтверждение клиента без tenant authority; конфликтующие подтверждения; отзыв источника после применения. Все данные синтетические.

### D-13 — SLA Pause, Exception, Breach и Escalation

| Поле | Синтетическое значение / правило |
|---|---|
| measurement_id / metric_code | SLA-MEASUREMENT-TEST-001 / RESTORATION |
| pause_id / reason_code / requested_by | PAUSE-001 / CONTRACT_REASON_01 / ACTOR-REQUESTER |
| approval_actor / authority_ref | ACTOR-APPROVER / AUTH-DECISION-001; варианты self-approval и invalid grant |
| requested_at / approved_at / effective_from / effective_to | UTC instants; варианты retrospective approval и open interval |
| maximum_duration / next_review_at | Ограниченный интервал и срок пересмотра |
| evidence_ref / checksum | EVIDENCE-PAUSE-001 / HASH-PAUSE-1 |
| exception_id / exception_type / target_event | EXCEPTION-001 / CONTRACTUAL_EVENT_EXCLUSION / EVENT-001 |
| calculation_revision / breach_id | CALC-1..N / BREACH-001 |
| escalation_policy_revision / level / recipient_scope | ESC-POLICY-1 / L1 / TENANT-TEST-01 |
| notification_id / delivery_state | NOTIFICATION-001 / Raised, Delivered, Acknowledged, Failed, Superseded |
| dispute_id / reason_code | DISPUTE-001 / CONFLICTING_EVIDENCE |

Варианты D-13: неутверждённая пауза; недопустимое основание; self-approval; retrospective approval; перекрывающиеся паузы; maximum duration; Calendar Exclusion рядом с Pause/Exception; Exception после breach; поздний stop event у границы breach; повтор escalation; dispute без остановки SLA. Все данные синтетические.

### D-14 — SLA Assessment и Financial Consequence handoff

| Поле | Синтетическое значение / правило |
|---|---|
| contract_id / version / position_id | CONTRACT-TEST-014 / V1 / POSITION-SLA-001 |
| measurement_id / calculation_revision | MEASUREMENT-001 / CALC-REV-2 |
| assessment_status / breach_status | Final / Breached; варианты PendingConfirmation, Disputed, ClearedByRecalculation |
| acceptance_id / acceptance_revision / accepted_quantity | ACCEPTANCE-001 / REV-1 / отдельный объём DP-12 |
| acceptance_policy_ref | Явное включение/невключение SLA как критерия приёмки |
| consequence_eligibility / formula_ref | Eligible / FORMULA-REF-01; варианты not eligible и disputed |
| currency / cap / floor / rounding_rule | Определяется DP-13 по договорной версии; тестовые значения синтетические |
| financial_document_id / original_document_id | FIN-DOC-001 / исходный документ для корректировки |
| correction_reference / business_operation_id | CORR-001 / устойчивый идемпотентный ключ |
| settlement_status / fulfilment_status | Финансовый статус отдельно от статуса WorkItem/Incident |

Варианты D-14: SLA breach при отсутствии acceptance rule; SLA result не влияет на accepted quantity; финальное начисление при disputed assessment; позднее снятие breach после документа; несколько метрик и общий cap; повторная доставка IC-09; информационный IC-10 не закрывает исполнение. Все данные синтетические; суммы и формулы не задают реальных договорных условий.

## 3. Наборы по семействам испытаний

| Семейство | Фикстуры | VT |
|---|---|---|
| Полномочия и Grant | D-01, D-02 | VT-01–04 |
| Документы и публикации | D-01–03 | VT-05–08 |
| Идентичность вагона | D-04 | VT-09–11 |
| Титул и обременение | D-01, D-04, D-06 | VT-12–15 |
| Доступность | D-01, D-04, D-05 | VT-16–19 |
| Вместимость площадки | D-04, D-05 | VT-20–23 |
| Двусторонние записи и изоляция | D-01–03 | VT-24–27 |
| Приёмка и финансы | D-01, D-07 | VT-28–32 |
| Архитектура/среда | Версионированные DSL, CI, конфигурация, нагрузочный профиль | VT-33–38 |
| Профильные договорные операции | D-01, D-04–07 | VT-39–61 |
| SLA Management / транзакции | D-01, D-08 | VT-62–68 |
| SLA Calendar / календарная арифметика | D-01, D-09 | VT-69–73 |
| SLA Metric / события DP-10 и корреляция циклов | D-01, D-08, D-10 | VT-74–80 |
| SLA Event Contract / authority, evidence, time и correlation | D-01, D-08, D-10, D-11 | VT-81–86 |
| SLA Source Authority / confirmation policy | D-01, D-08, D-11, D-12 | VT-87–92 |
| SLA Pause / Exception / Breach / Escalation | D-01, D-08, D-12, D-13 | VT-93–101 |
| SLA Acceptance / Financial Settlement handoff | D-01, D-08, D-10, D-14 | VT-102–108 |

## 4. Обязательные варианты данных

Для каждого семейства предусмотреть:
- валидный исходный объект;
- отсутствующее/неполное основание;
- просроченную или отозванную версию;
- конфликт источников;
- повтор с тем же ID доставки;
- повтор с новым ID доставки, но тем же бизнес-основанием;
- тот же внешний ключ с изменённым payload;
- конкурентные операции по одной версии;
- позднее событие;
- сбой до commit;
- сбой после commit до подтверждения.

## 5. Контрольные численные сценарии

Все числа ниже являются искусственными тестовыми значениями:
- VT-20: вместимость 100; факт 65; резерв 20; две заявки по 10; доступный остаток 15.
- VT-28: предъявлено 100; две конкурентные частичные приёмки 70 и 50; допустима только одна фиксация без автоматического уменьшения запроса.
- VT-17: два смежных полуоткрытых интервала не пересекаются; отдельный интервал с часовым пересечением проверяется как overlap.
- Идемпотентность: повторный delivery_id и новый delivery_id при том же business_operation_id не создают второй бизнес-эффект.

## 6. Сборка и хранение фикстур

- Хранить фикстуры в тестовом контуре/репозитории тестов, не в нормативной DDD-спецификации.
- Каждому набору присваивать версию и checksum; изменение набора требует истории изменений.
- Данные должны генерироваться повторяемо и очищаться транзакционно либо отдельной процедурой без удаления аудита.
- Секреты, реальные ПДн и документы клиентов не включать.
- Интеграционные заглушки помечать явно; их ответы не являются доказательством достоверности реального источника.
- Перед исполнением теста сверить набор с владельцем инварианта и ответственным за тестовый контур.

## 7. Вывод и статус

Логическая модель данных для синтетических тестовых фикстур определена по семи наборам D-01–D-14. Это спецификация данных, не сами сгенерированные фикстуры и не результат тестирования. Создание файлов фикстур, миграций, тестовых пользователей и интеграционных заглушек требует реализации тестового стенда.

**Статус:** Data Design Ready for Review / Fixtures Not Created / VT-01–108 Not Run.
