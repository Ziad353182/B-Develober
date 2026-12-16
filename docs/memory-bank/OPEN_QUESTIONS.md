# Open Questions

Last updated: 2026-12-16.

Questions waiting on a named owner. When answered, move the answer to DECISIONS.md with date and delete the question here.

## Senior and product

- Warehouse entry point: fifth bottom-nav destination, account entry, or home entry? And which warehouse id source?
- Cart owner: who builds cart, and when does add-to-cart enable?
- Backend image URLs for promo banners and product images? The mock uses bundled TEST artwork behind `imageUrl` until then.
- Should prescription placeholders stay `example.invalid` or get bundled TEST artwork?
- Price upper bound for patient request offers?
- Chat badge: what counts as unread?
- Ahmed scope and feature ownership confirmation.

## Backend

- Notification contract: fields, stable id, types and routes, unread count, read-state ownership, mark as read, pagination, errors, auth, rate limits, deletion, session revocation. Swagger or Postman?
- Coordinates contract: pharmacy and warehouse lat/lng storage, patient location, nearest calculation, response shape, missing-coordinate behavior.
- Search: English aliases per product with Arabic display, caching expectations, Arabic-only data confirmation.
- Logout: clear local notification cache or partition by account, final ruling.

## Designer

- Success and failure illustration source files for remaining flows.
- Exact design token values where code and Figma differ.
- Countdown duration and expiry behavior confirmation.
