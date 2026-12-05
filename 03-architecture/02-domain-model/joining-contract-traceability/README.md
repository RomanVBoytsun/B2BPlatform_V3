# Трассируемость CT-001

Раздел связывает требования CT-001 с бизнес-правилами JC-01–JC-510, сценариями использования, критериями приёмки, методами проверки и применимыми PoC/ADR.

## Канонические реестры

- [Трассировка требований](traceability.md) — читаемое представление связей.
- [Структурированный реестр](traceability.json) — источник идентификаторов и связей.
- [Обратная трассировка](reverse-traceability.md) — переход от источника или сценария к правилам CT-001.
- [Остаточные пробелы](remaining-gaps.md) — связи и критерии, требующие дальнейшей детализации.

JSON является источником данных; Markdown-представления поддерживаются в согласованном состоянии. Наличие ссылки не доказывает семантическую полноту или выполнение проверки. Статус Passed (Пройдено) присваивается только при наличии проверяемого доказательства.

## Архитектурные и технические материалы

- [Технические решения TD-01–TD-12](technical-decisions/technical-decisions.md).
- [Остаточные гарантии и проверочные сценарии](residual-guarantees.md).
- [Транзакции и конкурентные операции](audits/transactions/transaction-audit.md).
- [Безопасность, полномочия и юридические доказательства](audits/security/security-audit.md).
- [DDD, владение данными и межконтекстные контракты](audits/ddd/ddd-audit.md).

## Детализация TD

1. [TD-01 — юридические факты и доказательства](technical-decisions/td-01-legal-facts.md).
2. [TD-02 — Permission и полномочия](technical-decisions/td-02-authorization.md).
3. [TD-03 — транзакции и конкурентные операции](technical-decisions/td-03-transactions.md).
4. [TD-04 — блокировка и отзыв доступа](technical-decisions/td-04-access-revocation.md).
5. [TD-05 — подключение и реактивация тенанта](technical-decisions/td-05-tenant-lifecycle.md).
6. [TD-06 — удаление и точка необратимости](technical-decisions/td-06-deletion.md).
7. [TD-07 — история и корректировка фактов](technical-decisions/td-07-history-correction.md).
8. [TD-08 — доменные события и доставка](technical-decisions/td-08-domain-events.md).
9. [TD-09 — хранение, архивирование и выдача документов](technical-decisions/td-09-storage-archive.md).
10. [TD-10 — нормативы, TTL и SLA/SLO](technical-decisions/td-10-normative-policy.md).
11. [TD-11 — интеграции](technical-decisions/td-11-integrations.md).
12. [TD-12 — DDD, агрегаты и сервисные границы](technical-decisions/td-12-ddd-boundaries.md).

## Контроль целостности

Локальная проверка выполняется скриптом `python3 verify_traceability.py`. Скрипт проверяет идентификаторы, группы, согласованность Markdown/JSON и существование поддерживаемых локальных ссылок. Он не заменяет смысловую проверку требований, юридическую экспертизу, PoC или технические испытания.

[К доменной модели](../README.md)
