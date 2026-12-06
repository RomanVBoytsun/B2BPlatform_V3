# Архитектурные проверки PoC

Реализации PoC-1–8, конфигурации, автоматизированные проверки, замеры и отчёты. Условия проверок определяются требованиями и проектными решениями.

Определены 8 обязательных PoC и 95 сценариев. Реализации, стенды и результаты испытаний не подтверждены; статус сценариев — Not Run (Не выполнено).

[К разделу разработки](../README.md)

[Матрица PoC-1–8](poc-audit.md) — критерии, сценарии и их текущий статус проверки.

## Дополнительные PoC по безопасности и изоляции

- [PoC-WI-01 — Workload Identity и tenant-bound Secrets](poc-workload-identity.md) — проверка bootstrap, mTLS, OAuth 2.0 audience/scope, tenant-bound секретов, ротации и отзыва. Не входит в исходные 8 обязательных PoC и 95 сценариев §19–23; статус Design Ready / Not Run.
- [PoC-FENCE-01 — PostgreSQL WriteGuard и fencing](poc-writeguard-fencing.md) — проверка DB-side guard, блокировок, гонок и stale writer. Не входит в исходные 8 обязательных PoC и 95 сценариев §19–23; статус Design Ready / Not Run.

## Дополнительный PoC по DB fencing

- [PoC-FENCE-01 — PostgreSQL WriteGuard и fencing](poc-writeguard-fencing.md) — дополнительная проверка концепции для VT-36-J. Не входит в исходные 8 обязательных PoC и 95 сценариев §19–23; статус Design Ready / Not Run.

## Сценарии испытаний

- [PoC-1 и PoC-2](poc-scenarios-01-02.md).
- [PoC-3](poc-scenarios-03.md).
- [PoC-4 и PoC-5](poc-scenarios-04-05.md).
- [PoC-6–8](poc-scenarios-06-08.md).

Открытые архитектурные и технические вопросы CT-001 ведутся в [реестре открытых вопросов](../../project-management/05-open-questions/README.md) и профильных спецификациях.
