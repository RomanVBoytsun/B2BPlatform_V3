# CT-014 — команды и доменные события

[DDD-паспорт](README.md) · [Нормативная спецификация CT-014](../../02-contract-model/07-it-outsourcing-contract.md) · [Переходы состояний](state-transitions.md)

![Команда, проверка и доменное событие](../../../diagrams/ct-014/ct-014-ddd-command-event.svg)

Команда выражает намерение; событие фиксирует совершившийся бизнес-факт. Команда обрабатывается авторитетным владельцем данных после проверки полномочий и инвариантов. Отказ не публикуется как успешный факт; причина и аудит сохраняются по применимой политике.

## Единый реестр команд и событий

Перечень объединяет основной набор из 38 пар и 16 дополнительных концептуальных операций. Он не является исчерпывающим API-контрактом. Имена требуют технической детализации и не заменяют нормативные правила CT-014.

| Область | Команда | Доменное событие | Примечание |
|---|---|---|---|
| Contract Management | RegisterContract | ContractRegistered | Основная |
| Contract Management | ActivateContract | ContractActivated | Основная; не заменяет юридический факт вступления в силу |
| Contract Management | AddServicePosition | ServicePositionAdded | Основная |
| Contract Management | AmendServicePosition | ServicePositionAmended | Основная |
| Contract Management | TerminateContract | ContractTerminated | Основная |
| Contract Management | SubmitContractForVerification | ContractSubmittedForVerification | Дополнительная |
| Contract Management | ReturnContractForClarification | ContractReturnedForClarification | Дополнительная |
| Contract Management | CancelContractPreparation | ContractPreparationCancelled | Дополнительная |
| Contract Management | ConfirmContractRegistration | — | Альтернативное имя RegisterContract, не отдельная команда и не новый юридический факт |
| Service Fulfilment | RegisterRequest | RequestRegistered | Основная |
| Service Fulfilment | AcceptRequest | RequestAccepted | Основная |
| Service Fulfilment | RejectRequest | RequestRejected | Основная |
| Service Fulfilment | RegisterIncident | IncidentRegistered | Основная |
| Service Fulfilment | RegisterChange | ChangeRegistered | Основная |
| Service Fulfilment | GeneratePlannedWorkItem | WorkItemGenerated | Основная |
| Service Fulfilment | AssignWorkItem | WorkItemAssigned | Основная |
| Service Fulfilment | StartWorkItem | WorkItemStarted | Основная |
| Service Fulfilment | CompleteWorkItem | WorkItemCompleted | Основная |
| Service Fulfilment | CancelWorkItem | WorkItemCancelled | Основная |
| Service Fulfilment | CreateTask | TaskCreated | Основная |
| Service Fulfilment | AssignTask | TaskAssigned | Основная |
| Service Fulfilment | BlockTask | TaskBlocked | Основная |
| Service Fulfilment | ResumeTask | TaskResumed | Основная |
| Service Fulfilment | CompleteTask | TaskCompleted | Основная |
| Service Fulfilment | SubmitWorkResult | WorkResultSubmitted | Основная |
| Service Fulfilment | CorrectWorkResult | WorkResultCorrected | Основная |
| Service Fulfilment | MarkWorkItemReady | WorkItemReadied | Дополнительная |
| Service Fulfilment | GenerateRequestedWorkItem | WorkItemGenerated | Дополнительный сценарий генерации по запросу; общий факт генерации |
| Service Fulfilment | ReassignTask | TaskReassigned | Дополнительная |
| Service Fulfilment | StartTask | TaskStarted | Дополнительная |
| Service Fulfilment | CancelTask | TaskCancelled | Дополнительная |
| Service Fulfilment | PrepareWorkResult | WorkResultPrepared | Дополнительная |
| Service Fulfilment | WithdrawWorkResult | WorkResultWithdrawn | Дополнительная |
| Service Fulfilment | RequestClarification | RequestClarificationRequired | Дополнительная |
| Service Fulfilment | ResubmitRequest | RequestResubmitted | Дополнительная |
| Service Fulfilment | ReferAdditionalScopeForApproval | AdditionalScopeApprovalRequested | Дополнительная |
| Service Fulfilment | CloseRequest | RequestClosed | Дополнительная |
| SLA Management | StartSLAMeasurement | SLAMeasurementStarted | Основная |
| SLA Management | PauseSLAMeasurement | SLAMeasurementPaused | Основная |
| SLA Management | ResumeSLAMeasurement | SLAMeasurementResumed | Основная |
| SLA Management | CompleteSLAMeasurement | SLAMeasurementCompleted | Основная |
| SLA Management | RecalculateSLA | SLARecalculated | Основная |
| SLA Management | EvaluateSLABreach | SLABreached | Основная; только при подтверждённом нарушении |
| Service Acceptance | StartAcceptance | AcceptanceStarted | Основная |
| Service Acceptance | AcceptResult | ResultAccepted | Основная |
| Service Acceptance | PartiallyAcceptResult | ResultPartiallyAccepted | Основная |
| Service Acceptance | RejectResult | ResultRejected | Основная |
| Service Acceptance | ReturnResultForRework | ResultReturnedForRework | Основная |
| Financial Settlement | RegisterAcceptedVolume | AcceptedVolumeRegistered | Основная |
| Financial Settlement | CalculateSettlement | SettlementCalculated | Основная |
| Financial Settlement | GenerateFinancialDocument | FinancialDocumentGenerated | Основная |
| Financial Settlement | CorrectSettlement | SettlementCorrected | Основная |
| Financial Settlement | RegisterPayment | PaymentRegistered | Основная |
| Financial Settlement | SubmitAcceptedVolume | AcceptedVolumeSubmitted | Дополнительная |
| Financial Settlement | ReconcileHandoff | SettlementHandoffConfirmed / SettlementHandoffRejected | Дополнительная; результат сверки |

