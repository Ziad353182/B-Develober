# Features

Last updated: 2026-12-15.

Complete feature and module inventory for both apps. Status words: PLANNED, READY, IN_PROGRESS, BLOCKED, IN_REVIEW, VERIFIED, DONE, CANCELLED. DONE means behavior, tests, and acceptance verified. Update this file in the same pull request that changes a status. Owner unknown is written as unknown, never guessed.

## Pharmacist app, 23 modules planned

| # | Module or feature | Owner | Status | Evidence | Open items |
|---|---|---|---|---|---|
| 1 | Design system and shared core | Menna | DONE | Landed 2026-12-14 | Patient parity, missing components |
| 2 | Bottom navigation shell | Mustafa on Menna base | VERIFIED | Device verified, shell fix e36adce | Badge counts from backend |
| 3 | Section 4 Patient Request | Mustafa | VERIFIED | Readiness suite 456, 2026-12-15 | Chat badge read-state, price upper bound, backend |
| 4 | Section 7 Warehouse | Mustafa | VERIFIED | Suite 501, device verified, 2026-12-15 | Entry point, promo data, images, cart owner |
| 5 | Notifications inbox | Mustafa | IN_REVIEW | Draft PR #5, CI green | Senior review, backend contract |
| 6 | Offline toast | Mustafa | VERIFIED | Device drop and recovery proof | None |
| 7 | Loading skeletons | Mustafa founding, Menna shared | IN_PROGRESS | Skeletonizer agreement | Migration wave |
| 8 | Auth and onboarding | Unknown | PLANNED | Splash only today | Backend contract, owner ruling |
| 9 | Home | Unknown | PLANNED | Placeholder today | Scope and owner ruling |
| 10 | Search products | Unknown | PLANNED | Backend search question prepared | Aliases, caching, contract |
| 11 | Cart | Unknown | BLOCKED | Add-to-cart disabled | Cart owner decision |
| 12 | Ordering and checkout | Unknown | PLANNED | None | Backend, cart |
| 13 | Orders list and tracking | Unknown | PLANNED | Order states in PROJECT | Backend contract |
| 14 | Invoices and objections | Unknown | PLANNED | 48h reply rule in requirements | Backend contract |
| 15 | Returns and complaints | Unknown | PLANNED | Completed orders only rule | Backend contract |
| 16 | Account and profile | Unknown | PLANNED | Placeholder tab today | Scope ruling |
| 17 | Maps and location | Mustafa research | IN_PROGRESS | Free maps test app proven | Senior approval, coordinates contract |
| 18-23 | Remaining modules | Unknown | PLANNED | Names not yet confirmed from requirements | Senior confirms module list, then rows expand |

## Patient app, 11 modules planned

| # | Module or feature | Owner | Status | Evidence | Open items |
|---|---|---|---|---|---|
| 1 | Notifications inbox | Mustafa | IN_REVIEW | Draft PR #6, CI green | Senior review, per-type routes |
| 2 | Splash | Team base | DONE | In repo | Onward navigation |
| 3 | Auth and onboarding | Unknown | PLANNED | None | Backend contract |
| 4 | Prescription request creation | Unknown | PLANNED | Requirements only | Screens, backend |
| 5 | Pharmacy replies and choice | Unknown | PLANNED | Business rules recorded | Screens, backend |
| 6 | Chat with pharmacy | Unknown | PLANNED | Approved 2026-12-13 | Screens, backend |
| 7 | Order tracking | Unknown | PLANNED | None | Backend contract |
| 8 | Maps and nearby pharmacies | Unknown | PLANNED | Coordinates question prepared | Backend contract |
| 9 | Account and profile | Unknown | PLANNED | None | Scope ruling |
| 10-11 | Remaining modules | Unknown | PLANNED | Names not yet confirmed | Senior confirms module list |

## How to maintain

- One row per module, never delete a row, status moves forward with evidence.
- Evidence is a PR, commit, test count, or dated device walk. A claim without evidence is reported, not verified.
- When the senior confirms the full module names, replace the remaining-modules rows with named rows in the same change.
