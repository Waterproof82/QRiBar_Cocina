# ADR-005: Monitoreo y Error Tracking - Sentry

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina necesita un sistema robusto de monitoreo de errores en producción para:

- Detectar crashes y excepciones que los usuarios no reportan.
- Obtener trazabilidad completa del contexto en que ocurren los errores.
- Recibir notificaciones proactivas cuando algo falla.
- Disponer de herramientas de nivel profesional para diagnóstico y debugging.

**Requisitos identificados:**
- Soporte Full Stack (Web, Mobile, Backend).
- Notificaciones por email cuando ocurren errores.
- Información detallada del contexto del error (acciones del usuario, estado de la app).
- Herramientas avanzadas de diagnóstico.

## Opciones Consideradas

1. **Sentry**
2. **Firebase Crashlytics**
3. **Bugsnag**
4. **Datadog**
5. **Sin monitoreo** (solo logs locales)

## Decisión

Elegimos **Sentry** como plataforma de error tracking y monitoreo.

## Justificación

Sentry es más potente que las alternativas y ofrece funcionalidades de nivel profesional:

- **Full Stack**: Soporte unificado para Web, Mobile, Backend y Games en una sola plataforma, permitiendo correlacionar errores entre diferentes partes del sistema.

- **Breadcrumbs**: Muestra un rastro de las acciones del usuario antes del crash (ej: "Usuario clickeó Checkout" → "Request de red falló" → "Crash"). Esto es invaluable para reproducir y entender el contexto del error.

- **Session Replay**: Graba una reproducción tipo video de la sesión del usuario, permitiendo ver exactamente lo que el usuario vio antes del error.

- **Suspect Commits**: Analiza el stack trace y sugiere qué commit específico probablemente introdujo el bug, acelerando significativamente el proceso de debugging.

- **Advanced Routing**: Lógica personalizada y enrutamiento avanzado de alertas, permitiendo notificar a las personas correctas según el tipo de error.

- **Notificaciones por Email**: Sistema de alertas proactivo que notifica inmediatamente cuando ocurren errores críticos.

### Comparativa con Firebase Crashlytics

| Característica | Sentry | Crashlytics |
|----------------|--------|-------------|
| Breadcrumbs | ✅ Detallados | ⚠️ Básicos |
| Session Replay | ✅ Sí | ❌ No |
| Suspect Commits | ✅ Sí | ❌ No |
| Full Stack | ✅ Web, Mobile, Backend | ⚠️ Solo Mobile |
| Routing avanzado | ✅ Sí | ⚠️ Limitado |
| Costo | 💰 Pago | ✅ Gratuito |

## Consecuencias

### Positivas

- **Diagnóstico profesional**: Breadcrumbs y Session Replay permiten entender exactamente qué pasó antes del crash.
- **Identificación rápida de bugs**: Suspect Commits señala directamente el código problemático.
- **Proactividad**: Notificaciones por email alertan inmediatamente de problemas en producción.
- **Visión Full Stack**: Una sola plataforma para monitorear toda la aplicación (Android, Web).
- **Routing avanzado**: Las alertas llegan a las personas correctas según el tipo de error.
- **Contexto rico**: Información detallada del dispositivo, versión de app, usuario y estado al momento del error.

### Negativas

- **Costo**: A diferencia de Firebase Crashlytics (gratuito), Sentry tiene un modelo de pago que puede incrementar según el volumen de eventos.
- **Configuración adicional**: Requiere setup separado de Firebase, añadiendo complejidad a la configuración inicial.
- **Dependencia de servicio externo**: Añade otro vendor al stack tecnológico.
- **Curva de aprendizaje**: El dashboard de Sentry tiene muchas funcionalidades que requieren tiempo para dominar.

## Referencias

- [Sentry Flutter SDK](https://docs.sentry.io/platforms/flutter/)
- [Sentry Session Replay](https://docs.sentry.io/product/session-replay/)
- [Sentry Breadcrumbs](https://docs.sentry.io/product/issues/issue-details/breadcrumbs/)
- [Sentry Suspect Commits](https://docs.sentry.io/product/releases/suspect-commits/)
