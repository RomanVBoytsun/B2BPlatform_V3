# CT-014 — команды и доменные события


[DDD-паспорт](README.md) · [CT-014](../../02-contract-model/07-it-outsourcing-contract.md)

![Команда, проверка и доменное событие](../../../diagrams/ct-014/ct-014-ddd-command-event.svg)

Команда выражает намерение; событие фиксирует совершившийся бизнес-факт. Получатель самостоятельно принимает решение в пределах своей ответственности. Отказ не публикуется как успешный факт; причина и аудит сохраняются по применимой политике.

## 1. Перечень команд и событий

### 1.1. Contract Management

| Команда | Доменное событие |
|---|---|
| RegisterContract | ContractRegistered |
| ActivateContract | ContractActivated |
| AddServicePosition | ServicePositionAdded |
| AmendServicePosition | ServicePositionAmended |
| TerminateContract | ContractTerminated |

### 1.2. Service Fulfilment

| Команда | Доменное событие |
|---|---|
| RegisterRequest | RequestRegistered |
| AcceptRequest | RequestAccepted |
| RejectRequest | RequestRejected |
| RegisterIncident | IncidentRegistered |
| RegisterChange | ChangeRegistered |
| GeneratePlannedWorkItem | WorkItemGenerated |
| AssignWorkItem | WorkItemAssigned |
| StartWorkItem | WorkItemStarted |
| CompleteWorkItem | WorkItemCompleted |
| CancelWorkItem | WorkItemCancelled |
| CreateTask | TaskCreated |
| AssignTask | TaskAssigned |
| BlockTask | TaskBlocked |
| ResumeTask | TaskResumed |
| CompleteTask | TaskCompleted |
| SubmitWorkResult | WorkResultSubmitted |
| CorrectWorkResult | WorkResultCorrected |

### 1.3. SLA Management

| Команда | Доменное событие |
|---|---|
| StartSLAMeasurement | SLAMeasurementStarted |
| PauseSLAMeasurement | SLAMeasurementPaused |
| ResumeSLAMeasurement | SLAMeasurementResumed |
| CompleteSLAMeasurement | SLAMeasurementCompleted |
| RecalculateSLA | SLARecalculated |
| EvaluateSLABreach | SLABreached (только при подтверждённом нарушении) |

### 1.4. Service Acceptance

| Команда | Доменное событие |
|---|---|
| StartAcceptance | AcceptanceStarted |
| AcceptResult | ResultAccepted |
| PartiallyAcceptResult | ResultPartiallyAccepted |
| RejectResult | ResultRejected |
| ReturnResultForRework | ResultReturnedForRework |

### 1.5. Financial Settlement

| Команда | Доменное событие |
|---|---|
| RegisterAcceptedVolume | AcceptedVolumeRegistered |
| CalculateSettlement | SettlementCalculated |
| GenerateFinancialDocument | FinancialDocumentGenerated |
| CorrectSettlement | SettlementCorrected |
| RegisterPayment | PaymentRegistered |

В исходном перечне 38 пар; §4 добавляет 16 строк (всего 54 концептуальные операции). Перечень не исчерпывающий: ранее согласованные операции переназначения, возобновления, отзыва, сверки и другие операции CT-014 сохраняются; окончательное покрытие переходов проверяется отдельно. Событие о нарушении SLA возникает только при подтверждённом нарушении. Наименования концептуальные; юридическое вступление договора в силу не подменяется технической активацией.

## 2. IT-DDD-11–20

| ID | Согласованное правило |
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
| IT-DDD-20 | Применяются ранее согласованные принципы TD-03 и TD-08 с отдельной проверкой применимости к CT-014. |

Ссылки на принципы [TD-03 и TD-08](../../joining-contract-traceability/technical-decisions/technical-decisions.md) не означают автоматического переноса конкретных технических решений CT-001. Механизм устойчивой публикации, границы транзакций, схема идентификаторов и доказательства доставки открыты.

## 3. Дополнительные команды и правила взаимодействия

Дополнительные концептуальные операции; названия являются кандидатами технического контракта. ConfirmContractRegistration — альтернативное имя RegisterContract, не второй юридический факт.

| Команда | Событие |
|---|---|
| SubmitContractForVerification | ContractSubmittedForVerification |
| ReturnContractForClarification | ContractReturnedForClarification |
| CancelContractPreparation | ContractPreparationCancelled |
| MarkWorkItemReady | WorkItemReadied |
| GenerateRequestedWorkItem | WorkItemGenerated |
| ReassignTask | TaskReassigned |
| StartTask | TaskStarted |
| CancelTask | TaskCancelled |
| PrepareWorkResult | WorkResultPrepared |
| WithdrawWorkResult | WorkResultWithdrawn |
| SubmitAcceptedVolume | AcceptedVolumeSubmitted |
| ReconcileHandoff | SettlementHandoffConfirmed / SettlementHandoffRejected |
| RequestClarification | RequestClarificationRequired |
| ResubmitRequest | RequestResubmitted |
| ReferAdditionalScopeForApproval | AdditionalScopeApprovalRequested |
| CloseRequest | RequestClosed |

Различаются command_id, event_id, business_operation_id, correlation_id, causation_id; версия/порядковый номер ограничены авторитетным потоком. Время факта отдельно от времени регистрации. Повтор не создаёт эффекта, конфликт содержимого и несовместимость версии — безопасный отказ или отложенная обработка со сверкой; не гарантируется глобальный порядок. [Базовая матрица переходов](state-transitions.md). Специализированные автоматы и финальные API открыты.
