# Contractor Directory — команды и события

**Статус:** логическая семантика Accepted; API/event schemas и исполнение Not Run.

## Команды

- RegisterContractorCard
- UpdateContractorCard
- CorrectContractorCard
- AddLocalPartyIdentifier
- AddContractorContact
- AssignOrganizationReference
- RemoveOrganizationReference
- FindLocalDuplicateCandidates
- DeactivateContractorCard
- ArchiveContractorCard

Команда всегда исполняется в owner_scope, полученном из доверенного контекста аутентификации/маршрутизации, а не из произвольного поля запроса.

AssignOrganizationReference требует подтверждённого IdentityMatch и проверки ожидаемой организации. DP-08 не может самостоятельно подтверждать внешний идентификатор.

## События

- ContractorCardRegistered
- ContractorCardUpdated
- ContractorCardCorrected
- LocalPartyIdentifierAdded
- ContractorContactChanged
- OrganizationReferenceAssigned
- OrganizationReferenceRemoved
- LocalDuplicateCandidatesFound
- ContractorCardDeactivated
- ContractorCardArchived

События отражают локальный факт и содержат contractor_card_id, owner_scope, local_version, operation_id, correlation_id, schema_version и recorded_at. Персональные данные и секреты минимизируются.

Публикация событий за пределы локального каталога допускается только по согласованному контракту. Нет автоматической репликации карточки в другие tenant каталоги или Organization Registry.
