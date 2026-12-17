# Known Issues

Last updated: 2026-12-16.

Latent problems, tech debt, and do-not-touch knowledge. Newest first, with owner and unblock condition.

- CI tests pharmacist_app only, even for patient_app changes. Seen on PR #6 check naming. Owner: team. Unblock: senior confirms CI matrix.
- Patient notification taps land on root route, provisional until patient screens exist. Owner: Mustafa. Unblock: patient order and chat screens plus backend contract.
- Warehouse screens reachable by deep link only, no UI entry. Owner: product decision. Unblock: entry point ruling.
- Add-to-cart disabled until cart owner exists. Owner: product decision.
- Promo banners and product image fields are filled with bundled TEST artwork behind `imageUrl` (`asset://` test assets in `assets/test_images/`). Owner: Mustafa. Unblock: backend image URLs replace the seeded values through the same fields.
- Product cards stay text-only as drawn in the design; `WarehouseProduct.imageUrl` is carried by the domain model but not rendered. Unblock: product images decision.
- Prescription images still use `https://example.invalid/...` placeholders, so request list/details show the image-unavailable placeholder. Owner: Mustafa. Unblock: real prescription image source or test artwork ruling.
- Shared header and icon button touches from Mustafa waves need Menna review: AppScaffold centering, circular back tile 38dp, badge guard. Owner: Menna review.
- Do not touch: notification PR branches while under senior review, Menna design-system files without agreement, develop and main without senior review.
