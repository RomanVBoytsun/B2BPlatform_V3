# Этап 12 — модель развёртывания P1

**Статус:** ЗАВЕРШЁН.  
**Дата:** 2026-12-06.  
**Проверка:** GitHub Actions Architecture audit #1169 — Success.  
**Коммит архитектурной модели:** `56ae09c151726e0a575d7ee43ca62576a6306f77`.  
**Канонический результат:** [Deployment Model P1](../05-deployment/01-deployment-overview/01-deployment-model-p1.md).

## 1. Выполненный объём

Одним проходом определена логическая модель развёртывания Prototype и Production:

- разделены Development, Prototype/Test и Production;
- закреплён одномашинный профиль Prototype: Ubuntu Server 24.04 LTS, 4 vCPU, 16 GiB RAM, системный SSD 40 GB и отдельный SSD от 150 GB, Docker data-root `/srv/b2bplatform/docker`, UTC и административный SSH через VPN/административную сеть;
- определено логическое размещение Edge/Web, Gateway/BFF, трёх модульных приложений, Workers, IAM/Secrets, Messaging/Workflow, PostgreSQL, Object Storage/Audit и Observability;
- сохранены три приложения P1: Platform Management API, Owner Business API и Tenant Business API;
- определено логическое размещение Central Owner DB, Owner Business DB, отдельных Tenant DB, IAM DB и Temporal Persistence DB;
- зафиксированы сетевые зоны и разрешённые направления потоков, запрет прямого доступа клиентских сетей/Gateway/BFF к прикладным БД и разделение service identities;
- определён CI/CD-поток Build Once — Deploy Many с immutable artifact digest, разделением build/verification/signing/deployment identities и отдельным Production gate;
- определена последовательность перехода Prototype → Production с backup/restore, миграциями, проверкой данных, IAM/workload identity, smoke tests и Recovery Gate.

## 2. Принятые ограничения

- Prototype на одном сервере имеет единый физический отказовый домен; раздельные логические БД не означают физическую отказоустойчивость.
- Production требует независимых отказовых доменов, PostgreSQL HA/quorum/fencing, backup/WAL/PITR и DR; физическая топология и продукты не выбраны.
- Kubernetes не включён в Prototype и не выбран для Production.
- RAM budget 16 GiB не подтверждён после включения полного технологического стека; его необходимо пересчитать и проверить нагрузкой.
- Диск данных от 150 GB — стартовый профиль, не гарантия ёмкости при росте данных.
- Firewall/CIDR/ports, VLAN/subnets, DNS, service discovery, container resource limits, IaC, registry/signing tools и deployment agents остаются предметом последующей технической детализации.
- PoC-WI-01, PoC-BPM-01, PoC-AUDIT-WORM-01 и PoC-HA-01 сохраняют собственные статусы и не считаются выполненными.

## 3. Проверка

Architecture audit #1169 завершился Success. Успешны шаги проверки архитектурных артефактов и внутренних ссылок, CT-001 traceability и EV structure.

Это подтверждает целостность и проверяемость документации. Это не подтверждает фактическое развёртывание серверов/контейнеров, достаточность ресурсов, безопасность runtime, backup/restore, HA/DR или прохождение PoC.

## 4. Решение о закрытии

Критерий этапа 12 выполнен на уровне архитектурного проектирования: логические deployment views Prototype/Production, размещение компонентов P1, границы сред, logical DB placement, сетевые зоны, CI/CD promotion и переход между окружениями определены и зафиксированы.

**Этап 12 закрыт. Следующий этап — 13 «Проектирование UX/UI».**

Физическое развёртывание и проверка эксплуатационных характеристик остаются последующими работами по плану проекта; закрытие этапа 12 не означает их выполнения.

## Связанные документы

- [Deployment Model P1](../05-deployment/01-deployment-overview/01-deployment-model-p1.md)
- [Модель развёртывания](../05-deployment/README.md)
- [Единый план работ](02-project-plan/README.md)
- [Текущий статус](03-project-status/README.md)
