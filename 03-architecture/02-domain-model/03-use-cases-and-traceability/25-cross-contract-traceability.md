# Сквозная трассировка 225 ячеек — TRM

**Статус:** Draft (Черновик), первичная индексация, не полная трассируемость. Базовый SHA 4a77961d4ed9e2ad0c902235766f6b7a15cbd4f8. 222 строки Partially Mapped (Частично сопоставлено), 3 Not Applicable (Не применяется); применимость унаследована из CM. Кандидаты владельцев требуют семантического подтверждения; UC-кандидаты и их статус приведены в отдельных колонках и в JSON. UC-контроль: 171 кандидатная связь (66 уникальных UC ID), 0 обязательных бизнес-пробелов, 6 условных SLA-ячеек, 15 ячеек требуют профильного DDD/command-артефакта, 30 ячеек требуют архитектурных/аудиторских доказательств без отдельного бизнес-UC, 3 N/A. UC-TB-01 связывает UM-01–05 с типоспецифичными правилами CT-002–013. Связи UC — предложения для проверки, не подтверждённая семантическая полнота. Для 224 применимых строк в JSON заполнено 303 структурированных ссылки на правило, документ и текст правила; одна ячейка CT-001/финансы остаётся Not Applicable без профильного правила. Все 303 ID сверены с содержимым 12 исходных файлов. Source Review остаётся Open, VT не выполнены. Сокращения CP/OB/TB — контуры; DP — паспорта; UM — группы правил.

[CM](../02-contract-model/16-cross-contract-domain-matrix.md) · [DP](../01-ddd-foundations/19-ddd-domain-passports.md) · [VT](../01-ddd-foundations/24-ddd-verification-register.md)


