# Pharmacist registration flow

The first feature of the pharmacist application: a pharmacy submits its
details for the administration to approve. Three screens, one mocked
backend, and a set of Core changes that brought the shared components into
line with the design.

Everything here was measured against the Figma file and verified on an
iOS simulator. Where a number could not be verified, it says so.

## 1. Sources

| What | Where | State |
| --- | --- | --- |
| Register screens | Dawaa working copy `ctsY91sKwQU5eS7ucIuG4q`, page `0:1`, section `368:976` | Read and measured |
| Design System | `R1Q7SgNPKm34GrtuPdITQI` (copy) | **Not read.** The file opens, but every read is refused by the Figma MCP call limit on the Starter plan |
| Original Dawaa `VIQM4TlXuUKc3FHLTsTG85` | — | No access |

The working copy may be older than the original. Every measurement below is
against the copy.

### Frames implemented

| Node | Name | Screen |
| --- | --- | --- |
| `368:977` | Sign up | `PharmacyRegistrationPage` |
| `365:3740` | Home-Wating | `RegistrationUnderReviewPage` |
| `376:2863` | Home-Wating | `RegistrationRejectedPage` |

`368:1001` (login) sits in the same section but belongs to the
authentication feature and is deliberately not built.

The section's only prototype interaction is `399:6015`: "تعديل البيانات" on
the rejected frame navigates to `368:977`. That is implemented.

## 2. Core changes

Nine places where the Core disagreed with the design. Each is a change to a
token or a shared component, not a local override in the feature.

| Token / component | Was | Now | Source |
| --- | --- | --- | --- |
| `AppRadius.field` | `allSm` (12) | `allLg` (24) | Input component |
| `AppDimensions.fieldBorderWidth` | — (1) | `1.5` | Input component |
| `AppDimensions.fieldHeight` | 48 | 42 | 12 + 18 + 12 |
| `AppDimensions.checkboxSize` | — (18) | `24` | Agree row |
| Field content padding | h16 / v12 | 12 all round | Input component |
| Field label | `captionMedium` 12/18, secondary | `AppTypography.subtitle` 14/22 semiBold, primary | Input component |
| Field hint | 14, `textLightGrey` | `captionRegular` 12/18, `textGrey` | Input component |
| Checkbox border | `borderStrong`, 1 | `borderBrand`, 1.5 | Agree row |
| Status pill weight | semiBold | medium | Pill |
| `AppTypography.headingSmall` | — | 18/26 semiBold | Screen title |

`AppImages` was added next to `AppIcons`, with the same two guards in
`test/core/theme/app_images_test.dart`: every name points at a file that
exists, and every file is declared in `pubspec.yaml`.

**These are aligned to the Dawaa screens, not to the Design System**, which
could not be read. If the Design System disagrees, it wins and these are the
values to revisit.

## 3. Geometry

Measured from the running app at the design's 375 pt width, against the
file's own numbers.

| | Design | App |
| --- | --- | --- |
| Content column | x 16, w 343 | x 16, w 343 |
| Title | 18/26 semiBold | 26 tall |
| Title → subtitle | 4 | 4 |
| Subtitle → first label | 48 | 48 |
| Label | 14/22 semiBold | 22 tall |
| Label → box | 8 | 8 |
| Input box | 42, radius 24, border 1.5 | 42, radius 24, border 1.5 |
| Field → field | 24 | 24 |
| Licence upload | 343 × 124 | 343 × 122 |
| Location block | 343 × 96 | 343 × 96 |
| Checkbox | 24 | 24 |
| Submit button | 343 × 48, radius 24 | 343 × 48, radius 24 |

The content starts 86 below the design's status bar; the app uses 88
(`AppSpacing.xxxxxl + xl`) rather than carry a raw number.

The upload box comes out 2 pt short. It is built from its parts — padding
20, icon 28, gap 8, title 20, gap 4, caption 18, padding 20 — and the
caption's line box is what differs. Not corrected: fixing the height would
mean overriding one of the gaps the design states.

**The design canvas is 375 wide and no installed simulator is.** The app was
run on an iPhone 17 (402 pt), where the column is screen width − 32 = 370.
That is the responsive behaviour, not a deviation, but it means the
side-by-side comparison is of a 370-wide column against a 343-wide frame.

## 4. Architecture

```
lib/features/registration/
├── domain/
│   ├── entities/      PharmacyRegistration, PharmacyLocation,
│   │                  RegistrationOutcome, RegistrationStatus
│   ├── repositories/  RegistrationRepository
│   ├── services/      LicenceDocumentPicker          (port)
│   └── usecases/      SubmitPharmacyRegistration
├── data/
│   ├── datasources/   RegistrationRemoteDataSource
│   │                  DemoRegistrationRemoteDataSource   ← mock
│   │                  RegistrationFields
│   ├── repositories/  RegistrationRepositoryImpl
│   └── services/      DemoLicenceDocumentPicker          ← mock
├── presentation/
│   ├── cubit/         RegistrationCubit, RegistrationState
│   ├── pages/         PharmacyRegistrationPage
│   │                  RegistrationUnderReviewPage
│   │                  RegistrationRejectedPage
│   └── widgets/       LicenceUploadField, PharmacyLocationField,
│                      RegistrationResultView, AdministrationNote,
│                      DashedRoundedBorder
└── registration_module.dart
```

