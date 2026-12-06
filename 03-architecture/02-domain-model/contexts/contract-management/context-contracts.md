# Contract Management — межконтекстные контракты

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| CM-01 | Organization Registry / DP-03 → Contract Management | Organization Reference | Подтверждённый organization_id, статус и версия IdentityMatch; не локальная карточка |
| CM-02 | Contractor Directory / DP-08 → Contract Management | Local Contractor Reference | Ссылка на карточку только в том же owner_scope; хозяйственные условия не копируются |
| CM-03 | Contract Management → Service Fulfilment | Contract Terms / Obligation Basis | Версия договора/позиции, период/триггер, объём, условия возникновения обязательства и ссылки на доказательства |
| CM-04 | Contract Management → SLA Management | Applicable SLA Terms | Применимая версия SLA, календарь, паузы, пороги и период действия |
| CM-05 | Contract Management → Service Acceptance | Acceptance Criteria Reference | Версия критериев/объёма/качества и допустимые основания |
| CM-06 | Contract Management → Financial Settlement | Financial Terms Reference | Тариф/цена/валюта/налоги/период и версия; расчёт принадлежит Financial Settlement |
| CM-07 | Contract Management → Contract Access / DP-06 | Entitlement Evidence | Конкретный ресурс, действие, scope, период, статус и версия основания; не является Grant |
| CM-08 | Contract Management → Document Access / Signing | Contract Document Reference | Ссылка на оригинал/подписанное соглашение и его доказательства; Document Storage владеет бинарным содержимым |
| CM-09 | Joining Contracts / DP-04 → Contract Management | Platform Contract Reference | CT-001 и хозяйственные договоры не смешиваются; только подтверждённые ссылки, если есть явная бизнес-связь |
| CM-10 | Contract Management instances ↔ друг другу | External Agreement Reference / Reconciliation | Для двустороннего договора, если обе стороны ведут локальные записи: проверенное сопоставление без автоматического объединения локальных агрегатов |

## Принципы

1. Контракт содержит ссылку на владельца каждой сущности; потребитель получает версионированное представление, а не право прямой записи.
2. Service Fulfilment, SLA, Acceptance и Settlement не изменяют юридические условия договора.
3. Entitlement Evidence не равен EmployeeGrant; DP-06 независимо проверяет Employment, Authority Decision и Permission.
4. Document Storage владеет содержимым документа; Contract Management владеет ссылкой и юридической применимостью документа к версии договора.
5. Контракты и схемы версионируются; устаревшее сообщение не должно заменять актуальную применимую версию.
6. Двусторонняя локальная запись договора не является автоматической синхронизацией сторон: конфликт разрешается процедурой сверки.
