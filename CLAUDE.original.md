# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this
repository.

## Project Overview

RYPM (Royal York Property Management) is a Flutter mobile app for property management and rental.
Package name: `rypm_app`. It supports property browsing, listing, tenant management, chat, video
calls, tours, and identity verification.

## Build & Run Commands

```bash
flutter pub get              # Install dependencies
flutter run                  # Run in debug mode
flutter run --release        # Run in release mode
flutter build apk            # Build Android APK
flutter build appbundle      # Build Android App Bundle
flutter build ios            # Build iOS
flutter analyze              # Run static analysis
flutter test                 # Run tests
flutter test test/widget_test.dart  # Run a single test file
```

## Architecture

### State Management: BLoC/Cubit

- Uses `flutter_bloc` throughout. Each feature has its own Cubit(s) in a `cubit/` subdirectory.
- All cubits are registered as `BlocProvider`s in `main.dart` at the app root (25+ cubits).
- Pattern: Feature cubit calls API service methods, emits states, UI rebuilds via `BlocBuilder`/
  `BlocConsumer`.

### Project Layout

- **`lib/api/`** — API layer. `base_service.dart` wraps Dio with centralized error handling and auth
  token injection. Feature-specific services live in `api/api_service/`. Endpoints defined in
  `api_url.dart`.
- **`lib/app_pages/`** — Feature screens organized by feature (auth, properties, chat, add_property,
  settings, etc.). Each feature folder contains its views, cubits, and feature-specific widgets.
- **`lib/common_widget/`** — 50+ shared UI components (buttons, text fields, dialogs, app bars,
  dropdowns, bottom nav).
- **`lib/models/`** — Data models organized by feature. Models use `fromJson`/`toJson` pattern (no
  code generation).
- **`lib/routes/`** — Named route navigation. `app_routes.dart` defines route name constants.
  `app_pages.dart` has `generateRoute` with `MaterialPageRoute` for each route (100+ routes).
- **`lib/config/`** — `PreferencesManager` wraps SharedPreferences for token storage, user prefs,
  and tutorial flags.
- **`lib/theme/`** — `AppColors` (color constants), `AppTheme` (Material theme config).
- **`lib/utils/`** — Constants, text styles, image paths, navigation service, enums, toast helpers.
- **`lib/services/`** — `SecureStorageService` for encrypted PIN storage.

### API Layer

- Base URL: `https://apis.royalyorkpropertymanagement.ca/api/v2`
- Auth: Bearer token stored via `PreferencesManager`, injected in request headers by `BaseService`.
- Response pattern: services check `status` or `success` boolean in JSON responses.

### Navigation

- Named routes with `Navigator` and `NavigationService` (global navigator key in `main.dart`).
- Initial route: splash screen.

### Responsive Design

- Uses `flutter_screenutil` with design size 393x852.
- Screen dimension helpers in `lib/extensions/screen_dimensions.dart`.

## Key Integrations

- **Firebase**: Auth, messaging, ML Kit (face/object detection for identity verification)
- **Stream Chat**: Real-time messaging UI (`stream_chat_flutter`)
- **Stream Video**: Video calls (`stream_video_flutter`)
- **Twilio Voice**: Voice calling
- **Google Maps**: Property map view with clustering
- **Syncfusion**: PDF viewer and signature pad (for lease signing)

## Analysis Configuration

- Uses `flutter_lints` (standard Flutter lint rules)
- `use_build_context_synchronously` is explicitly ignored in `analysis_options.yaml`

## Coding Guidelines for Claude

### General Principles

- Always prefer **readability and maintainability over cleverness**
- Follow existing project patterns strictly (do not introduce new architecture styles)
- Avoid adding new dependencies unless absolutely necessary
- Keep functions small and focused (single responsibility)

---

### Flutter & UI Guidelines

- Use `flutter_screenutil` for all dimensions (`.w`, `.h`, `.sp`)
- Avoid hardcoded sizes, colors, or padding
- Always use:
    - `AppColors` for colors
    - `AppTextStyleSU` for text styles
    - Use `semiBold` fonts for `bold`
- Prefer composition over deeply nested widgets
- Extract reusable widgets when UI repeats more than twice
- Use `keyboard_toolbar.dart` on `Textfields` to show skip/next or done options.
- `TextField` should always open above keyboard, if keyboard is visible.

---

### State Management (BLoC / Cubit)

- Do NOT introduce new state management solutions
- Follow existing pattern:
    - Cubit → Service → API
- Keep business logic inside Cubits, NOT UI
- UI should only:
    - trigger actions
    - listen to states
- Always handle:
    - loading
    - success
    - error states

---

### API & Networking

- Always use `BaseService` for API calls
- Do NOT call Dio directly from UI or Cubits
- Ensure:
    - proper error handling
    - null safety for responses
- Follow existing response parsing patterns (`fromJson` / `toJson`)

---

### Navigation

- Use named routes from `app_routes.dart`
- Prefer `NavigationService` over direct `Navigator` usage where applicable
- Always pass arguments in a structured way (Map or model)

---

### Code Consistency Rules

- Match naming conventions already used in the project
- Do not mix styles (e.g., camelCase vs snake_case inconsistently)
- Keep folder structure consistent with existing features

---

### Performance Guidelines

- Avoid unnecessary rebuilds in `BlocBuilder`
- Use `const` constructors wherever possible
- Avoid heavy logic inside `build()` methods
- use `ValueListenableBuilder` to change UI on screen instead of `setState()`

---

### Error Handling

- Never silently fail
- Always log or handle errors properly
- Show user-friendly messages where applicable

---

### Refactoring Rules

- Do not refactor unrelated code
- Keep changes minimal and scoped to the task
- Preserve existing behavior unless explicitly asked to change

---

### When Adding New Features

- Follow existing feature folder structure inside `app_pages/`
- Create:
    - cubit/
    - view/
    - widgets/
- Keep feature isolation intact

---

### Testing & Debugging

- Ensure code passes `flutter analyze`
- Avoid introducing warnings
- Write testable code (separate logic from UI)

---

### Important Constraints

- Do NOT:
    - introduce breaking changes
    - modify core architecture
    - rewrite large parts of the app unless explicitly asked