The cubit holds the form's values; the text fields keep controllers only for
the caret and the keyboard. No widget knows that the backend is mocked.

### One cubit for the flow

The router provides `RegistrationCubit` from a `ShellRoute` covering all
three routes, not from each page. The rejected screen's only action is
"edit the details", and a pharmacist told to correct one field must not find
the other six empty. A cubit created per route cannot survive that round
trip. `PharmacyRegistrationPage` seeds its controllers from whatever the
cubit already holds.

This was found by running the flow, not by reading it.

## 5. The mock

`DemoRegistrationRemoteDataSource` answers for an endpoint that does not
exist. **It invents no request format**: it never serialises the
registration, because a field name written there would be a guess at a
contract. `RegistrationFields` names the app's own field keys and says so.

Deleting that file and its line in `registration_module.dart` removes every
invented behaviour from the app at once.

The outcome is chosen from the licence number so a reviewer can reach each
state on demand:

| Licence number ends with | Result |
| --- | --- |
| `0000` | Rejected per field, as a 422 would be |
| `9999` | A 503 — the banner offers to retry |
| `1111` | Accepted, then sent back with reviewer notes |
| anything else | Accepted and left under review |

Latency is 1600 ms, long enough that the button's loading state is seen.

`DemoLicenceDocumentPicker` returns a fabricated PDF named
`licence-demo.pdf`. The sheet that would offer camera, gallery and files has
not been designed.

## 6. Animations

The result screens use `RegistrationResultEntrance`: the artwork fades in
and scales from 0.94 over the first 70 % of `AppDurations.slow`, the words
follow from 30 % with a 12 pt rise. It honours `context.disableAnimations`,
so Reduce Motion gets the end state immediately.

The under-review artwork is the designer's own animated GIF (8 frames,
240 ms). Nothing decorative was added.

Between the form and a result the router cross-fades rather than pushes:
the two screens are the same step of the same task seen a moment apart. The
design specifies no transition.

## 7. Not in the design

Built from Core tokens, and flagged rather than invented quietly:

- **The attached-licence state.** The design draws the empty upload box
  only. The filled state shows the file icon, the name, "تغيير الملف" and a
  clear button.
- **The submission failure banner.** The design has no failure state for the
  form. It is an `AppStatusBanner` with a retry action.
- **Field error states.** The design has no error variant for the Input
  component. The app uses the Core error border and message.

## 8. Unresolved decisions

1. **The terms checkbox gates the button.** No requirement says so. It is
   the ordinary meaning of the checkbox, and the disabled state it produces
   is one the design already defines.
2. **The licence document is optional.** Nothing documents it as required,
   so nothing enforces it. A pharmacy registration with no licence attached
   is almost certainly wrong — this needs a decision.
3. **The password field has no reveal toggle.** The design draws none. A
   password a user cannot check is a password they mistype; worth revisiting.
4. **Input value text is 12 pt**, to keep the box 42 whether empty or
   filled. Small for a value a pharmacist checks before submitting.
5. **The licence number has required-only validation.** No format is
   documented.
6. **The location is optional** and the map screen does not exist; tapping
   it says so.
7. **Registration is the app's entry point** until authentication exists.
   One line in `app_router.dart`.

## 9. Testing

51 tests were added; 261 pass in all.

| File | Tests | Covers |
| --- | --- | --- |
| `registration_cubit_test.dart` | 19 | Terms gate, trimming, progress, per-field errors, clearing on edit, retry, picker re-entry, emit after close |
| `demo_registration_remote_data_source_test.dart` | 6 | Each documented trigger, whitespace, latency |
| `pharmacy_registration_page_test.dart` | 17 | Both locales: rendering, gate, validation, submit, loading, failure, retry, field errors, RTL/LTR, state kept across the round trip |
| `registration_result_pages_test.dart` | 7 | Both locales: both results, missing note, long note |
| `app_images_test.dart` | 3 | Assets exist, declared, used |

`flutter analyze`: no issues.

The widget tests found a real defect: the "لديك حساب؟ / تسجيل الدخول" line
was a `Row`, which overflows instead of breaking. It is a `Wrap` now.

## 10. Verified on device

iPhone 17, iOS 26.5. Each of these was done by hand on the running app:

- The form renders in Arabic, right to left, with the phone and licence
  numbers left to right.
- Submitting empty reports every required field; the messages clear as each
  field is edited.
- Focus draws the brand border.
- The picker attaches a file and the box shows it; the clear button removes it.
- The button is dead until the terms are accepted.
- Submitting shows the loading state, then the under-review screen.
- `129999` fails, scrolls the banner into view, and keeps what was typed.
- Retrying from the banner with `121111` reaches the rejected screen with
  the reviewer's note.
- "تعديل البيانات" returns to the form with every value and the attached
  file still there.

## 11. Side effects of the first iOS build

`pod install` ran for the first time in this checkout and modified
`ios/Runner.xcodeproj/project.pbxproj` and
`ios/Runner.xcworkspace/contents.xcworkspacedata`, and created
`ios/Podfile.lock`. These are CocoaPods integration, not feature code.
