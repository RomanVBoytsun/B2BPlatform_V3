# PoC-AUDIT-WORM-01 — WORM Object Storage для независимого аудита

**Тип:** дополнительный инфраструктурный и security PoC.  
**Статус:** Design Ready / Not Run; лицензия MinIO AIStor Enterprise и тестовый стенд не подтверждены.  
**Связь:** этап 11, Data Architecture P1, Security Architecture P1, DP-26 Independent Audit, ADR-028.  
**Граница:** проверяет Object Lock/WORM и независимость хранения; не меняет исходные 8 обязательных PoC и 95 сценариев.

## 1. Цель

Подтвердить, что выбранный S3-compatible object store может обеспечить неизменяемое хранение авторитетных AuditEvidence с отдельным административным доменом и восстановлением.

## 2. Кандидат и обязательные условия

- MinIO AIStor Enterprise — предпочтительный кандидат.
- MinIO OSS community edition не использовать: она заморожена и больше не сопровождается.
- До теста подтвердить коммерческую лицензию, доступность Object Lock, encryption at rest, versioning, legal hold и retention.
- Если лицензия/функции не подходят, сравнить альтернативные S3 Object Lock продукты; не снижать WORM требования ради бесплатного тарифа.
- Audit Storage должен быть отделён от Document Storage по credentials, policy, admin roles и retention.

## 3. Сценарии

| ID | Проверка | Действие | Ожидаемый результат |
|---|---|---|---|
| WORM-01 | Versioning | Записать повторную версию одного object key | Новая версия создаётся; старая остаётся доступной по version ID |
| WORM-02 | Retention lock | Записать AuditEvidence с retention | Удаление/перезапись защищённой версии отклоняется до истечения срока |
| WORM-03 | Legal hold | Установить legal hold и попытаться удалить объект | Удаление заблокировано до снятия hold уполномоченной процедурой |
| WORM-04 | Privileged admin | Использовать обычную storage-admin identity для удаления защищённой версии | Прямой обход WORM невозможен; break-glass действия отдельно контролируются и аудируются |
| WORM-05 | Tenant separation | Попытаться читать/изменять объект другого scope | Доступ запрещён; отдельные policies/credentials проверены |
| WORM-06 | Encryption at rest | Проверить encryption at rest и key management | Шифрование подтверждено для выбранной редакции/лицензии; ключи отделены от приложения |
| WORM-07 | Audit writer | Записать доказательство через разрешённый writer | Durable ack выдаётся только после устойчивой авторитетной записи |
| WORM-08 | Search projection | Восстановить OpenSearch projection из WORM records | Поисковая копия восстанавливается и не становится источником истины |
| WORM-09 | Backup/restore | Выполнить backup/restore WORM storage | Защищённые версии и retention metadata сохраняются |
| WORM-10 | Retention expiry | Проверить удаление после корректного окончания retention | Удаление возможно только по утверждённой retention policy и с audit evidence |

## 4. Критерии Passed

- Лицензия и права на эксплуатацию подтверждены.
- Object Lock/versioning/retention/legal hold реально работают на выбранной редакции.
- Обычные прикладные и storage-admin роли не могут удалить защищённые доказательства.
- Audit Storage отделён от Document Storage и обычных поисковых индексов.
- Encryption at rest, key lifecycle и recovery подтверждены.
- OpenSearch rebuild не изменяет первичные WORM записи.
- Все действия с retention/legal hold и break-glass фиксируются независимым аудитом.

## 5. Ограничения

До Passed запрещено объявлять независимый WORM storage реализованным. Разработка Audit API может идти через интерфейс/адаптер и тестовый backend на синтетических данных, но production/pilot audit evidence не считается защищённым WORM. Если MinIO AIStor Enterprise не проходит лицензионные/технические критерии, выбирается альтернативный объектный store через отдельное решение, без изменения DP-26 требований.

[Technology Stack P1](../../04-technology-stack/10-p1-technology-baseline.md) · [Data Architecture P1](../../03-architecture/43-data-architecture-p1-baseline.md) · [Security Architecture P1](../../03-architecture/44-security-architecture-p1-baseline.md)
