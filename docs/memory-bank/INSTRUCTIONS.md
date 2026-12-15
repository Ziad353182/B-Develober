# Instructions

Last updated: 2026-12-15.

How we build the pharmacy platform. Any team member or AI assistant reads this before touching code.

Technical references that stay beside the code, read them for depth: `pharmacist_app/docs/core-foundation.md` explains every core piece and why, `pharmacist_app/docs/feature-template.md` is the copyable skeleton for a new feature. This memory bank is the layer above them: progress, decisions, ownership, state. Neither replaces the other.

## Stack

- Flutter and Dart, latest stable only. Check pub.dev at addition time, never add a package from memory, never add an old or deprecated package.
- State management: Cubit, state in its own file separate from its cubit, cubits under `presentation/cubits/<part>/`.
- Navigation: GoRouter, declarative routes, StatefulShellRoute with indexedStack for tab shells.
- Dependency injection: GetIt, centralized registration, feature modules.
- Icons: project assets only, through AppIcons names. No Material Icons.
- Loading skeletons: skeletonizer package, agreed with the senior, through one shared wrapper using design tokens.
- Localization: Arabic primary RTL, English supported. No hard-coded user strings.
- Backend: not delivered yet. API base URL stays empty until backend delivers. Features run on mock repositories behind domain ports, swapped by dependency injection when the API lands. Never invent endpoints or contracts.

## Architecture

Clean Architecture, feature-first. Each feature: `data`, `domain`, `presentation`.

- Domain is pure: no Flutter imports, no data imports. Business rules live in domain rule classes, proven by exact-value tests.
- Presentation never calls repositories. Pages resolve cubits, cubits depend on domain repository ports.
- Data implements domain ports. Mock and real implementations share the same port.
- Shared and design-system code lives in core, owned by Menna. Feature code builds on it, never forks a parallel shared library.
- A component used in two or more places becomes reusable. General components belong to the design system, feature-local reuse stays in the feature until a second real use.

## Hard rules

- No silent errors. Every failure reaches the user or the log with context. No empty catch, no swallowed future.
- Every state handled: loading, empty, error, retry, offline. Loading shows skeleton, empty and error never show skeleton.
- Red test first for fixes. Focused tests during work, one full suite at the end, exact counts, no decrease.
- Analyze and format clean before any pull request.
- Small plain commits, short messages. Pull requests small, one feature batch, description in plain words.
- No push or merge to develop or main without senior review. Draft pull requests first.
- No secrets in code, commits, logs, or chat. Tokens only in session environment or gitignored files.
- Responsive: 320, 360, 375, 430, tablet widths, text scale 1.0 and 1.3, RTL first. No overflow anywhere.
- Device testing on a physical phone for UI work, not only widget tests.
- Numbers are measured, never estimated from memory. If not measured, say not measured.

## Workflow

1. Read this file and the memory bank files that touch the task.
2. Verify current state from code and git, not from memory or chat.
3. Plan the smallest coherent change. Batch related work, one deliverable per phase.
4. Implement with tests, verify gates, walk on device for UI.
5. Update PROGRESS, FEATURES, and DECISIONS in the same change when facts changed.
6. Report honestly: what was done, measured numbers, what is blocked and what unblocks it.

## Anti-patterns

- Inventing backend contracts, routes, or product decisions.
- Touching another owner's shared files without agreement.
- Giant widgets or cubits, logic in build methods, setState for feature state.
- Hard-coded colors, sizes, or strings outside design tokens.
- Copying team code to personal repositories.
- Claiming done without verification.