Для команд и событий Service Acceptance профильным источником является [DP-12 commands and events](../service-acceptance/commands-events.md). Приведённые ниже общие имена не заменяют этот профиль и не утверждают API/schema.

## Правила проектирования команд и событий

| ID | Правило |
|---|---|
| IT-DDD-11 | Команда обрабатывается авторитетным владельцем данных. |
| IT-DDD-12 | Перед выполнением проверяются полномочия и бизнес-инварианты. |
| IT-DDD-13 | Событие публикуется только после фиксации соответствующего бизнес-факта. |
| IT-DDD-14 | Повторная обработка команд и событий идемпотентна. |
| IT-DDD-15 | События не предоставляют получателю право прямой записи в чужие данные. |
| IT-DDD-16 | Контракты событий версионируются. |
| IT-DDD-17 | Сохраняется причинно-следственная связь операций. |
| IT-DDD-18 | Для значимых событий предусматриваются гарантии доставки, повторной обработки и сверки. |
| IT-DDD-19 | Межконтекстные события не заменяют авторитетную проверку критических условий. |
| IT-DDD-20 | Принципы TD-03 и TD-08 рассматриваются как кандидаты для CT-014; их применимость проверяется отдельно. |

Для сообщений различаются command_id, event_id, business_operation_id, correlation_id и causation_id. Время бизнес-факта отделяется от времени регистрации; версия и порядковый номер ограничены авторитетным потоком. Повтор не создаёт повторного эффекта. Конфликт содержимого и несовместимая версия приводят к безопасному отказу либо отложенной обработке со сверкой. Глобальный порядок и exactly-once delivery не предполагаются.

Механизм устойчивой публикации, Outbox/Inbox или эквивалент, границы транзакций, схемы идентификаторов и доказательства доставки определяются в [транзакционной модели](transactions.md) и проверяются по [реестру технических решений](technical-decisions.md). Ссылки на TD-03 и TD-08 не означают автоматического переноса технических решений CT-001.
