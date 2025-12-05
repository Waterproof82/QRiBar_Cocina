# ADR-007: Gestión de Estado - BLoC/Cubit + Freezed

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina necesita un sistema robusto de gestión de estado que permita:

- **Separación clara entre UI y lógica de negocio**: La interfaz de usuario no debe contener lógica de negocio.
- **Control de eventos y estados**: Gestionar el flujo de datos de forma predecible en toda la aplicación.
- **Testabilidad**: Los estados y transiciones deben ser fácilmente testeables.
- **Inmutabilidad**: Garantizar que los estados no se modifiquen accidentalmente.

**Requisitos identificados:**
- Patrón sólido y bien establecido en la comunidad Flutter.
- Soporte para múltiples estados por funcionalidad.
- Pattern matching para manejar diferentes estados de forma elegante.
- Estados inmutables para evitar efectos secundarios.

## Opciones Consideradas

1. **BLoC / Cubit** (flutter_bloc)
2. **Provider**
3. **Riverpod**
4. **GetX**
5. **MobX**

## Decisión

Elegimos **BLoC/Cubit con Freezed** para la gestión de estado.

### Combinación

| Componente | Responsabilidad |
|------------|-----------------|
| **BLoC/Cubit** | Gestión de eventos y transiciones de estado |
| **Freezed** | Definición de estados inmutables con pattern matching |

## Justificación

BLoC/Cubit + Freezed es la mejor combinación para nuestros requisitos:

### BLoC/Cubit

- **Separación UI/Lógica**: El patrón BLoC establece una separación clara entre la interfaz de usuario y la lógica de negocio. La UI envía eventos, el BLoC procesa y emite estados.
- **Control de eventos y estados**: Flujo unidireccional y predecible (Event → BLoC → State → UI).
- **Patrón sólido**: Ampliamente adoptado en la comunidad Flutter, con excelente documentación y soporte.
- **Testabilidad**: Los BLoCs son fácilmente testeables al ser clases Dart puras que transforman eventos en estados.

### Freezed

- **Inmutabilidad garantizada**: Los estados generados por Freezed son inmutables por diseño, evitando modificaciones accidentales.
- **Pattern matching**: Métodos `when`, `map`, `maybeWhen` para manejar todos los estados de forma exhaustiva y type-safe.
- **Reducción de boilerplate**: Genera automáticamente `copyWith`, `==`, `hashCode`, `toString`.
- **Union types**: Permite definir múltiples estados como variantes de un mismo tipo.

### Ejemplo de uso

```dart
// Estado con Freezed
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(User user) = _Authenticated;
  const factory AuthState.error(String message) = _Error;
}

// Uso en UI con pattern matching
BlocBuilder<AuthBloc, AuthState>(
  builder: (context, state) {
    return state.when(
      initial: () => const SizedBox(),
      loading: () => const CircularProgressIndicator(),
      authenticated: (user) => HomeScreen(user: user),
      error: (message) => ErrorWidget(message: message),
    );
  },
)
```

## Consecuencias

### Positivas

- **Separación clara**: La UI solo renderiza estados, no contiene lógica de negocio.
- **Estados predecibles**: Flujo unidireccional facilita el debugging y razonamiento sobre el código.
- **Inmutabilidad**: Freezed garantiza que los estados no se modifiquen, evitando bugs sutiles.
- **Pattern matching exhaustivo**: El compilador obliga a manejar todos los estados posibles.
- **Testabilidad**: BLoCs y estados son fácilmente testeables de forma aislada.
- **DevTools**: Excelente integración con Flutter DevTools para inspeccionar estados y eventos.
- **Comunidad**: Amplia adopción, documentación y recursos disponibles.

### Negativas

- **Gestión de múltiples estados**: Coordinar diferentes BLoCs y sus estados puede ser complejo. El orden de ejecución (race conditions) puede causar problemas si no se organiza correctamente.
- **Boilerplate inicial**: Cada feature requiere crear BLoC, eventos, estados y archivos Freezed.
- **Generación de código**: Freezed requiere ejecutar `build_runner` para generar el código, añadiendo un paso al flujo de desarrollo.
- **Curva de aprendizaje**: El patrón BLoC + Freezed tiene una curva de aprendizaje moderada para desarrolladores nuevos.
- **Verbosidad**: Para casos simples, BLoC puede parecer excesivo comparado con soluciones más ligeras como Provider.

## Referencias

- [flutter_bloc Package](https://pub.dev/packages/flutter_bloc)
- [BLoC Library Documentation](https://bloclibrary.dev/)
- [Freezed Package](https://pub.dev/packages/freezed)
- [BLoC Pattern - Why and How](https://bloclibrary.dev/#/whybloc)
- Ver también: [ADR-003 - Arquitectura](ADR-003-arquitectura-clean-architecture.md), [ADR-006 - Inyección de Dependencias](ADR-006-inyeccion-dependencias-getit.md)
