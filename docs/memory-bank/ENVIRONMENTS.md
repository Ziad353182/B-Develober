# Environments

Last updated: 2026-12-15.

- Backend API: not delivered. API base URL stays empty. Features run on mock repositories behind domain ports.
- No staging or production mobile environment is confirmed yet. When backend delivers, record here: environment names, base URL source, how config is injected, which environment is safe for testing.
- Secrets never live in this repo or this folder. Tokens only in session environment or gitignored local files. API keys for maps are held by backend, never in the app.
- Test accounts: none recorded. When created, record account purpose and where credentials are stored, never the credentials themselves.
- Feature flags: none confirmed. When added, record name, default, owner, and removal condition here.
