# Prototype

Первый этап — развёртывание прототипа B2BPlatform_V3 на одной машине. После этапа Prototype предусмотрена миграция на полноценную IT-инфраструктуру.

## Целевой профиль машины

Профиль задан владельцем проекта. Фактические параметры машины подлежат проверке перед развёртыванием.

| Параметр | Целевой профиль | Что фиксировать по факту |
| --- | --- | --- |
| ОС | Ubuntu Server 24.04 LTS | Версия, kernel, архитектура |
| CPU | 4 vCPU | Фактическое число доступных vCPU |
| RAM | 16 GiB | Общий объём, доступная память, swap |
| Системный диск | 40 GB SSD | Устройство, размер, тип/модель |
| Диск данных | от 150 GB SSD | Отдельное устройство, размер, тип/модель, UUID |
| Docker data-root | `/srv/b2bplatform/docker` | Фактический Docker Root Dir |
| Часовой пояс | UTC для сервисной среды | timedatectl, NTP synchronization |
| Управление | SSH из административной сети/VPN | CIDR, host key, sudo |

## Статус

Целевой профиль и логическое размещение компонентов определены в [Deployment Model P1](../01-deployment-overview/01-deployment-model-p1.md). Фактическая конфигурация не проверена; ресурсный бюджет требует пересчёта с учётом полного выбранного стека. IaC, Compose-конфигурация, firewall и порядок установки относятся к последующим этапам.

[Переход между окружениями](../07-environment-transition/README.md) · [К модели развёртывания](../README.md)

[Топология и бюджет ресурсов — Draft](01-topology-draft.md)

## Перенесённые материалы предыдущей редакции

- [Legacy reference](legacy-reference/README.md) — исходные конфигурационные параметры, контейнерная схема, карта узлов, план установки, Stage Gates и аудит готовности. Использовать только как справочник; актуальный baseline — Deployment Model P1.
- [Implementation toolkit](implementation/README.md) — Compose templates, Caddy, PostgreSQL init, env bootstrap, node-map capture, SPA verification и PowerShell runner. Файлы требуют адаптации к P1 и не являются готовым deployment package.
