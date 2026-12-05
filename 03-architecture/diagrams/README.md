# Дополнительные концептуальные схемы

Дополнительные концептуальные схемы, не автоматический экспорт Structurizr. Стрелки показывают упрощённые логические зависимости; точные интерфейсы определяются моделью. 

- [architecture-planes](platform-and-deployment/architecture-planes.svg)
- [business-model](organization-and-services/business-model.svg)
- [Обзор контекста (прежний эскиз L1)](platform-and-deployment/c4-l1.svg) — не C4-представление.
- [Обзор слоёв (прежний эскиз L2)](platform-and-deployment/c4-l2.svg) — не C4-представление.
- [Предварительная схема сервисов B2BPlatform_V3](organization-and-services/service-target-concept.svg) — логические домены и контуры.
- [Предварительная декомпозиция сервисов](organization-and-services/service-decomposition.svg) — концептуальная схема ARCH-02.
- [Эволюция сервисной архитектуры](organization-and-services/service-evolution.svg) — Prototype → MVP → Production, сценарий развития.
- [modular-evolution](domains-and-contracts/modular-evolution.svg)
- [context-map](domains-and-contracts/context-map.svg)
- [db-per-tenant](platform-and-deployment/db-per-tenant.svg)
- [authorization](security-and-authority/authorization.svg)
- [outbox](general/outbox.svg)
- [prototype](platform-and-deployment/prototype.svg)
- [production](platform-and-deployment/production.svg)
- [ram-budget](platform-and-deployment/ram-budget.svg)

[К архитектурному обзору](../01-architecture-overview.md)

Нормативный источник C4 — [Structurizr DSL](../01-c4/workspace.dsl). [Автоматическая генерация представлений](../01-c4/README.md).

- [Договорные области и логические БД — вариант Б](organization-and-services/owner-business-boundaries.svg) — концептуальная схема разделения; прежние схемы контуров, сервисов, DB и deployment требуют синхронизации при детализации.

- [Организационная модель OM-01–OM-09](organization-and-services/organization-roles.svg) — концептуальная схема, не C4.

- [Подключение Клиента — распределение ответственности](organization-and-services/client-onboarding-responsibility.svg) — концептуальная схема варианта Б, не C4.

- [Authority Bootstrap](security-and-authority/authority-bootstrap.svg) — концептуальная схема первичного доверенного запуска, не C4.

## Правила публикации