| ID | CT | Раздел | Прим. | Контур | Кандидат владельца | UC-кандидаты | UC-контроль | Документ / правило | Общий ориентир | Кандидат VT | Статус |
|---|---|---|---|---|---|---|---|---|---|
| TRM-001-01 | CT-001 | Бизнес-модель | A | CP | DP-04/DP-03 | UC-01, UC-02 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-02 | CT-001 | Роли | A | CP | DP-04/DP-01/DP-02 | UC-01, UC-02, UC-03 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-001-03 | CT-001 | Юридические факты | A | CP | DP-04/DP-26 | UC-01, UC-02 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-001-04 | CT-001 | Жизненный цикл | A | CP | DP-04/DP-05 | UC-01, UC-02, UC-17, UC-18 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-05 | CT-001 | Безопасность | A | CP | DP-02/DP-06/DP-04/DP-07 | UC-01, UC-02, UC-17, UC-18, UC-07, UC-08, UC-10 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-001-06 | CT-001 | Обязательства | A | CP | DP-04/DP-05 | UC-01, UC-02, UC-18 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-07 | CT-001 | Исполнение | C | CP | DP-05/DP-04 | UC-01, UC-02, UC-18 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-08 | CT-001 | SLA | — | CP | — (хозяйственная возможность) | — | not_applicable | UM-08 | — | Not Applicable (Не применяется) |
| TRM-001-09 | CT-001 | Приёмка | — | CP | — (хозяйственная возможность) | — | not_applicable | UM-09 | — | Not Applicable (Не применяется) |
| TRM-001-10 | CT-001 | Финансы | — | CP | — (хозяйственная возможность) | — | not_applicable | UM-10 | — | Not Applicable (Не применяется) |
| TRM-001-11 | CT-001 | Агрегаты | S | CP | DP-04/DP-05 | UC-01, UC-02, UC-13 | candidate_mapping | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-12 | CT-001 | Команды и события | A | CP | DP-04/DP-05/DP-26 | UC-01, UC-02, UC-18, UC-19, UC-20 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-001-13 | CT-001 | Транзакции | A | CP | DP-04/DP-05/DP-02 | UC-01, UC-02, UC-13, UC-18 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-001-14 | CT-001 | Сервисные границы | S | CP | DP-04/DP-05 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-001-15 | CT-001 | Аудит | A | CP | DP-26/DP-04 | UC-01, UC-02, UC-18 | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-01 | CT-014 | Бизнес-модель | A | OB | DP-09 | UC-CT014-01, UC-CT014-02 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-02 | CT-014 | Роли | A | OB | DP-09/DP-02/DP-06 | UC-CT014-03, UC-CT014-04 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-014-03 | CT-014 | Юридические факты | A | OB | DP-09 | UC-CT014-01, UC-CT014-02 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-014-04 | CT-014 | Жизненный цикл | A | OB | DP-09/DP-10 | UC-CT014-02, UC-CT014-11 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-05 | CT-014 | Безопасность | A | OB | DP-02/DP-06/DP-09/DP-26 | UC-CT014-03, UC-CT014-04, UC-CT014-11 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-014-06 | CT-014 | Обязательства | A | OB | DP-09/DP-10 | UC-CT014-05, UC-CT014-06 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-07 | CT-014 | Исполнение | A | OB | DP-10 | UC-CT014-05, UC-CT014-06, UC-CT014-07, UC-CT014-12 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-08 | CT-014 | SLA | A | OB | DP-11/DP-09/DP-10 | UC-CT014-08 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-09 | CT-014 | Приёмка | A | OB | DP-12/DP-10 | UC-CT014-07, UC-CT014-09 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-014-10 | CT-014 | Финансы | A | OB | DP-13/DP-12/DP-09 | UC-CT014-09, UC-CT014-10 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-014-11 | CT-014 | Агрегаты | A | OB | DP-09/DP-10/DP-11/DP-12/DP-13 | UC-CT014-05, UC-CT014-07, UC-CT014-11 | candidate_mapping | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-12 | CT-014 | Команды и события | A | OB | DP-09/DP-10/DP-11/DP-12/DP-13 | UC-CT014-05, UC-CT014-06, UC-CT014-07, UC-CT014-08, UC-CT014-10, UC-CT014-12 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-014-13 | CT-014 | Транзакции | A | OB | DP-09/DP-10/DP-12/DP-13 | UC-CT014-05, UC-CT014-06, UC-CT014-07, UC-CT014-09, UC-CT014-10, UC-CT014-12 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-014-14 | CT-014 | Сервисные границы | A | OB | DP-09/DP-10/DP-11/DP-12/DP-13 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-014-15 | CT-014 | Аудит | A | OB | DP-26/DP-09/DP-10/DP-12/DP-13 | UC-CT014-04, UC-CT014-11, UC-CT014-12 | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-01 | CT-015 | Бизнес-модель | A | OB | DP-09/DP-22 | UC-CT015-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-02 | CT-015 | Роли | A | OB | DP-09/DP-02/DP-06/DP-22 | UC-CT015-01, UC-CT015-02, UC-CT015-03, UC-CT015-04 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-015-03 | CT-015 | Юридические факты | A | OB | DP-09/DP-22 | UC-CT015-03 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-015-04 | CT-015 | Жизненный цикл | A | OB | DP-09/DP-22 | UC-CT015-05 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-05 | CT-015 | Безопасность | A | OB | DP-02/DP-06/DP-09/DP-22/DP-26 | UC-CT015-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-015-06 | CT-015 | Обязательства | A | OB | DP-09/DP-10/DP-22 | UC-CT015-01, UC-CT015-03 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-07 | CT-015 | Исполнение | A | OB | DP-10/DP-22 | UC-CT015-02, UC-CT015-03 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-08 | CT-015 | SLA | A | OB | DP-11/DP-09/DP-22 | UC-CT015-04 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-09 | CT-015 | Приёмка | A | OB | DP-12/DP-10/DP-22 | UC-CT015-04 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-015-10 | CT-015 | Финансы | A | OB | DP-13/DP-09/DP-22 | UC-CT015-04 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-015-11 | CT-015 | Агрегаты | A | OB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-22 | UC-CT015-01 | candidate_mapping | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-12 | CT-015 | Команды и события | A | OB | DP-09/DP-10/DP-22 | UC-CT015-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-015-13 | CT-015 | Транзакции | A | OB | DP-09/DP-10/DP-12/DP-13/DP-22 | UC-CT015-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-015-14 | CT-015 | Сервисные границы | A | OB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-22 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-015-15 | CT-015 | Аудит | A | OB | DP-26/DP-22/DP-09 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-01 | CT-002 | Бизнес-модель | A | TB | DP-09/DP-17 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-02 | CT-002 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-002-03 | CT-002 | Юридические факты | A | TB | DP-09 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-002-04 | CT-002 | Жизненный цикл | A | TB | DP-09/DP-17 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-05 | CT-002 | Безопасность | A | TB | DP-02/DP-06/DP-09 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-002-06 | CT-002 | Обязательства | A | TB | DP-09/DP-17 | UC-CT002-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-07 | CT-002 | Исполнение | A | TB | DP-17/DP-10 | UC-CT002-01, UC-CT002-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-08 | CT-002 | SLA | C | TB | DP-11/DP-09/DP-17 | — | conditional_uc_if_profiled | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-09 | CT-002 | Приёмка | A | TB | DP-12/DP-17 | UC-CT002-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-002-10 | CT-002 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT002-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-002-11 | CT-002 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-17 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-12 | CT-002 | Команды и события | A | TB | DP-09/DP-10/DP-17 | UC-CT002-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-002-13 | CT-002 | Транзакции | A | TB | DP-17/DP-09/DP-12/DP-13 | UC-CT002-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-002-14 | CT-002 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-17 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-002-15 | CT-002 | Аудит | A | TB | DP-26/DP-09/DP-17 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-01 | CT-003 | Бизнес-модель | A | TB | DP-09/DP-17 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-02 | CT-003 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-003-03 | CT-003 | Юридические факты | A | TB | DP-09 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-003-04 | CT-003 | Жизненный цикл | A | TB | DP-09/DP-17 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-05 | CT-003 | Безопасность | A | TB | DP-02/DP-06/DP-09 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-003-06 | CT-003 | Обязательства | A | TB | DP-09/DP-17 | UC-CT003-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-07 | CT-003 | Исполнение | A | TB | DP-17/DP-10 | UC-CT003-01, UC-CT003-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-08 | CT-003 | SLA | C | TB | DP-11/DP-09/DP-17 | UC-CT003-02 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-09 | CT-003 | Приёмка | A | TB | DP-12/DP-17 | UC-CT003-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-003-10 | CT-003 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT003-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-003-11 | CT-003 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-17 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-12 | CT-003 | Команды и события | A | TB | DP-09/DP-10/DP-17 | UC-CT003-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-003-13 | CT-003 | Транзакции | A | TB | DP-17/DP-09/DP-12/DP-13 | UC-CT003-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-003-14 | CT-003 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-17 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-003-15 | CT-003 | Аудит | A | TB | DP-26/DP-09/DP-17 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-01 | CT-012 | Бизнес-модель | A | TB | DP-09/DP-19 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-02 | CT-012 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-012-03 | CT-012 | Юридические факты | A | TB | DP-09/DP-15 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-012-04 | CT-012 | Жизненный цикл | A | TB | DP-09/DP-19 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-05 | CT-012 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-012-06 | CT-012 | Обязательства | A | TB | DP-09/DP-19 | UC-CT012-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-07 | CT-012 | Исполнение | A | TB | DP-19/DP-10/DP-16 | UC-CT012-01, UC-CT012-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-08 | CT-012 | SLA | C | TB | DP-11/DP-09/DP-19 | UC-CT012-02 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-09 | CT-012 | Приёмка | A | TB | DP-12/DP-19 | UC-CT012-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-012-10 | CT-012 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT012-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-012-11 | CT-012 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-12 | CT-012 | Команды и события | A | TB | DP-09/DP-10/DP-19/DP-15/DP-16 | UC-CT012-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-012-13 | CT-012 | Транзакции | A | TB | DP-19/DP-09/DP-12/DP-13/DP-15/DP-16 | UC-CT012-01 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-012-14 | CT-012 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-19 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-012-15 | CT-012 | Аудит | A | TB | DP-26/DP-09/DP-19 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-01 | CT-004 | Бизнес-модель | A | TB | DP-09/DP-18 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-02 | CT-004 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-004-03 | CT-004 | Юридические факты | A | TB | DP-09 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-004-04 | CT-004 | Жизненный цикл | A | TB | DP-09/DP-18 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-05 | CT-004 | Безопасность | A | TB | DP-02/DP-06/DP-09 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-004-06 | CT-004 | Обязательства | A | TB | DP-09/DP-18 | UC-CT004-01, UC-CT004-02 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-07 | CT-004 | Исполнение | A | TB | DP-18/DP-10/DP-16 | UC-CT004-01, UC-CT004-02, UC-CT004-03 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-08 | CT-004 | SLA | C | TB | DP-11/DP-09/DP-18 | UC-CT004-03 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-09 | CT-004 | Приёмка | A | TB | DP-12/DP-18 | UC-CT004-03, UC-CT004-04 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-004-10 | CT-004 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT004-04 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-004-11 | CT-004 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-18/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-12 | CT-004 | Команды и события | A | TB | DP-09/DP-10/DP-18/DP-16 | UC-CT004-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-004-13 | CT-004 | Транзакции | A | TB | DP-18/DP-09/DP-12/DP-13/DP-16 | UC-CT004-04 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-004-14 | CT-004 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-18 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-004-15 | CT-004 | Аудит | A | TB | DP-26/DP-09/DP-18 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-01 | CT-008 | Бизнес-модель | A | TB | DP-09/DP-18 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-02 | CT-008 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-008-03 | CT-008 | Юридические факты | A | TB | DP-09 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-008-04 | CT-008 | Жизненный цикл | A | TB | DP-09/DP-18 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-05 | CT-008 | Безопасность | A | TB | DP-02/DP-06/DP-09 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-008-06 | CT-008 | Обязательства | A | TB | DP-09/DP-18 | UC-CT008-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-07 | CT-008 | Исполнение | A | TB | DP-18/DP-10/DP-16 | UC-CT008-01, UC-CT008-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-08 | CT-008 | SLA | C | TB | DP-11/DP-09/DP-18 | UC-CT008-02 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-09 | CT-008 | Приёмка | A | TB | DP-12/DP-18 | UC-CT008-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-008-10 | CT-008 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT008-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-008-11 | CT-008 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-18/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-12 | CT-008 | Команды и события | A | TB | DP-09/DP-10/DP-18/DP-16 | UC-CT008-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-008-13 | CT-008 | Транзакции | A | TB | DP-18/DP-09/DP-12/DP-13/DP-16 | UC-CT008-03 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-008-14 | CT-008 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-18 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-008-15 | CT-008 | Аудит | A | TB | DP-26/DP-09/DP-18 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-01 | CT-006 | Бизнес-модель | A | TB | DP-09/DP-19 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-02 | CT-006 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-006-03 | CT-006 | Юридические факты | A | TB | DP-09/DP-15 | UC-CT006-02, UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-006-04 | CT-006 | Жизненный цикл | A | TB | DP-09/DP-19 | UC-CT006-02, UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-05 | CT-006 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-006-06 | CT-006 | Обязательства | A | TB | DP-09/DP-19 | UC-CT006-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-07 | CT-006 | Исполнение | A | TB | DP-19/DP-10/DP-16 | UC-CT006-01, UC-CT006-03 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-08 | CT-006 | SLA | C | TB | DP-11/DP-09/DP-19 | — | conditional_uc_if_profiled | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-09 | CT-006 | Приёмка | A | TB | DP-12/DP-19 | UC-CT006-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-006-10 | CT-006 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT006-02 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-006-11 | CT-006 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-12 | CT-006 | Команды и события | A | TB | DP-09/DP-10/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-006-13 | CT-006 | Транзакции | A | TB | DP-19/DP-09/DP-12/DP-13/DP-15/DP-16 | UC-CT006-03 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-006-14 | CT-006 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-19 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-006-15 | CT-006 | Аудит | A | TB | DP-26/DP-09/DP-19 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-01 | CT-007 | Бизнес-модель | A | TB | DP-09/DP-19 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-02 | CT-007 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-007-03 | CT-007 | Юридические факты | A | TB | DP-09/DP-15 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-007-04 | CT-007 | Жизненный цикл | A | TB | DP-09/DP-19 | UC-CT007-02, UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-05 | CT-007 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-007-06 | CT-007 | Обязательства | A | TB | DP-09/DP-19 | UC-CT007-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-07 | CT-007 | Исполнение | A | TB | DP-19/DP-10/DP-16 | UC-CT007-01, UC-CT007-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-08 | CT-007 | SLA | C | TB | DP-11/DP-09/DP-19 | — | conditional_uc_if_profiled | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-09 | CT-007 | Приёмка | A | TB | DP-12/DP-19 | UC-CT007-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-007-10 | CT-007 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT007-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-007-11 | CT-007 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-12 | CT-007 | Команды и события | A | TB | DP-09/DP-10/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-007-13 | CT-007 | Транзакции | A | TB | DP-19/DP-09/DP-12/DP-13/DP-15/DP-16 | UC-CT007-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-007-14 | CT-007 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-19 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-007-15 | CT-007 | Аудит | A | TB | DP-26/DP-09/DP-19 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-01 | CT-013 | Бизнес-модель | A | TB | DP-09/DP-19 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-02 | CT-013 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-013-03 | CT-013 | Юридические факты | A | TB | DP-09/DP-15 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-013-04 | CT-013 | Жизненный цикл | A | TB | DP-09/DP-19 | UC-CT013-02, UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-05 | CT-013 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-CT013-01, UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-013-06 | CT-013 | Обязательства | A | TB | DP-09/DP-19 | UC-CT013-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-07 | CT-013 | Исполнение | A | TB | DP-19/DP-10/DP-16 | UC-CT013-01, UC-CT013-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-08 | CT-013 | SLA | C | TB | DP-11/DP-09/DP-19 | — | conditional_uc_if_profiled | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-09 | CT-013 | Приёмка | A | TB | DP-12/DP-19 | UC-CT013-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-013-10 | CT-013 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT013-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-013-11 | CT-013 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-12 | CT-013 | Команды и события | A | TB | DP-09/DP-10/DP-19/DP-15/DP-16 | — | supporting_artifact_gap | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-013-13 | CT-013 | Транзакции | A | TB | DP-19/DP-09/DP-12/DP-13/DP-15/DP-16 | UC-CT013-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-013-14 | CT-013 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-19 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-013-15 | CT-013 | Аудит | A | TB | DP-26/DP-09/DP-19 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-01 | CT-009 | Бизнес-модель | A | TB | DP-09/DP-19 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-02 | CT-009 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-009-03 | CT-009 | Юридические факты | A | TB | DP-09/DP-15 | UC-CT009-03, UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-009-04 | CT-009 | Жизненный цикл | A | TB | DP-09/DP-19 | UC-CT009-03, UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-05 | CT-009 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-CT009-01, UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-009-06 | CT-009 | Обязательства | A | TB | DP-09/DP-19 | UC-CT009-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-07 | CT-009 | Исполнение | A | TB | DP-19/DP-10 | UC-CT009-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-08 | CT-009 | SLA | C | TB | DP-11/DP-09/DP-19 | — | conditional_uc_if_profiled | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-09 | CT-009 | Приёмка | A | TB | DP-12/DP-19 | UC-CT009-02 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-009-10 | CT-009 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT009-02 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-009-11 | CT-009 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-19/DP-15 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-12 | CT-009 | Команды и события | A | TB | DP-09/DP-10/DP-19/DP-15 | UC-CT009-03 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-009-13 | CT-009 | Транзакции | A | TB | DP-19/DP-09/DP-12/DP-13/DP-15 | UC-CT009-01 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-009-14 | CT-009 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-19 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-009-15 | CT-009 | Аудит | A | TB | DP-26/DP-09/DP-19 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-01 | CT-005 | Бизнес-модель | A | TB | DP-09/DP-20 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-02 | CT-005 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-005-03 | CT-005 | Юридические факты | A | TB | DP-09 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-005-04 | CT-005 | Жизненный цикл | A | TB | DP-09/DP-20 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-05 | CT-005 | Безопасность | A | TB | DP-02/DP-06/DP-09 | UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-005-06 | CT-005 | Обязательства | A | TB | DP-09/DP-20 | UC-CT005-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-07 | CT-005 | Исполнение | A | TB | DP-20/DP-10/DP-16 | UC-CT005-01, UC-CT005-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-08 | CT-005 | SLA | C | TB | DP-11/DP-09/DP-20 | UC-CT005-03 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-09 | CT-005 | Приёмка | A | TB | DP-12/DP-20 | UC-CT005-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-005-10 | CT-005 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT005-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-005-11 | CT-005 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-20/DP-16 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-12 | CT-005 | Команды и события | A | TB | DP-09/DP-10/DP-20/DP-16 | UC-CT005-02 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-005-13 | CT-005 | Транзакции | A | TB | DP-20/DP-09/DP-12/DP-13/DP-16 | UC-CT005-01 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-005-14 | CT-005 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-20 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-005-15 | CT-005 | Аудит | A | TB | DP-26/DP-09/DP-20 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-01 | CT-010 | Бизнес-модель | A | TB | DP-09/DP-21 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-02 | CT-010 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-010-03 | CT-010 | Юридические факты | A | TB | DP-09/DP-15/DP-21 | UC-CT010-03, UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-010-04 | CT-010 | Жизненный цикл | A | TB | DP-09/DP-21 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-05 | CT-010 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-CT010-01, UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-010-06 | CT-010 | Обязательства | A | TB | DP-09/DP-21 | UC-CT010-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-07 | CT-010 | Исполнение | A | TB | DP-21/DP-10 | UC-CT010-01, UC-CT010-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-08 | CT-010 | SLA | C | TB | DP-11/DP-09/DP-21 | — | conditional_uc_if_profiled | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-09 | CT-010 | Приёмка | A | TB | DP-12/DP-21 | UC-CT010-02 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-010-10 | CT-010 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT010-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-010-11 | CT-010 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-21/DP-15 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-12 | CT-010 | Команды и события | A | TB | DP-09/DP-10/DP-21/DP-15 | UC-CT010-03 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-010-13 | CT-010 | Транзакции | A | TB | DP-21/DP-09/DP-12/DP-13/DP-15 | UC-CT010-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-010-14 | CT-010 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-21 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-010-15 | CT-010 | Аудит | A | TB | DP-26/DP-09/DP-21 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-01 | CT-011 | Бизнес-модель | A | TB | DP-09/DP-21 | UC-TB-01 | candidate_mapping | UM-01 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-02 | CT-011 | Роли | A | TB | DP-09/DP-02/DP-06 | UC-TB-01 | candidate_mapping | UM-02 | VT-03/04 | Partially Mapped (Частично сопоставлено) |
| TRM-011-03 | CT-011 | Юридические факты | A | TB | DP-09/DP-15/DP-21 | UC-TB-01 | candidate_mapping | UM-03 | VT-05–08 | Partially Mapped (Частично сопоставлено) |
| TRM-011-04 | CT-011 | Жизненный цикл | A | TB | DP-09/DP-21 | UC-TB-01 | candidate_mapping | UM-04 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-05 | CT-011 | Безопасность | A | TB | DP-02/DP-06/DP-09/DP-15 | UC-CT011-01, UC-TB-01 | candidate_mapping | UM-05 | VT-01–08 | Partially Mapped (Частично сопоставлено) |
| TRM-011-06 | CT-011 | Обязательства | A | TB | DP-09/DP-21 | UC-CT011-01 | candidate_mapping | UM-06 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-07 | CT-011 | Исполнение | A | TB | DP-21/DP-10 | UC-CT011-02 | candidate_mapping | UM-07 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-08 | CT-011 | SLA | C | TB | DP-11/DP-09/DP-21 | UC-CT011-02 | candidate_mapping | UM-08 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-09 | CT-011 | Приёмка | A | TB | DP-12/DP-21 | UC-CT011-03 | candidate_mapping | UM-09 | VT-28/29/31 | Partially Mapped (Частично сопоставлено) |
| TRM-011-10 | CT-011 | Финансы | A | TB | DP-13/DP-12/DP-09 | UC-CT011-03 | candidate_mapping | UM-10 | VT-30/32 | Partially Mapped (Частично сопоставлено) |
| TRM-011-11 | CT-011 | Агрегаты | S | TB | DP-09/DP-10/DP-12/DP-13/DP-21/DP-15 | — | supporting_artifact_gap | UM-11 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-12 | CT-011 | Команды и события | A | TB | DP-09/DP-10/DP-21/DP-15 | UC-CT011-03 | candidate_mapping | UM-12 | — | Partially Mapped (Частично сопоставлено) |
| TRM-011-13 | CT-011 | Транзакции | A | TB | DP-21/DP-09/DP-12/DP-13/DP-15 | UC-CT011-02 | candidate_mapping | UM-13 | VT-28–32 | Partially Mapped (Частично сопоставлено) |
| TRM-011-14 | CT-011 | Сервисные границы | S | TB | DP-09/DP-10/DP-11/DP-12/DP-13/DP-21 | — | architecture_or_evidence_artifact | UM-14 | VT-33–38 | Partially Mapped (Частично сопоставлено) |
| TRM-011-15 | CT-011 | Аудит | A | TB | DP-26/DP-09/DP-21 | — | architecture_or_evidence_artifact | UM-15 | — | Partially Mapped (Частично сопоставлено) |



[Аудит исходных требований и UC](28-requirement-uc-audit.md) · [Обратный индекс](28-requirement-uc-index.json).
