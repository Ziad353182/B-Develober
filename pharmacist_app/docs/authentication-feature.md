# Authentication — what is decided, and what is not

> **Superseded in part by the API contract.** Version 1.0 of the backend
> contract arrived on 16 December 2026 and closes several questions this file
> listed as open — the password rule, the shape of sign-in, and what sign-in
> returns. It also opens new ones. Read
> [`api-contract-gaps.md`](api-contract-gaps.md) first; where the two
> disagree, the contract wins.

This file is the companion to `lib/features/auth`. It exists because the login
screen was built against a design file and a task description, not against an
API contract or a written set of business rules. Everything below separates
**what the design or the requirements actually say** from **what nobody has
decided yet**.

Nothing in `lib/features/auth` invents a backend contract. Where a contract was
needed to make the screen testable, the code uses the app's own names and says
so in its doc comment.

---

## 1. What is implemented, and where it came from

| Thing | Where it came from |
|---|---|
| Screen layout, spacing, type scale | Measured from the design export of the `login` frame (Section 3 of the Dawaa file) |
| Arabic copy | Taken verbatim from the same frame |
| Phone + password as the only two fields | The same frame |
| "نسيت كلمة المرور؟" link | The same frame — the link exists; **what it does is not designed** |
| Routing a pending or rejected account to the registration result screens | An implementation decision (see §3.1) |
| The demo scenario table | Invented, deliberately and visibly (see §4) |

## 2. Open decisions — these block a production release

### 2.1 Password rules at sign-in

**Status: undecided. Do not treat the current behaviour as approved.**

The login password field validates only that it is **not empty**.

It deliberately does **not** apply the registration form's length rule. An
account created before a rule was introduced would otherwise be blocked from
even attempting to sign in, which turns a server-side question into a
client-side lockout.

What needs deciding:

- Is there a minimum length, a character-class rule, or neither?
- If a rule exists, does it apply at registration only, or at sign-in too?
- Who owns the rule — Backend validates it, Flutter only mirrors it?

Until this is answered, the client must not reject a password the server has
never seen.

### 2.2 Account states

**Status: three states are supported. Others are not, on purpose.**

`PharmacistAccountStatus` has exactly three values:

- `active`
- `pendingApproval`
- `notApproved`

These are the three the registration flow already has screens for, so they are
the three the requirements support.

`disabled`, `suspended`, `locked` and `deleted` are **not** modelled. They were
left out because no requirement describes them: adding them would mean
inventing both the state and the screen that explains it to the pharmacist.

Wrong credentials are **not** an account state. They are an
`UnauthorizedFailure`, so a mistyped password can never be shown to the user as
"your account is not approved".

What needs deciding: does the platform have any account state beyond these
three, and what is the pharmacist told when they hit it?

### 2.3 Forgot password

**Status: the link exists in the design. The flow does not.**

Tapping it shows a placeholder message. There is no screen, no API, and no
written description of what recovery looks like (SMS code? email? call the
administration?).

### 2.4 What happens after a successful sign-in

**Status: temporary.**

There is no home screen yet, so `LoginSuccessPage` stands in for one. It is not
in the design file.

It is also the one screen in the flow whose artwork does not match the rest:
the result screens use the designer's illustrations, and this one has only an
animated glyph. Either the designer supplies a success illustration in the same
set, or this screen is deleted when the home screen lands. **Delete it rather
than grow it.**

### 2.5 Session and tokens

**Status: no contract.**

`AuthRepository.signIn` returns a `LoginOutcome` and nothing else. It carries no
token, no refresh token and no expiry, because none of those have been defined.

When the real contract arrives, the signature changes. That is the intended
cost: a fabricated token shape would have been harder to remove than an absent
one.

## 3. Implementation decisions worth knowing

### 3.1 Pending and rejected reuse the registration result screens

A pharmacist whose account is awaiting approval sees the same screen whether
they arrive by finishing registration or by trying to sign in. It is the same
account condition seen through a different door, and a second pair of screens
would be two things to keep in step.

Trade-off: those screens' copy is written from the registration flow's point of
view. If that reads wrong when reached from login, the copy needs a second
variant — the routing does not.

### 3.2 The password reveal toggle is always available

The design does not draw a reveal toggle. It is on anyway, on both forms.

Reason: a password typed on a phone keyboard with no way to check it is a
support ticket. The toggle is `canRequestFocus: false`, so using it does not
close the keyboard, and the field sets `autocorrect: false` and
`enableSuggestions: false` so the password never reaches the keyboard's
dictionary.

If the designer wants it removed, `showRevealToggle: false` does it per field.

## 4. The demo data source

`DemoAuthRemoteDataSource` is the only fabricated thing in the feature, and it
is fabricated **on purpose and in one place**.

It exists so every state can be reached on a device with no backend. It is
registered in `auth_module.dart` and implements `AuthRemoteDataSource`; swapping
it for a real implementation is a one-line change there and touches nothing in
the presentation layer.

The scenario is chosen by the **last four digits of the phone number**, the same
way the registration demo keys off the licence number:

| Phone ends with | What happens |
|---|---|
| `0000` | Validation failure on the phone field |
| `7777` | Network failure (retryable) |
| `9999` | Server failure, 503 (retryable) |
| `1111` | Account not approved, with an administration note |
| `2222` | Account pending approval |
| anything else | Signs in, if the password is `dawaa1234` |

The password is checked **before** the status branches, so a wrong password
never surfaces as an account status.

Arabic-Indic digits are normalised first, so `٠١٠١٢٣٤١١١١` reaches the same
scenario as `01012341111`.

**This table is not an API contract.** No endpoint, request body or response
shape here corresponds to anything the Backend has published.
