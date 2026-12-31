# Splitra

A Flutter mobile application for effortless group expense tracking and bill splitting, structured with Clean Architecture.

## Architecture

- `lib/core/` — constants, errors, routing, Material 3 theme, and utility formatters
- `lib/data/` — data sources, models, and repository implementations
- `lib/domain/` — entities, repository contracts, and use cases
- `lib/presentation/` — screens and reusable UI components
- `lib/di/` — lightweight dependency locator

## Run

```bash
flutter pub get
flutter run
```