[Единый стандарт оформления и публикации концептуальных схем](../00-architecture-description-standard.md#оформление-и-публикация-концептуальных-схем) — нормативный источник правил оформления.

111 SVG CT-001 и `status-formatting-standard.svg` остаются в корне: действующий реестр контроля изображений и валидатор CT-001 проверяют эти пути. PNG в `png/` — производные файлы. Остальные 167 SVG распределены по тематическим каталогам. Реестр [SVG и контрольных сумм](../02-domain-model/joining-contract-image-audit.json) связывает каждый исходник с его нормативным источником и производным PNG. SVG является редактируемым исходником; PNG генерируется из него.

## Тематические каталоги

- [Платформа, C4 и развёртывание](platform-and-deployment/README.md)
- [Аудит, трассируемость и приёмка](governance-and-audit/README.md)
- [Безопасность, доверие и полномочия](security-and-authority/README.md)
- [Организации, тенанты и сервисные области](organization-and-services/README.md)
- [DDD, домены и договорные модели](domains-and-contracts/README.md)
- [Документы, согласования и операционные процессы](documents-and-operations/README.md)
- [CT-014 — ИТ-аутсорсинг](ct-014/README.md)
- [Общие архитектурные схемы](general/README.md)

## Концептуальные модели и иллюстрации

- [trust-levels.svg](security-and-authority/trust-levels.svg) — концептуальная иллюстрация; не C4.
- [trust-functional-areas.svg](security-and-authority/trust-functional-areas.svg) — концептуальная иллюстрация; не C4.
- [trust-boundaries.svg](security-and-authority/trust-boundaries.svg) — концептуальная иллюстрация; не C4.
- [contract-signing-methods.svg](documents-and-operations/contract-signing-methods.svg) — концептуальная иллюстрация; не C4.
- [contract-signing-workflow-draft.svg](documents-and-operations/contract-signing-workflow-draft.svg) — концептуальный вариант процесса.
- [signing-policy.svg](documents-and-operations/signing-policy.svg) — концептуальная иллюстрация; не C4.
- [signature-evidence-draft.svg](documents-and-operations/signature-evidence-draft.svg) — концептуальная схема доказательств подписи.
- [root-authority.svg](security-and-authority/root-authority.svg) — концептуальная иллюстрация; не C4.
- [iad-delegation-example.svg](security-and-authority/iad-delegation-example.svg) — концептуальная иллюстрация; не C4.
- [owner-minimum-staff.svg](organization-and-services/owner-minimum-staff.svg) — концептуальная иллюстрация; не C4.
- [critical-operation-classes.svg](documents-and-operations/critical-operation-classes.svg) — концептуальная иллюстрация; не C4.
- [critical-operation-approval.svg](documents-and-operations/critical-operation-approval.svg) — концептуальная иллюстрация; не C4.
- [critical-operation-lifecycle.svg](documents-and-operations/critical-operation-lifecycle.svg) — концептуальная иллюстрация; не C4.
- [sod-role-matrix.svg](security-and-authority/sod-role-matrix.svg) — концептуальная иллюстрация; не C4.

## Управление секретами

- [secrets-management.svg](security-and-authority/secrets-management.svg) — концептуальная схема SEC, не C4.
- [secrets-isolation.svg](security-and-authority/secrets-isolation.svg) — концептуальная схема SEC, не C4.
- [secrets-issuance.svg](security-and-authority/secrets-issuance.svg) — концептуальная схема SEC, не C4.
- [secrets-lifecycle.svg](security-and-authority/secrets-lifecycle.svg) — концептуальная схема SEC, не C4.

## Управление криптографическими ключами

- [key-envelope-encryption.svg](security-and-authority/key-envelope-encryption.svg) — концептуальная схема KEY, не C4.
- [key-tenant-isolation.svg](security-and-authority/key-tenant-isolation.svg) — концептуальная схема KEY, не C4.
- [key-platform-vs-user-signing.svg](security-and-authority/key-platform-vs-user-signing.svg) — концептуальная схема KEY, не C4.
- [key-lifecycle.svg](security-and-authority/key-lifecycle.svg) — концептуальная схема KEY, не C4.
- [key-recovery.svg](security-and-authority/key-recovery.svg) — концептуальная схема KEY, не C4.

## Служебные идентичности

- [service-human-identity.svg](organization-and-services/service-human-identity.svg) — концептуальная схема SI, не C4.
- [service-identity-management.svg](organization-and-services/service-identity-management.svg) — концептуальная схема SI, не C4.
- [service-workload-identity.svg](organization-and-services/service-workload-identity.svg) — концептуальная схема SI, не C4.
- [service-business-context.svg](organization-and-services/service-business-context.svg) — концептуальная схема SI, не C4.
- [service-interaction-scenarios.svg](organization-and-services/service-interaction-scenarios.svg) — концептуальная схема SI, не C4.
- [service-tenant-scope.svg](organization-and-services/service-tenant-scope.svg) — концептуальная схема SI, не C4.
- [service-environment-isolation.svg](organization-and-services/service-environment-isolation.svg) — концептуальная схема SI, не C4.
- [service-identity-lifecycle.svg](organization-and-services/service-identity-lifecycle.svg) — концептуальная схема SI, не C4.

## Доверенное развёртывание

- [trusted-deployment-pipeline.svg](platform-and-deployment/trusted-deployment-pipeline.svg) — концептуальная схема TD, не C4.
- [trusted-artifact-promotion.svg](platform-and-deployment/trusted-artifact-promotion.svg) — концептуальная схема TD, не C4.
- [deployment-gate.svg](platform-and-deployment/deployment-gate.svg) — концептуальная схема TD, не C4.
- [deployment-identities.svg](platform-and-deployment/deployment-identities.svg) — концептуальная схема TD, не C4.
- [deployment-lifecycle.svg](platform-and-deployment/deployment-lifecycle.svg) — концептуальная схема TD, не C4.
- [deployment-drift.svg](platform-and-deployment/deployment-drift.svg) — концептуальная схема TD, не C4.

## Независимый аудит

- [independent-audit.svg](governance-and-audit/independent-audit.svg) — концептуальная схема AUD, не C4.
- [audit-storage-index.svg](governance-and-audit/audit-storage-index.svg) — концептуальная схема AUD, не C4.
- [audit-outbox-delivery.svg](governance-and-audit/audit-outbox-delivery.svg) — концептуальная схема AUD, не C4.
- [audit-integrity.svg](governance-and-audit/audit-integrity.svg) — концептуальная схема AUD, не C4.
- [audit-organization-scope.svg](governance-and-audit/audit-organization-scope.svg) — концептуальная схема AUD, не C4.

## Аварийный привилегированный доступ

- [break-glass-architecture.svg](security-and-authority/break-glass-architecture.svg) — концептуальная схема BG, не C4.
- [break-glass-scopes.svg](security-and-authority/break-glass-scopes.svg) — концептуальная схема BG, не C4.
- [break-glass-activation.svg](security-and-authority/break-glass-activation.svg) — концептуальная схема BG, не C4.
- [break-glass-vs-ce.svg](security-and-authority/break-glass-vs-ce.svg) — концептуальная схема BG, не C4.
- [break-glass-lifecycle.svg](security-and-authority/break-glass-lifecycle.svg) — концептуальная схема BG, не C4.
- [break-glass-audit.svg](security-and-authority/break-glass-audit.svg) — концептуальная схема BG, не C4.

## Восстановление после компрометации

- [compromise-scope.svg](general/compromise-scope.svg) — концептуальная схема REC, не C4.
- [compromise-recovery-process.svg](general/compromise-recovery-process.svg) — концептуальная схема REC, не C4.
- [compromise-dependencies.svg](general/compromise-dependencies.svg) — концептуальная схема REC, не C4.
- [recovery-trust-state.svg](security-and-authority/recovery-trust-state.svg) — концептуальная схема REC, не C4.
- [recovery-key-compromise.svg](security-and-authority/recovery-key-compromise.svg) — концептуальная схема REC, не C4.
- [root-of-trust-recovery.svg](security-and-authority/root-of-trust-recovery.svg) — концептуальная схема REC, не C4.
- [recovery-gate.svg](security-and-authority/recovery-gate.svg) — концептуальная схема REC, не C4.
- [trusted-recovery-point.svg](platform-and-deployment/trusted-recovery-point.svg) — концептуальная схема REC, не C4.

## Модель угроз технического корня доверия

- [threat-stride.svg](security-and-authority/threat-stride.svg) — концептуальная схема TM, не C4.
- [threat-trust-boundaries.svg](security-and-authority/threat-trust-boundaries.svg) — концептуальная схема TM, не C4.
- [threat-risk-lifecycle.svg](security-and-authority/threat-risk-lifecycle.svg) — концептуальная схема TM, не C4.
- [threat-prototype-limits.svg](security-and-authority/threat-prototype-limits.svg) — концептуальная схема TM, не C4.
- [threat-risk-matrix.svg](security-and-authority/threat-risk-matrix.svg) — концептуальная схема TM, не C4.

## Юридическое представительство

- [representation-modes.svg](security-and-authority/representation-modes.svg) — концептуальная схема REP, не C4.
- [representation-authority-checks.svg](security-and-authority/representation-authority-checks.svg) — концептуальная схема REP, не C4.
- [representation-contract-signatures.svg](security-and-authority/representation-contract-signatures.svg) — концептуальная схема REP, не C4.
- [representation-signature-cardinality.svg](security-and-authority/representation-signature-cardinality.svg) — концептуальная схема REP, не C4.

## Смена руководителя

- [management-change-impact.svg](documents-and-operations/management-change-impact.svg) — концептуальная схема MC, не C4.
- [management-change-process.svg](documents-and-operations/management-change-process.svg) — концептуальная схема MC, не C4.
- [management-change-dates.svg](documents-and-operations/management-change-dates.svg) — концептуальная схема MC, не C4.
- [management-change-delegations.svg](documents-and-operations/management-change-delegations.svg) — концептуальная схема MC, не C4.
- [management-change-administrator.svg](documents-and-operations/management-change-administrator.svg) — концептуальная схема MC, не C4.
- [management-change-joint.svg](documents-and-operations/management-change-joint.svg) — концептуальная схема MC, не C4.

## Жизненный цикл МЧД

- [poa-management.svg](security-and-authority/poa-management.svg) — концептуальная схема POA, не C4.
- [poa-authoritative-data.svg](security-and-authority/poa-authoritative-data.svg) — концептуальная схема POA, не C4.
- [poa-issuance.svg](security-and-authority/poa-issuance.svg) — концептуальная схема POA, не C4.
- [poa-statuses.svg](security-and-authority/poa-statuses.svg) — концептуальная схема POA, не C4.
- [poa-verification.svg](security-and-authority/poa-verification.svg) — концептуальная схема POA, не C4.
- [poa-authority-mapping.svg](security-and-authority/poa-authority-mapping.svg) — концептуальная схема POA, не C4.
- [poa-subdelegation.svg](security-and-authority/poa-subdelegation.svg) — концептуальная схема POA, не C4.
- [poa-revocation.svg](security-and-authority/poa-revocation.svg) — концептуальная схема POA, не C4.

## Внутреннее делегирование полномочий

- [iad-authority-model.svg](security-and-authority/iad-authority-model.svg) — концептуальная схема IAD, не C4.
- [iad-basis-types.svg](security-and-authority/iad-basis-types.svg) — концептуальная схема IAD, не C4.
- [iad-delegation-hierarchy.svg](security-and-authority/iad-delegation-hierarchy.svg) — концептуальная схема IAD, не C4.
- [iad-financial-limits.svg](security-and-authority/iad-financial-limits.svg) — концептуальная схема IAD, не C4.
- [iad-issuance.svg](security-and-authority/iad-issuance.svg) — концептуальная схема IAD, не C4.
- [iad-lifecycle.svg](security-and-authority/iad-lifecycle.svg) — концептуальная схема IAD, не C4.
- [iad-versioning.svg](security-and-authority/iad-versioning.svg) — концептуальная схема IAD, не C4.
- [iad-cascade-revocation.svg](security-and-authority/iad-cascade-revocation.svg) — концептуальная схема IAD, не C4.
- [iad-authorization-gate.svg](security-and-authority/iad-authorization-gate.svg) — концептуальная схема IAD, не C4.

## Внутренние согласования и подписание

- [wf-functional-model.svg](documents-and-operations/wf-functional-model.svg) — концептуальная схема WF, не C4.
- [wf-document-actions.svg](documents-and-operations/wf-document-actions.svg) — концептуальная схема WF, не C4.
- [wf-route-types.svg](documents-and-operations/wf-route-types.svg) — концептуальная схема WF, не C4.
- [wf-completion-rules.svg](documents-and-operations/wf-completion-rules.svg) — концептуальная схема WF, не C4.
- [wf-participant-resolution.svg](documents-and-operations/wf-participant-resolution.svg) — концептуальная схема WF, не C4.
- [wf-decision-methods.svg](documents-and-operations/wf-decision-methods.svg) — концептуальная схема WF, не C4.
- [wf-contract-parties.svg](documents-and-operations/wf-contract-parties.svg) — концептуальная схема WF, не C4.
- [wf-decision-versioning.svg](documents-and-operations/wf-decision-versioning.svg) — концептуальная схема WF, не C4.
- [wf-lifecycle.svg](documents-and-operations/wf-lifecycle.svg) — концептуальная схема WF, не C4.
- [wf-business-critical-approval.svg](documents-and-operations/wf-business-critical-approval.svg) — концептуальная схема WF, не C4.

## Регистрация и подтверждение договора присоединения

- [joining-contract-verification.svg](joining-contract-verification.svg) — концептуальная схема CT-001, не C4.
- [joining-signing-evidence.svg](joining-signing-evidence.svg) — концептуальная схема CT-001, не C4.
- [joining-contract-dates.svg](joining-contract-dates.svg) — концептуальная схема CT-001, не C4.
- [joining-effective-gate.svg](joining-effective-gate.svg) — концептуальная схема CT-001, не C4.
- [joining-provisioning-gate.svg](joining-provisioning-gate.svg) — концептуальная схема CT-001, не C4.

## Продление, замена и срок договора присоединения

- [joining-term-types.svg](joining-term-types.svg) — концептуальная схема CT-001, не C4.
- [joining-term-change.svg](joining-term-change.svg) — концептуальная схема CT-001, не C4.
- [joining-continuity-options.svg](joining-continuity-options.svg) — концептуальная схема CT-001, не C4.
- [joining-amendment-versions.svg](joining-amendment-versions.svg) — концептуальная схема CT-001, не C4.
- [joining-renewal-gate.svg](joining-renewal-gate.svg) — концептуальная схема CT-001, не C4.
- [joining-atomic-replacement.svg](joining-atomic-replacement.svg) — концептуальная схема CT-001, не C4.
- [joining-replacement-scenarios.svg](joining-replacement-scenarios.svg) — концептуальная схема CT-001, не C4.
- [joining-service-scope-change.svg](joining-service-scope-change.svg) — концептуальная схема CT-001, не C4.

## Прекращение договора присоединения и каскадный отзыв доступа

- [joining-termination-boundaries.svg](joining-termination-boundaries.svg) — концептуальная схема CT-001, не C4.
- [joining-planned-termination.svg](joining-planned-termination.svg) — концептуальная схема CT-001, не C4.
- [joining-termination-process.svg](joining-termination-process.svg) — концептуальная схема CT-001, не C4.
- [joining-termination-replacement-gate.svg](joining-termination-replacement-gate.svg) — концептуальная схема CT-001, не C4.
- [joining-termination-organization.svg](joining-termination-organization.svg) — концептуальная схема CT-001, не C4.
- [joining-client-access-cascade.svg](joining-client-access-cascade.svg) — концептуальная схема CT-001, не C4.
- [joining-termination-access-revocation.svg](joining-termination-access-revocation.svg) — концептуальная схема CT-001, не C4.
- [joining-termination-retention.svg](joining-termination-retention.svg) — концептуальная схема CT-001, не C4.
- [joining-termination-export.svg](joining-termination-export.svg) — концептуальная схема CT-001, не C4.

## Повторное присоединение и реактивация

- [joining-reactivation-scenarios.svg](joining-reactivation-scenarios.svg) — концептуальная схема CT-001, не C4.
- [joining-reactivation-process.svg](joining-reactivation-process.svg) — концептуальная схема CT-001, не C4.
- [joining-reactivation-states.svg](joining-reactivation-states.svg) — концептуальная схема CT-001, не C4.
- [joining-reactivation-authorities.svg](joining-reactivation-authorities.svg) — концептуальная схема CT-001, не C4.
- [joining-reactivation-client-gate.svg](joining-reactivation-client-gate.svg) — концептуальная схема CT-001, не C4.
- [joining-reactivation-migration.svg](joining-reactivation-migration.svg) — концептуальная схема CT-001, не C4.
- [joining-reactivation-operation-guard.svg](joining-reactivation-operation-guard.svg) — концептуальная схема CT-001, не C4.
- [joining-reonboarding-after-decommission.svg](joining-reonboarding-after-decommission.svg) — концептуальная схема CT-001, не C4.

## Итоговая матрица CT-001

- [joining-independent-lifecycles.svg](joining-independent-lifecycles.svg) — концептуальная схема, не C4.
- [joining-authoritative-view.svg](joining-authoritative-view.svg) — концептуальная схема, не C4.
- [joining-correction-vs-amendment.svg](joining-correction-vs-amendment.svg) — концептуальная схема, не C4.
- [joining-user-access-gate.svg](joining-user-access-gate.svg) — концептуальная схема, не C4.
- [joining-business-command-gate.svg](joining-business-command-gate.svg) — концептуальная схема, не C4.
- [joining-contract-transitions.svg](joining-contract-transitions.svg) — концептуальная схема, не C4.

## CT-001 — юридические факты и признание основания

- [joining-legal-facts-recognition.svg](joining-legal-facts-recognition.svg) — концептуальная схема CT-001.
- [joining-legal-recognition-timeline.svg](joining-legal-recognition-timeline.svg) — концептуальная схема CT-001.
- [joining-legal-recognition-access.svg](joining-legal-recognition-access.svg) — концептуальная схема CT-001.

## Срок подтверждения и актуальность результата

- [joining-verification-result-model.svg](joining-verification-result-model.svg) — концептуальная схема CT-001/CRIT.
- [joining-verification-actuality.svg](joining-verification-actuality.svg) — концептуальная схема CT-001/CRIT.
- [joining-verification-approval-timeline.svg](joining-verification-approval-timeline.svg) — концептуальная схема CT-001/CRIT.
- [joining-verification-actuality-gate.svg](joining-verification-actuality-gate.svg) — концептуальная схема CT-001/CRIT.

## Позднее обнаружение пролонгации

- [joining-late-renewal-timeline.svg](joining-late-renewal-timeline.svg) — концептуальная схема CT-001.
- [joining-late-renewal-process.svg](joining-late-renewal-process.svg) — концептуальная схема CT-001.
- [joining-late-renewal-correction.svg](joining-late-renewal-correction.svg) — концептуальная схема CT-001.
- [joining-late-renewal-tenant.svg](joining-late-renewal-tenant.svg) — концептуальная схема CT-001.
- [joining-late-renewal-deletion-guard.svg](joining-late-renewal-deletion-guard.svg) — концептуальная схема CT-001.
- [joining-late-renewal-access.svg](joining-late-renewal-access.svg) — концептуальная схема CT-001.

## Отмена первичного подключения

- [joining-provisioning-cancellation-gate.svg](joining-provisioning-cancellation-gate.svg) — концептуальная схема CT-001.
- [joining-provisioning-cancellation-states.svg](joining-provisioning-cancellation-states.svg) — концептуальная схема CT-001.
- [joining-tenant-cancellation-lifecycle.svg](joining-tenant-cancellation-lifecycle.svg) — концептуальная схема CT-001.
- [joining-provisioning-resource-compensation.svg](joining-provisioning-resource-compensation.svg) — концептуальная схема CT-001.
- [joining-provisioning-cancellation-access.svg](joining-provisioning-cancellation-access.svg) — концептуальная схема CT-001.
- [joining-provisioning-cancellation-guard.svg](joining-provisioning-cancellation-guard.svg) — концептуальная схема CT-001.
- [joining-provisioning-restart.svg](joining-provisioning-restart.svg) — концептуальная схема CT-001.

## Отмена реактивации

- [joining-reactivation-cancellation-gate.svg](joining-reactivation-cancellation-gate.svg) — концептуальная схема CT-001.
- [joining-reactivation-cancellation-states.svg](joining-reactivation-cancellation-states.svg) — концептуальная схема CT-001.
- [joining-reactivation-cancellation-timeline.svg](joining-reactivation-cancellation-timeline.svg) — концептуальная схема CT-001.
- [joining-reactivation-migration-stop.svg](joining-reactivation-migration-stop.svg) — концептуальная схема CT-001.
- [joining-reactivation-cancellation-guard.svg](joining-reactivation-cancellation-guard.svg) — концептуальная схема CT-001.
- [joining-reactivation-cancellation-retention.svg](joining-reactivation-cancellation-retention.svg) — концептуальная схема CT-001.
- [joining-reactivation-cancellation-retry.svg](joining-reactivation-cancellation-retry.svg) — концептуальная схема CT-001.

## Универсальная корректировка договорных фактов

- [joining-contract-correction-model.svg](joining-contract-correction-model.svg) — концептуальная схема CT-001.
- [joining-contract-correction-states.svg](joining-contract-correction-states.svg) — концептуальная схема CT-001.
- [joining-contract-correction-impact.svg](joining-contract-correction-impact.svg) — концептуальная схема CT-001.
- [joining-contract-correction-identity.svg](joining-contract-correction-identity.svg) — концептуальная схема CT-001.
- [joining-contract-correction-history.svg](joining-contract-correction-history.svg) — концептуальная схема CT-001.
- [joining-contract-correction-reconciliation.svg](joining-contract-correction-reconciliation.svg) — концептуальная схема CT-001.
- [joining-contract-correction-guard.svg](joining-contract-correction-guard.svg) — концептуальная схема CT-001.

## Повторная проверка действующего договора

- [joining-reverification-model.svg](joining-reverification-model.svg) — концептуальная схема CT-001.
- [joining-reverification-access-gate.svg](joining-reverification-access-gate.svg) — концептуальная схема CT-001.
- [joining-reverification-states.svg](joining-reverification-states.svg) — концептуальная схема CT-001.
- [joining-reverification-outcomes.svg](joining-reverification-outcomes.svg) — концептуальная схема CT-001.
- [joining-reverification-version-history.svg](joining-reverification-version-history.svg) — концептуальная схема CT-001.
- [joining-reverification-continuity.svg](joining-reverification-continuity.svg) — концептуальная схема CT-001.
- [joining-reverification-client-access.svg](joining-reverification-client-access.svg) — концептуальная схема CT-001.
- [joining-reverification-version-guard.svg](joining-reverification-version-guard.svg) — концептуальная схема CT-001.

## Совместимость состояний CT-001

- [joining-state-compatibility-model.svg](joining-state-compatibility-model.svg) — концептуальная схема CT-001.
- [joining-state-compatibility-matrix.svg](joining-state-compatibility-matrix.svg) — концептуальная схема CT-001.
- [joining-state-process-matrix.svg](joining-state-process-matrix.svg) — концептуальная схема CT-001.
- [joining-state-access-gates.svg](joining-state-access-gates.svg) — концептуальная схема CT-001.
- [joining-state-reconciliation.svg](joining-state-reconciliation.svg) — концептуальная схема CT-001.

## Вывод тенанта из эксплуатации

- [joining-decommissioning-barriers.svg](joining-decommissioning-barriers.svg) — концептуальная схема CT-001.
- [joining-decommissioning-states.svg](joining-decommissioning-states.svg) — концептуальная схема CT-001.
- [joining-decommissioning-gate.svg](joining-decommissioning-gate.svg) — концептуальная схема CT-001.
- [joining-decommissioning-competition.svg](joining-decommissioning-competition.svg) — концептуальная схема CT-001.
- [joining-decommissioning-fencing.svg](joining-decommissioning-fencing.svg) — концептуальная схема CT-001.
- [joining-decommissioning-reconciliation.svg](joining-decommissioning-reconciliation.svg) — концептуальная схема CT-001.
- [joining-decommissioning-archive.svg](joining-decommissioning-archive.svg) — концептуальная схема CT-001.

## Первичное назначение администратора

- [joining-initial-administrator.svg](joining-initial-administrator.svg) — схема первоначального администратора.

## Доступ бывшего Пользователя к документам

- [Каналы получения](joining-document-access-channels.svg).
- [Проверки выдачи](joining-document-access-gate.svg).
- [Раздельные сроки хранения](joining-document-retention.svg).

## Нормативы выгрузки и архивирования

- [Нормативная политика](joining-normative-policy.svg).
- [Контрольные сроки](joining-normative-timeline.svg).
- [Контроль доставки](joining-notification-escalation.svg).

## Доменные события

- [Команда, факт и обработка](joining-event-model.svg).
- [Логические источники событий](joining-event-ownership.svg).
- [Устойчивая публикация и обработка](joining-event-delivery.svg).
- [Повторы, версии и сверка](joining-event-reconciliation.svg).

## Трассируемость CT-001

- [Двунаправленная трассируемость](joining-traceability-chain.svg).
- [Независимые статусы](joining-traceability-status.svg).
- [Контроль допуска](joining-traceability-gate.svg).

## DDD-паспорт Joining Contracts

- [Логическая граница](joining-ddd-boundary.svg).
- [Инвариант organization_id](joining-ddd-invariant.svg).
- [Кандидаты сервисной границы](joining-ddd-service-options.svg).

## Оформление статусов

- [Двуязычные контекстные наименования](status-formatting-standard.svg).


## CT-014 — исполнение ИТ-услуг

- [ct-014-planned-execution.svg](ct-014/ct-014-planned-execution.svg) — плановое и заявочное возникновение работ, общий процесс исполнения, результат, приёмка и отдельная финансовая передача (IT-73–84). Концептуальная схема, не C4 и не физическая декомпозиция сервисов.


- [ct-014-execution-states.svg](ct-014/ct-014-execution-states.svg) — независимые жизненные циклы Work Item, Task, Work Result и Acceptance.
- [ct-014-workitem-task-result.svg](ct-014/ct-014-workitem-task-result.svg) — связь работы, задач и фактического результата.
- [ct-014-acceptance-settlement.svg](ct-014/ct-014-acceptance-settlement.svg) — процесс приёмки и идемпотентная передача принятого объёма в финансовый контур.


## CT-014 — договорные услуги, SLA и расчёты

- [ct-014-service-position-versioning.svg](ct-014/ct-014-service-position-versioning.svg) — договорная позиция как источник обязательств, вспомогательная библиотека шаблонов и версии условий.
- [ct-014-sla-event-model.svg](ct-014/ct-014-sla-event-model.svg) — журнал событий SLA, паузы и воспроизводимость расчёта.
- [ct-014-financial-document-flow.svg](ct-014/ct-014-financial-document-flow.svg) — принятый объём, расчёт, акт/счёт, оплата и корректировки.

- [ct-014-ddd-responsibilities.svg](ct-014/ct-014-ddd-responsibilities.svg) — логические области CT-014, не C4.

- [ct-014-ddd-aggregates.svg](ct-014/ct-014-ddd-aggregates.svg) — 10 кандидатов агрегатов и их владельцы, не схема микросервисов.

- [ct-014-ddd-command-event.svg](ct-014/ct-014-ddd-command-event.svg) — команда, проверка и доменное событие CT-014.

- [ct-014-ddd-contracts.svg](ct-014/ct-014-ddd-contracts.svg) — реестр логических контрактов IC-01–10.

- [ct-014-ddd-transactions.svg](ct-014/ct-014-ddd-transactions.svg) — локальные транзакции, Outbox / Inbox.
- [ct-014-ddd-partial-acceptance.svg](ct-014/ct-014-ddd-partial-acceptance.svg) — пример конкурентной частичной приёмки TX-06.

- [ct-014-ddd-security.svg](ct-014/ct-014-ddd-security.svg) — логические границы доступа CT-014, IT-DDD-41–50.

- [ct-014-ddd-service-options.svg](ct-014/ct-014-ddd-service-options.svg) — варианты сервисных границ и эволюция CT-014.

- [ct-014-planned-obligation-identity.svg](ct-014/ct-014-planned-obligation-identity.svg) — A02-05 / TX-02, уникальность планового обязательства при смене версии.

- [ct-014-ddd-state-transitions.svg](ct-014/ct-014-ddd-state-transitions.svg) — базовые переходы A03-02–05, отдельно от перечня состояний.

- [ct-014-ddd-acceptance-boundary.svg](ct-014/ct-014-ddd-acceptance-boundary.svg) — A04-06, авторитетный контроль совокупной приёмки по связанным версиям.

- [ct-014-traceability.svg](ct-014/ct-014-traceability.svg) — цепочка требований, UC, критериев и доказательств.

- [owner-business-ct014-ct015.svg](organization-and-services/owner-business-ct014-ct015.svg) — кандидаты общих логических областей Owner Business; не C4 L2.

- [transport-contract-group.svg](domains-and-contracts/transport-contract-group.svg) — самостоятельные обязательства CT-002/003/012.

- [wagon-maintenance-contract-group.svg](domains-and-contracts/wagon-maintenance-contract-group.svg) — CT-004/008, самостоятельные услуги и общие инварианты.

- [wagon-fleet-contract-group.svg](domains-and-contracts/wagon-fleet-contract-group.svg) — CT-006/007/013/009, самостоятельные договорные основания и общие кандидаты Tenant Business.

- [wagon-fleet-contract-group.svg](domains-and-contracts/wagon-fleet-contract-group.svg)
- [wagon-storage-disposal-contract-group.svg](domains-and-contracts/wagon-storage-disposal-contract-group.svg) — CT-005/010/011.

- [wagon-storage-disposal-contract-group.svg](domains-and-contracts/wagon-storage-disposal-contract-group.svg)
- [unified-contract-model.svg](domains-and-contracts/unified-contract-model.svg) — общая модель CT-001–015.

- [unified-model-applicability.svg](domains-and-contracts/unified-model-applicability.svg) — предварительная применимость пяти общих возможностей к CT-001–015.

- [unified-model-applicability.svg](domains-and-contracts/unified-model-applicability.svg) — предварительная применимость пяти общих возможностей к CT-001–015.

- [unified-model-applicability.svg](domains-and-contracts/unified-model-applicability.svg) — предварительная применимость пяти общих возможностей к CT-001–015.
- [unified-contract-model.svg](domains-and-contracts/unified-contract-model.svg) — общая концептуальная модель CT-001–015.

- [unified-model-applicability.svg](domains-and-contracts/unified-model-applicability.svg) — стартовая матрица общих возможностей CT-001–015.
- [cross-contract-domain-matrix.svg](domains-and-contracts/cross-contract-domain-matrix.svg) — матрица 15 типов × 15 разделов, предварительная применимость.

- [data-ownership-source-of-truth.svg](domains-and-contracts/data-ownership-source-of-truth.svg) — логические контуры владения бизнес-фактами.

- [ddd-contract-domain-candidates.svg](domains-and-contracts/ddd-contract-domain-candidates.svg) — логические области; границы требуют проверки.

- [ddd-passport-scope.svg](domains-and-contracts/ddd-passport-scope.svg) — 27 концептуальных паспортов; границы требуют проверки.

- [ddd-directed-contracts.svg](domains-and-contracts/ddd-directed-contracts.svg) — направления бизнес-фактов; формальные границы открыты.

- [ddd-boundary-assessment.svg](domains-and-contracts/ddd-boundary-assessment.svg) — 25 групп оценки границ; блокеры открыты.

- [ddd-blocker-resolution.svg](domains-and-contracts/ddd-blocker-resolution.svg) — девять блокеров и критерии перехода; BT открыты.

- [ddd-blocker-verification.svg](domains-and-contracts/ddd-blocker-verification.svg) — документальная сверка BT; BT открыты.

- [c4-owner-business-delta.svg](platform-and-deployment/c4-owner-business-delta.svg) — обзор C4 delta; не экспорт DSL.

- [uc-registry-scope.svg](governance-and-audit/uc-registry-scope.svg) — структура исходных и профильных UC.

- [uc-appendix-audit.svg](governance-and-audit/uc-appendix-audit.svg) — матрица сверки приложений A–H.

- [rv-acceptance-chain.svg](governance-and-audit/rv-acceptance-chain.svg) — цепочка доказательств RV.

- [ev-evidence-workflow.svg](governance-and-audit/ev-evidence-workflow.svg) — процесс формирования доказательств.

- [fnd-resolution-workflow.svg](governance-and-audit/fnd-resolution-workflow.svg) — порядок устранения несоответствий.
- [contract-tariff-price-list.svg](domains-and-contracts/contract-tariff-price-list.svg) — условия тарификации и прайс-листы договора.
- [document-approval-signatory.svg](documents-and-operations/document-approval-signatory.svg) — согласование, утверждение, юридическое подписание и публикация документов.
