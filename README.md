# B-Develober — Mobile (Flutter)

Pharmacy and warehouse platform. Two Flutter applications for Android and iOS,
built from the Mobile Development requirements document.

| Application | Folder | Audience |
| --- | --- | --- |
| Pharmacist | `pharmacist_app/` | Pharmacy owners and employees |
| Patient | `patient_app/` | Patients ordering from nearby pharmacies |

They are separate binaries by design: the patient application must never be
able to display wholesale prices or warehouse offers, and separate builds make
that guarantee structural rather than a matter of hiding UI.

> **Status: project initialisation only.** No business feature is implemented.

---

## 1. Project structure

Both applications share the same layout.

```
<app>/
├── config/                  Build-time environment files (dart-define)
├── lib/
│   ├── main.dart            Entry point for every environment
│   ├── bootstrap.dart       Startup: DI, global error handlers, runApp
│   ├── app/
│   │   ├── app.dart         Root widget: theme, localisation, router
│   │   ├── di/              Composition root (get_it registrations)
│   │   └── router/          go_router graph and route constants
│   ├── core/                Infrastructure shared by every feature
│   │   ├── config/          Environment and app configuration
│   │   ├── error/           Exceptions, Failure union, mappers
│   │   ├── localization/    Supported locales and resolution
│   │   ├── logging/         Logger interface and console implementation
│   │   ├── network/         Dio client, interceptors, error translation
│   │   ├── notifications/   Push notification interface
│   │   ├── result/          Result<T> type returned by use cases
│   │   ├── storage/         Secure storage and preferences
│   │   ├── theme/           Colours, spacing, light and dark themes
│   │   └── usecase/         Use case contracts
│   ├── features/            One folder per feature (data/domain/presentation)
│   └── l10n/                ARB files and generated localisations
└── test/                    Unit and widget tests
```

**Rule:** `core/` holds infrastructure only. Business behaviour lives in
`features/<name>/`, split into `data`, `domain` and `presentation`.

---

## 2. Architecture

**Clean Architecture, organised by feature.**

```
presentation  →  domain  →  data
 (Cubit/Bloc)   (use cases)  (repositories, API)
```

- The presentation layer never reaches the data layer directly.
- Repositories know nothing about widgets.
- Widgets render state; they contain no business logic.

**Decisions taken**

| Area | Choice | Reason |
| --- | --- | --- |
| State management | `flutter_bloc` (Cubit) | Explicit, predictable state; testable without widgets |
| Navigation | `go_router` | Declarative; notification deep links resolve like in-app routes |
| Dependency injection | `get_it`, hand written | Readable wiring without a code generation step |
| Error handling | Typed exceptions → sealed `Failure` | Exhaustive `switch`; adding a case forces every handler to be revisited |
| Return type | `Result<T>` | Failure is part of the signature and cannot be ignored silently |
| Environments | `--dart-define-from-file` | No endpoint compiled into source control |
| Push notifications | Interface only | No provider agreed yet; swapping one in is a single registration change |

---

## 3. Dependencies

| Package | Why |
| --- | --- |
| `flutter_bloc` | State management |
| `go_router` | Declarative routing and deep links |
| `get_it` | Service locator for dependency injection |
| `dio` | REST client with interceptors and multipart upload |
| `flutter_secure_storage` | Session tokens in the Keychain / Android encrypted store |
| `shared_preferences` | Non-sensitive settings (language, theme) |
| `flutter_localizations` + `intl` | Arabic and English, right to left |
| `freezed` / `freezed_annotation` | Sealed `Failure` union with value equality |
| `json_serializable` / `json_annotation` | JSON parsing without hand written boilerplate |
| `build_runner` | Runs the generators |
| `flutter_lints` | Base lint set, extended in `analysis_options.yaml` |

Nothing else is added until a requirement needs it.

---

## 4. Configuration completed

- **Android:** `minSdk 24` (Android 7.0), application label set.
- **iOS:** deployment target 15.0, display name set.
- **Application IDs (placeholders):** `com.bdeveloper.pharmacist_app`,
  `com.bdeveloper.patient_app`.
- **Environments:** `config/development.json`, `staging.json`, `production.json`.
- **Analysis:** strict casts, strict inference, strict raw types; unused code
  and missing `await` are errors. `flutter analyze` is clean.
- **Generated code is committed**, so a fresh clone runs without a build step.

---

## 5. Commands

Run from inside `pharmacist_app/` or `patient_app/`.

```bash
# Install dependencies
flutter pub get

# Run
flutter run --dart-define-from-file=config/development.json

# Regenerate code after changing a model or a Failure case
dart run build_runner build

# Verify
flutter analyze
flutter test

# Build
flutter build apk    --release --dart-define-from-file=config/production.json
flutter build appbundle --release --dart-define-from-file=config/production.json
flutter build ipa    --release --dart-define-from-file=config/production.json
```

---

## 6. Pending external setup

These are blocked on decisions or credentials from outside the mobile team.

1. **API base URLs** — `config/*.json` holds placeholders.
2. **API contract** — endpoints, payloads and the error envelope shape
   (`core/network/models/api_error_response.dart` follows the assumed shape).
3. **Token refresh** — the refresh flow is not defined; the interceptor
   reports expiry and does not attempt a refresh.
4. **Push provider** — choose one, add its config files, replace
   `NoopPushNotificationService` in the composition root.
5. **Final application IDs** and store accounts (Apple Developer, Google Play).
6. **Device permissions** — location, camera, microphone, notifications and
   files are declared alongside the feature that uses them, not up front,
   because stores flag permissions an application never exercises.
7. **Design system** — colours are a single seed placeholder; component
   theming and fonts follow the approved UI.
