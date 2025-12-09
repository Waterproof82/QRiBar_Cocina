# ADR-001: Base de Datos - Firebase Realtime Database

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina es una aplicación que requiere **comunicación en tiempo real** entre usuarios (clientes) y el personal de barra/cocina para la gestión de pedidos. La sincronización instantánea es un requisito crítico: los pedidos deben reflejarse sin demora en ambos extremos.

**Restricciones identificadas:**
- La app funciona como webapp, por lo que el modo offline no es un requisito (ante cortes de conexión, la app se recupera automáticamente al restaurarse la red).
- Se necesitaba unificar la solución de base de datos con el sistema de autenticación para reducir complejidad.
- Los datos se estructuran como JSON (pedidos, estados, usuarios).

## Opciones Consideradas

1. **Firebase Realtime Database**
2. **Firebase Firestore**

## Decisión

Elegimos **Firebase Realtime Database**

## Justificación

Firebase Realtime Database ofrece las mejores condiciones para nuestro caso de uso específico:

- **Mayor velocidad en uso simultáneo**: Realtime Database está optimizado para escenarios con múltiples usuarios accediendo y modificando datos concurrentemente, como es el caso de pedidos en tiempo real.
- **Consultas por nodos**: Permite segregar las consultas por nodos específicos del árbol JSON, evitando lecturas completas de toda la base de datos. Esto reduce significativamente el número de queries y el consumo de ancho de banda, a diferencia de Firestore donde las consultas pueden ser menos eficientes para este patrón.
- **Integración nativa con Firebase Auth**: Unifica autenticación y datos en un solo ecosistema, simplificando el desarrollo y las reglas de seguridad.
- **Menor tiempo de desarrollo**: La estructura JSON plana y la API sencilla aceleran la implementación.

## Consecuencias

### Positivas

- Sincronización instantánea de pedidos entre usuarios y barra/cocina.
- Integración sencilla con Firebase Auth (un solo SDK, reglas de seguridad unificadas).
- Menor tiempo de desarrollo gracias a la API simple y bien documentada.
- Control granular sobre qué nodos escuchar, optimizando el rendimiento.
- Potencia y control sobre la estructura de datos en tiempo real.

### Negativas

- **Vendor lock-in**: Dependencia del ecosistema Google/Firebase.
- **Sin soporte offline**: La app no funciona sin conexión (aceptable dado que es una webapp).
- **Escalabilidad**: Si el uso crece significativamente, será necesario optimizar la estructura de datos, reducir información prescindible y manejar más lógica en el frontend.
- **Consultas limitadas**: Realtime Database tiene capacidades de query más básicas que SQL tradicional (sin JOINs, filtros complejos limitados).

## Referencias

- [Firebase Realtime Database Documentation](https://firebase.google.com/docs/database)
- [Realtime Database vs Firestore](https://firebase.google.com/docs/database/rtdb-vs-firestore)
