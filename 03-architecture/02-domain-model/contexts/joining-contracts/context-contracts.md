# Контракты и зависимости

Канонические правила: [CT-001](../../02-contract-model/05-joining-contract.md). [Паспорт](README.md).

| Источник → получатель | Предмет | Статус |
|---|---|---|
| Organization Registry → Joining Contracts | Идентификация стороны | Концептуально определено |
| Authority & Access → Joining Contracts | Проверка полномочий | Концептуально определено |
| Identity & Employment → Joining Contracts | Проверка участников | Концептуально определено |
| Joining Contracts → Tenant Lifecycle | Применимое договорное основание | Концептуально определено |
| Tenant Lifecycle → Joining Contracts | Результаты подключения и эксплуатации | Концептуально определено |
| Joining Contracts → Contract Document Access | Разрешённые документы | Требует детализации |
| Joining Contracts → Independent Audit | Юридические и административные факты | Требует детализации |

Стрелки означают направление предоставления сведений, не обязательно синхронный вызов. Upstream/Downstream, Customer–Supplier, Published Language, необходимость ACL, версии контрактов и форматы открыты. CRIT/SOD и авторитетные версии обязательны; критический доступ не зависит исключительно от запоздавшего события. [Context Map](../../01-ddd-foundations/01-context-map-draft.md).

## Дополнительные межконтекстные контракты

| ID | Источник → получатель | Предмет |
|---|---|---|
| CC-01 | Organization Registry → Joining Contracts | Идентичность организации |
| CC-02 | Identity & Employment → Joining Contracts | Идентичность участников |
| CC-03 | Authority & Access → Joining Contracts | Актуальность полномочий |
| CC-04 | Joining Contracts → Tenant Lifecycle | Применимое договорное основание |
| CC-05 | Tenant Lifecycle → Joining Contracts | Результаты эксплуатации |
| CC-06 | Joining Contracts → Contract Document Access | Договорные документы и основания выдачи |
| CC-07 | Joining Contracts → Independent Audit | Юридические и административные факты |
| CC-08 | Critical Operations Management → Joining Contracts | Независимые подтверждения |

![Логические взаимодействия](../../joining-contract-traceability/audits/ddd/ddd-audit-context-map.svg)

| Механизм | Принцип |
|---|---|
| Published Language | Согласованная семантика межконтекстных контрактов |
| ACL — Anti-Corruption Layer | При несовместимости доменных моделей, не обязательно для каждого взаимодействия |
| Версионность | Независимые версии контрактов |
| Авторизация | Проверка актуальных полномочий перед исполнением |
| Изоляция | Запрет прямого изменения чужих авторитетных данных |

Концептуальная детализация определяет следующие правила. Направления передачи сведений не определяют протокол, синхронность, формальные отношения Upstream/Downstream или физические границы. Contract Document Access, Critical Operations Management и Independent Audit не утверждаются здесь как отдельные Bounded Context или сервисы. Конкретные ACL, Published Language, схемы и версии контрактов остаются открытыми.
