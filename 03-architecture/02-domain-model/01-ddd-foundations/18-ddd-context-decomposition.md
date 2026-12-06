# DDD Context Map — пакет логической декомпозиции CT-001–015

Логическая декомпозиция доменных областей по типам договоров. Identity & Employment и Authority & Access имеют статус отдельных Bounded Context; остальные области остаются кандидатами до проверки границ.

![Логические области ответственности](../../diagrams/domains-and-contracts/ddd-contract-domain-candidates.svg)

## 1. Предложения по всем разделам

| ID | Раздел | Правило |
|---|---|---|
| DM-01 | Назначение | Сохранить три контура Control Plane, Owner Business и Tenant Business. Identity & Employment и Authority & Access — существующие Bounded Context; остальные границы оценивать отдельно. |
| DM-02 | Границы | Control Plane: Joining Contracts, Organization Registry, Tenant Lifecycle, Contract Access (DP-06) и Cross-Tenant Access (DP-07) как отдельные логические кандидаты. Contractor Directory (DP-08) — одна доменная модель с независимыми экземплярами Owner Business и каждого Tenant Business. Не переносить локальные карточки/хозяйственные данные в центральный контур. |
| DM-03 | Сущности | Организация, лицо, Account, Employment и договорные роли имеют независимые идентификаторы; локальные карточки контрагентов — не центральные master-записи. |
| DM-04 | Агрегаты | Contract/ContractVersion/ContractPosition — кандидаты общего ядра DP-09 с типизированными расширениями CT-002–015; не утверждать один большой агрегат или универсальный BC. Обязательство, WorkItem, WorkResult, Acceptance, Settlement — отдельные кандидаты по инвариантам. |
| DM-05 | Владение данными | Owner Business: пять согласованных логических областей CT-014/015. Tenant Business: аналогичные возможности только по применимости; отдельные экземпляры данных и полномочий. |
| DM-06 | Команды | Команда направляется владельцу инварианта: регистрация договора, создание обязательства, назначение вагона, подтверждение результата, принятие, расчёт. Не разрешать запись в чужую область. |
| DM-07 | События | Доменные события фиксируются после подтверждения факта. Различать юридическое событие, факт внешней системы и локальное решение; версия, источник, корреляция и идемпотентность обязательны по применимости. |
| DM-08 | Контракты | Кандидаты Published Language: Contract Terms, Obligation Basis, Execution Evidence, Accepted Basis, Settlement Reference, Asset Identity/Authority. ACL для несовпадающей семантики и внешних источников; схемы и владельцы уточняются. |
| DM-09 | Зависимости | DP-02 предоставляет Authority Decision; Contract Management — Entitlement; CORE-04 — Permission; DP-01 — Employment; DP-06 оценивает/владеет EmployeeGrant; DP-07 владеет гостевым запросом/согласием и передаёт Decision Reference в DP-06 при необходимости. Target Tenant API выполняет финальную авторизацию. Направления не утверждают формальный тип DDD-отношения. |
| DM-10 | Транзакции | Защищать устойчивую идентичность обязательств, совокупную приёмку, начисление и конкурентные действия; титул и занятость требуют отдельной авторитетной границы. Внешний эффект подтверждается сверкой. |
| DM-11 | Безопасность | Серверная авторизация, изоляция тенантов, отдельный технический допуск, CRIT/SOD, отзыв и защита критической записи. Межконтурная публикация не даёт права произвольного чтения; аудит не является телеметрией. |
| DM-12 | Сервисная граница | Prototype: оценка крупных модульных приложений; Owner Business API — согласованная гипотеза. Tenant Business и центральные области оценивать по ARCH-02 и существующему C4; не утверждать новый набор контейнеров. |
| DM-13 | Специализация вагонного парка | Кандидаты областей Wagon Identity, Asset Rights, Wagon Availability, Transport Operations, Wagon Maintenance, Fleet Transactions, Yard Operations, Scrap & Disposal. Разделять идентичность, титул, право распоряжения и операционную занятость. |
| DM-14 | Специализация ИТ | CT-015: Support Scope, Supported Object, Update Execution и ссылки лицензий/подписок; сохранять общие модули CT-014 по совпадению семантики. Не утверждать автоматическую интеграцию с 1С. |
| DM-15 | Проверка готовности | Для каждой области подготовить паспорт по 12 пунктам DDD-регламента, матрицу фактов/владельцев, зависимости, конкуренцию, безопасность, TD/PoC и трассировку. C4 L2 окончательно согласовать только после выполнения критериев готовности. |

## 2. Кандидаты специализации по типам

