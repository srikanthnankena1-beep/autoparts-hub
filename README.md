# AutoParts Hub

**Automotive spare parts e-commerce and inventory management — developed in Appian Community Edition.**

> **Important:** this application was built entirely in **Appian Community Edition** (Appian 26.9), not in React / Supabase / Vercel. The original specification was written for React + Tailwind + Supabase + Vercel; the user chose to build it in Appian instead. Appian Community Edition cannot export an application as a package (Export App / Import Package / Compare and Deploy are disabled), so this repository holds the design, the SAIL and expression-rule code, process-model descriptions and diagrams, screenshots, product images and the pin-to-pin PDF documentation — not an importable export file. The live application runs only in Appian Community Edition.

- **Live site:** https://us.appian.community/suite/sites/autoparts-hub
- **Appian Designer:** https://us.appian.community/suite/design/app/b4dpQn5CQJSZbjwEhfNPJg
- **App name:** `AutoParts_Hub` (prefix `APH`)
- **Built by:** Srikanth Nankena (Sr. Appian Developer, IBM) — 27–28 November 2026

## What it is

A web shop for car spare parts, with a stockroom behind it. Customers browse parts by car brand, search, view product details, use a cart and place orders. Managers see the dashboard, add/edit products, change prices and stock, watch low-stock alerts and handle orders.

- **10 manufacturers** (Toyota, Honda, Ford, BMW, Mercedes-Benz, Audi, Hyundai, Nissan, Chevrolet, Volkswagen) × **10 parts each = 100 products**
- **10 categories:** Brake Pads, Oil Filters, Air Filters, Spark Plugs, Alternators, Radiators, Shock Absorbers, Car Batteries, Fuel Pumps, Timing Belts
- **2 roles:** Customer and Manager (`APH_Customers`, `APH_Managers` groups)
- **Payment:** demonstration / Cash on Delivery only — no real card data is collected

## Stock rules (the heart of the shop)

| Stock | Status | Meaning |
|---|---|---|
| 0 | Out of Stock | Cannot be bought. Add to Cart must be disabled. Critical. |
| 1–2 | Low Stock | Warning. Manager must be told to restock. |
| 3+ | In Stock | Normal. No warning. |

Live counts on the dashboard: **10 manufacturers, 100 products, 19 low stock, 10 out of stock.**

## What's in this repo

| Path | What it is |
|---|---|
| `code/APH_Dashboard.sail` | The dashboard interface (SAIL) — four live count cards. |
| `code/expression-rules/` | The three expression rules: `APH_getStockStatus`, `APH_isLowStock`, `APH_calculateLineTotal`. |
| `code/process-models/APH_CheckLowStock.md` | The low-stock process model, node by node, with its flowchart. |
| `docs/data-model.md` | All 9 record types, field by field, with relationships. |
| `docs/seed-data.md` | The 10 manufacturers and 100 products (SKUs, prices, stock). |

## Data model (9 record types)

`APH_Manufacturer`, `APH_Product`, `APH_VehicleCompatibility`, `APH_User`, `APH_CartItem`, `APH_Order`, `APH_OrderItem`, `APH_Notification`, `APH_InventoryHistory` — all synced, database-backed record types. Full field lists and relationships are in `docs/data-model.md` and PDF Chapter 3.

## Status (28 Nov 2026, honest)

**Verified live:** 9 tables, 10 manufacturers, 100 products, dashboard counts (10 / 100 / 19 / 10), 3 expression rules passing their tests, the Site with Dashboard / Manufacturers / Products pages.

**Proven at runtime (28 Nov 2026, 1:13 PM):** the `APH_CheckLowStock` process model. It was restructured to the pattern Appian's own generated models use — a `notification` process variable (APH_Notification) filled field by field by a Script Task ("Build Notification"), with Write Records writing just the variable, no record constructor. A fresh debug run (product 3, Toyota Corolla Air Filter, stock 2) ran end to end with zero errors and created notification id 3 (severity "Low", unread, unresolved). No inline `recordType!` constructor form works in this Appian version — every form was tried and fails at runtime. One input constraint: `productId` must be a real product row (id 0 fails on a database foreign-key check). The normal-stock branch is proven too (28 Nov 2026, 5:26 PM): with stock 12, the process computed "In Stock", took the End Node branch, and wrote no notification — count stayed at 1.

**Not yet built:** order-placement process model, cart/checkout interfaces, manager alerts/reports pages, vehicle-compatibility rows, SKU-uniqueness check.

## Theme

Dark navy `#0F172A`, steel gray `#64748B`, automotive orange `#F97316`, light gray `#F8FAFC`, success green `#22C55E`, warning amber `#F59E0B`, danger red `#EF4444`.

## Note on the data

All product prices, lifespans, warranties and compatible models are **demonstration data** for this learning project — not verified manufacturer specifications.
