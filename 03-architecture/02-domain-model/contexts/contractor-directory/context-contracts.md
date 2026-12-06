# Contractor Directory — межконтекстные контракты

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| CD-01 | Organization Registry / DP-03 → Contractor Directory | Organization Reference / IdentityMatch Evidence | Подтверждённая ссылка organization_id, статус и версия сопоставления; DP-08 не копирует глобальный профиль как master |
| CD-02 | Contractor Directory → Organization Registry | Identity Match Request | Запрос на сопоставление/подтверждение; локальная карточка не становится источником глобального идентификатора |
| CD-03 | Contractor Directory → Contract Management | Local Contractor Reference | Ссылка на карточку в том же owner_scope; договор и Entitlement принадлежат Contract Management |
| CD-04 | Contract Management → Contractor Directory | Contractor Usage Reference | Использование/ссылка на карточку и ограничения изменения/архивирования; договорные факты не передаются во владение DP-08 |
| CD-05 | Contractor Directory → Independent Audit | Local Card Change Evidence | Инициатор, owner_scope, версия, основание, изменённые атрибуты с минимизацией ПДн |

## Правила обмена

1. Organization Registry предоставляет глобальную идентичность; DP-08 хранит только ссылку и необходимые атрибуты отображения с указанием версии/времени актуальности.
2. Если IdentityMatch отозван или стал конфликтным, локальная карточка сохраняется; ссылка помечается требующей сверки, хозяйственные факты автоматически не перепривязываются.
3. Contract Management использует карточку как локальную ссылку, но владеет договорной стороной, версиями договора и Entitlement.
4. Между Owner Business и Tenant Business нет прямого обмена карточками; перенос/копирование возможно только отдельным разрешённым процессом с созданием локальной карточки-получателя.
5. Отсутствие подтверждённого organization_id не обязательно блокирует локальную карточку, если бизнес-процесс допускает неподтверждённого контрагента.
