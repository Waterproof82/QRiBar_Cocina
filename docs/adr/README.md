# Architecture Decision Records (ADR)

Este directorio contiene los registros de decisiones arquitectónicas del proyecto **QRiBar Cocina**.

## ¿Qué es un ADR?

Un ADR (Architecture Decision Record) documenta una decisión arquitectónica importante junto con su contexto y consecuencias. El objetivo es capturar el **"por qué"** detrás de cada decisión técnica.

## Índice de ADRs

| ID | Título | Estado | Fecha |
|----|--------|--------|-------|
| [ADR-001](ADR-001-base-de-datos-firebase-realtime.md) | Base de Datos - Firebase Realtime Database | Aceptado | 2025-12-05 |
| [ADR-002](ADR-002-autenticacion-firebase-auth.md) | Autenticación - Firebase Auth con Estrategia Dual | Aceptado | 2025-12-05 |
| [ADR-003](ADR-003-arquitectura-clean-architecture.md) | Arquitectura - Clean Architecture con Feature-First | Aceptado | 2025-12-05 |
| [ADR-004](ADR-004-internacionalizacion-flutter-l10n.md) | Internacionalización - Flutter Localizations (l10n oficial) | Aceptado | 2025-12-05 |
| [ADR-005](ADR-005-monitoreo-sentry.md) | Monitoreo y Error Tracking - Sentry | Aceptado | 2025-12-05 |
| [ADR-006](ADR-006-inyeccion-dependencias-getit.md) | Inyección de Dependencias - GetIt | Aceptado | 2025-12-05 |
| [ADR-007](ADR-007-gestion-estado-bloc-freezed.md) | Gestión de Estado - BLoC/Cubit + Freezed | Aceptado | 2025-12-05 |
| [ADR-008](ADR-008-navegacion-gorouter.md) | Navegación - GoRouter | Aceptado | 2025-12-05 |
| [ADR-009](ADR-009-calidad-codigo-linting-lefthook-sonarqube.md) | Calidad de Código - Linting + Lefthook + SonarQube | Aceptado | 2025-12-05 |

## Estados posibles

- **Propuesto**: Decisión en discusión, aún no implementada.
- **Aceptado**: Decisión aprobada y en uso.
- **Deprecado**: Decisión que ya no se recomienda pero sigue en uso.
- **Reemplazado**: Decisión sustituida por otra (ver ADR que la reemplaza).

## Plantilla

Para crear un nuevo ADR, usa la plantilla en [_template.md](_template.md).
