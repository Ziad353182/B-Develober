# Testing

Last updated: 2026-12-15.

- Red test first for fixes. Business rules proven by exact-value tests.
- Focused tests during work, one full suite at the end chunked by test directory, exact counts reported, no decrease.
- Analyze and format clean before any pull request. CI green before merge.
- UI work walked on a physical device, screenshots for visual claims.
- Status vocabulary: PLANNED, READY, IN_PROGRESS, BLOCKED, IN_REVIEW, VERIFIED, DONE, CANCELLED. DONE means behavior, tests, and acceptance verified, not only UI existing.
- A narrow test run never proves a whole feature. State exactly what ran.
