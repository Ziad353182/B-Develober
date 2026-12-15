# Memory Bank

This folder is the shared memory of the pharmacy platform project. It exists so every team member, and any AI assistant working with them, starts from the same facts instead of guessing.

## Read order

1. `INSTRUCTIONS.md` - how we work, stack, architecture, hard rules.
2. `PROJECT.md` - what the product is, apps, modules, business rules.
3. `PROGRESS.md` - what is done, in progress, blocked, with dates and evidence.
4. `DECISIONS.md` - every settled decision, who decided, when, and what it replaced.
5. `TEAM.md` - who owns what, who finished what.
6. `FEATURES.md` - feature map, owner, status, entry points, open items.
7. `OPEN_QUESTIONS.md` - questions waiting on senior, backend, designer, or product.
8. `GLOSSARY.md` - one name per concept, Arabic and English, canonical code names.
9. `ENVIRONMENTS.md` - backend, config, secrets handling, test accounts.
10. `KNOWN_ISSUES.md` - latent problems, tech debt, do-not-touch list.

## Precedence when files disagree

DECISIONS over PROJECT over INSTRUCTIONS over FEATURES over PROGRESS over OPEN_QUESTIONS. Code is the truth about what exists today. A contradiction is logged in OPEN_QUESTIONS and fixed, never silently resolved by guessing.

## Staleness and update triggers

- Every file carries its last updated date. If a file is older than the work you are touching, verify against code before trusting it.
- PROGRESS and FEATURES update in the same pull request that changes the facts.
- DECISIONS is appended the day a decision is made, with status, context, alternatives, consequences, and revisit condition.
- OPEN_QUESTIONS entries carry date opened, owner, blocking or not, and needed-by date when known.
- Done items older than two months move to an archive section so active files stay short.

## AI task boundaries and context budget

- Load only what the task needs. UI task: INSTRUCTIONS, FEATURES, GLOSSARY, KNOWN_ISSUES. Logic task: DOMAIN_RULES, DECISIONS, TESTING. Integration task: API_CONTRACTS, ENVIRONMENTS, SECURITY, COMPLIANCE.
- If a fact is not in this bank or the code, say unknown and add it to OPEN_QUESTIONS. Never infer.
- Forbidden without a recorded accepted decision: schema or contract changes, new dependencies, touching auth or prescription flows, editing another owner's shared files.
- Report format: files touched, assumptions made, evidence, items needing verification, next owner.
- Every file header carries last verified date, verified by, and verified against commit, PR, or named person. A pull request that changes behavior updates the relevant file, checked in review.

## Onboarding check

After reading, a new member or AI session must answer: what are the two apps, who owns design system, who owns Sections 4 and 7, what is blocked on backend, what are the price and contact rules, where do secrets live, and what must never be touched without agreement. If any answer is missing, this bank has a gap, fix it.

## Rules for keeping this alive

- Facts only. Every claim needs a source: a commit, a PR, a test count, a dated decision, or a named person who said it.
- Unknown is written as unknown. Never fill a gap with a guess.
- When a decision changes, update `DECISIONS.md` and mark what it replaced. Do not delete history.
- When work finishes, update `PROGRESS.md` and `FEATURES.md` in the same pull request.
- No secrets, tokens, keys, or personal data in this folder, ever.
- If this folder and the code disagree, the code is the truth and this folder gets fixed in the same change.

## For AI assistants

Read `INSTRUCTIONS.md` first, then the files above that touch your task. Do not invent requirements, endpoints, routes, or decisions. If something you need is marked unknown or open, stop and ask instead of assuming. Respect feature ownership in `TEAM.md`: shared and design-system files belong to their owner, touch them only with agreement and list the touch in your pull request.
