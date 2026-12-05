# Сверка приложений A–H — AH-A–AH-H

**Статус:** Accepted (Согласовано) — концептуальная первичная сверка. База 0bc04e8176e36141dbc2432cbefa9b7c3c19c1f9. UP-01–15 и 76 паспортов согласованы концептуально. Первичная сверка разделов с просмотренными источниками; не полный построчный аудит. Связи — кандидаты; технические испытания Not Run (Не выполнено). Исходные файлы неизменны.

![Сверка A–H](../../diagrams/governance-and-audit/uc-appendix-audit.svg)

| Пункт | UC-кандидаты | Ограничение источника | Уточнение |
|---|---|---|---|
| [A.1](../../../02-functional-requirements/appendices/a-organization-identity.md) | UC-13, UC-14 | Ключ РФ: страна и ОГРН/ОГРНИП; филиал использует ID головного лица, КПП локален; иностранные компании вручную. | Раздельные правила идентификации и проверки несовпадающих реквизитов. |
| [A.2](../../../02-functional-requirements/appendices/a-organization-identity.md) | UC-01, UC-04, UC-13, UC-14 | Подтверждённый ключ и карточка заказчика; две действующие компании-пользователя не склеиваются. | Запрет автоматического объединения при конфликте. |
| [A.3](../../../02-functional-requirements/appendices/a-organization-identity.md) | UC-14, UC-16, UC-10 | Сохранить прежние УЗ первого Клиента; отозвать вторую связь; аннулировать все УЗ после склейки, включая первого Клиента. | Развести УЗ до/после; сохранять person_id; только второй Исполнитель повторно подаёт заявку. |
| [A.4](../../../02-functional-requirements/appendices/a-organization-identity.md) | UC-14, UC-09, UC-11 | Протокол доступа по двум группам УЗ; пробелы аудита; внутренний СТП без уведомления компаний о наличии протокола. | Отдельная ветвь протокола и ограниченной выдачи. |
| [A.5](../../../02-functional-requirements/appendices/a-organization-identity.md) | UC-13, UC-14, UC-16 | PoC-6: однозначность, конфликт, запрет склейки двух Пользователей, отзыв и протокол. | Добавить критерии PoC-6. |
| [B.1](../../../02-functional-requirements/appendices/b-onboarding-and-initial-assignment.md) | UC-01, UC-02, UC-03, UC-20 | Действующий подтверждённый договор, существующий ID/назначение при применимости, готовая БД, Active и IAM назначение. | Подготовка БД параллельно приглашению; доступ после всех трёх условий. |
| [B.2](../../../02-functional-requirements/appendices/b-onboarding-and-initial-assignment.md) | UC-04, UC-05, UC-03, UC-06 | Первый запрос без кандидатуры; существующее назначение переиспользуется; Клиент распределяет Grant. | Развести согласование связи и завершение подключения. |
| [B.3](../../../02-functional-requirements/appendices/b-onboarding-and-initial-assignment.md) | UC-03, UC-04, UC-16 | Один процесс на organization_id; сбор 5 рабочих дней, принятие приглашения и базовая активация 3, отправка 1; MFA — P2; Europe/Moscow; день события исключён. | Первый корректно зафиксированный ответ, подтверждение канала, остаток окна, поздние заявки, молчание не отказ. |
| [B.4](../../../02-functional-requirements/appendices/b-onboarding-and-initial-assignment.md) | UC-03, UC-04, UC-16 | Критерии первичного назначения. | Сверить календарные и конкурентные сценарии с B.3–B.4 и PoC-6. |
| [C.1](../../../02-functional-requirements/appendices/c-administrator-recovery.md) | UC-03, UC-10, UC-16 | Смена до увольнения; атомарная смена назначения; потеря доступа и компрометация различаются. | Развести смену, увольнение, восстановление УЗ и компрометацию. |
| [C.2](../../../02-functional-requirements/appendices/c-administrator-recovery.md) | UC-16, UC-12 | Восстановление действующего администратора по внешнему заявлению и версии назначения. | Не создавать новое назначение автоматически. |
| [C.3](../../../02-functional-requirements/appendices/c-administrator-recovery.md) | UC-16, UC-10 | Восстановление всей компании: блокировка прежних УЗ, отзыв сессий, новое назначение. | Отдельная ветвь восстановления компании. |
| [C.4](../../../02-functional-requirements/appendices/c-administrator-recovery.md) | UC-16, UC-03 | Аварийное восстановление Владельца; заявки ждут при отсутствии утверждающего. | Повторная проверка очереди; не смешивать с recovery Клиента. |
| [C.5](../../../02-functional-requirements/appendices/c-administrator-recovery.md) | UC-16, UC-03 | Исходные критерии восстановления. | Сохранить сроки таблицы C.3 и критерии C.5; не вводить единый срок. |
| [D.1](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-06, UC-07, UC-08, UC-09, UC-16, UC-19 | Матрица ролей MVP. | Раздельные полномочия просмотра, скачивания, Grant, публикации, гостевого доступа и архива. |
| [D.2](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-05, UC-06, UC-11 | Исполнитель не управляет индивидуальными Grant Клиента. | Проверка границ ответственности. |
| [D.3](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-03, UC-05, UC-06, UC-10, UC-11, UC-16, UC-17, UC-23 | AUTH-01–18: УЗ, работодатель, Entitlement, generation, employment_id, Deny. | Новая generation после окончательного прекращения; пауза сохраняет её; компрометация без увольнения отдельно. |
| [D.4](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-06, UC-11, UC-23 | Владение данными и версии. | Сверить Entitlement/Grant/appointment_version с DP/RC. |
| [D.5](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-06, UC-16 | Grant связан с entitlement_id, generation, employment_id. | Проверка старой generation и просроченного подтверждения. |
| [D.6](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-09, UC-11, UC-22 | Runtime-проверка ресурса и основания; JWT недостаточен. | Проверять принадлежность, действие, generation сервером. |
| [D.7](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-09, UC-10, UC-14, UC-17, UC-22, UC-23 | SLO новых запросов ≤5 минут от вступления изменения в силу; начатая передача по D.7. | Раздельно измерять отзыв новых запросов и полный отзыв записи G. |
| [D.8](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-06, UC-10, UC-17, UC-23, UC-18 | Переходы доступа. | Не смешивать окончательное прекращение и паузу. |
| [D.9](../../../02-functional-requirements/appendices/d-client-authorization.md) | UC-09, UC-10, UC-11, UC-16 | PoC-3 и критерии IAM. | Проверить Keycloak и альтернативы по источнику. |
| [E.1](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09, UC-21, UC-22 | Единый список, карточка, отдельные Grant; проверка до первого байта. | Раздельные сценарии списка, карточки, выдачи. |
| [E.2](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-21, UC-22, UC-23 | Черновик скрыт; обычная правка сохраняет ID; ошибочный заказчик — отзыв и новое основание. | История Grant; публикация после проверки новой стороны. |
| [E.3](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09, UC-11, UC-22 | Авторизация до выдачи; BFF получает разрешённые строки. | Запрет прямой ссылки снятой версии. |
| [E.4](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09 | Общая граница курсора; до N+1 разрешённых строк от источника. | Глобальный порядок, отсутствие дублей при неизменных данных, фиксированный состав источников. |
| [E.5](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09 | Поиск и фильтры. | Авторизация и фильтрация до LIMIT. |
| [E.6](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09 | Частичная первая страница допустима; сбой участвующего источника далее прерывает обход. | Без строк и нового курсора; новый обход с первой страницы. |
| [E.7](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09 | p95 списка/поиска ≤600 мс; дедлайн 800 мс; 25 RPS 30 минут; страницы 25/50; 1/5/10 Исполнителей. | Отдельный бюджет BFF, не заменять PoC-1 300 мс; пик 50 RPS по исходному профилю. |
| [E.8](../../../02-functional-requirements/appendices/e-contracts-and-documents.md) | UC-09, UC-11 | PoC-3 для ADR-019. | Полнота, сбои, порядок, задержки и нагрузка по источнику. |
| [F.1](../../../02-functional-requirements/appendices/f-cross-tenant-card-editing.md) | UC-15 | Две отдельные команды с разными полномочиями. | Развести собственный профиль и внутренние метаданные. |
| [F.2](../../../02-functional-requirements/appendices/f-cross-tenant-card-editing.md) | UC-13, UC-15 | Неизвестное или внутреннее поле профиля отклоняет весь запрос. | Whitelist; ответ только разрешённых полей; идентификаторы отдельно. |
| [F.3](../../../02-functional-requirements/appendices/f-cross-tenant-card-editing.md) | UC-15 | Аудит автора, организации, карточки, полей, версии; карточки независимы. | Раздельные версии и запрет изменения другой карточки. |
| [F.4](../../../02-functional-requirements/appendices/f-cross-tenant-card-editing.md) | UC-15, UC-17 | Возврат права после подтверждения Владельца по конкретной карточке. | До подтверждения запись закрыта; чтение отдельно. |
| [F.5](../../../02-functional-requirements/appendices/f-cross-tenant-card-editing.md) | UC-15, UC-11 | PoC-8: изоляция полей, параллельные правки, возврат права. | Смешанный запрос отклоняется целиком. |
| [G.1](../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md) | UC-06, UC-10, UC-15, UC-16, UC-23 | Локальная блокировка одной строки полномочия. | Оба порядка commit: запись раньше сохраняется; отзыв раньше отклоняет запись. |
| [G.2](../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md) | UC-06, UC-15, UC-16 | Авторитетные источники и версии. | Раздельные назначения/основания профиля; внутренние метаданные отдельно. |
| [G.3](../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md) | UC-06, UC-15, UC-16, UC-23 | Локальная версия в БД назначения; новое право после закрытия старого. | Проверка appointment_version, IAM, generation по применимости. |
| [G.4](../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md) | UC-06, UC-10, UC-14, UC-15, UC-16, UC-23 | Разовое подтверждение; 5 секунд PoC до локальной блокировки; все БД; эскалация 5 минут. | Эскалация не SLO полного отзыва; новая БД включается; повтор с тем же ID. |
| [G.5](../../../02-functional-requirements/appendices/g-authority-confirmation-and-write-revocation.md) | UC-06, UC-10, UC-15, UC-16 | PoC-3/8: оба порядка, тайм-аут, потеря подтверждения, перепривязка. | Проверить просрочку подтверждения и недоступную БД. |
| [H.1](../../../02-functional-requirements/appendices/h-audit-export-and-archive.md) | UC-09, UC-10, UC-14, UC-15, UC-16, UC-19, UC-22 | WORM — источник; 12 месяцев входы/чтение; 36 месяцев критические действия; 36 месяцев от закрытия инцидента; поиск 90 дней. | Продление расследования, восстановление индекса, контроль целостности, исключить документы/секреты. |
| [H.2](../../../02-functional-requirements/appendices/h-audit-export-and-archive.md) | UC-19, UC-20, UC-18 | 30 календарных дней от подтверждённой доставки; 5/10 рабочих дней резервный канал/эскалация; пересмотр 30 календарных дней; архив до 90 дней. | Gate доставки, запросов, получения, читаемости бэкапа, отсутствия реактивации; подтверждение всех копий. |
| [H.3](../../../02-functional-requirements/appendices/h-audit-export-and-archive.md) | UC-19, UC-20 | Архив через СТП, юридическое согласование, изолированное восстановление; 50/150 ГБ за 1/2 рабочих дня для выгрузки. | Не открывать новый тенант; проверить полноту, передачу, повтор и уничтожение копий. |

## Обратный индекс

| UC | Пункты |
|---|---|
| UC-01 | A.2, B.1 |
| UC-02 | B.1 |
| UC-03 | B.1, B.2, B.3, B.4, C.1, C.4, C.5, D.3 |
| UC-04 | A.2, B.2, B.3, B.4 |
| UC-05 | B.2, D.2, D.3 |
| UC-06 | B.2, D.1, D.2, D.3, D.4, D.5, D.8, G.1, G.2, G.3, G.4, G.5 |
| UC-07 | D.1 |
| UC-08 | D.1 |
| UC-09 | A.4, D.1, D.6, D.7, D.9, E.1, E.3, E.4, E.5, E.6, E.7, E.8, H.1 |
| UC-10 | A.3, C.1, C.3, D.3, D.7, D.8, D.9, G.1, G.4, G.5, H.1 |
| UC-11 | A.4, D.2, D.3, D.4, D.6, D.9, E.3, E.8, F.5 |
| UC-12 | C.2 |
| UC-13 | A.1, A.2, A.5, F.2 |
| UC-14 | A.1, A.2, A.3, A.4, A.5, D.7, G.4, H.1 |
| UC-15 | F.1, F.2, F.3, F.4, F.5, G.1, G.2, G.3, G.4, G.5, H.1 |
| UC-16 | A.3, A.5, B.3, B.4, C.1, C.2, C.3, C.4, C.5, D.1, D.3, D.5, D.9, G.1, G.2, G.3, G.4, G.5, H.1 |
| UC-17 | D.3, D.7, D.8, F.4 |
| UC-18 | D.8, H.2; §10–11, §18 UC-18; PoC-4/7 |
| UC-19 | D.1, H.1, H.2, H.3 |
| UC-20 | B.1, H.2, H.3 |
| UC-21 | E.1, E.2 |
| UC-22 | D.6, D.7, E.1, E.2, E.3, H.1 |
| UC-23 | D.3, D.4, D.7, D.8, E.2, G.1, G.3, G.4 |

Следующий шаг — внести уточнения в паспорта; сверить основные части I–IV, точные команды/события, профильные расширения и PoC. Для 53 профильных UC приложения применяются по функции и основанию, не автоматически. CI/PNG/PoC не выполнены. [JSON](34-uc-appendix-audit.json).
