# Сквозная трассировка 225 ячеек — TRM

**Статус:** Draft (Черновик), первичная индексация, не полная трассируемость. Базовый SHA 4a77961d4ed9e2ad0c902235766f6b7a15cbd4f8. 222 строки Partially Mapped (Частично сопоставлено), 3 Not Applicable (Не применяется); применимость унаследована из CM, кандидаты владельцев и VT — ориентиры, не подтверждённая семантическая связь. VT не выполнены. Точные ссылки проверены для 224 строк; оставшиеся пробелы обозначены отдельно. Сокращения CP/OB/TB — контуры; DP — паспорта; UM — группы правил.

[CM](16-cross-contract-domain-matrix.md) · [DP](19-ddd-domain-passports.md) · [VT](24-ddd-verification-register.md)


| ID | CT | Раздел | Прим. | Контур | Кандидат владельца | Документ / правило | Общий ориентир | Кандидат VT | Статус |
|---|---|---|---|---|---|---|---|---|---|
| TRM-001-01 | CT-001 | Бизнес-модель | A | CP | DP-04/05/06 (уточнить) | [JC-02](05-joining-contract.md), [JC-29](05-joining-contract.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-02 | CT-001 | Роли | A | CP | DP-04/05/06 (уточнить) | [JC-23](05-joining-contract.md), [JC-24](05-joining-contract.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-001-03 | CT-001 | Юридические факты | A | CP | DP-04/05/06 (уточнить) | [JC-21](05-joining-contract.md), [JC-25](05-joining-contract.md), [JC-35](05-joining-contract.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-001-04 | CT-001 | Жизненный цикл | A | CP | DP-04/05/06 (уточнить) | [JC-08](05-joining-contract.md), [JC-09](05-joining-contract.md), [JC-10](05-joining-contract.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-05 | CT-001 | Безопасность | A | CP | DP-04/05/06 (уточнить) | [JC-14](05-joining-contract.md), [JC-74](05-joining-contract.md), [JC-75](05-joining-contract.md), [JC-80](05-joining-contract.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-001-06 | CT-001 | Обязательства | A | CP | DP-04/05/06 (уточнить) | [JC-29](05-joining-contract.md), [JC-30](05-joining-contract.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-07 | CT-001 | Исполнение | C | CP | DP-04/05/06 (уточнить) | [JC-15](05-joining-contract.md), [JC-16](05-joining-contract.md), [JC-18](05-joining-contract.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-08 | CT-001 | SLA | — | CP | — (хозяйственная возможность) | [JC-49](05-joining-contract.md) | UM-08 | — | Not Applicable (Не применяется) |
| TRM-001-09 | CT-001 | Приёмка | — | CP | — (хозяйственная возможность) | [JC-22](05-joining-contract.md), [JC-25](05-joining-contract.md) | UM-09 | — | Not Applicable (Не применяется) |
| TRM-001-10 | CT-001 | Финансы | — | CP | — (хозяйственная возможность) | нет подтверждённого профильного правила | UM-10 | — | Not Applicable (Не применяется) |
| TRM-001-11 | CT-001 | Агрегаты | S | CP | DP-04/05/06 (уточнить) | [JC-02](05-joining-contract.md), [JC-07](05-joining-contract.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-12 | CT-001 | Команды и события | A | CP | DP-04/05/06 (уточнить) | [JC-431](05-joining-contract.md), [JC-432](05-joining-contract.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-13 | CT-001 | Транзакции | A | CP | DP-04/05/06 (уточнить) | [JC-07](05-joining-contract.md), [JC-43](05-joining-contract.md), [JC-80](05-joining-contract.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-001-14 | CT-001 | Сервисные границы | S | CP | DP-04/05/06 (уточнить) | [DD-R04](contexts/joining-contracts/service-boundary-assessment.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-001-15 | CT-001 | Аудит | A | CP | DP-04/05/06 (уточнить) | [JC-50](05-joining-contract.md), [JC-85](05-joining-contract.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-01 | CT-014 | Бизнес-модель | A | OB | DP-09 | [IT-01](07-it-outsourcing-contract.md), [IT-02](07-it-outsourcing-contract.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-02 | CT-014 | Роли | A | OB | DP-09 | [IT-08](07-it-outsourcing-contract.md), [IT-21](07-it-outsourcing-contract.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-014-03 | CT-014 | Юридические факты | A | OB | DP-09 | [IT-07](07-it-outsourcing-contract.md), [IT-11](07-it-outsourcing-contract.md), [IT-12](07-it-outsourcing-contract.md), [IT-13](07-it-outsourcing-contract.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-014-04 | CT-014 | Жизненный цикл | A | OB | DP-09 | [IT-15](07-it-outsourcing-contract.md), [IT-19](07-it-outsourcing-contract.md), [IT-20](07-it-outsourcing-contract.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-05 | CT-014 | Безопасность | A | OB | DP-02/06/09 | [IT-25](07-it-outsourcing-contract.md), [IT-27](07-it-outsourcing-contract.md), [IT-34](07-it-outsourcing-contract.md), [IT-35](07-it-outsourcing-contract.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-014-06 | CT-014 | Обязательства | A | OB | DP-09/10 | [IT-37](07-it-outsourcing-contract.md), [IT-38](07-it-outsourcing-contract.md), [TX-02](contexts/it-outsourcing/transactions.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-07 | CT-014 | Исполнение | A | OB | DP-10 | [IT-39](07-it-outsourcing-contract.md), [IT-40](07-it-outsourcing-contract.md), [IT-41](07-it-outsourcing-contract.md), [TX-04](contexts/it-outsourcing/transactions.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-08 | CT-014 | SLA | A | OB | DP-11 | [IT-62](07-it-outsourcing-contract.md), [IT-63](07-it-outsourcing-contract.md), [IT-64](07-it-outsourcing-contract.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-09 | CT-014 | Приёмка | A | OB | DP-12 | [IT-66](07-it-outsourcing-contract.md), [IT-67](07-it-outsourcing-contract.md), [TX-06](contexts/it-outsourcing/transactions.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-014-10 | CT-014 | Финансы | A | OB | DP-13 | [IT-68](07-it-outsourcing-contract.md), [IT-69](07-it-outsourcing-contract.md), [IT-71](07-it-outsourcing-contract.md), [TX-08](contexts/it-outsourcing/transactions.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-014-11 | CT-014 | Агрегаты | A | OB | DP-09–13 | [IT-DDD-01](contexts/it-outsourcing/README.md), [IT-DDD-04](contexts/it-outsourcing/README.md), [IT-DDD-06](contexts/it-outsourcing/README.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-12 | CT-014 | Команды и события | A | OB | DP-09–13 | [IT-DDD-11](contexts/it-outsourcing/commands-events.md), [IT-DDD-13](contexts/it-outsourcing/commands-events.md), [IT-DDD-16](contexts/it-outsourcing/commands-events.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-13 | CT-014 | Транзакции | A | OB | DP-09–13 | [IT-DDD-31](contexts/it-outsourcing/transactions.md), [IT-DDD-34](contexts/it-outsourcing/transactions.md), [IT-DDD-39](contexts/it-outsourcing/transactions.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-014-14 | CT-014 | Сервисные границы | A | OB | DP-09–13 | [IT-DDD-51](contexts/it-outsourcing/service-boundary-assessment.md), [IT-DDD-52](contexts/it-outsourcing/service-boundary-assessment.md), [IT-DDD-60](contexts/it-outsourcing/service-boundary-assessment.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-014-15 | CT-014 | Аудит | A | OB | DP-26 | [IT-DDD-40](contexts/it-outsourcing/transactions.md), [IT-36](07-it-outsourcing-contract.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-01 | CT-015 | Бизнес-модель | A | OB | DP-09 | [1C-D01-01](08-onec-support-contract.md), [1C-D01-02](08-onec-support-contract.md), [1C-D01-03](08-onec-support-contract.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-02 | CT-015 | Роли | A | OB | DP-09 | [1C-D02-01](08-onec-support-contract.md), [1C-D02-02](08-onec-support-contract.md), [1C-D02-03](08-onec-support-contract.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-015-03 | CT-015 | Юридические факты | A | OB | DP-09 | [1C-D03-01](08-onec-support-contract.md), [1C-D03-02](08-onec-support-contract.md), [1C-D03-03](08-onec-support-contract.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-015-04 | CT-015 | Жизненный цикл | A | OB | DP-09 | [1C-D04-01](08-onec-support-contract.md), [1C-D04-02](08-onec-support-contract.md), [1C-D04-03](08-onec-support-contract.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-05 | CT-015 | Безопасность | A | OB | DP-02/06/09 | [1C-D05-01](08-onec-support-contract.md), [1C-D05-02](08-onec-support-contract.md), [1C-D05-03](08-onec-support-contract.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-015-06 | CT-015 | Обязательства | A | OB | DP-09/10; профиль DP-22 | [1C-D06-01](08-onec-support-contract.md), [1C-D06-02](08-onec-support-contract.md), [1C-D06-03](08-onec-support-contract.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-07 | CT-015 | Исполнение | A | OB | DP-10; профиль DP-22 | [1C-D07-01](08-onec-support-contract.md), [1C-D07-02](08-onec-support-contract.md), [1C-D07-03](08-onec-support-contract.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-08 | CT-015 | SLA | A | OB | DP-11 | [1C-D08-01](08-onec-support-contract.md), [1C-D08-02](08-onec-support-contract.md), [1C-D08-03](08-onec-support-contract.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-09 | CT-015 | Приёмка | A | OB | DP-12 | [1C-D09-01](08-onec-support-contract.md), [1C-D09-02](08-onec-support-contract.md), [1C-D09-03](08-onec-support-contract.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-015-10 | CT-015 | Финансы | A | OB | DP-13 | [1C-D10-01](08-onec-support-contract.md), [1C-D10-02](08-onec-support-contract.md), [1C-D10-03](08-onec-support-contract.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-015-11 | CT-015 | Агрегаты | A | OB | DP-09–13; профиль DP-22 | [1C-D11-01](08-onec-support-contract.md), [1C-D11-02](08-onec-support-contract.md), [1C-D11-03](08-onec-support-contract.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-12 | CT-015 | Команды и события | A | OB | DP-09–13; профиль DP-22 | [1C-D12-01](08-onec-support-contract.md), [1C-D12-02](08-onec-support-contract.md), [1C-D12-03](08-onec-support-contract.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-13 | CT-015 | Транзакции | A | OB | DP-09–13; профиль DP-22 | [1C-D13-01](08-onec-support-contract.md), [1C-D13-02](08-onec-support-contract.md), [1C-D13-03](08-onec-support-contract.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-015-14 | CT-015 | Сервисные границы | A | OB | DP-09–13; профиль DP-22 | [1C-D14-01](08-onec-support-contract.md), [1C-D14-02](08-onec-support-contract.md), [1C-D14-03](08-onec-support-contract.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-015-15 | CT-015 | Аудит | A | OB | DP-26 | [1C-D15-01](08-onec-support-contract.md), [1C-D15-02](08-onec-support-contract.md), [1C-D15-03](08-onec-support-contract.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-01 | CT-002 | Бизнес-модель | A | TB | DP-09 | [TR-01](10-transport-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-02 | CT-002 | Роли | A | TB | DP-09 | [TR-02](10-transport-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-002-03 | CT-002 | Юридические факты | A | TB | DP-09 | [TR-03](10-transport-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-002-04 | CT-002 | Жизненный цикл | A | TB | DP-09 | [TR-04](10-transport-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-05 | CT-002 | Безопасность | A | TB | DP-02/06/09 | [TR-05](10-transport-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-002-06 | CT-002 | Обязательства | A | TB | DP-09/10; профиль DP-17 | [TR-06](10-transport-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-07 | CT-002 | Исполнение | A | TB | DP-10; профиль DP-17 | [TR-07](10-transport-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-08 | CT-002 | SLA | C | TB | DP-11 | [TR-08](10-transport-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-09 | CT-002 | Приёмка | A | TB | DP-12 | [TR-09](10-transport-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-002-10 | CT-002 | Финансы | A | TB | DP-13 | [TR-10](10-transport-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-002-11 | CT-002 | Агрегаты | S | TB | DP-09–13; профиль DP-17 | [TR-11](10-transport-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-12 | CT-002 | Команды и события | A | TB | DP-09–13; профиль DP-17 | [TR-12](10-transport-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-13 | CT-002 | Транзакции | A | TB | DP-09–13; профиль DP-17 | [TR-13](10-transport-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-002-14 | CT-002 | Сервисные границы | S | TB | DP-09–13; профиль DP-17 | [TR-14](10-transport-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-002-15 | CT-002 | Аудит | A | TB | DP-26 | [TR-15](10-transport-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-01 | CT-003 | Бизнес-модель | A | TB | DP-09 | [FF-01](10-transport-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-02 | CT-003 | Роли | A | TB | DP-09 | [FF-02](10-transport-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-003-03 | CT-003 | Юридические факты | A | TB | DP-09 | [FF-03](10-transport-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-003-04 | CT-003 | Жизненный цикл | A | TB | DP-09 | [FF-04](10-transport-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-05 | CT-003 | Безопасность | A | TB | DP-02/06/09 | [FF-05](10-transport-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-003-06 | CT-003 | Обязательства | A | TB | DP-09/10; профиль DP-17 | [FF-06](10-transport-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-07 | CT-003 | Исполнение | A | TB | DP-10; профиль DP-17 | [FF-07](10-transport-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-08 | CT-003 | SLA | C | TB | DP-11 | [FF-08](10-transport-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-09 | CT-003 | Приёмка | A | TB | DP-12 | [FF-09](10-transport-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-003-10 | CT-003 | Финансы | A | TB | DP-13 | [FF-10](10-transport-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-003-11 | CT-003 | Агрегаты | S | TB | DP-09–13; профиль DP-17 | [FF-11](10-transport-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-12 | CT-003 | Команды и события | A | TB | DP-09–13; профиль DP-17 | [FF-12](10-transport-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-13 | CT-003 | Транзакции | A | TB | DP-09–13; профиль DP-17 | [FF-13](10-transport-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-003-14 | CT-003 | Сервисные границы | S | TB | DP-09–13; профиль DP-17 | [FF-14](10-transport-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-003-15 | CT-003 | Аудит | A | TB | DP-26 | [FF-15](10-transport-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-01 | CT-012 | Бизнес-модель | A | TB | DP-09 | [WP-01](10-transport-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-02 | CT-012 | Роли | A | TB | DP-09 | [WP-02](10-transport-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-012-03 | CT-012 | Юридические факты | A | TB | DP-09 | [WP-03](10-transport-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-012-04 | CT-012 | Жизненный цикл | A | TB | DP-09 | [WP-04](10-transport-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-05 | CT-012 | Безопасность | A | TB | DP-02/06/09 | [WP-05](10-transport-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-012-06 | CT-012 | Обязательства | A | TB | DP-09/10; профиль DP-15/16/19 | [WP-06](10-transport-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-07 | CT-012 | Исполнение | A | TB | DP-19; профиль DP-15/16 | [WP-07](10-transport-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-08 | CT-012 | SLA | C | TB | DP-11 | [WP-08](10-transport-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-09 | CT-012 | Приёмка | A | TB | DP-12 | [WP-09](10-transport-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-012-10 | CT-012 | Финансы | A | TB | DP-13 | [WP-10](10-transport-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-012-11 | CT-012 | Агрегаты | S | TB | DP-09–13; профиль DP-15/16/19 | [WP-11](10-transport-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-12 | CT-012 | Команды и события | A | TB | DP-09–13; профиль DP-15/16/19 | [WP-12](10-transport-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-13 | CT-012 | Транзакции | A | TB | DP-09–13; профиль DP-15/16/19 | [WP-13](10-transport-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-012-14 | CT-012 | Сервисные границы | S | TB | DP-09–13; профиль DP-15/16/19 | [WP-14](10-transport-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-012-15 | CT-012 | Аудит | A | TB | DP-26 | [WP-15](10-transport-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-01 | CT-004 | Бизнес-модель | A | TB | DP-09 | [WR-01](11-wagon-maintenance-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-02 | CT-004 | Роли | A | TB | DP-09 | [WR-02](11-wagon-maintenance-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-004-03 | CT-004 | Юридические факты | A | TB | DP-09 | [WR-03](11-wagon-maintenance-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-004-04 | CT-004 | Жизненный цикл | A | TB | DP-09 | [WR-04](11-wagon-maintenance-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-05 | CT-004 | Безопасность | A | TB | DP-02/06/09 | [WR-05](11-wagon-maintenance-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-004-06 | CT-004 | Обязательства | A | TB | DP-09/10; профиль DP-18 | [WR-06](11-wagon-maintenance-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-07 | CT-004 | Исполнение | A | TB | DP-10; профиль DP-18 | [WR-07](11-wagon-maintenance-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-08 | CT-004 | SLA | C | TB | DP-11 | [WR-08](11-wagon-maintenance-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-09 | CT-004 | Приёмка | A | TB | DP-12 | [WR-09](11-wagon-maintenance-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-004-10 | CT-004 | Финансы | A | TB | DP-13 | [WR-10](11-wagon-maintenance-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-004-11 | CT-004 | Агрегаты | S | TB | DP-09–13; профиль DP-18 | [WR-11](11-wagon-maintenance-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-12 | CT-004 | Команды и события | A | TB | DP-09–13; профиль DP-18 | [WR-12](11-wagon-maintenance-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-13 | CT-004 | Транзакции | A | TB | DP-09–13; профиль DP-18 | [WR-13](11-wagon-maintenance-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-004-14 | CT-004 | Сервисные границы | S | TB | DP-09–13; профиль DP-18 | [WR-14](11-wagon-maintenance-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-004-15 | CT-004 | Аудит | A | TB | DP-26 | [WR-15](11-wagon-maintenance-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-01 | CT-008 | Бизнес-модель | A | TB | DP-09 | [WC-01](11-wagon-maintenance-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-02 | CT-008 | Роли | A | TB | DP-09 | [WC-02](11-wagon-maintenance-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-008-03 | CT-008 | Юридические факты | A | TB | DP-09 | [WC-03](11-wagon-maintenance-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-008-04 | CT-008 | Жизненный цикл | A | TB | DP-09 | [WC-04](11-wagon-maintenance-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-05 | CT-008 | Безопасность | A | TB | DP-02/06/09 | [WC-05](11-wagon-maintenance-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-008-06 | CT-008 | Обязательства | A | TB | DP-09/10; профиль DP-18 | [WC-06](11-wagon-maintenance-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-07 | CT-008 | Исполнение | A | TB | DP-10; профиль DP-18 | [WC-07](11-wagon-maintenance-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-08 | CT-008 | SLA | C | TB | DP-11 | [WC-08](11-wagon-maintenance-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-09 | CT-008 | Приёмка | A | TB | DP-12 | [WC-09](11-wagon-maintenance-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-008-10 | CT-008 | Финансы | A | TB | DP-13 | [WC-10](11-wagon-maintenance-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-008-11 | CT-008 | Агрегаты | S | TB | DP-09–13; профиль DP-18 | [WC-11](11-wagon-maintenance-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-12 | CT-008 | Команды и события | A | TB | DP-09–13; профиль DP-18 | [WC-12](11-wagon-maintenance-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-13 | CT-008 | Транзакции | A | TB | DP-09–13; профиль DP-18 | [WC-13](11-wagon-maintenance-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-008-14 | CT-008 | Сервисные границы | S | TB | DP-09–13; профиль DP-18 | [WC-14](11-wagon-maintenance-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-008-15 | CT-008 | Аудит | A | TB | DP-26 | [WC-15](11-wagon-maintenance-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-01 | CT-006 | Бизнес-модель | A | TB | DP-09 | [LS-01](12-wagon-fleet-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-02 | CT-006 | Роли | A | TB | DP-09 | [LS-02](12-wagon-fleet-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-006-03 | CT-006 | Юридические факты | A | TB | DP-09 | [LS-03](12-wagon-fleet-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-006-04 | CT-006 | Жизненный цикл | A | TB | DP-09 | [LS-04](12-wagon-fleet-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-05 | CT-006 | Безопасность | A | TB | DP-02/06/09 | [LS-05](12-wagon-fleet-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-006-06 | CT-006 | Обязательства | A | TB | DP-09/10; профиль DP-19 | [LS-06](12-wagon-fleet-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-07 | CT-006 | Исполнение | A | TB | DP-10; профиль DP-19 | [LS-07](12-wagon-fleet-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-08 | CT-006 | SLA | C | TB | DP-11 | [LS-08](12-wagon-fleet-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-09 | CT-006 | Приёмка | A | TB | DP-12 | [LS-09](12-wagon-fleet-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-006-10 | CT-006 | Финансы | A | TB | DP-13 | [LS-10](12-wagon-fleet-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-006-11 | CT-006 | Агрегаты | S | TB | DP-09–13; профиль DP-19 | [LS-11](12-wagon-fleet-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-12 | CT-006 | Команды и события | A | TB | DP-09–13; профиль DP-19 | [LS-12](12-wagon-fleet-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-13 | CT-006 | Транзакции | A | TB | DP-09–13; профиль DP-19 | [LS-13](12-wagon-fleet-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-006-14 | CT-006 | Сервисные границы | S | TB | DP-09–13; профиль DP-19 | [LS-14](12-wagon-fleet-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-006-15 | CT-006 | Аудит | A | TB | DP-26 | [LS-15](12-wagon-fleet-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-01 | CT-007 | Бизнес-модель | A | TB | DP-09 | [RI-01](12-wagon-fleet-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-02 | CT-007 | Роли | A | TB | DP-09 | [RI-02](12-wagon-fleet-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-007-03 | CT-007 | Юридические факты | A | TB | DP-09 | [RI-03](12-wagon-fleet-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-007-04 | CT-007 | Жизненный цикл | A | TB | DP-09 | [RI-04](12-wagon-fleet-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-05 | CT-007 | Безопасность | A | TB | DP-02/06/09 | [RI-05](12-wagon-fleet-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-007-06 | CT-007 | Обязательства | A | TB | DP-09/10; профиль DP-19 | [RI-06](12-wagon-fleet-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-07 | CT-007 | Исполнение | A | TB | DP-10; профиль DP-19 | [RI-07](12-wagon-fleet-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-08 | CT-007 | SLA | C | TB | DP-11 | [RI-08](12-wagon-fleet-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-09 | CT-007 | Приёмка | A | TB | DP-12 | [RI-09](12-wagon-fleet-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-007-10 | CT-007 | Финансы | A | TB | DP-13 | [RI-10](12-wagon-fleet-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-007-11 | CT-007 | Агрегаты | S | TB | DP-09–13; профиль DP-19 | [RI-11](12-wagon-fleet-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-12 | CT-007 | Команды и события | A | TB | DP-09–13; профиль DP-19 | [RI-12](12-wagon-fleet-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-13 | CT-007 | Транзакции | A | TB | DP-09–13; профиль DP-19 | [RI-13](12-wagon-fleet-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-007-14 | CT-007 | Сервисные границы | S | TB | DP-09–13; профиль DP-19 | [RI-14](12-wagon-fleet-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-007-15 | CT-007 | Аудит | A | TB | DP-26 | [RI-15](12-wagon-fleet-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-01 | CT-013 | Бизнес-модель | A | TB | DP-09 | [RO-01](12-wagon-fleet-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-02 | CT-013 | Роли | A | TB | DP-09 | [RO-02](12-wagon-fleet-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-013-03 | CT-013 | Юридические факты | A | TB | DP-09 | [RO-03](12-wagon-fleet-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-013-04 | CT-013 | Жизненный цикл | A | TB | DP-09 | [RO-04](12-wagon-fleet-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-05 | CT-013 | Безопасность | A | TB | DP-02/06/09 | [RO-05](12-wagon-fleet-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-013-06 | CT-013 | Обязательства | A | TB | DP-09/10; профиль DP-19 | [RO-06](12-wagon-fleet-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-07 | CT-013 | Исполнение | A | TB | DP-10; профиль DP-19 | [RO-07](12-wagon-fleet-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-08 | CT-013 | SLA | C | TB | DP-11 | [RO-08](12-wagon-fleet-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-09 | CT-013 | Приёмка | A | TB | DP-12 | [RO-09](12-wagon-fleet-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-013-10 | CT-013 | Финансы | A | TB | DP-13 | [RO-10](12-wagon-fleet-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-013-11 | CT-013 | Агрегаты | S | TB | DP-09–13; профиль DP-19 | [RO-11](12-wagon-fleet-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-12 | CT-013 | Команды и события | A | TB | DP-09–13; профиль DP-19 | [RO-12](12-wagon-fleet-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-13 | CT-013 | Транзакции | A | TB | DP-09–13; профиль DP-19 | [RO-13](12-wagon-fleet-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-013-14 | CT-013 | Сервисные границы | S | TB | DP-09–13; профиль DP-19 | [RO-14](12-wagon-fleet-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-013-15 | CT-013 | Аудит | A | TB | DP-26 | [RO-15](12-wagon-fleet-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-01 | CT-009 | Бизнес-модель | A | TB | DP-09 | [SA-01](12-wagon-fleet-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-02 | CT-009 | Роли | A | TB | DP-09 | [SA-02](12-wagon-fleet-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-009-03 | CT-009 | Юридические факты | A | TB | DP-09 | [SA-03](12-wagon-fleet-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-009-04 | CT-009 | Жизненный цикл | A | TB | DP-09 | [SA-04](12-wagon-fleet-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-05 | CT-009 | Безопасность | A | TB | DP-02/06/09 | [SA-05](12-wagon-fleet-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-009-06 | CT-009 | Обязательства | A | TB | DP-09/10; профиль DP-19 | [SA-06](12-wagon-fleet-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-07 | CT-009 | Исполнение | A | TB | DP-10; профиль DP-19 | [SA-07](12-wagon-fleet-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-08 | CT-009 | SLA | C | TB | DP-11 | [SA-08](12-wagon-fleet-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-09 | CT-009 | Приёмка | A | TB | DP-12 | [SA-09](12-wagon-fleet-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-009-10 | CT-009 | Финансы | A | TB | DP-13 | [SA-10](12-wagon-fleet-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-009-11 | CT-009 | Агрегаты | S | TB | DP-09–13; профиль DP-19 | [SA-11](12-wagon-fleet-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-12 | CT-009 | Команды и события | A | TB | DP-09–13; профиль DP-19 | [SA-12](12-wagon-fleet-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-13 | CT-009 | Транзакции | A | TB | DP-09–13; профиль DP-19 | [SA-13](12-wagon-fleet-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-009-14 | CT-009 | Сервисные границы | S | TB | DP-09–13; профиль DP-19 | [SA-14](12-wagon-fleet-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-009-15 | CT-009 | Аудит | A | TB | DP-26 | [SA-15](12-wagon-fleet-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-01 | CT-005 | Бизнес-модель | A | TB | DP-09 | [ST-01](13-wagon-storage-disposal-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-02 | CT-005 | Роли | A | TB | DP-09 | [ST-02](13-wagon-storage-disposal-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-005-03 | CT-005 | Юридические факты | A | TB | DP-09 | [ST-03](13-wagon-storage-disposal-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-005-04 | CT-005 | Жизненный цикл | A | TB | DP-09 | [ST-04](13-wagon-storage-disposal-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-05 | CT-005 | Безопасность | A | TB | DP-02/06/09 | [ST-05](13-wagon-storage-disposal-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-005-06 | CT-005 | Обязательства | A | TB | DP-09/10; профиль DP-20 | [ST-06](13-wagon-storage-disposal-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-07 | CT-005 | Исполнение | A | TB | DP-10; профиль DP-20 | [ST-07](13-wagon-storage-disposal-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-08 | CT-005 | SLA | C | TB | DP-11 | [ST-08](13-wagon-storage-disposal-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-09 | CT-005 | Приёмка | A | TB | DP-12 | [ST-09](13-wagon-storage-disposal-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-005-10 | CT-005 | Финансы | A | TB | DP-13 | [ST-10](13-wagon-storage-disposal-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-005-11 | CT-005 | Агрегаты | S | TB | DP-09–13; профиль DP-20 | [ST-11](13-wagon-storage-disposal-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-12 | CT-005 | Команды и события | A | TB | DP-09–13; профиль DP-20 | [ST-12](13-wagon-storage-disposal-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-13 | CT-005 | Транзакции | A | TB | DP-09–13; профиль DP-20 | [ST-13](13-wagon-storage-disposal-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-005-14 | CT-005 | Сервисные границы | S | TB | DP-09–13; профиль DP-20 | [ST-14](13-wagon-storage-disposal-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-005-15 | CT-005 | Аудит | A | TB | DP-26 | [ST-15](13-wagon-storage-disposal-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-01 | CT-010 | Бизнес-модель | A | TB | DP-09 | [SC-01](13-wagon-storage-disposal-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-02 | CT-010 | Роли | A | TB | DP-09 | [SC-02](13-wagon-storage-disposal-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-010-03 | CT-010 | Юридические факты | A | TB | DP-09 | [SC-03](13-wagon-storage-disposal-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-010-04 | CT-010 | Жизненный цикл | A | TB | DP-09 | [SC-04](13-wagon-storage-disposal-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-05 | CT-010 | Безопасность | A | TB | DP-02/06/09 | [SC-05](13-wagon-storage-disposal-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-010-06 | CT-010 | Обязательства | A | TB | DP-09/10; профиль DP-21 | [SC-06](13-wagon-storage-disposal-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-07 | CT-010 | Исполнение | A | TB | DP-10; профиль DP-21 | [SC-07](13-wagon-storage-disposal-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-08 | CT-010 | SLA | C | TB | DP-11 | [SC-08](13-wagon-storage-disposal-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-09 | CT-010 | Приёмка | A | TB | DP-12 | [SC-09](13-wagon-storage-disposal-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-010-10 | CT-010 | Финансы | A | TB | DP-13 | [SC-10](13-wagon-storage-disposal-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-010-11 | CT-010 | Агрегаты | S | TB | DP-09–13; профиль DP-21 | [SC-11](13-wagon-storage-disposal-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-12 | CT-010 | Команды и события | A | TB | DP-09–13; профиль DP-21 | [SC-12](13-wagon-storage-disposal-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-13 | CT-010 | Транзакции | A | TB | DP-09–13; профиль DP-21 | [SC-13](13-wagon-storage-disposal-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-010-14 | CT-010 | Сервисные границы | S | TB | DP-09–13; профиль DP-21 | [SC-14](13-wagon-storage-disposal-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-010-15 | CT-010 | Аудит | A | TB | DP-26 | [SC-15](13-wagon-storage-disposal-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-01 | CT-011 | Бизнес-модель | A | TB | DP-09 | [DS-01](13-wagon-storage-disposal-contract-group.md) | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-02 | CT-011 | Роли | A | TB | DP-09 | [DS-02](13-wagon-storage-disposal-contract-group.md) | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-011-03 | CT-011 | Юридические факты | A | TB | DP-09 | [DS-03](13-wagon-storage-disposal-contract-group.md) | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-011-04 | CT-011 | Жизненный цикл | A | TB | DP-09 | [DS-04](13-wagon-storage-disposal-contract-group.md) | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-05 | CT-011 | Безопасность | A | TB | DP-02/06/09 | [DS-05](13-wagon-storage-disposal-contract-group.md) | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-011-06 | CT-011 | Обязательства | A | TB | DP-09/10; профиль DP-21 | [DS-06](13-wagon-storage-disposal-contract-group.md) | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-07 | CT-011 | Исполнение | A | TB | DP-10; профиль DP-21 | [DS-07](13-wagon-storage-disposal-contract-group.md) | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-08 | CT-011 | SLA | C | TB | DP-11 | [DS-08](13-wagon-storage-disposal-contract-group.md) | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-09 | CT-011 | Приёмка | A | TB | DP-12 | [DS-09](13-wagon-storage-disposal-contract-group.md) | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-011-10 | CT-011 | Финансы | A | TB | DP-13 | [DS-10](13-wagon-storage-disposal-contract-group.md) | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-011-11 | CT-011 | Агрегаты | S | TB | DP-09–13; профиль DP-21 | [DS-11](13-wagon-storage-disposal-contract-group.md) | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-12 | CT-011 | Команды и события | A | TB | DP-09–13; профиль DP-21 | [DS-12](13-wagon-storage-disposal-contract-group.md) | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-13 | CT-011 | Транзакции | A | TB | DP-09–13; профиль DP-21 | [DS-13](13-wagon-storage-disposal-contract-group.md) | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-011-14 | CT-011 | Сервисные границы | S | TB | DP-09–13; профиль DP-21 | [DS-14](13-wagon-storage-disposal-contract-group.md) | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-011-15 | CT-011 | Аудит | A | TB | DP-26 | [DS-15](13-wagon-storage-disposal-contract-group.md) | UM-15 | — | Partially Mapped (Частично сопоставлено) |



[Аудит исходных требований и UC](28-requirement-uc-audit.md) · [Обратный индекс](28-requirement-uc-index.json).
