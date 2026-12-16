# Security

Last updated: 2026-12-15.

- No credentials, tokens, keys, real patient records, or production data in this repo or this folder, ever.
- Secrets live only in session environment or gitignored local files. Map fallback keys are held by backend.
- Wholesale prices never reach patient surfaces. Contact details reveal only after patient choice. These are security rules, not only product rules.
- Note and chat content is never logged. Logs carry context and ids, not user text.
- Auth model, roles, and session rules: UNKNOWN until backend contract. Record here when settled, with decider and date.
- Any change touching auth, permissions, or sensitive data needs senior review before merge.
