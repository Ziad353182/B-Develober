# Glossary

Last updated: 2026-12-15.

One name per concept, Arabic and English, with the canonical code identifier. Use these names in code, docs, and chat. New terms get added here in the same change that introduces them.

| Term | Arabic | Meaning | Code name |
|---|---|---|---|
| Pharmacy | صيدلية | Buyer, orders from warehouses, replies to patient requests | Pharmacy |
| Warehouse | مخزن | Seller, supplies pharmacies, sets credit terms | Warehouse |
| Patient request | طلب مريض | Prescription or shortage request broadcast to nearby pharmacies | PatientRequest |
| Offer | عرض | Pharmacy reply to a patient request with availability and optional total price | PharmacistOffer |
| Availability | التوفر | Full, partial, or unavailable | Availability |
| Chosen order | الطلب المختار | The offer the patient selected, becomes an order | ChosenOrder |
| Credit | الآجل | Deferred payment terms between warehouse and pharmacy | CreditStatus |
| Promo | عرض ترويجي | Warehouse promotional banner | WarehousePromo |
| Notification inbox | صندوق الإشعارات | In-app pull notifications, no push | Notifications |
| Design system | نظام التصميم | Shared tokens and components owned by Menna | core |

Rules: never invent a synonym for a term above. If a concept has no row, add the row first, then use the name.
