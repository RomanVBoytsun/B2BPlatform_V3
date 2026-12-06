# SLA Management — команды и события

**Статус:** логическая семантика; типоспецифичные API/event schemas и реализация Not Run.

## Команды — кандидаты
- ValidateSLACalendarRevision
- CompileSLACalendarSnapshot
- ActivateSLAProfile
- AmendSLAProfileForFuturePeriod
- StartSLAMeasurement
- RecordSLAEvent
- ApplySLAPause
- ResumeSLAMeasurement
- ApplySLAException
- CalculateSLA
- RecalculateSLA
- RegisterSLADispute
- ResolveSLADispute
- EscalateSLA
- ResolveSLAEscalation
- ReconcileSLAOperation

Команды проверяют scope, договорное основание, версии профиля/Calendar Revision/Calendar Snapshot/tzdb/правил, полномочия и expected aggregate version. Ручная корректировка требует основания и не удаляет исходные факты.

## События — кандидаты
- SLACalendarSnapshotCompiled / SLACalendarCompilationRejected
- SLAProfileActivated / SLAProfileRevisionCreated
- SLAMeasurementStarted
- SLAEventRecorded
- SLAPauseApplied / SLAMeasurementResumed
- SLAExceptionApplied
- SLAMetricMeasurementStarted / SLAMetricMeasurementStopped
- SLACalculationCompleted / SLACalculationSuperseded
- SLABreachDetected / SLABreachClearedByRecalculation
- SLADisputeRegistered / SLADisputeResolved
- SLAEscalationRaised / SLAEscalationResolved
- SLAReconciliationRequired / SLAReconciled

Входящее событие соответствует [контракту DP-10 → DP-11](event-contracts.md): общий envelope, source revision, occurred_at/recorded_at, actor/authority, subject correlation, scope, evidence и типоспецифичный payload. Дедупликация строится по устойчивому ключу источника; поздние события инициируют контролируемый пересчёт, а не отбрасываются по времени поступления.
