# Безопасность и аудит

## Выбранный стек P1

- TLS и Caddy Edge reverse proxy.
- OpenBao 2.7.3.3 — preferred secrets/PKI manager; PoC-WI-01 обязателен.
- Workload Identity — mTLS и краткоживущие сертификаты; bootstrap issuer проверяется отдельно.
- WORM Object Lock — обязательный профиль независимого аудита; MinIO AIStor Enterprise — preferred candidate с обязательной проверкой лицензии/шифрования.
- OpenSearch — поисковая копия аудита, не источник истины.

MinIO OSS community edition не использовать: проект заморожен и не получает исправлений. AIStor Free не использовать как защищённый WORM backend без доказательства требуемого encryption at rest и лицензируемых функций.

## Требования к аудиту

Аудит фиксирует actor, action, target, authority basis, result, timestamp и correlation. Критические записи защищены от изменения/удаления прикладными администраторами. WORM storage и поисковая копия разделены по credentials, политикам и административным ролям.

## Открытые проверки

PoC-WI-01: OpenBao/PKI/workload auth/dynamic PostgreSQL credentials/revocation. Отдельный PoC для WORM: Object Lock, retention/legal hold, независимость администрирования, encryption at rest, backup и recovery.

[Technology Stack P1](../10-p1-technology-baseline.md) · [Security Architecture P1](../../03-architecture/44-security-architecture-p1-baseline.md)
