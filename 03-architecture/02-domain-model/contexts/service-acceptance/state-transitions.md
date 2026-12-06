# DP-12 Service Acceptance — переходы состояний

**Статус:** логическая state model (модель состояний); конкретные Permission, API и тесты — Not Run.

## 1. Acceptance Case

| Исходное состояние | Команда/условие | Целевое состояние | Гарантия |
|---|---|---|---|
| — | OpenAcceptanceCase | PendingReview | Основание и версия результата проверены |
| PendingReview | StartAcceptanceReview | InReview | Уполномоченный участник назначен |
| PendingReview / InReview | RequestAcceptanceClarification | ClarificationRequired | Замечания/вопросы зафиксированы |
| ClarificationRequired | ReceiveClarification / resubmitted revision | InReview | Сохраняется история исходных запросов и версий |
| InReview | AcceptResult | Accepted | Весь допустимый остаток принят атомарно |
| InReview | PartiallyAcceptResult | PartiallyAccepted | Договор разрешает; объём и остаток зафиксированы |
| InReview | RejectResult | Rejected | Мотивировка и объём/область отказа зафиксированы |
| InReview | ReturnResultForRework | ReworkRequired | Требования к исправлению и ссылка на результат сохранены |
| ReworkRequired | New WorkResult revision submitted | PendingReview | Новая revision связана с предыдущей; история не затирается; устойчивое acceptance_basis_id сохраняется для той же линии предъявления |
| Accepted / PartiallyAccepted | CorrectAcceptanceDecision | Corrected / Superseded | Только отдельное основание и полномочное решение; исходное сохраняется |
| Accepted / PartiallyAccepted | SubmitAcceptedVolume | HandoffPending | Устойчивый operation_id и Outbox |
| HandoffPending | HandoffConfirmed | HandoffConfirmed | DP-13 подтвердил приём передачи |
| HandoffPending | HandoffRejected | HandoffRejected | Причина сохранена; исправление/сверка без потери решения |
| HandoffPending | Unknown outcome | ReconciliationRequired | Нельзя создавать новый operation_id до сверки |

## 1.1. Переход при новой revision WorkResult

- DP-10 передаёт стабильный work_result_lineage_id и явный revision_change_scope.
- При нулевом принятом объёме новая revision может заменить рассматриваемую после проверки условий.
- При уже принятом объёме новая revision рассматривается только для непринятого остатка; accepted_quantity не сбрасывается.
- Изменение ранее принятого объёма требует отдельной корректировки решения и финансового последствия.
- Неизвестный или противоречивый revision_change_scope блокирует автоматическое рассмотрение и требует clarification/reconciliation.

## 1.2. Deemed Acceptance — отдельный условный поток

| Состояние/событие | Команда/условие | Результат | Ограничение |
|---|---|---|---|
| InReview | ValidSubmissionAndNoticeConfirmed | ReviewDeadlineRunning | Срок начинается только после выполнения договорных условий и доказанного уведомления |
| ReviewDeadlineRunning | DeadlineReached | DeemedAcceptanceCandidate | Только кандидат; истечение срока само по себе не является приёмкой |
| DeemedAcceptanceCandidate | ReconcileDeemedAcceptance | DeemedAcceptanceEligible / ReconciliationRequired | Проверяются применимая версия, адресат, доставка, deadline, objection window и полнота предъявления |
| DeemedAcceptanceEligible | RecordDeemedAcceptance | Accepted / PartiallyAccepted | Отдельное полномочное решение по точному scope и договорному основанию |
| ReviewDeadlineRunning / DeemedAcceptanceCandidate | RegisterAcceptanceObjection | InReview / Disputed | Квалифицируемое возражение блокирует deemed acceptance по соответствующему scope |
| Любое состояние до решения | NotificationUnknown / SubmissionInvalid | ReconciliationRequired | Нельзя выводить молчаливое согласие из неизвестной доставки или неполного предъявления |

## 2. Особые правила

- PartiallyAccepted не означает, что непринятый остаток автоматически отклонён; он остаётся в состоянии, определённом решением и договором.
- Rejected и ReworkRequired — разные исходы. Отклонение не предполагает автоматическую повторную подачу.
- Deemed acceptance (молчаливая приёмка) — отдельный способ фиксации решения, допустимый только при прямом договорном основании и доказанном выполнении условий.
- HandoffConfirmed не меняет Acceptance Decision; это состояние передачи в DP-13.
- Финансовый отказ не отменяет решение приёмки автоматически.
- Прекращение договора не удаляет уже принятые решения и не блокирует автоматически остаточные юридические/расчётные действия.

## 2.1. Жизненный цикл спора и апелляции

| Состояние | Команда/условие | Следующее состояние | Гарантия |
|---|---|---|---|
| — | OpenAcceptanceDispute | Open | Есть полномочие, срок, decision revision и точный scope |
| Open | RequestEvidence | EvidenceRequested | Запрос и срок сохранены |
| Open / EvidenceRequested | AssignDisputeReviewer | UnderReview | Проверена независимость по person_id и scope |
| UnderReview | ResolveAcceptanceDispute | Upheld / PartiallyUpheld / Overturned | Новое решение связано с исходным; история неизменяема |
| Open / EvidenceRequested | WithdrawDispute | Withdrawn | Отзыв не удаляет исходное Acceptance Decision |
| Upheld / PartiallyUpheld / Overturned | CloseDispute | Closed | Финансовые последствия передаются DP-13 отдельным контрактом |
| Любое состояние | Неизвестные/противоречивые доказательства | ReconciliationRequired | Нет автоматического выбора и изменения accepted quantity |

Апелляция создаёт отдельный связанный процесс рассмотрения и не меняет исходное решение до принятия самостоятельного результата по применимым правилам. Сам факт спора не устанавливает финансовый hold.

## 2.2. Частичные финансовые handoff

Каждое принятое решение/scope, передаваемое в DP-13, имеет отдельный operation_id. HandoffPending, HandoffConfirmed, HandoffRejected и ReconciliationRequired ведутся отдельно для каждой операции. Корректировка подтверждённой передачи выполняется отдельным compensating handoff с original_operation_id; исходная операция и её результат сохраняются.

## 3. WorkResult lifecycle независим

WorkResult Submitted/Corrected/Withdrawn остаётся под управлением DP-10. Acceptance Case ссылается на точную revision и не копирует/не изменяет состояние WorkResult. Новая версия результата не переписывает ранее принятое количество; переход по открытым делам определяется отдельным правилом.