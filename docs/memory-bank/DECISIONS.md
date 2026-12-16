# Decisions

Last updated: 2026-12-15.

Settled decisions, newest first. Format: date, decision, decided by, replaces.

- 2026-12-15: Loading skeletons use the skeletonizer package through one shared wrapper. Decided with senior agreement, confirmed by Mustafa. Replaces custom AppListShimmer as the target standard.
- 2026-12-15: Header back ring is 38dp, owner visual choice on device, reference measured 44dp. Caret glyph 8x15dp, tap target 48.
- 2026-12-15: Pull request preparation is a master review first: clean code, security, performance, stability, clean architecture, state management, behavior, logic, business rules, every state, silent errors. Backend items excluded and recorded.
- 2026-12-14: State separated from cubit in separate files, cubits under presentation/cubits folders. Mustafa standard for his sections.
- 2026-12-14: Delivery in logical batches to the senior: notifications first, then warehouse, then patient request. Each batch stands alone with green gates.
- 2026-12-13: In-app patient-pharmacy chat exists and is approved. Replaces earlier no-chat assumption.
- 2026-12-13: Free maps: keyless primary, single backend-held Geoapify fallback with counters and safety stops. Multi-account key rotation rejected as terms violation. TomTom layer rejected on measured Arabic quality.
- 2026-12-12: Backend stores notifications and can change their state. API shape not yet delivered.
- 2026-12-11: Push notifications cancelled, final. In-app pull notifications with inbox and badge. Logout does not delete local notifications initially, account scoping accepted in principle, final contract pending backend.
- Business rules from requirements: total price only when prescription available in full, contact revealed only after pharmacy chosen, only pharmacy owner confirms final order, wholesale prices never shown to patients, credit terms 15, 30, 45, 60 days, cash discount tiers, returns on completed orders only, no prescription OCR, no e-payment.