| CT | Область-кандидат | Факты и ответственность |
|---|---|---|
| CT-001 | Joining Contracts | Юридический факт присоединения и Contract Basis; Tenant Lifecycle выполняет provisioning по CC-04/05, не меняя юридическое состояние |
| CT-002/003 | Transport Operations | Заказ, поручение, участок, транспортный факт |
| CT-012 | Wagon Availability / Fleet Transactions | DP-16: проверка совместимости и резервирование; DP-19: заказ предоставления, факт передачи/предоставления и освобождения |
| CT-004/008 | Wagon Maintenance | Ремонтное посещение, обработка, доказательство качества |
| CT-006/007/013/009 | Fleet Transactions / Asset Rights | Передача, график, аренда, титул и право распоряжения |
| CT-005 | Yard Operations | Вместимость, размещение и освобождение |
| CT-010/011 | Scrap & Disposal | Партия лома, масса, этап разделки, происхождение |
| CT-014/015 | Owner Business / Service Fulfilment | ИТ-работы, объекты сопровождения, обновления |

## 3. Кандидаты логических контрактов

| Источник | Получатель | Семантика | Ограничение |
|---|---|---|---|
| Cross-Tenant Access | Contract Access / Target Tenant Business API | Guest Access Decision Reference | DP-07 владеет гостевой заявкой/согласием; DP-06 независимо решает вопрос EmployeeGrant; Target API проверяет все Gate |
| Joining Contracts | Tenant Lifecycle | Версионированный Applicable Contract Basis по CC-04 | Effective не активирует tenant автоматически; непрерывная замена и termination оцениваются Tenant Lifecycle по авторитетным версиям |
| Authority & Access / Contract Access | DP-02 → DP-06 → API владельца ресурса | Authority Decision и индивидуальный Grant | DP-02 владеет Authority Decision; DP-06 независимо оценивает и владеет Grant; Contract Management владеет Entitlement; CORE-04 — Permission; Employment принадлежит DP-01; Target API выполняет финальную авторизацию |
| Contract Management / DP-09 | Service Fulfilment | Версионированные Contract Terms, Position и Obligation Basis | IC-01 как ориентир; проверка применимости |
| Contract Management | SLA / Acceptance / Finance | Версии соответствующих условий | IC-02/05/07 как ориентир |
| Service Fulfilment | SLA / Acceptance | Факты исполнения и доказательства результата | IC-03/04 как ориентир |
| Service Acceptance | Financial Settlement | Принятый расчётный объём | IC-06; отдельные основания авансов открыты |
| Wagon Identity | Asset Rights / Availability / Fleet / Transport / Maintenance / Yard / Disposal | Внутренний wagon_id и разрешённые внешние идентификаторы с namespace/source, происхождением и периодом действия | Кандидат; авторитетный реестр и scope открыты; не считать внешний номер глобально уникальным |
| Asset Rights | Fleet Transactions / Availability / Disposal | Подтверждённое доказательство титула, права пользования/распоряжения и обременения | Кандидат; authority source, юридическая сила, срок действия и scope открыты; критические операции при неопределённости блокируются |
| Wagon Availability | Fleet Transactions / Transport / Maintenance / Yard | Решение о совместимости интервалов и резервировании в подтверждённом scope | Кандидат; атомарность гарантируется только внутри утверждённой authority boundary; глобальная межтенантная гарантия не заявляется |
| Yard Operations | Wagon Availability / Fleet Transactions | Вместимость площадки/зоны, фактическое размещение, перемещение и освобождение места | Кандидат; источник вместимости и событий въезда/выезда открыт; физическая занятость площадки не равна глобальной занятости вагона |
| Внешние источники | Профильные области | Подтверждённые факты с происхождением, временем события/получения и версией | ACL, SLA актуальности, сверка, повторы, исправления и разрешение конфликтов; протоколы открыты |

## 4. Открытые вопросы и критерии

- Авторитетные источники титула, права распоряжения, занятости, вместимости и двустороннего сопоставления записей не назначены; межтенантная глобальная доступность не доказана.
- Contract Access (DP-06) и Cross-Tenant Access (DP-07) сохраняются как отдельные логические кандидаты с независимыми агрегатами Grant и GuestAccessRequest/Decision. Contractor Directory (DP-08) использует общую модель, но отдельные данные/права/историю в Owner Business DB и каждой Tenant DB. Физическое выделение в сервисы и shared directory не утверждены. Document Signing, Approval Workflow, Critical Operations Management и Independent Audit сохраняют действующие функциональные решения.
- Logistics Post-MVP не переводится в MVP этим пакетом; специализированные операции — целевая модель.
- Формальные upstream/downstream, Published Language/ACL, границы агрегатов, полные паспорта, C4 L2, CI и PoC открыты. Не изменять исходные 00/01.
- Согласование DM-01–15 разрешает дальнейшую детализацию, но не является Architecture Accepted или Implementation Verified.

[Паспорта DP-01–27](19-ddd-domain-passports.md) — Draft (Черновик).
