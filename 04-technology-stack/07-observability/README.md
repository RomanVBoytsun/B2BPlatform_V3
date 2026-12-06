# Наблюдаемость

## Выбранный стек P1

- Zabbix 8.0 LTS — инфраструктурный мониторинг.
- OpenTelemetry SDK/Collector — сбор и передача телеметрии.
- Jaeger 2.23.x — распределённая трассировка (Jaeger v2; v1 EOL).

## Обязательные данные

- Метрики доступности, latency, errors и saturation.
- Структурированные логи с correlation_id.
- Трассы синхронных и асинхронных операций.
- Состояние RabbitMQ, Temporal Workers, миграций, Tenant Lifecycle и Placement.
- PostgreSQL primary/standby, replication lag, quorum/fencing, backup/WAL age и restore status.
- События безопасности и аудита с отдельным разграничением доступа.

Секреты, токены, пароли и избыточные ПДн не попадают в логи и traces.

## Проверки

Совместимость версий, метрики и дашборды, retention, alert thresholds, доступность collector/backend и мониторинг восстановления.

[Technology Stack P1](../10-p1-technology-baseline.md) · [К технологическому стеку](../README.md)
