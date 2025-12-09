# ADR-003: Arquitectura - Clean Architecture con Feature-First

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina necesitaba una arquitectura que garantizara:

- **Escalabilidad**: Capacidad de crecer y añadir funcionalidades sin degradar la calidad del código.
- **Mantenibilidad**: Facilidad para modificar y corregir el código a largo plazo.
- **Testabilidad**: Posibilidad de escribir tests unitarios y de integración de forma sencilla.
- **Robustez**: Seguir las mejores prácticas de desarrollo para un proyecto profesional.

**Restricciones identificadas:**
- Aplicar principios SOLID, especialmente SRP (Single Responsibility Principle) y DIP (Dependency Inversion Principle).
- Facilitar la localización de código relacionado con cada funcionalidad.
- Permitir independencia entre capas para facilitar testing y reemplazo de implementaciones.

## Opciones Consideradas

1. **Clean Architecture + Feature-First**
2. **MVVM (Model-View-ViewModel)**
3. **MVC (Model-View-Controller)**
4. **Sin arquitectura definida**

## Decisión

Elegimos **Clean Architecture con organización Feature-First**

### Estructura de Capas

```
lib/
├── app/              # Configuración global (router, config, l10n, extensiones)
├── data/             # Capa de datos (implementaciones)
│   ├── data_sources/ # Fuentes de datos (Firebase, APIs, local)
│   ├── dtos/         # Data Transfer Objects
│   ├── mappers/      # Transformación DTO ↔ Entity
│   └── repositories/ # Implementaciones de repositorios (final class)
├── domain/           # Capa de dominio (reglas de negocio)
│   ├── entities/     # Entidades del negocio
│   ├── events/       # Eventos de dominio
│   ├── repositories/ # Contratos/Interfaces (abstract class)
│   ├── use_cases/    # Casos de uso
│   └── value_objects/# Objetos de valor
├── features/         # Funcionalidades agrupadas (Feature-First)
│   ├── authentication/
│   ├── biometric/
│   ├── cocina/
│   ├── login/
│   ├── onboarding/
│   └── splash/
├── shared/           # Componentes compartidos
│   ├── widgets/      # Widgets reutilizables
│   └── utils/        # Utilidades comunes
└── context/          # Información de proyecto para agentes IA
```

### Patrones Implementados

- **Dependency Injection** con GetIt
- **Freezed** para estados inmutables en BLoC
- **`abstract class`** para contratos/interfaces (domain)
- **`final class`** para implementaciones concretas (data)

## Justificación

Clean Architecture con Feature-First es la mejor opción para nuestros requisitos:

- **Cumplimiento de SOLID**: La separación en capas garantiza SRP (cada clase tiene una responsabilidad) y DIP (las capas superiores dependen de abstracciones, no de implementaciones concretas).
- **Feature-First para localización**: Agrupar todo lo relacionado con una funcionalidad (UI, BLoC, widgets) en una carpeta facilita encontrar y modificar código relacionado.
- **Testabilidad**: Los casos de uso y repositorios dependen de interfaces, permitiendo inyectar mocks fácilmente en tests.
- **Independencia de frameworks**: La capa de dominio no depende de Flutter ni Firebase, solo de Dart puro.
- **Escalabilidad**: Añadir nuevas features es tan simple como crear una nueva carpeta en `features/` siguiendo el mismo patrón.

## Consecuencias

### Positivas

- **Separación clara de responsabilidades**: Cada capa tiene un propósito bien definido.
- **Fácil testing**: Los use cases y repositorios son fácilmente testeables con mocks.
- **Localización rápida**: Todo lo relacionado con una feature está agrupado en una carpeta.
- **Reemplazo de implementaciones**: Cambiar Firebase por otra fuente de datos solo requiere modificar la capa `data/`.
- **Código predecible**: Los desarrolladores saben dónde encontrar cada tipo de archivo.
- **Mantenibilidad a largo plazo**: La estructura soporta el crecimiento del proyecto.

### Negativas

- **Mayor cantidad de archivos**: Para cumplir con SRP, se segregan responsabilidades en múltiples archivos (trade-off aceptado conscientemente).
- **Boilerplate inicial**: Crear una nueva feature requiere varios archivos (entity, DTO, mapper, repository interface, repository implementation, use case, BLoC).
- **Curva de aprendizaje**: Nuevos desarrolladores necesitan tiempo para entender la estructura y el flujo de datos entre capas.
- **Overhead para funcionalidades simples**: Features pequeñas pueden parecer sobre-arquitecturadas.

## Referencias

- [Clean Architecture - Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Flutter Clean Architecture - Reso Coder](https://resocoder.com/flutter-clean-architecture-tdd/)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
- Ver también: [ADR-001 - Base de Datos](ADR-001-base-de-datos-firebase-realtime.md), [ADR-002 - Autenticación](ADR-002-autenticacion-firebase-auth.md)
