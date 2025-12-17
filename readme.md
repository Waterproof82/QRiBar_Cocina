# Qribar Cocina App

## Overview

Qribar Cocina is a mobile application designed to optimize order management in professional kitchen environments. It facilitates real-time visualization and handling of orders by table and order number, allowing kitchen teams efficient management and fluid communication.

The application is built with Flutter and Dart, following Clean Architecture principles and leveraging the latest features and optimizations of Dart 3 to ensure optimal performance, maintainability, and scalability.

## Development Environment

### Prerequisites

* **Flutter SDK**: Ensure you have the latest stable version installed
* **Dart SDK**: Version 3.x or higher (included with Flutter)
* **IDE**: Visual Studio Code with Flutter/Dart extensions recommended
* **Firebase CLI**: Required for Firebase Realtime Database integration

### Project Setup

1. Clone the repository
2. Copy `.env.example` to `.env` and configure your environment variables
3. Run `flutter pub get` to install dependencies
4. Configure Firebase:
   - Update `firebase.json` with your project settings
   - Update `.firebaserc` with your Firebase project ID
   - Ensure `database.rules.json` contains appropriate security rules

### Running the Application

```bash
# Development
flutter run

# Build for Android
flutter build apk

# Run tests
flutter test

# Run tests with coverage
flutter test --coverage
```

### Project Structure

```
qribar_cocina/
├── lib/
│   ├── app/                    # App configuration, constants, extensions
│   │   ├── config/             # Theme, DI setup
│   │   ├── const/              # App constants, colors, sizes
│   │   ├── enums/              # Application enums
│   │   ├── extensions/         # Dart extensions
│   │   ├── l10n/               # Localization files
│   │   ├── localization/       # Language management
│   │   ├── router/             # Navigation/routing
│   │   └── types/              # Custom types (Result, errors)
│   ├── data/                   # Data layer
│   │   ├── data_sources/       # Remote and local data sources
│   │   ├── models/             # Data models
│   │   └── repositories/       # Repository implementations
│   ├── features/               # Feature modules
│   │   ├── app/                # App-wide bloc/providers
│   │   ├── authentication/     # Auth bloc
│   │   ├── biometric/          # Biometric authentication
│   │   ├── cocina/             # Kitchen screens
│   │   ├── login/              # Login feature
│   │   ├── onboarding/         # Onboarding flow
│   │   └── splash/             # Splash screen
│   └── shared/                 # Shared utilities and widgets
├── test/                       # Unit and widget tests
├── assets/                     # Images, fonts, SVGs
├── android/                    # Android platform code
└── coverage/                   # Test coverage reports
```

## Key Features

* **Real-time Order Management:** Instant visualization and updating of orders and their statuses.
* **Organization by Table and Order:** Intuitive navigation between specific tables and orders.
* **Line Item Status Management:** Control over the status of each order item (e.g., "pending," "cooked").
* **Biometric Authentication:** Secure access using fingerprint/face recognition.
* **User Authentication:** Email/password authentication with Firebase.
* **Multi-language Support:** User interface adaptable to different languages (Spanish, English).
* **Responsive Design:** Adaptability to various screen sizes and device orientations.
* **Error Monitoring:** Sentry integration for real-time error tracking and performance monitoring.


## Reproducible Docker Build & CI/CD

The project uses a reproducible Docker build for Flutter/Android, ensuring consistent APK generation across all environments and seamless integration with CI/CD and Docker Hub.

### Docker Image Features

* Includes Flutter SDK, Android SDK, Java (OpenJDK 17)
* Builds your APK automatically on container run
* Ensures reproducibility and eliminates local environment issues
* Ready for CI/CD and Docker Hub publishing

### Usage (Local)

1. **Build the Docker image locally:**
  ```bash
  docker build -t qribar-cocina-builder .
  ```
2. **Run the container to generate the APK:**
  ```bash
  docker run --rm -v "$PWD":/app qribar-cocina-builder
  ```
  The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

### CI/CD Integration & Docker Hub

- The workflow `.github/workflows/docker_publish.yml` builds and pushes the image to Docker Hub on every push to `develop`.
- The workflow `.github/workflows/flutter_ci.yml` (CI/CD): Descarga y ejecuta la imagen Docker publicada en Docker Hub (tag `develop`) para generar el APK, asegurando builds 100% reproducibles.

**Required GitHub Secrets:**

