# 2025-12-16

Refactored all database path usages in `ListenersRemoteDataSourceImpl` to use centralized constants from `lib/app/const/db_paths.dart`.
- Ensured all Firebase/Realtime Database paths are now single-sourced.
- Complies with Clean Architecture and SRP.
