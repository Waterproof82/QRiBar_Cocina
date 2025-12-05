# ADR-009: Calidad de Código - Linting + Lefthook + SonarQube

**Fecha**: 2025-12-05  
**Estado**: Aceptado

## Contexto

QRiBar Cocina requiere un sistema robusto de control de calidad de código para:

- **Prevenir errores** antes de que lleguen al repositorio.
- **Mantener consistencia** en el estilo y estructura del código.
- **Detectar problemas profundos** como code smells, duplicación y complejidad.
- **Bloquear commits defectuosos** automáticamente.

**Requisitos identificados:**
- Estándares de calidad estrictos.
- Prevención de commits con errores de análisis o formato.
- Análisis profundo más allá del linter básico de Dart.
- Automatización para no depender de la disciplina manual del desarrollador.

## Opciones Consideradas

### Linting
1. **Reglas personalizadas** (analysis_options.yaml propio)
2. **very_good_analysis** (paquete de Very Good Ventures)
3. **flutter_lints** (oficial de Flutter)

### Pre-commit Hooks
1. **Lefthook**
2. **Husky**
3. **Git hooks manuales**
4. **Sin hooks** (confiar en CI)

### Análisis Profundo
1. **SonarQube**
2. **Solo linter de Dart**
3. **CodeClimate**
4. **Codacy**

## Decisión

Elegimos un **sistema de tres capas** para garantizar calidad de código:

### 1. Linting Personalizado (analysis_options.yaml)

Reglas Dart/Flutter configuradas manualmente para control granular:

```yaml
linter:
  rules:
    # Prevención de errores
    avoid_print: true
    avoid_unused_constructor_parameters: true
    
    # Inmutabilidad
    prefer_final_locals: true
    prefer_final_in_for_each: true
    prefer_const_constructors: true
    prefer_const_declarations: true
    
    # Clean Code
    avoid_unnecessary_containers: true
    sort_child_properties_last: true
    always_use_package_imports: true
    require_trailing_commas: true
    prefer_single_quotes: true
```

### 2. Lefthook (Pre-commit Hooks)

Bloquea commits que no cumplan los estándares:

```yaml
pre-commit:
  parallel: true
  commands:
    analyze:
      glob: "*.dart"
      run: flutter analyze
    
    check-format:
      glob: "*.dart"
      run: dart format . --set-exit-if-changed
```

### 3. SonarQube (Análisis Profundo - Local)

Análisis estático avanzado para detectar:
- Code smells
- Código duplicado
- Complejidad ciclomática
- Vulnerabilidades de seguridad
- Métricas de mantenibilidad

## Justificación

### Reglas Personalizadas vs Paquetes

- **Mayor control**: Permite activar exactamente las reglas que aplican al proyecto, sin arrastrar reglas innecesarias o demasiado estrictas de paquetes predefinidos.
- **Estrictez requerida**: Se priorizan reglas que garantizan inmutabilidad, consistencia y prevención de errores comunes.

### Lefthook

- **Prevención proactiva**: Los errores se detectan antes del commit, no después en CI.
- **Ejecución paralela**: `parallel: true` ejecuta analyze y format simultáneamente, minimizando el tiempo de espera.
- **Ligero y rápido**: Más eficiente que Husky, escrito en Go.

### SonarQube

- **Análisis más profundo**: Va más allá del linter de Dart, detectando problemas estructurales y de diseño.
- **Estándar de industria**: Herramienta profesional usada en grandes proyectos.
- **Métricas detalladas**: Dashboard con métricas de calidad, deuda técnica y tendencias.

## Consecuencias

### Positivas

- **Cero commits defectuosos**: Lefthook bloquea commits con errores de análisis o formato incorrecto.
- **Consistencia garantizada**: Todos los archivos Dart siguen el mismo estilo y convenciones.
- **Detección temprana**: Los problemas se detectan en el momento del commit, no en code review o producción.
- **Análisis profundo**: SonarQube detecta problemas que el linter básico no ve (duplicación, complejidad, code smells).
- **Automatización**: No depende de la disciplina manual del desarrollador.
- **Código más limpio**: Las reglas de inmutabilidad y const promueven código más predecible.

### Negativas

- **Overhead en commits**: Lefthook añade tiempo a cada commit (mitigado con `parallel: true`).
- **Configuración inicial**: Requiere setup de Lefthook y SonarQube localmente.
- **Mantenimiento manual de reglas**: A diferencia de paquetes como `very_good_analysis`, las reglas deben actualizarse manualmente.
- **SonarQube local**: Consume recursos del sistema; en futuro podría moverse a CI/CD.
- **Curva de aprendizaje**: SonarQube tiene muchas métricas que requieren tiempo para interpretar correctamente.

## Referencias

- [Dart Linter Rules](https://dart.dev/tools/linter-rules)
- [Lefthook](https://github.com/evilmartians/lefthook)
- [SonarQube](https://www.sonarqube.org/)
- [Flutter Analysis Options](https://dart.dev/guides/language/analysis-options)
