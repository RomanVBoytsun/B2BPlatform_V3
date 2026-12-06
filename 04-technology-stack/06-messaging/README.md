# Обмен сообщениями и исполнение процессов

## Выбранный стек P1

- RabbitMQ 4.4.1 — брокер доменных событий и интеграционных сообщений.
- AMQP 0-9-1; durable queues, publisher confirms, consumer acknowledgements.
- Transactional Outbox/Inbox, idempotency, bounded retry и DLQ.
- Temporal Server 1.32.2 + Temporal .NET SDK 1.22.0 — preferred self-hosted runtime блока BPM и длительных Saga после PoC.

## Разделение ответственности

- RabbitMQ — транспорт и повторная доставка сообщений.
- Temporal — durable workflow state/history, timers, retries и orchestration.
- BPM не становится владельцем бизнес-объектов, задач, согласований или аудита.
- События фиксируются только после локального commit владельца факта.
- Exactly-once между БД и брокером не заявляется.

## Проверки

RabbitMQ publisher confirms, durability, DLQ, replay и monitoring; Temporal restart/replay/determinism, worker deployment, idempotent Activities, parallel approvals и tenant isolation.

[Technology Stack P1](../10-p1-technology-baseline.md) · [Integration Architecture P1](../../03-architecture/45-integration-architecture-p1-baseline.md)
