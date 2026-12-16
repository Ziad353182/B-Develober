# API contract v1.0 — what it settles, and what it does not

Source: *Pharmacy Warehouse Platform — Login and Registration API Contracts*,
version 1.0, dated 14 December 2026. Received 16 December 2026.

This file records how the pharmacist app reads that document. It is not a
summary of it; it lists only the points that changed the code or that block
work.

## 1. Endpoint map, and what the app uses

The contract defines seven endpoints (section 1.2). The pharmacist app needs
four of them:

| Endpoint | Used by | Status in app |
| --- | --- | --- |
| `POST /api/auth/login` | sign-in screen | implemented, untested against a server |
| `POST /api/auth/refresh` | `SessionTokenProvider` | implemented, untested against a server |
| `POST /api/auth/logout` | not wired yet — no sign-out control exists | implemented, uncalled |
| `POST /api/pharmacies/register` | registration form | **blocked**, see section 4 |

`/api/patients/register`, `/api/warehouses/register` and
`/api/admins/register` belong to other apps.

## 2. None of these endpoints exists yet

Section 10 is the contract's own to-do list. Point 1: the backend project
contains only `WeatherForecastController`, so no route above is live. Point 4:
there is no JWT service and no authentication configured in `Program.cs`.

`API_BASE_URL` is also still empty in every environment.

So `registerAuthModule` picks its data source from the configuration: with a
base URL it wires `RemoteAuthDataSource`, without one it wires
`DemoAuthRemoteDataSource`. Today that is always the demo. The real data
source is covered by tests that fake the transport and has never completed a
round trip.

## 3. What the contract settled, and what changed because of it

- **Sign-in takes an email *or* a phone number.** `LoginRequestDto` has one
  `EmailOrPhone` field (section 2.1), and the backend looks the account up by
  email first, then by phone (section 3.1.6). The screen used to be
  phone-only, with a digits-only formatter that made an address impossible to
  type. Both are gone. **This conflicts with the approved Figma design,**
  which labels the field "رقم الهاتف" — a product decision is needed, and the
  contract was followed in the meantime.
- **The password rule is eight characters.** Section 11:
  `LoginRequestDto.Password`, `MinimumLength = 8`. This was an open question
  and is now closed. `Validators.minPasswordLength` already held 8, so only
  the sign-in field changed — it validated presence only.
- **Sign-in returns a session, not an approval status.** The app's old
  `LoginOutcome` modelled sign-in as returning `active` / `pendingApproval` /
  `notApproved`. The contract has no such thing; it returns tokens and a user
  (section 3.1.4). `AuthSession` replaces it.
- **`AccountType` is 1 patient, 2 pharmacy, 3 warehouse, 4 admin** (section
  2.3). An unrecognised value parses to `null` rather than to a default,
  because defaulting would admit the wrong role into the pharmacist app.
- **The refresh token rotates on every use** (section 3.2.3), so a refresh
  replaces the stored session whole.

## 4. Open problems

### 4.1 A pharmacy awaiting approval cannot be told so at sign-in

Registration sets `approvalStatus: Pending` and `isActive: false` (section
6.1.5), and only an admin flips it. But section 3.1.7 gives **401 for wrong
credentials *and* for an inactive account**, and section 3.1.6 step 4 asks
for a deliberately generic message so as not to reveal whether an account
exists.

A pharmacist who registers and then tries to sign in before approval is
therefore told their credentials are wrong. They will retype their password,
then phone support.

The app cannot fix this: the information is not in the response. It needs a
backend decision — a distinct status code or error code for "account exists,
not yet active" is the obvious one.

Consequence in code: `_goToAccount` no longer branches. The "under review"
and "not approved" screens are reachable from registration only.

### 4.2 The registration contract asks for fields the design does not collect

`CreatePharamactDto` (section 6.1.1) requires, through `UserRequestDto`:
`userName`, `email`, `phoneNumber`, `firstName`, `lastName`, `password`,
`confirmPassword`; and at the top level `name`, `ownerPhone`,
`purchasingManagerPhone`, `whatsappNumber`, `governorate`,
`districtOrMarkaz`, `street`, `latitude`, `longitude`, `licensePhoto`.

The approved registration screen collects: pharmacy name, pharmacist name,
one phone, licence number, password, terms, an optional licence document and
an optional location.

Missing from the design: email (**required**), first and last name as
separate fields, password confirmation, purchasing manager phone, WhatsApp
number, governorate, district, street, username. And the design's **licence
number has no field in the contract at all** — the contract has
`licensePhoto`, a URL.

This is a product decision about the form, not an implementation detail.
Registration was left on its demo data source until it is made.

### 4.3 There is no upload endpoint

`licensePhoto` must be a URL or a storage key, not base64 (sections 5.1.7 and
9.3), and the contract says the image should be uploaded through a separate
endpoint. No such endpoint is in the map. The app cannot produce a URL.

### 4.4 There is no password-reset endpoint

The map lists seven endpoints and none resets a password. The recovery screen
is built and its port exists, but `RemoteAuthDataSource.requestPasswordReset`
throws `UnsupportedError` rather than pretend. Only the demo answers it.

### 4.5 The error envelope has no machine-readable code

The contract's envelope is `{ status, message, errors }` (section 2.5).
`ApiErrorResponse` also declares `error_code`, which nothing in the contract
sends, so `FailureDetails.errorCode` will always be null and no screen can
branch on it. Branching has to use the status code or the field keys.

### 4.6 Logout identifies the user by a body field

`LogoutDto` carries `userId` (section 3.3.1). The contract's own note says
taking it from the JWT would be better. Implemented as specified; nothing
calls it yet, because the app has no sign-out control.

## 5. Field keys for validation errors

ASP.NET returns model-state errors keyed by the camelCased property name, so
a 400 from login keys on `emailOrPhone` and `password`. `LoginFields` holds
those two strings. This is inferred from the framework, not stated in the
contract, and is worth confirming on the first real response.
