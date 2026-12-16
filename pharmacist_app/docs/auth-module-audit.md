# Pharmacist authentication module — end-to-end audit

**Date:** 16 December 2026
**Branch:** `feature/pharmacist-registration` (nothing committed)
**Contract:** *Pharmacy Warehouse Platform — Login and Registration API Contracts v1.0*
**Verification run:** `flutter analyze` clean · `flutter test` 685 passing · signed in on an
iPhone 17 simulator against the demo source

This audit covers Login, Registration and Forgot Password. It separates what was
verified from what cannot be verified yet, and why.

---

## 0. The one fact that governs the whole report

**None of the seven endpoints in the contract is implemented.** The contract says so
itself, in section 10, its list of work remaining before code delivery:

> 1. No Controllers exist — the project has only `WeatherForecastController`.
> 4. No JWT service, and no authentication configured in `Program.cs`.

So no request in this module has ever reached a server. Every row below marked
*contract-verified* means the client sends what the contract specifies and parses what
the contract specifies, proven by tests that use the contract's own example payloads
verbatim. It does **not** mean a live round trip was observed, because there is nothing
to round-trip against.

The app is wired so that this flips without a code change: `registerAuthModule` picks
the real data source whenever `AppConfig.apiBaseUrl` is non-empty, and the demo source
otherwise. A condition, not a `TODO`, because a `TODO` gets forgotten.

---

## 1. Verification matrix

### Login — `POST /api/auth/login`

| Scenario | Backend / API | UI behaviour | Test result | Status |
|---|---|---|---|---|
| Initial state | — | Empty form, submit enabled, no errors shown | widget | ✅ |
| Empty fields | not sent | Local validators mark both fields | widget | ✅ |
| Identifier is an email | sent as `emailOrPhone` | Accepted, kept LTR | widget + device | ✅ |
| Identifier is a phone | sent as `emailOrPhone` | Accepted | widget | ✅ |
| Identifier is neither | not sent | Refused locally | widget | ✅ |
| Password under 8 chars | not sent | Refused locally (contract §11, `MinimumLength = 8`) | widget | ✅ |
| Valid credentials | 200 `LoginResponseDto` | Success screen | unit + device | ✅ contract-verified |
| Response parsing | contract §3.1.5 payload verbatim | tokens, expiry, user, permissions | unit | ✅ contract-verified |
| `permissions` absent | omitted | Parses as empty list, no crash | unit | ✅ |
| `email` null | `"email": null` | Parses, `email` stays null | unit | ✅ |
| **Session stored** | — | Written to secure storage **only** on success | unit | ✅ **fixed, see 2.1** |
| Session not stored on failure | any error | Storage untouched; an existing session survives | unit | ✅ |
| Wrong credentials | 401 | Failure banner, server message shown | unit | ✅ contract-verified |
| Inactive account | 401, same body | **Indistinguishable from wrong password** | unit | ⚠️ see 3.1 |
| Locked account | 423 | Failure banner, no retry offered | unit | ✅ contract-verified |
| Validation from server | 400 / 422 `errors` map | Messages land under the named fields | unit | ✅ contract-verified |
| Server error | 500 | Failure banner, retry offered | unit | ✅ |
| Network error | no connection | Failure banner, retry offered | unit | ✅ |
| Timeout | connect/send/receive | Mapped to a timeout failure, retry offered | unit | ✅ |
| Repeated submission | one request | Guard in cubit + button detaches while loading | unit | ✅ |
| Loading state | — | Stops on **every** outcome; no path leaves it spinning | unit | ✅ |
| Navigation after success | — | Only when `isSucceeded && outcome != null` | unit | ✅ |
| Show / hide password | — | Toggles, icon changes | device | ✅ |
| Token attached to requests | `Authorization: Bearer` | Added by interceptor from the stored session | unit | ✅ |
| Token refresh | `POST /api/auth/refresh` on a 401 | Once per request, refresh call exempt | unit | ✅ contract-verified |
| Refresh rotation | old token sent, new pair stored | Whole session replaced (contract §3.2.3) | unit | ✅ contract-verified |
| Refresh refused | 401 | Session cleared, treated as expired | unit | ✅ |
| Refresh failed on network | no connection | Session **kept** — Wi-Fi dropping is not a logout | unit | ✅ |
| Session restored at launch | — | **Not implemented** | — | ⛔ see 3.6 |
| Sign-out | `POST /api/auth/logout` | Implemented, **never called** | — | ⛔ see 3.6 |

