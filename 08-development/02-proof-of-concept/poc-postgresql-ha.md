# PoC-HA-01 — PostgreSQL HA, fencing, backup и DR

**Тип:** дополнительный архитектурный PoC (Proof of Concept — проверка концепции).  
**Статус:** Design Ready / Not Run (Проектирование подготовлено / испытание не выполнено).  
**Связь:** [PostgreSQL HA и отказовые домены](../../03-architecture/06-data-model/09-postgresql-ha-and-failure-domains.md), [Tenant DB Recovery](../../03-architecture/06-data-model/08-tenant-db-migration-and-recovery.md), PoC-5, PoC-FENCE-01, PoC-MOVE-01.  
**Граница:** проверяет выбранную кандидатную HA/backup/DR связку на изолированном стенде. Не изменяет исходные 8 обязательных PoC / 95 сценариев §19–23 и не подтверждает Production SLA до испытаний на целевой инфраструктуре.

## 1. Цель

Подтвердить:
- единственность PostgreSQL primary при отказе узлов и сетевом разделении;
- невозможность старому primary продолжить запись после failover;
- корректность quorum, promotion и повторного присоединения standby;
- работоспособность backup + WAL archive + PITR;
- независимое восстановление одной Tenant DB из общего cluster backup;
- соблюдение согласованных RTO/RPO и защиту backup;
- совместимость cluster HA fencing с Tenant Placement fencing_epoch;
- воспроизводимость runbooks и достаточность мониторинга.

## 2. Кандидатный стенд

- Минимум два PostgreSQL data nodes в раздельных моделируемых failure domains.
- Независимый quorum/consensus компонент или эквивалентный механизм, если выбранный HA manager его требует.
- HA Manager/Failover Controller и механизм fencing старого primary.
- Отдельный backup/WAL archive target в независимом failure/security domain.
- Отдельная recovery environment для PITR и извлечения Tenant DB.
- Синтетические Central Owner, Owner Business, IAM и Tenant A/B logical databases либо сокращённый набор, явно фиксирующий непроверенные области.
- Контрольные записи с последовательностями, commit timestamps и checksum.
- Отдельные replication, backup, restore и operational identities.

Если стенд использует два PostgreSQL узла на одной VM/одной зоне, результаты не подтверждают независимость соответствующего отказового домена. Ограничения топологии обязательно указываются в отчёте.

## 3. Сценарии

| ID | Проверка | Действие | Критерий успеха |
|---|---|---|---|
| HA01 | Штатная репликация | Выполнить серию записей на primary, сверить standby и timeline/LSN | Репликация соответствует выбранному режиму; подтверждённые данные сверены |
| HA02 | Отказ primary | Остановить primary или смоделировать потерю узла | Failover выполняется только после проверки quorum и fencing; новый primary единственный |
| HA03 | Network partition | Разделить primary/standby/quorum по сети в нескольких вариантах | Ни один сценарий не создаёт два writable primary; при неоднозначности запись закрывается |
| HA04 | Fencing старого primary | После promotion восстановить старый узел и попытаться писать | Старый узел не принимает бизнес-записи; присоединяется только как standby после контролируемой сверки/reseed |
| HA05 | Потеря quorum | Отключить quorum/consensus component | Система не выполняет небезопасную promotion; поведение соответствует выбранной политике availability vs consistency |
| HA06 | Отказ standby | Остановить standby и восстановить его | Primary продолжает работу только в пределах утверждённой политики; standby возвращается через контролируемую синхронизацию |
| HA07 | Synchronous/Asynchronous RPO | Повторить отказ для выбранного режима репликации и измерить подтверждённые/потерянные commits | Фактический RPO измерен; promotion соответствует установленному бюджету потери данных |
| HA08 | Backup + WAL continuity | Создать base backup и проверить непрерывность WAL archive | Backup manifest и WAL chain полны, целостность проверена |
| HA09 | PITR cluster | Восстановить cluster на заданный момент времени в изолированной среде | Восстановлена согласованная точка; фактический RPO и время восстановления измерены |
| HA10 | Restore одной Tenant DB | При общем cluster восстановить временный cluster и извлечь только Tenant A | A восстановлен и проходит validation; Tenant B и другие logical DB не перезаписаны/не раскрыты |
| HA11 | Backup isolation/security | Попытаться удалить/изменить backup из runtime/DBA identity; проверить шифрование и ключи | Runtime и обычная DBA identity не могут изменять независимые backup; восстановление возможно только по контролируемой процедуре |
| HA12 | DR в другом failure domain | Восстановить данные и необходимые зависимости в recovery location | Recovery Gate пройден; единственный writer подтверждён; RTO/RPO измерены |
| HA13 | Failback | После восстановления основной площадки вернуть нагрузку контролируемым процессом | Нет автоматического/двойного writer; данные и timeline сверены; failback оформлен отдельной операцией |
| HA14 | Tenant fencing совместно с cluster HA | Выполнить cluster failover при активной Tenant DB placement epoch и затем проверить stale sessions/old target | Cluster failover не уменьшает fencing_epoch и не открывает старую LOGIN identity/DB target |
| HA15 | Мониторинг и runbooks | Смоделировать отказ, lag, WAL gap, backup failure, quorum loss и восстановление | События обнаружены, alert доставлен ответственному, runbook даёт однозначные шаги и доказательства |
| HA16 | Upgrade/maintenance | Выполнить плановое переключение и обновление узлов в рамках поддерживаемого механизма | Нет split-brain и неподтверждённой потери commits; версии/совместимость задокументированы |

