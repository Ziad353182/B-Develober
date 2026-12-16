# Known Issues

Last updated: 2026-12-15.

Latent problems, tech debt, and do-not-touch knowledge. Newest first, with owner and unblock condition.

- CI tests pharmacist_app only, even for patient_app changes. Seen on PR #6 check naming. Owner: team. Unblock: senior confirms CI matrix.
- Patient notification taps land on root route, provisional until patient screens exist. Owner: Mustafa. Unblock: patient order and chat screens plus backend contract.
- Warehouse screens reachable by deep link only, no UI entry. Owner: product decision. Unblock: entry point ruling.
- Add-to-cart disabled until cart owner exists. Owner: product decision.
- Promo carousel slides are placeholders behind the real data seam. Owner: Mustafa. Unblock: promo data source.
- Product cards text-only, imageUrl not rendered. Unblock: product images decision.
- Shared header and icon button touches from Mustafa waves need Menna review: AppScaffold centering, circular back tile 38dp, badge guard. Owner: Menna review.
- Do not touch: notification PR branches while under senior review, Menna design-system files without agreement, develop and main without senior review.
