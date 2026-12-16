# Project

Last updated: 2026-12-15.

Pharmacy platform connecting pharmacies, drug warehouses, and patients.

## Apps

- Pharmacist app: 23 modules planned. Pharmacies search warehouses, compare prices and discounts, order, manage credit, receive patient prescription requests, chat with patients.
- Patient app: 11 modules planned. Patients send prescription and shortage photos to nearby pharmacies, choose a reply, chat, track status.
- Backend: middleman for search, prices, discounts, distribution, orders, invoices, permissions, geofencing. Contract not yet delivered to mobile.

## Core business rules

- Distribution preference: highest discount, lowest price, nearest warehouse.
- Order states: New, Confirmed, Injected, Preparing, Shipped, Completed, Cancelled, partial or full return approved.
- Patient request replies: Available in Full, Partially Available, Unavailable. Total price only for Available in Full.
- Contact details revealed only after the patient chooses a pharmacy.
- Only the pharmacy owner confirms the final order. Employees search, view, cart, edit.
- Wholesale prices never shown to patients.
- Credit terms 15, 30, 45, 60 days. Warehouse decides terms outside the platform.
- No prescription OCR. No e-payment. Rating by pharmacist after receipt only.
- Pharmacy self-registers with license and manual map location, admin approval before prices, search, or orders.
- Warehouses are admin-entered and activated, credentials issued.

## Current technical state

- Mock repositories behind domain ports, empty API base URL until backend delivers.
- Notifications are in-app pull, no push.
- Maps plan: keyless primary, backend-held fallback key.