### Registration — `POST /api/pharmacies/register`

| Scenario | Backend / API | UI behaviour | Test result | Status |
|---|---|---|---|---|
| Every form field, validation | not sent | Local validators work | widget | ✅ |
| Licence document picker | — | Demo picker only | widget | ⚠️ no real picker |
| Submission | — | **Demo source only** | widget | ⛔ see 3.2 |
| Request payload | `CreatePharamactDto` | **Cannot be built** — ~10 required values missing | — | ⛔ **blocked** |
| Licence photo upload | — | **No upload endpoint exists** | — | ⛔ **blocked** |
| Backend validation errors | 400 `errors` map | Field keys **cannot match** the DTO | — | ⛔ see 3.3 |
| Duplicate email / phone | 409 `errors` map | Now reaches the fields | unit | ✅ **fixed, see 2.2** |
| Pending approval | 201, `approvalStatus: 1` | Under-review screen, animated | widget | ✅ matches contract |
| Rejected | — | Screen exists, animated | widget | ⚠️ unreachable at submit |
| Approved | — | No screen; not possible at submit time | — | ✅ correct per §6.1.5 |
| Network / server failure | — | Banner, retry | widget | ✅ |
| Duplicate submission | — | Guarded by `canSubmit` | unit | ✅ |
| Back navigation | — | Works, form preserved | widget | ✅ |

### Forgot Password

| Scenario | Backend / API | UI behaviour | Test result | Status |
|---|---|---|---|---|
| Screen, designed from the system | — | Built; no Figma frame existed | widget + device | ✅ |
| Input validation | not sent | Required + format enforced | unit | ✅ |
| Request submission | **no endpoint exists** | Demo source only | unit | ⛔ **blocked** |
| Confirmation state | — | Animated result view | widget + device | ✅ |
| Duplicate submission | — | Guarded, and blocked once accepted | unit | ✅ |
| Network / server failure | — | Banner, retry | unit | ✅ |
| Back to sign-in | — | Works | widget | ✅ |
| Verification / OTP step | — | **Not built** | — | ⛔ see 3.4 |
| Set a new password | — | **Not built** | — | ⛔ see 3.4 |
| Expired or wrong code | — | **Not built** | — | ⛔ see 3.4 |

### Cross-flow

| Scenario | Result |
|---|---|
| All navigation paths reachable, no dead ends | ✅ |
| Loading / error / empty / success states consistent | ✅ |
| Animated status icons across snackbars, banners, result views | ✅ |
| Reduce-motion honoured, including the GIFs | ✅ |
| RTL and LTR | ✅ (responsive matrix tests) |
| Arabic and English | ✅ |
| Duplicate requests prevented in all three flows | ✅ |
| Form data preserved returning to a screen | ✅ |
| **UI never shows success on a failed request** | ✅ verified on all three |

---

## 2. Issues found and fixed

### 2.1 The session was never stored — critical

`AuthSessionStore.write` was called from exactly one place: `SessionTokenProvider.refresh`.
The sign-in path returned the `AuthSession` to the screen, which navigated and dropped it.

Consequences, all of them silent:

- `readAccessToken()` answered null, so every authenticated request would have gone out
  with no `Authorization` header.
- `refresh()` found no stored session and reported `sessionExpired`, so the first 401
  would have logged the pharmacist out instead of renewing.
- The app showed a signed-in pharmacist who had no session.

**Fix:** `AuthRepositoryImpl` now writes the session after the call returns and before
reporting success, so no caller can see a success for a session that was not kept. It is
the right layer — the repository already owns the boundary, and the cubit stays free of
storage.

Covered by `test/features/auth/auth_repository_impl_test.dart`: the session is stored on
success, nothing is stored on failure, and an existing session is not destroyed by a
failed attempt.

### 2.2 Conflict responses lost their field messages

A 409 fell to the default branch and became a `ServerException`, which has no
`fieldErrors`. The contract's own conflict example (§8.1) is a duplicate email or phone
and carries the same `errors` map as a 400 — so a pharmacist registering with an address
they already used would have seen a generic server error rather than a line under the
field they have to change.

