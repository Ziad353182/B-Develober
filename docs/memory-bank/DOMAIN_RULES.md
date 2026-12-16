# Domain Rules

Last updated: 2026-12-15.

Numbered, testable business rules. Reference the ID in code comments and tests. Source: requirements document and senior answers, dates in DECISIONS.md.

- DR-01 Total price required and shown only when prescription available in full. Partial and unavailable carry no total price.
- DR-02 Contact details reveal only after the patient chooses a pharmacy.
- DR-03 Only pharmacy owner confirms final order. Employees search, view, cart, edit.
- DR-04 Order progression is one step forward only, no skip, no reverse, terminal state refuses advance.
- DR-05 Credit request allowed only when credit status is not activated or rejected.
- DR-06 Discount percent clamped 0 to 100, result rounded to two decimals. Non-finite input never produces a price or badge crash.
- DR-07 Low stock flags below 10 packs. Exactly 10 is not low.
- DR-08 Countdown expiry at the deadline instant counts as expired.
- DR-09 Distribution preference: highest discount, lowest price, nearest warehouse.
- DR-10 Returns on completed orders only. Rating by pharmacist after receipt only.
- DR-11 No prescription OCR, no e-payment.
- DR-12 Warehouse search failure keeps the loaded catalogue visible with a banner and retry.
