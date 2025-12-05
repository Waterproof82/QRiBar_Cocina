# ADR-006: Inyección de Dependencias - GetIt

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina implementa Clean Architecture (ver ADR-003), lo que requiere un mecanismo para:

- **Cumplir con DIP (Dependency Inversion Principle)**: Las capas superiores deben depender de abstracciones, no de implementaciones concretas.
- **Facilitar testing**: Poder inyectar mocks en lugar de implementaciones reales durante los tests.
- **Desacoplar del BuildContext**: Acceder a dependencias desde cualquier parte del código sin depender del widget tree.
- **Mantener el código limpio**: Evitar pasar dependencias manualmente a través de múltiples constructores.

**Restricciones identificadas:**
- Independencia del widget tree para acceso global a servicios.
- Soporte para diferentes ciclos de vida (singleton, lazy singleton, factory).
- Simplicidad en la configuración y uso.

## Opciones Consideradas

1. **GetIt** (Service Locator)
2. **Provider / Riverpod** (DI basado en widget tree)
3. **Injectable** (generación de código sobre GetIt)
4. **Inyección manual** (pasar dependencias por constructor)

## Decisión

Elegimos **GetIt** como sistema de inyección de dependencias.

> **Nota**: Provider se utiliza en un caso específico para experimentar con gestión de estado, pero GetIt es la solución principal para DI.

## Justificación

GetIt es la mejor opción para nuestros requisitos de inyección de dependencias:

- **Cumplimiento de DIP**: Permite registrar interfaces (abstract class) y resolver implementaciones concretas (final class), cumpliendo con el principio de inversión de dependencias.

- **Independencia del BuildContext**: A diferencia de Provider/Riverpod, GetIt permite acceder a dependencias desde cualquier lugar del código (use cases, repositories, data sources) sin necesidad de `BuildContext`.

- **Facilita testing**: En los tests, se puede resetear el contenedor y registrar mocks fácilmente:
  ```dart
  getIt.reset();
  getIt.registerSingleton<AuthRepository>(MockAuthRepository());
  ```

- **Simplicidad**: API sencilla y directa sin necesidad de generación de código (a diferencia de Injectable).

- **Ciclos de vida flexibles**: Soporte para singleton, lazy singleton y factory según las necesidades de cada dependencia.

### Ejemplo de uso

```dart
// Registro (setup)
getIt.registerLazySingleton<AuthRepository>(
  () => AuthRepositoryImpl(getIt<AuthDataSource>()),
);

// Resolución (uso)
final authRepo = getIt<AuthRepository>();
```

## Consecuencias

### Positivas

- **DIP garantizado**: Las capas dependen de abstracciones registradas en GetIt, no de implementaciones.
- **Testing simplificado**: Fácil sustitución de dependencias por mocks sin modificar el código de producción.
- **Acceso global limpio**: Dependencias accesibles sin pasar por el widget tree ni múltiples constructores.
- **Código desacoplado**: Las clases declaran sus dependencias como interfaces, sin conocer las implementaciones.
- **Sin generación de código**: Configuración manual pero simple, sin overhead de build_runner.
- **Flexibilidad**: Diferentes estrategias de instanciación según la necesidad (singleton, factory, lazy).

### Negativas

- **Service Locator vs "True DI"**: El patrón Service Locator puede ocultar las dependencias de una clase (no son visibles en el constructor), dificultando entender qué necesita cada clase sin revisar su implementación.
- **Dependencia global implícita**: El acceso global a `getIt` puede llevar a abusos si no se usa con disciplina.
- **Configuración manual**: A diferencia de Injectable, requiere registrar cada dependencia manualmente, lo que puede ser tedioso en proyectos grandes.
- **Sin validación en compile-time**: Errores de dependencias no registradas solo se detectan en runtime.

## Referencias

- [GetIt Package](https://pub.dev/packages/get_it)
- [Service Locator Pattern](https://en.wikipedia.org/wiki/Service_locator_pattern)
- [Dependency Inversion Principle](https://en.wikipedia.org/wiki/Dependency_inversion_principle)
- Ver también: [ADR-003 - Arquitectura Clean Architecture](ADR-003-arquitectura-clean-architecture.md)