| Secret              | Description                  |
|---------------------|------------------------------|
| `DOCKERHUB_USERNAME`| Docker Hub username          |
| `DOCKERHUB_TOKEN`   | Docker Hub access token/pass |

**Image will be published as:**
`docker pull <DOCKERHUB_USERNAME>/qribar_cocina:latest`

**CI/CD APK build:**
El workflow de CI descarga la imagen Docker y ejecuta el build del APK dentro del contenedor, subiendo el APK como artefacto.

---

## Error Monitoring with Sentry

The application uses [Sentry](https://sentry.io) for error tracking and performance monitoring.

### Configuration

Environment variables are managed via `.env` file using `envied` for type-safe access:

```env
# .env file
SENTRY_DSN=https://your-key@your-org.ingest.sentry.io/your-project-id
SENTRY_ENVIRONMENT=development  # development | staging | production
```

### Environment Types

| Environment | Description |
|-------------|-------------|
| `development` | Local development |
| `staging` | Testing/QA environment |
| `production` | Live production environment |

### Features

* **Automatic error capture:** Flutter errors, BLoC errors, and unhandled exceptions
* **Performance monitoring:** Transaction traces and profiling
* **Environment-based configuration:** Different sample rates for production vs development
* **BLoC context:** Errors include bloc type and state information
* **Obfuscated DSN:** Sensitive credentials are obfuscated in compiled code

### After modifying `.env`

Run the code generator to update environment configuration:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Architecture and Design Principles

The project follows a clean layered architecture, promoting separation of concerns and facilitating testability and maintenance:

1.  **Presentation Layer:**
    * **Widgets:** UI components responsible for rendering the interface.
    * **BLoC/Cubit:** Manages UI state and presentation logic. BLoCs (`LoginFormBloc`, `ListenerBloc`) and Cubits (`LanguageCubit`) are `abstract class`es that define contracts, and their concrete implementations (`LoginFormBlocImpl`, `ListenerBlocImpl`, `LanguageCubitImpl`) are `final class`es.

2.  **Domain Layer:**
    * **Models (Entities):** Representations of business entities (e.g., `Pedido`, `Product`).
    * **Use Cases:** Contain the application's specific business logic. They are `abstract class`es (e.g., `LoginUseCase`) and their implementations are `final class`es (e.g., `LoginUseCaseImpl`).
    * **Ports:** Abstract interfaces that define how the domain layer interacts with the data layer (e.g., `LoginPort`, `EventSourcePort`, `PedidoCommandPort`). Following the Ports & Adapters (Hexagonal) architecture pattern.

3.  **Data Layer:**
    * **Adapters:** Implement domain ports, orchestrating access to different data sources. Their implementations are `final class`es (e.g., `LoginAdapter`, `ListenerAdapter`). Following the Ports & Adapters (Hexagonal) architecture pattern.
    * **Data Sources:** Interact directly with external APIs (remote) or local storage. Their contracts are `abstract class`es (e.g., `AuthRemoteDataSourceContract`, `ListenersRemoteDataSourceContract`, `PreferencesLocalDataSourceContract`, `LocalizationLocalDataSourceContract`) and their implementations are `final class`es (e.g., `AuthRemoteDataSourceImpl`, `ListenersRemoteDataSource`, `Preferences`, `LocalizationLocalDataSource`).

## Dart 3 Optimization and Best Practices

* **Class Modifiers (`final class`, `abstract class`):**
    * **`final class`:** Used for all utility classes (e.g., `AppColors`, `AppTheme`, `IdBarDataSource`) and concrete implementations (e.g., `*Impl` classes, `*Adapter`, `*DataSource`). This ensures that these classes cannot be extended, implemented, or mixed in outside their own library, providing strict control over the codebase and guaranteeing the immutability and "finality" of their design.
    * **`abstract class`:** Used to define contracts (interfaces) in the Domain and Data layers (e.g., `LoginUseCase`, `ListenerBloc`, `LoginPort`). This is crucial for **Dependency Inversion** and **testability**, allowing high-level components to depend on abstractions rather than concrete implementations.
* **Dependency Injection (DI):**
    * `GetIt` is used for global dependency registration and resolution.
    * Dependencies are injected via **constructors**, promoting cleaner and more testable code.
* **`const` Constructors and `static const` Fields:** Applied whenever possible to optimize performance by creating objects at compile time (e.g., in `AppColors`, `AppTheme`).
* **Concurrent Initialization:** Use of `Future.wait` in `initDi()` to execute multiple initialization tasks asynchronously and in parallel, improving application startup time.
* **UI State Management:**
    * Use of `BlocListener`, `BlocBuilder`, `BlocSelector` for granular and optimized UI rebuilds, avoiding unnecessary renders.
    * Conversion of `StatelessWidget`s to `StatefulWidget`s (e.g., `PedidosListMenu`, `PedidosMesasListMenu`) when necessary to manage a `ScrollController` and its lifecycle, ensuring controllers persist and scroll animations work correctly.
    * Implementation of listeners in `ChangeNotifier` (`NavegacionProvider`) and `WidgetsBinding.instance.addPostFrameCallback` to ensure UI operations (like scrolling) are performed after the widget tree is fully built.

## Key Component: ListenersRemoteDataSource

### Description

`ListenersRemoteDataSource` is a key implementation in the QRiBar Cocina project that acts as a remote data source for listening and handling real-time events from Firebase Realtime Database. Its main purpose is to manage changes in data related to products, categories, and orders, and to notify higher layers of the application so they can react accordingly.

### Core Functionality

The `ListenersRemoteDataSource` class is responsible for:

* Connecting to Firebase Realtime Database.
* Listening for real-time changes (additions, modifications, deletions) in specific database nodes (products, categories, orders).
* Transforming raw data received from Firebase into domain objects (`Pedido`, `Product`, `CategoriaProducto`).
* Emitting events (`ListenerEvent`) through a `Stream` to notify repositories or BLoCs about detected changes.

### Main Methods

1.  **`addProduct()`**: Initiates listening and managing changes for product data.
2.  **`addCategoriaMenu()`**: Initiates listening and managing changes for product category data.
3.  **`addSalaMesas()`**: Performs an initial read and updates the status of tables/rooms.
4.  **`addAndChangedPedidos()`**: Initiates listening for new and changed order data.
5.  **`removePedidos()`**: Initiates listening for removed order data from the database.
6.  **`dispose()`**: Stops all active listeners in Firebase and closes the event stream to prevent memory leaks and release resources.

### Project Integration

`ListenersRemoteDataSource` is used in conjunction with:

* **`ListenerAdapter`**: Acts as an intermediary between this data source (`ListenersRemoteDataSource`) and the business logic (`ListenerBloc`), orchestrating initialization and data flow. Implements `EventSourcePort` and `PedidoCommandPort`.
* **`ListenerBloc`**: Receives events (`ListenerEvent`) generated by the `eventsStream` of `ListenersRemoteDataSource` (via `ListenerAdapter`) and emits states that update the UI.

### Example Usage

The following example shows how `ListenersRemoteDataSource` is initialized and integrated into the project (typically via dependency injection):

```dart
final listenersRemoteDataSource = ListenersRemoteDataSource(
  database: FirebaseDatabase.instance,
);

final listenerAdapter = ListenerAdapter(
  database: FirebaseDatabase.instance, // Or injected from GetIt
  dataSource: listenersRemoteDataSource,
);

final listenerBloc = ListenerBlocImpl( // Using the concrete implementation
  eventSource: listenerAdapter, // Implements EventSourcePort
  pedidoCommand: listenerAdapter, // Implements PedidoCommandPort
  authRemoteDataSourceContract: /* your AuthRemoteDataSourceContract implementation */,
)
  ..add(const ListenerEvent.startListening());
```

## Firebase → Bloc Flow (Ports & Adapters)

```
┌───────────────────────────┐
│   Firebase Realtime DB    │
│   (Streams of data)       │
└─────────────┬─────────────┘
              │
              ▼
┌───────────────────────────┐
│   ListenerAdapter         │
│ (implements Ports)        │
│ - EventSourcePort         │
│ - PedidoCommandPort       │
└─────────────┬─────────────┘
              │
              ▼
┌───────────────────────────┐
│   EventStreamManager      │
│ - Subscribes to adapter   │
│ - Maps raw events → Bloc  │
│ - Handles errors          │
│ - Maintains a single sub  │
└─────────────┬─────────────┘
              │ onEvent(e)
              ▼
┌───────────────────────────┐
│      ListenerBloc         │
│ - Receives ListenerEvent  │
│ - Updates state           │
│   (_Productos, _Pedidos,  │
│    _Categorias, etc.)     │
│ - Emits ListenerState     │
└─────────────┬─────────────┘
              │
              ▼
┌───────────────────────────┐
│          UI Layer         │
│ - Listens to Bloc state   │
│ - Renders widgets         │
│ - Shows CustomSnackBar    │
│   for errors              │
└───────────────────────────┘
```

## Testing

The project includes comprehensive unit and widget tests located in the `test/` directory:

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/app/bloc/listener_bloc_test.dart
```

### Test Structure

- `test/app/` - App-level tests (bloc, cubit, extensions)
- `test/data/` - Data layer tests (models, repositories)
- `test/helpers/` - Test utilities and mocks

## Localization

The app supports multiple languages configured in [l10n.yaml](l10n.yaml):

- **Spanish (es)** - Default
- **English (en)**

To add new translations, update the ARB files in `lib/app/l10n/`.


## CI/CD Pipeline

The project uses GitHub Actions for continuous integration and delivery. The main workflow is defined in [`.github/workflows/ci_cd_pipeline.yml`](.github/workflows/ci_cd_pipeline.yml).

### Pipeline Overview

```
┌────────────────────────────┐
│  🛡️ Quality & Tests        │
│  • Format check            │
│  • Static analysis         │
│  • Unit tests              │
└─────────────┬──────────────┘
              │
              │
┌─────────────▼──────────────┐
│  🐳 Build & Push Docker    │
│  • Build Docker image      │
│  • Push to Docker Hub      │
└─────────────┬──────────────┘
              │
              │
┌─────────────▼──────────────┐
│  🏗️ Build APK (Docker)     │
│  • Pull Docker image       │
│  • Decode keystore         │
│  • Inject secrets          │
│  • Build APK in container  │
│  • Upload artifact         │
└─────────────┬──────────────┘
              │
              │
┌─────────────▼──────────────┐
│  📢 Status Report          │
│  • Summary & final status  │
└────────────────────────────┘
```

**Key points:**
- The Docker image is built and pushed before the APK build job.
- The APK is built inside the published Docker image, ensuring a reproducible environment.
- The Status Report job summarizes the results of all previous jobs.

### Triggers

| Event             | Branch    | Action                        |
|-------------------|-----------|-------------------------------|
| `push`            | `main`    | Full pipeline                 |
| `pull_request`    | `develop` | Quality & Tests, Docker build |
| `workflow_dispatch` | any     | Manual trigger                |

### Required GitHub Secrets

| Secret                     | Description                        |
|----------------------------|------------------------------------|
| `SENTRY_DSN`               | Sentry error tracking DSN           |
| `ANDROID_KEYSTORE_BASE64`  | Base64-encoded `.jks` keystore      |
| `ANDROID_STORE_PASSWORD`   | Keystore password                   |
| `ANDROID_KEY_PASSWORD`     | Key password                        |
| `ANDROID_KEY_ALIAS`        | Key alias name                      |
| `GOOGLE_SERVICES_JSON_BASE64` | Base64-encoded Firebase config |
| `DOCKERHUB_USERNAME`       | Docker Hub username                 |
| `DOCKERHUB_TOKEN`          | Docker Hub access token/pass        |

### Artifacts

On successful builds, the signed release APK is uploaded as a GitHub artifact (`app-release`).

## Code Quality

- **Analysis**: Configured via [analysis_options.yaml](analysis_options.yaml)
- **Git Hooks**: Managed with Lefthook ([lefthook.yml](lefthook.yml))
  - `analyze`: Runs Flutter analyzer on staged Dart files
  - `check-format`: Verifies code formatting
  - `secrets-check`: Prevents accidental commit of secrets
- **DevTools**: Configuration in [devtools_options.yaml](devtools_options.yaml)

## Snyk Security Scan (CI/CD)

El pipeline de este proyecto incluye un job automático de análisis de vulnerabilidades con [Snyk](https://snyk.io/):

- El análisis se ejecuta en cada Pull Request y Push a main/develop.
- Se escanean todas las dependencias declaradas en `pubspec.yaml` y `pubspec.lock`.
- Si se detectan vulnerabilidades críticas/altas, el merge queda bloqueado.
- El estado del análisis aparece en la sección de checks de GitHub.

### Configuración de Secrets

Debes definir el secret `SNYK_TOKEN` en la configuración del repositorio para habilitar el escaneo.

### Ejecución manual

Puedes ejecutar el análisis localmente:

```sh
snyk test --all-projects --severity-threshold=high
```

Más información en [docs oficiales de Snyk para Dart/Flutter](https://docs.snyk.io/).