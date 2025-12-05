# ADR-004: Internacionalización - Flutter Localizations (l10n oficial)

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina necesita soportar múltiples idiomas para atender a usuarios de diferentes regiones. Actualmente se requiere soporte para español e inglés, con la posibilidad de añadir más idiomas en el futuro.

**Requisitos identificados:**
- Cambio de idioma en tiempo real sin reiniciar la aplicación.
- Sistema fiable y estable con soporte a largo plazo.
- Detección automática de traducciones faltantes.
- Posibilidad de escalar a más idiomas fácilmente.

## Opciones Consideradas

1. **Flutter Localizations (l10n oficial)** - Sistema nativo de Flutter con archivos ARB
2. **Easy Localization** - Paquete de terceros popular
3. **GetX Translations** - Sistema de traducción integrado en GetX
4. **Slang** - Generación de código type-safe para traducciones

## Decisión

Elegimos **Flutter Localizations (l10n oficial)** con archivos ARB y generación automática de código.

### Configuración

```yaml
# l10n.yaml
arb-dir: lib/app/l10n
template-arb-file: app_es.arb
output-localization-file: app_localizations.dart
```

### Idiomas soportados

- 🇪🇸 Español (idioma base)
- 🇬🇧 Inglés

## Justificación

El sistema oficial de Flutter Localizations es la mejor opción por las siguientes razones:

- **Estándar oficial**: Al ser la solución nativa de Flutter, garantiza estabilidad, compatibilidad con futuras versiones y soporte a largo plazo por parte del equipo de Flutter.
- **Cambio de idioma en tiempo real**: El sistema permite cambiar el idioma de la aplicación sin necesidad de reiniciar, mejorando la experiencia de usuario.
- **Detección de traducciones faltantes**: El sistema avisa automáticamente cuando faltan traducciones en algún idioma, facilitando el mantenimiento.
- **Generación de código type-safe**: Las traducciones se acceden mediante código generado (`AppLocalizations.of(context).nombreClave`), evitando errores de strings hardcodeados.
- **Potencia y claridad**: La estructura de archivos ARB es clara y el sistema soporta plurales, géneros y parámetros interpolados.

## Consecuencias

### Positivas

- **Estabilidad garantizada**: Como solución oficial, tiene soporte continuo del equipo de Flutter.
- **Cambio de idioma dinámico**: Los usuarios pueden cambiar el idioma sin reiniciar la app.
- **Detección automática de errores**: El compilador y el sistema detectan traducciones faltantes.
- **Type-safe**: Acceso a traducciones mediante código generado, evitando errores tipográficos.
- **Escalabilidad**: Añadir nuevos idiomas es tan simple como crear un nuevo archivo ARB.
- **Integración nativa**: Funciona perfectamente con el sistema de `Locale` de Flutter y detecta automáticamente el idioma del dispositivo.

### Negativas

- **Generación de código requerida**: Es necesario ejecutar `flutter gen-l10n` o tener el build_runner activo para regenerar las traducciones.
- **Archivos ARB menos intuitivos**: El formato JSON de los archivos ARB puede ser menos amigable que otras alternativas para traductores no técnicos.
- **Configuración inicial**: Requiere configurar `l10n.yaml` y ajustar el `MaterialApp` correctamente.
- **Dependencia de context**: El acceso a traducciones requiere `BuildContext`, lo que puede ser incómodo en capas no-UI.

## Referencias

- [Flutter Internationalization Documentation](https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization)
- [Archivo ARB Format](https://github.com/google/app-resource-bundle/wiki/ApplicationResourceBundleSpecification)
- [flutter_localizations Package](https://api.flutter.dev/flutter/flutter_localizations/flutter_localizations-library.html)
