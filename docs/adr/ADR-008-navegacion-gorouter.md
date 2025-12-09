# ADR-008: Navegación - GoRouter

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina es una aplicación Flutter que corre tanto en Android como en Web. Se necesita un sistema de navegación que:

- Soporte **deep linking** para abrir secciones específicas desde enlaces externos.
- Gestione correctamente la **barra de direcciones y el botón atrás** en navegadores web.
- Permita **redirecciones condicionales** (guards) para proteger rutas según el estado de autenticación.
- Ofrezca una **API declarativa y fácil de mantener** para definir rutas.

**Restricciones identificadas:**
- Soporte multiplataforma (Android + Web).
- Navegación condicional basada en estado de autenticación.
- Mantenibilidad a largo plazo con respaldo oficial.

## Opciones Consideradas

1. **GoRouter** (declarativo, oficial de Flutter)
2. **Navigator 2.0** (API nativa, muy verbosa)
3. **Auto Route** (generación de código)
4. **Beamer**
5. **Navigator 1.0** (imperativo clásico)

## Decisión

Elegimos **GoRouter** como sistema de navegación.

## Justificación

GoRouter es la opción estándar y más recomendada para proyectos modernos en Flutter:

### Respaldo Oficial

- **Mantenido por el equipo de Flutter (Google)**: Esto garantiza soporte a largo plazo, compatibilidad inmediata con nuevas versiones de Flutter y estabilidad.

### Simplifica Navigator 2.0

- La API nativa de Navigator 2.0 (Router) es **extremadamente verbosa y difícil de implementar**. GoRouter la envuelve en una sintaxis declarativa y fácil de leer:

```dart
GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/pedidos/:id',
      builder: (context, state) => PedidoScreen(id: state.pathParameters['id']!),
    ),
  ],
)
```

### Soporte Web de Primera Clase

- Si la app corre en web, GoRouter gestiona la **barra de direcciones (URLs)** y el **botón de "atrás" del navegador** correctamente, algo que Navigator 1.0 no maneja bien.

### Deep Linking

- Configurar **enlaces profundos** (abrir la app desde un link externo) es muy sencillo con GoRouter.

### Redirecciones (Guards)

- Manejar lógica como **"si no está logueado, enviar al Login"** es muy fácil usando `redirect`:

```dart
redirect: (context, state) {
  final isLoggedIn = authService.isAuthenticated;
  if (!isLoggedIn && state.matchedLocation != '/login') {
    return '/login';
  }
  return null;
},
```

### Comparativa

| Característica | GoRouter | Navigator 2.0 | Auto Route | Navigator 1.0 |
|----------------|----------|---------------|------------|---------------|
| API Declarativa | ✅ Sí | ⚠️ Verbosa | ✅ Sí | ❌ Imperativa |
| Soporte Web | ✅ Excelente | ✅ Sí | ✅ Sí | ⚠️ Limitado |
| Deep Linking | ✅ Fácil | ✅ Manual | ✅ Fácil | ❌ Difícil |
| Generación código | ❌ No requiere | ❌ No | ✅ Requiere | ❌ No |
| Respaldo oficial | ✅ Flutter team | ✅ Nativo | ❌ Comunidad | ✅ Nativo |
| Curva aprendizaje | ⚠️ Moderada | ❌ Alta | ⚠️ Moderada | ✅ Baja |

## Consecuencias

### Positivas

- **Soporte oficial a largo plazo**: Respaldado por el equipo de Flutter, garantizando compatibilidad futura.
- **API declarativa**: Definición de rutas clara y mantenible en un solo lugar.
- **Deep linking sencillo**: Configuración fácil para enlaces externos.
- **Guards/Redirects**: Protección de rutas basada en estado de autenticación de forma elegante.
- **Soporte Web completo**: Gestión correcta de URLs y navegación del navegador.
- **Sin generación de código**: A diferencia de Auto Route, no requiere build_runner.
- **Navegación tipada**: Soporte para parámetros de ruta con type safety.

### Negativas

- **ShellRoute complejo**: La navegación anidada con `ShellRoute` (para layouts con navegación persistente como bottom bars) puede ser compleja de implementar y entender.
- **Curva de aprendizaje inicial**: Aunque más simple que Navigator 2.0 puro, requiere tiempo para dominar conceptos como `GoRouterState`, `redirect`, y rutas anidadas.
- **Menos flexible que Navigator 2.0 puro**: Para casos muy específicos, la abstracción de GoRouter puede limitar el control fino sobre la navegación.

## Referencias

- [GoRouter Package](https://pub.dev/packages/go_router)
- [GoRouter Documentation](https://docs.page/flutter/go_router)
- [Navigation and Routing - Flutter](https://docs.flutter.dev/ui/navigation)
- [Deep Linking with GoRouter](https://docs.flutter.dev/cookbook/navigation/set-up-app-links)
