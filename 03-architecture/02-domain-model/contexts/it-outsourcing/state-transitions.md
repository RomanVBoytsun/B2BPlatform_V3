# CT-014 — базовые переходы состояний

**Статус:** Accepted (Согласовано), A03-01–08. Концептуальные переходы; точные Permission, команды/события и тестовые спецификации открыты.

[CT-014](../../02-contract-model/07-it-outsourcing-contract.md) · [Команды и события](commands-events.md)

![Допустимые базовые переходы](../../../diagrams/ct-014/ct-014-ddd-state-transitions.svg)

## 1. Договор, Work Item, Task

| Объект | Исходное состояние | Целевое состояние | Условие |
|---|---|---|---|
| Договор | Draft (Черновик) | PendingVerification (Ожидает проверки) | Представлены сведения для проверки |
| Договор | PendingVerification (Ожидает проверки) | Draft (Черновик) | Отрицательная проверка, уточнение |
| Договор | PendingVerification (Ожидает проверки) | Registered (Зарегистрирован) | Подтверждён факт заключения |
| Договор | Registered (Зарегистрирован) | Effective (Действует) | Наступили подтверждённые условия вступления в силу |
| Договор | Registered (Зарегистрирован) | Terminated (Прекращён) | Надлежащее юридическое основание до вступления в силу |
| Договор | Effective (Действует) | Terminated (Прекращён) | Подтверждённое прекращение |
| Договор | Draft (Черновик) / PendingVerification (Ожидает проверки) | Cancelled (Отменён) | Юридический факт не подтверждён |
| Work Item | Generated (Сформировано) | Ready (Готово) | Проверены основание и обязательные данные |
| Work Item | Ready (Готово) | Assigned (Назначено) | Назначен ответственный |
| Work Item | Assigned (Назначено) | InProgress (В работе) | Начато исполнение |
| Work Item | InProgress (В работе) | Completed (Выполнено) | Атомарно проверены обязательные задачи |
| Work Item | Generated / Ready / Assigned / InProgress (незавершённая работа) | Cancelled (Отменено) | Применимое основание и полномочие |
| Task | Created (Создана) | Assigned (Назначена) | Назначен исполнитель |
| Task | Assigned (Назначена) | InProgress (В работе) | Начато исполнение |
| Task | InProgress (В работе) | Blocked (Заблокирована) | Зафиксированы причина и зависимость |
| Task | Blocked (Заблокирована) | InProgress (В работе) | Устранена причина блокировки |
| Task | InProgress (В работе) | Done (Завершена) | Зафиксировано выполнение |
| Task | Created / Assigned / InProgress / Blocked (незавершённая задача) | Cancelled (Отменена) | Основание, полномочие и аудит |

Переназначение Task сохраняет историю; повторное исполнение завершённого Work Item оформляется прослеживаемым продолжением. Блокировка Task не является автоматической паузой SLA.

## 2. Work Result и Acceptance

Work Result: Draft (Черновик) → Submitted (Представлен). Correction (Корректировка) относится к новой корректирующей записи/версии; Superseded (Заменён) — к замещённой версии; Withdrawn (Отозван) — к отозванному представлению. Уже принятые факты требуют отдельного основания и согласованной корректировки. Точный момент замещения и конкурентная защита версии требуют детализации.

Acceptance: Pending (Ожидает) → Accepted (Принято), PartiallyAccepted (Принято частично), Rejected (Отклонено) либо Rework (На доработке). Частичная и молчаливая приёмка только по договору. Повторная подача создаёт отдельное решение, сохраняет историю и подчиняется TX-06; состояние Work Result не копирует Acceptance.

Детальная модель Acceptance Case, совокупного принятого объёма, корректировок и handoff в DP-13 закреплена в [профильном паспорте DP-12](../service-acceptance/README.md) и [переходах DP-12](../service-acceptance/state-transitions.md).

## 3. Незавершённая детализация

Общее ядро обращений — кандидат: Registered (Зарегистрировано), ClarificationRequired (Требуется уточнение), Accepted (Принято), Rejected (Отклонено), Closed (Закрыто). Не является исчерпывающим автоматом; типоспецифические переходы и дополнительный объём требуют уточнения.

Для каждого перехода необходимо дополнить матрицу командами, событиями, полномочиями, предусловиями, отказами и тестовыми критериями (A03-07). Согласование команд — команд и событий — [реестр команд](commands-events.md); транзакционных гарантий — [матрица транзакций](transactions.md); полномочий — [модель безопасности](security.md); трассировки — [реестр требований](traceability.md). SLA и финансовые жизненные циклы — отдельные пакеты. Все испытания Not Run (Не выполнено).

## 4. Базовое сопоставление команд и событий — A05-06

Кандидатные имена, общие предусловия: авторитетное основание, полномочие, версия, инвариант. При нарушении — отказ без успешного события, аудит по политике. Критерий: допустимый переход фиксируется один раз, недопустимый не меняет состояние. Конкретные Permission и негативные тесты открыты.

| Переход | Команда | Событие | Специальное предусловие |
|---|---|---|---|
| Draft → PendingVerification | SubmitContractForVerification | ContractSubmittedForVerification | Сведения представлены |
| PendingVerification → Draft | ReturnContractForClarification | ContractReturnedForClarification | Отрицательная проверка |
| PendingVerification → Registered | RegisterContract | ContractRegistered | Подтверждён факт заключения |
| Registered → Effective | ActivateContract | ContractActivated | Наступило юридическое основание |
| Registered / Effective → Terminated | TerminateContract | ContractTerminated | Подтверждено прекращение |
| Draft / PendingVerification → Cancelled | CancelContractPreparation | ContractPreparationCancelled | Юридический факт не подтверждён |
| Generated → Ready | MarkWorkItemReady | WorkItemReadied | Проверено основание |
| Ready → Assigned | AssignWorkItem | WorkItemAssigned | Ответственный назначен |
| Assigned → InProgress | StartWorkItem | WorkItemStarted | Исполнение начато |
| InProgress → Completed | CompleteWorkItem | WorkItemCompleted | TX-04 |
| Незавершённый WorkItem → Cancelled | CancelWorkItem | WorkItemCancelled | Основание отмены |
| Created → Assigned | AssignTask | TaskAssigned | Исполнитель назначен |
| Assigned → InProgress | StartTask | TaskStarted | Начало задачи |
| InProgress → Blocked | BlockTask | TaskBlocked | Причина и зависимость |
| Blocked → InProgress | ResumeTask | TaskResumed | Причина устранена |
| InProgress → Done | CompleteTask | TaskCompleted | Факт выполнения |
| Незавершённая Task → Cancelled | CancelTask | TaskCancelled | Причина отмены |
| Draft → Submitted | SubmitWorkResult | WorkResultSubmitted | Версия и доказательства |
| Корректирующая версия | CorrectWorkResult | WorkResultCorrected | Исходный факт сохранён; принятые факты отдельно |
| Отзыв представления | WithdrawWorkResult | WorkResultWithdrawn | Нет обхода принятого факта |
| Pending → Accepted | AcceptResult | ResultAccepted | TX-06, полный объём |
| Pending → PartiallyAccepted | PartiallyAcceptResult | ResultPartiallyAccepted | TX-06, договор разрешает |
| Pending → Rejected | RejectResult | ResultRejected | Мотивировка и договорный порядок |
| Pending → Rework | ReturnResultForRework | ResultReturnedForRework | Замечания и связь с результатом |
