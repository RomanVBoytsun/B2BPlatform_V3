# Cross-Tenant Access — межконтекстные контракты

| ID | Источник → получатель | Контракт | Правила |
|---|---|---|---|
| XTA-01 | Identity & Employment → Cross-Tenant Access | Subject/Employment Reference | Проверка субъекта, Account и Employment; DP-07 не владеет идентичностью |
| XTA-02 | Authority & Access / DP-02 → Cross-Tenant Access | Authority Decision | Полномочия согласующего и scope решения |
| XTA-03 | Tenant Lifecycle → Cross-Tenant Access | Target Tenant State | Только допустимое состояние и tenant_id; не Placement напрямую |
| XTA-04 | Cross-Tenant Access → Contract Access / DP-06 | Guest Access Decision Reference | Может инициировать независимую оценку Grant; не создаёт Grant автоматически |
| XTA-05 | Cross-Tenant Access → Target Tenant Business API | Guest Decision Reference | API владельца ресурса проверяет актуальность решения и все остальные Gate |
| XTA-06 | Cross-Tenant Access → Independent Audit | Request/Decision Evidence | Фиксация инициатора, согласующего, основания, scope, версий и результата |

DP-07 владеет запросом/решением; DP-06 — Grant; Target API — окончательной авторизацией. Эти обязанности не объединяются.
