# Source of Truth

Last updated: 2026-12-15.

Which file owns which fact, and what wins in a conflict.

| Fact | Owner file |
|---|---|
| How we build, stack, hard rules | INSTRUCTIONS.md |
| Product scope and business rules | PROJECT.md |
| Settled decisions and history | DECISIONS.md |
| Current state | PROGRESS.md |
| Feature status and acceptance | FEATURES.md |
| Ownership and authority | TEAM.md |
| Unresolved questions | OPEN_QUESTIONS.md |
| Terms and code names | GLOSSARY.md |
| Backend contracts | API_CONTRACTS.md |
| Security boundaries | SECURITY.md |
| Verification standard | TESTING.md |
| Work transitions | HANDOFFS.md |
| Latent problems | KNOWN_ISSUES.md |
| Environments and config | ENVIRONMENTS.md |

Precedence: DECISIONS over PROJECT over INSTRUCTIONS over FEATURES over PROGRESS over OPEN_QUESTIONS. Code is truth about what exists today. A report, chat message, or AI summary is never proof. Every important claim carries evidence: file, test, commit, PR, or named person, plus date verified. Conflict is reported to the responsible owner and logged in OPEN_QUESTIONS, never resolved by guessing.
