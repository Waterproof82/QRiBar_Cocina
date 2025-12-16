# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).


## [Unreleased]
### Changed
- Centralized all database (Firebase/Realtime Database) paths in `lib/app/const/db_paths.dart` using a typed enum `DbPath` with methods for dynamic/nested path construction. Data sources now use this enum for type-safe, maintainable access to all database paths. ([Clean Architecture, SOLID])

## [1.0.0] - 2025-12-12
### Added
- Reproducible Dockerfile for Flutter/Android builds
- `build_apk.sh` script for automatic APK generation
- GitHub Actions workflow to build and push Docker image to Docker Hub
- Documentation in README for Docker/CI/CD usage