**Fix:** a 409 **that carries field messages** now maps to `ValidationException`. For the
screen the two are the same thing: mark the fields, offer no retry. A 409 without an
`errors` map stays a server error, because then there is nothing for a field to show.

Covered by the new `test/core/network/network_exception_mapper_test.dart` — 13 tests,
and the first tests this mapper has ever had. They pin every status the contract uses
(400, 401, 403, 409 both ways, 422, 423, 500) and every transport failure.

### 2.3 Four files still claimed no contract existed

`auth_token_provider.dart`, `token_refresh_coordinator.dart`, `api_error_response.dart`
and the registration data source all carried comments saying the contract was
unpublished and the endpoints unknown. That was true a day ago and is now false, which
is worse than saying nothing — it tells the next person not to look.

Each now states what the contract actually says, including that `error_code` is **not**
in it, so `FailureDetails.errorCode` is always null and nothing can branch on it.

### 2.4 The registration field keys are knowably wrong

`RegistrationFields` uses `pharmacy_name`, `licence_number` and so on. ASP.NET keys
model-state errors by the camelCased DTO path, so a rejected `CreatePharamactDto` would
key on `name`, `ownerPhone`, `owner.user.email`. None of these would ever match.

Not corrected, because the request cannot be built at all yet and the final key set
depends on which fields the form ends up with. The file now says this plainly, so
whoever wires the real data source knows it is their job.

---

## 3. Blockers — all of them need a decision outside Flutter

### 3.1 A pending pharmacist cannot be told apart from a wrong password

Section 3.1.6 asks for a generic message so the response does not reveal whether an
account exists. Section 3.1.7 then returns **401 with the same body** for wrong
credentials *and* for an inactive account. A pharmacy awaiting approval is inactive
(§6.1.5: `isActive: false`).

So a pharmacist whose application is still under review types the right password and is
told their credentials are wrong. There is no field in the response to branch on.

This cannot be fixed in the app. It needs the backend to either return a distinct status
or add a machine-readable code to the envelope. **This is the most user-visible problem
in the module.**

### 3.2 Registration cannot be integrated

`CreatePharamactDto` requires roughly ten values the approved form does not collect —
an email address above all, which is mandatory — while the form's licence *number* has
no field in the DTO at all. Building the request means inventing data. The form needs a
product decision first.

### 3.3 No upload endpoint for the licence photo

Section 9.3 says `LicensePhoto` should be a URL or storage key rather than base64, and
to upload through a separate endpoint. **No such endpoint is in the contract's map.**

### 3.4 No password-reset endpoint at all

The contract defines seven endpoints and none of them resets a password. The screen that
exists collects the identifier and confirms the request; there is deliberately no OTP
step, no code validation and no new-password screen, because inventing a recovery
mechanism would mean inventing the business rules behind it. **What the mechanism should
be is an open product question.**

### 3.5 The envelope has no machine-readable code

Only `{ status, message, errors }`. Every screen that needs to tell two failures apart
has to use the status code or the keys in `errors`.

### 3.6 Sign-out and session restore are not wired

`POST /api/auth/logout` is implemented in the data source and never called; nothing
reads the stored session at launch, so a returning pharmacist signs in again.

Both need a home screen, which does not exist — there is a placeholder success screen.
Deliberately not built here: it is outside this task, and a logout button with nowhere
to live would be worse than none. **These are the first two things to wire when the home
screen lands.**

---

## 4. What was run

| Check | Result |
|---|---|
| `flutter analyze` | No issues found |
| `flutter test` | **685 passing**, 0 failing |
| New tests this audit | 17 (4 repository, 13 mapper) |
| Build | iOS simulator debug, succeeded |
| Device | Signed in on an iPhone 17, success screen and show/hide password confirmed |

## 5. Completion status

**Login is complete against the contract** and will work the moment the endpoint exists.
Its one remaining problem (3.1) is the backend's.

**Registration and Forgot Password are not complete and cannot be**, for the reasons in
3.2 to 3.4. Both run on isolated demo sources that the configuration switch replaces
without a code change.

Marking this module done would be wrong while 3.1 to 3.4 stand. They are not Flutter
work.
