# DP-10 → DP-11 — контракт контрольных событий SLA

**Статус:** логический контракт событий и требований к доказательствам. Типоспецифичные схемы JSON/AsyncAPI, интеграционные адаптеры и реализация — Not Run. События ниже являются кандидатами DP-10, пока не утверждены владельцем Service Fulfilment.

## 1. Назначение и границы

DP-10 Service Fulfilment — единственный владелец фактов исполнения и исходных событий. DP-11 SLA Management — потребитель событий, который сопоставляет их с явно разрешёнными метриками применимой версии договора и выполняет измерение. DP-11 не создаёт, не исправляет и не подтверждает исходное событие от имени DP-10.

SLA Profile Revision (DP-11) ссылается на ContractVersion/Position и содержит разрешённый mapping: metric_code, subject type, start/stop event type, predicate, источник/authority class, evidence requirement, calendar and pause policy. Отсутствие mapping означает, что событие не влияет на измерение.

## 2. Общий envelope (обязательные поля)

| Поле | Требование |
|---|---|
| event_id | Уникальный идентификатор события в DP-10 |
| event_type / schema_version | Тип события и неизменяемая версия схемы |
| source_system / source_event_id / source_revision | Идентичность исходного факта у владельца; revision увеличивается при исправлении |
| aggregate_type / aggregate_id / aggregate_version | Авторитетный агрегат DP-10 и версия после фиксации события |
| operation_id / business_operation_id | Идентификаторы команды и бизнес-операции, если применимы |
| contract_id / contract_version / position_id | Договорное основание; ссылки не заменяют актуальную проверку DP-09 |
| owner_scope / tenant_id | Хозяйственный контур; tenant_id обязателен для Tenant Business |
| subject_type / subject_id | Непосредственный объект события: ServiceRequest, Incident или WorkItem |
| correlation_id / causation_id | Причинная цепочка, не ключ предметного сопоставления |
| occurred_at / recorded_at | Предметное UTC-время события и время его фиксации DP-10; хранятся раздельно |
| actor_ref / authority_decision_ref | Субъект/система-инициатор и подтверждение полномочий, где требуется |
| evidence_refs[] | Ссылки на доказательства с типом, владельцем, версией, checksum и ACL reference |
| payload_hash | Контроль целостности канонического payload |

event_id идентифицирует сообщение DP-10; source_event_id + source_revision идентифицирует предметный факт/редакцию. Transport message ID не является бизнес-ключом. DP-11 сохраняет исходный envelope или неизменяемую ссылку на него.

## 3. Типоспецифичные payload

| Event | Обязательные предметные атрибуты | Что событие подтверждает | Чего не подтверждает |
|---|---|---|---|
| ServiceRequestRegistered | service_request_id, service_position_ref, request_type, registered_by, registration_channel | Регистрацию запроса | Принятие обязательства, реакцию или начало работ |
| IncidentRegistered | incident_id, service_position_ref, incident_type, impact_scope, reported_by, detection/source | Регистрацию инцидента | Причину, ответственность Исполнителя, начало работ или SLA-паузу |
| ServiceRequestAcknowledged / IncidentAcknowledged | subject_ref, acknowledged_by, acknowledgement_kind, response_note_ref (если требуется договором) | Явное подтверждение получения/реакции | Принятие к исполнению, назначение исполнителя или начало работ |
| WorkItemStarted | work_item_id, obligation_ref, started_by, work_start_kind, linked_subject_refs[] | Фактическое начало квалифицируемой работы | Реакцию, восстановление услуги или окончательное устранение |
| WorkaroundProvided | incident_id, workaround_id, provided_by, workaround_description_ref, scope/limitations, validation_state | Предоставление временного обходного решения | Восстановление полного сервиса или устранение первопричины |
| ServiceRestored | incident_id, restored_service_scope, restored_by/source, verification_method, verification_result, observed_at, evidence_ref | Подтверждённое восстановление согласованной функции услуги | Окончательное устранение первопричины |
| IncidentResolutionVerified | incident_id, resolution_ref, verified_by/source, verification_method, verification_result, verified_at, evidence_ref | Подтверждённое окончательное устранение по договорному критерию | Приёмку WorkResult или отсутствие будущего повторного инцидента |

Поля конкретной схемы уточняются по CT/услуге. Неприменимые поля нельзя заполнять фиктивными значениями; схема должна обозначать условную обязательность.

## 4. Правила авторитетности и доказательств

1. Событие публикуется только после локального commit авторитетного агрегата DP-10; Outbox фиксируется в той же транзакции.
2. Actor должен иметь актуальные Account/Employment и полномочия в owner_scope/tenant_id. Для автоматического источника указываются service identity, доверенный connector/source и правило верификации.
3. Доказательство должно быть доступно DP-11 по отдельной проверке ACL и оставаться адресуемым по версии/checksum; наличие ссылки не означает автоматическую доступность содержимого.
4. Workaround требует записи самого решения и его области/ограничений; ServiceRestored требует отдельного результата проверки услуги; IncidentResolutionVerified требует отдельного критерия верификации и результата проверки.
5. События восстановления и устранения не выводятся из WorkItemCompleted, TaskCompleted, WorkResultSubmitted, закрытия заявки или таймера мониторинга без утверждённого договорного mapping и источника.
6. DP-11 проверяет совпадение subject, scope, contract position, source authority, metric mapping, event type и predicates. Совпадение по тексту, времени или похожему номеру недостаточно.
7. Если событие должно завершить несколько метрик, это перечисляется в mapping каждой метрики; автоматического fan-out нет.

## 5. Время, исправления и повторная доставка

- occurred_at — время фактического события, зафиксированное авторитетным источником; recorded_at — время его регистрации в DP-10. Для SLA-арифметики используется occurred_at после проверки допустимости источника/предела рассогласования.
- Событие из будущего, без timezone/однозначного instant или с недостоверным временем не закрывает метрику автоматически; оно переводится в quarantine/dispute.
- Исправление создаёт новую source_revision с ссылкой supersedes_event_id/revision, reason_code, corrected_by и evidence; исходная редакция неизменяема.
- Повтор идентичного source_event_id + source_revision + payload_hash идемпотентен. Тот же ключ с другим hash — конфликт, а не обновление.
- Позднее событие вызывает новую calculation_revision; ранее опубликованные оценки остаются исторически доступными и при необходимости выпускается корректирующее событие.
- DP-11 сохраняет source event identity, occurred_at/recorded_at, received_at, mapping revision, decision outcome и reason code.

## 6. Отказные состояния

DP-11 не применяет событие к SLA Measurement, если отсутствует точная корреляция, договорное основание, разрешённый mapping, обязательное доказательство, актуальный scope или валидный event time. Результат — RejectedForSLA либо QuarantinedForReview с причиной и ссылкой на исходное событие; исходное событие DP-10 не удаляется и не изменяется.

**Открытые вопросы:** допустимое рассогласование occurred_at/recorded_at; перечень допустимых источников мониторинга; требования к независимому подтверждению восстановления; договорные критерии окончательного устранения по типам услуг; ACL/evidence transport; сроки хранения и replay.
