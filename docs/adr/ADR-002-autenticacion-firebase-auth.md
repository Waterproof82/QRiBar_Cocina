# ADR-002: Autenticación - Firebase Auth con Estrategia Dual

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina tiene dos tipos de usuarios con necesidades de acceso completamente diferentes:

1. **Clientes (Web)**: Usuarios finales que realizan pedidos desde su navegador. Necesitan acceso rápido y sin fricción, sin proceso de registro.
2. **Personal de Barra/Cocina (Android)**: Usuarios internos que gestionan los pedidos. Requieren acceso controlado y privado, limitado a personal autorizado.

**Restricciones identificadas:**
- El acceso de clientes debe ser inmediato, sin barreras de registro.
- El acceso de personal debe ser privado y controlado por el administrador.
- La autenticación debe integrarse con las reglas de seguridad de Firebase Realtime Database para controlar permisos de lectura/escritura.
- Ya se utiliza Firebase como base de datos principal (ver ADR-001).

## Opciones Consideradas

1. **Firebase Auth** (autenticación anónima + email/password)
2. **Auth0**
3. **Supabase Auth**
4. **Sistema de autenticación propio**

## Decisión

Elegimos **Firebase Auth** con una estrategia dual:

| Tipo de Usuario | Método de Autenticación |
|-----------------|-------------------------|
| Cliente Web | Autenticación Anónima |
| Personal Barra/Cocina | Email/Password (cuentas creadas manualmente por el administrador) |

## Justificación

Firebase Auth es la elección natural por las siguientes razones:

- **Unificación del ecosistema**: Al usar Firebase Realtime Database, integrar Firebase Auth permite unificar autenticación y datos bajo un mismo SDK, simplificando el desarrollo y mantenimiento.
- **Integración con reglas de seguridad**: Los UIDs de Firebase Auth se utilizan directamente en las Database Rules para controlar permisos de acceso a nodos específicos de la base de datos.
- **Autenticación anónima nativa**: Firebase ofrece autenticación anónima out-of-the-box, perfecta para el flujo de clientes sin registro.
- **Control total sobre usuarios internos**: Las cuentas de personal se crean manualmente, garantizando que solo usuarios autorizados accedan al panel de cocina.
- **Gestión de acceso dinámica**: Los usuarios de cocina pueden ser eliminados al finalizar su relación laboral, y desde la app Android se puede revocar el acceso redirigiendo al usuario fuera del entorno.

## Consecuencias

### Positivas

- **Acceso sin fricción para clientes**: Los usuarios web acceden instantáneamente sin formularios de registro.
- **Sesión persistente**: La sesión se almacena cifrada en local y se valida contra la base de datos, permitiendo acceso sin nuevo login.
- **Control de acceso granular**: Los permisos de base de datos se vinculan directamente al UID del usuario autenticado.
- **Seguridad del panel interno**: Solo usuarios con credenciales creadas por el administrador pueden acceder a barra/cocina.
- **Revocación de acceso inmediata**: Los usuarios pueden ser eliminados y expulsados del sistema en tiempo real.

### Negativas

- **Gestión manual de usuarios**: Actualmente el administrador debe crear cada cuenta de personal manualmente (mitigable en el futuro con un sistema de altas automatizado).
- **Sin recuperación de contraseña autónoma**: El personal de cocina depende del administrador para gestionar sus credenciales (mejora planificada para el futuro).
- **Vendor lock-in**: Dependencia del ecosistema Firebase/Google para la autenticación.
- **Usuarios anónimos no recuperables**: Si un cliente pierde su sesión local (limpia caché), no puede recuperar su historial previo.

## Referencias

- [Firebase Authentication Documentation](https://firebase.google.com/docs/auth)
- [Firebase Anonymous Authentication](https://firebase.google.com/docs/auth/web/anonymous-auth)
- [Firebase Security Rules with Auth](https://firebase.google.com/docs/database/security/rules-conditions#authentication)
- Ver también: [ADR-001 - Base de Datos](ADR-001-base-de-datos-firebase-realtime.md)
