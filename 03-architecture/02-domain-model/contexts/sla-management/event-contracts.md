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

## 7. Авторитетность источников и политика подтверждения

### 7.1. Разделение ролей

DP-10 владеет исходным фактом исполнения и его жизненным циклом. DP-09 владеет договорной политикой допустимых источников и подтверждений для конкретной метрики и версии условий. DP-11 проверяет соответствие события этой политике и решает, можно ли применить его к SLA Measurement. DP-12 независимо принимает WorkResult и объём; подтверждение SLA-события не является приёмкой.

Внешний мониторинг не пишет напрямую в DP-11. Его сигнал поступает через доверенный адаптер в DP-10, где фиксируются происхождение, нормализованный факт и версия правила наблюдения. DP-10 остаётся авторитетным поставщиком события для DP-11.

### 7.2. Классы источников

| Класс | Типовые события | Допустимое подтверждение | Ограничения |
|---|---|---|---|
| Исполнитель (Performer Assertion) | WorkItemStarted, WorkaroundProvided | Аутентифицированный сотрудник/сервисная учётная запись с полномочием и доказательством | Заявление исполнителя не считается независимой проверкой |
| Автоматизированный мониторинг (Trusted Monitoring) | ServiceRestored, доступность функции | Доверенный connector, зарегистрированный источник, версия probe/rule, наблюдения и окно устойчивости | Подтверждает только измеряемый технический критерий, не первопричину и не приёмку |
| Клиент (Customer Confirmation) | Acknowledgement, подтверждение доступности/результата | Аутентифицированный представитель клиента с актуальными полномочиями и привязкой к предмету | Молчание не считается подтверждением, если договор прямо не устанавливает иной механизм |
| Независимый проверяющий (Independent Verifier) | ServiceRestored, IncidentResolutionVerified | Уполномоченный субъект, не являющийся исполнителем проверяемого действия, с методом и результатом | Независимость проверяется по actor/assignment/segregation policy, а не по названию роли |

Класс источника не является универсальным рейтингом доверия. Допустимые классы, комбинации и минимальные доказательства задаются DP-09 в применимой ContractVersion/Position и SLA Profile Revision.

### 7.3. Политика подтверждения на уровне метрики

Каждая metric mapping revision содержит:
- allowed_source_classes и допустимые source_system/connector IDs;
- confirmation_mode: single_authoritative, dual_confirmation, monitoring_window либо manual_verification;
- required_actor_authority и ограничения на self-verification;
- required_evidence_types и правила доступности/целостности;
- verification_method / result predicate;
- observation_window и устойчивость сигнала, если применяется мониторинг;
- допустимое рассогласование occurred_at/recorded_at и правило доверия к event time;
- effective interval, contract/profile revision и версию политики.

single_authoritative допускает один договорно установленный источник. dual_confirmation требует две разные роли/источника, определённые договором. monitoring_window требует выполнения согласованного технического условия в заданном окне. manual_verification требует уполномоченного проверяющего и доказательства метода/результата.

Ни один режим не подразумевается по умолчанию: отсутствие политики означает NotEligibleForSLA, а не автоматический выбор исполнителя или мониторинга.

### 7.4. Проверки DP-11 при приёме события

1. Проверить источник/connector по allowlist применимой политики и целостность подписи/транспортной аутентификации, если она предусмотрена.
2. Проверить owner_scope/tenant_id, contract_id/version/position, subject correlation и разрешённый event-to-metric mapping.
3. Проверить actor authority, Employment/Grant и запрет self-verification, если требуется независимое подтверждение.
4. Проверить evidence type, version, checksum, доступность по ACL и соответствие verification predicate.
5. Для мониторинга проверить probe/rule version, сигналы, длительность окна и отсутствие запрещённого состояния в окне.
6. Проверить event-time, допустимое рассогласование и source revision; недостоверное событие направить в quarantine.
7. Зафиксировать decision: AcceptedForMeasurement, PendingConfirmation, RejectedForSLA или QuarantinedForReview, reason_code, policy revision и ссылки на источники.

PendingConfirmation не останавливает таймер. Measurement останавливается только когда выполнено полное договорное условие. Отсутствие подтверждения само по себе не означает breach или паузу.

### 7.5. Независимость и запрет подмены

- Исполнитель может заявить о восстановлении, но не подтверждает собственную независимую проверку.
- Клиентское подтверждение SLA не равно Service Acceptance и не изменяет решение DP-12.
- Мониторинг доступности не подтверждает устранение первопричины, если его сигналы этого не доказывают.
- WorkItemCompleted, WorkResultSubmitted и IncidentResolved не заменяют отдельные SLA control events.
- Противоречивые подтверждения сохраняются для сверки; автоматический выбор источника без договорного правила запрещён.
- Все решения и исправления аудируются; отзыв полномочия/источника инициирует новую оценку текущих измерений по versioned policy, не стирая историю.

**Открытые вопросы:** договорные source classes и confirmation modes по каждому CT-014 service type; перечень доверенных monitoring connectors и критерии probe; observation window; полномочия клиентских ролей и независимых проверяющих; порог event-time skew; процесс разрешения конфликтующих подтверждений.

## 8. Отказные состояния

DP-11 не применяет событие к SLA Measurement, если отсутствует точная корреляция, договорное основание, разрешённый mapping, обязательное доказательство, актуальный scope или валидный event time. Результат — RejectedForSLA либо QuarantinedForReview с причиной и ссылкой на исходное событие; исходное событие DP-10 не удаляется и не изменяется.

**Открытые вопросы:** допустимое рассогласование occurred_at/recorded_at; перечень допустимых источников мониторинга; требования к независимому подтверждению восстановления; договорные критерии окончательного устранения по типам услуг; ACL/evidence transport; сроки хранения и replay.
