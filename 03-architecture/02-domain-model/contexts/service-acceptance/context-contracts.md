# DP-12 Service Acceptance — межконтекстные контракты

**Статус:** логические контракты. CT-014 является детализированным профилем; схемы API/event, транспорт и ACL — Not Run.

| ID | Источник → получатель | Контракт | Семантика и ограничения |
|---|---|---|---|
| SA-IC-01 | DP-10 → DP-12 | WorkResult Submission | source_submission_id, work_result_id/revision, stable work_result_lineage_id, acceptance_scope_ref, supersedes reference, revision_change_scope (replacement of unaccepted remainder / correction requiring separate decision / independent additional result), work_item_ref, contract/position reference, period, submitted quantity/unit, result scope, evidence refs, actor/authority, source version. DP-10 остаётся владельцем результата и доказательств исполнения; DP-12 не выводит семантику revision самостоятельно |
| SA-IC-02 | DP-09 → DP-12 | Acceptance Terms | ContractVersion/Position, acceptance criteria, eligible result types, full/partial/deemed acceptance policy, valid-submission trigger, review period, authorized notice recipient/channel, delivery evidence requirements, timezone/deadline calculation, objection window, pause/exclusion rules, quantity/unit/precision, dispute and correction rules, effective interval. DP-09 остаётся владельцем юридических условий |
| SA-IC-03 | DP-11 → DP-12 | SLA Assessment Reference | Неизменяемая ссылка на measurement/calculation revision, metric, period, outcome, breach/dispute/finality status и evidence. Используется только по явному acceptance rule; не предопределяет решение |
| SA-IC-04 | DP-12 → DP-13 | Accepted Volume Handoff | acceptance_case/decision IDs and revisions, operation_id, operation_type (AcceptedVolume / CompensatingAdjustment), original_operation_id for correction, contract/version/position, WorkResult/revision, acceptance_measure_type, accepted_measure or accepted_scope_refs, unit/precision where applicable, period, dispute/finality status and disputed scope refs, evidence refs, decision actor/authority. Денежная сумма, валюта и тариф не передаются как рассчитанный DP-12 результат; DP-13 проверяет условия расчёта и самостоятельно создаёт финансовые факты |
| SA-IC-05 | DP-13 → DP-12 | Handoff Processing Acknowledgement | operation_id, outcome, receiving reference, accepted/rejected reason, schema version. Подтверждает только обработку передачи, не меняет решение приёмки |
| SA-IC-06 | DP-12 → DP-26 | Acceptance Audit Evidence | Кто, на каком основании, по какой версии результата/договора и с каким количеством принял решение; исходные и корректирующие revisions, полномочия, evidence refs и причинная цепочка. DP-26 владеет независимым аудитом |

## Подтверждения полномочий для защищённой записи — Приложение G

Это локальные профильные контракты авторизации DP-12, не новые сквозные IC-01–10 и не утверждённые API-схемы.

| Локальный контракт | Источник → потребитель | Что подтверждается | Ограничение |
|---|---|---|---|
| SA-AUTH-01 | DP-01 Identity & Employment → DP-12 | Активность конкретного Employment и соответствие person/account/organization на версии источника | Только кадровое основание; не подтверждает юридическое представительство или Grant |
| SA-AUTH-02 | DP-02 Authority & Access → DP-12 | Конкретная версия Authority Decision/IAD/Root Authority и статус проверки применимых доказательств | Только если требуется применимой acceptance/representation policy; внешняя МЧД подтверждается по freshness policy и не получает гарантию отсутствия неизвестного будущего события |
| CA-08 | DP-06 Contract Access → DP-12 | Активный EmployeeGrant/GrantGeneration для конкретного subject/action/object/scope | Только индивидуальный Grant; не подтверждает Employment, Authority Decision, Permission или Entitlement |
| Local check | DP-09 Contract Management / Owner Business DB → DP-12 | ContractVersion, Position, Entitlement и Acceptance Terms | Проверка и блокировка версии в той же локальной транзакции Owner Business DB |
| Local check | CORE-04 → DP-12 | System Role/Permission, Account status | Системное право остаётся отдельным от Employment, Authority и Grant |

**Открытое сопоставление G.2:** Приложение G.2 использует термин IAM для подтверждения администратора/Employment. В архитектуре Keycloak/IAM DB не является источником Person/Employment; для DP-12 источники — DP-01 и CORE-04, а IAM может выступать только серверным фасадом, объединяющим подтверждения. Это требует подтверждения владельцами G/Identity и не должно интерпретироваться как перенос владения Employment в Keycloak.

### Единый envelope подтверждения

Каждый обязательный источник возвращает однооперационное подтверждение, привязанное как минимум к:
- confirmation_ref и source_context;
- source_record_ref и source_version/generation;
- subject/person_id, employment_id (если применимо);
- accepting organization/owner_scope;
- action, object_ref, acceptance_case_id/acceptance_scope_ref;
- operation_id и hash нормализованной команды;
- decision (Allowed/Deny) и reason_code;
- issued_at, schema_version и policy/verification version.

Подтверждение используется только для этой операции и проверяется не позднее 5 секунд с получения под локальной блокировкой той же строки полномочия. Повторное использование, кэширование как долгоживущего права или перенос на другой scope запрещены. Транспорт, подпись envelope и точные типы полей требуют отдельной спецификации.

## Соответствие сквозному каталогу CT-014

| Сквозной контракт | Локальный контракт DP-12 | Примечание |
|---|---|---|
| IC-04: DP-10 → DP-12 | SA-IC-01 | Предъявление WorkResult и доказательств |
| IC-05: DP-09 → DP-12 | SA-IC-02 | Применимые условия и порядок приёмки |
| IC-08: DP-11 → DP-12 | SA-IC-03 | SLA Assessment — только условный вход |
| IC-06: DP-12 → DP-13 | SA-IC-04 | Подтверждённый принятый объём |
| — | SA-IC-05 | Ответный статус обработки IC-06; не новый сквозной бизнес-контракт CT-014 без отдельного решения |
| — | SA-IC-06 | Независимая аудиторская публикация; не подменяет IC-06 |

## Правила

1. Получатель не изменяет авторитетный агрегат поставщика.
2. WorkResultSubmitted не означает принятие.
3. SLA breach не является автоматическим отказом и не изменяет accepted quantity.
4. DP-13 получает только принятый объём, а не предъявленный или отклонённый.
5. Повтор передачи с тем же operation_id возвращает прежний результат обработки; иной payload с тем же ключом — конфликт.
6. Успешная передача не означает выставление счёта или оплату.
7. Неизвестный исход передачи требует сверки, а не слепого повторного создания финансового эффекта.