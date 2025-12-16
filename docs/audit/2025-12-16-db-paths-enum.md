# 2025-12-16

Refactored all database path usages to use a typed enum `DbPath` with methods in `lib/app/enums/db_paths.dart`.
- All Firebase/Realtime Database paths are now type-safe and centralized.
- Added methods for dynamic/nested path construction.
- Refactored data sources to use the enum instead of string constants.
- Complies with Clean Architecture, SRP, and SOLID principles.