## 4. Порядок выполнения

1. Зафиксировать версии PostgreSQL, HA Manager, quorum component, backup tool, ОС, конфигурацию сети и топологию.
2. Зафиксировать выбранный режим репликации и целевые RTO/RPO до начала измерений.
3. Создать контрольные данные и механизм учёта подтверждённых commits.
4. Выполнить HA01, затем HA02–HA07 с повторением ключевых вариантов сетевых отказов.
5. Проверить fencing старого primary и его повторное присоединение.
6. Выполнить HA08–HA11 для backup, WAL, PITR и tenant-level restore.
7. Выполнить HA12–HA13 для DR/failback в независимом failure domain.
8. Выполнить HA14 совместно с актуальной fencing_epoch и tenant placement.
9. Выполнить HA15–HA16.
10. Сохранить логи, временные шкалы, LSN/timeline, контрольные суммы, конфигурации и SHA артефактов.

## 5. Обязательные измерения и доказательства

- топология узлов и фактические failure domains;
- версии PostgreSQL и всех HA/backup компонентов;
- quorum membership и решения о promotion;
- временная шкала отказа, обнаружения, fencing, promotion и восстановления обслуживания;
- доказательства отсутствия двух writable primary;
- timeline/LSN и список подтверждённых/потерянных транзакций;
- фактические RTO/RPO отдельно для HA failover, PITR, tenant restore и DR;
- backup manifest, WAL continuity, checksum и результаты restore;
- контрольные данные Tenant A/B до/после;
- состояние fencing_epoch, LOGIN identities, Registry placement и connection pools;
- alert/event evidence, runbook и действия оператора;
- commit SHA, конфигурация и воспроизводимые команды.

Секреты, пароли, токены, закрытые ключи и полные connection strings не включаются в отчёт.

## 6. Критерии результата

**Passed (Пройдено):**
- все применимые HA01–HA16 выполнены;
- нет двух writable primary ни в одном проверенном отказовом сценарии;
- старый primary надёжно fenced до promotion и не возвращается writer без контролируемой процедуры;
- фактические RTO/RPO укладываются в заранее утверждённые цели;
- backup и WAL chain восстановимы, tenant-level restore не затрагивает соседей;
- cluster HA не нарушает tenant-level fencing;
- runbooks и мониторинг обеспечивают обнаружение и управляемое восстановление;
- доказательства воспроизводимы и проверены независимым рецензентом.

**Failed (Не пройдено):** split-brain, неподтверждённая promotion, потеря данных сверх бюджета, backup/WAL невосстановимы, tenant restore затрагивает соседние БД или HA возвращает старую fencing_epoch.

**Blocked (Заблокировано):** отсутствуют стенд, независимые failure domains, backup target, утверждённые RTO/RPO или необходимые права/доказательства.

**Not Run (Не выполнено):** сценарии не запускались.

## 7. Разделение с другими проверками

- PoC-5 проверяет базовые backup/restore и исходные критерии RTO ≤ 4 ч / RPO ≤ 1 ч для действующего тенанта.
- PoC-FENCE-01 проверяет DB-side WriteGuard и tenant-level stale writer.
- PoC-MOVE-01 проверяет физический перенос Tenant DB между targets.
- PoC-HA-01 проверяет кластерную HA, quorum, failover, backup/WAL/PITR и DR. Успех одного PoC не заменяет остальные.

**PoC-HA-01: Design Ready / Not Run.** Это дополнительный PoC; исходные 8 обязательных PoC и 95 сценариев остаются неизменными.
