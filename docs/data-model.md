# Data Model — AutoParts Hub

All 9 record types are synced, database-backed record types on the data source "W0040 Data Source (Connected System)", schema W0040, with "Create Table" checked. Appian adds five automatic fields to every record type: `id` (Number Integer, primary key), `createdBy`, `createdOn`, `modifiedBy`, `modifiedOn`.

All relationships are **Many to One** with **"Do not write or delete"** — changing or deleting a child must never change or delete its parent.

## APH_Manufacturer — table APH_MANUFACTURER

One row = one car brand (10 rows).

| Field | Type | Notes |
|---|---|---|
| name | Text | Brand name, e.g. "Mercedes-Benz" |
| description | Long Text (4,000) | Short paragraph |
| country | Text | Country name |
| logo_image | Text | File name only, e.g. `toyota.png` (placeholder) |
| created_date | Date and Time | All 10 added 28 Nov 2026, 12:00 AM |

## APH_Product — table APH_PRODUCT

One row = one part for sale (100 rows).

| Field | Type | Notes |
|---|---|---|
| manufacturer_id | Number (Integer) | Relationship "manufacturer" → APH_Manufacturer.id |
| name | Text | e.g. "Toyota Camry Brake Pads" |
| sku | Text | e.g. `TOY-BRK-001` (brand code + category code + number) |
| category | Text | One of the 10 categories |
| description | Extra Long Text (64,000) | Paragraph |
| price | Number (Decimal) | Money, with cents |
| stock_quantity | Number (Integer) | Units in stock — watched by the low-stock system |
| material | Text | e.g. "Ceramic" |
| estimated_lifespan | Text | e.g. "50000 miles" (unit included, so Text) |
| replacement_interval | Text | e.g. "50000 miles or 4 years" |
| warranty | Text | e.g. "2 years" |
| weight | Number (Decimal) | Kilograms |
| dimensions | Text | e.g. "12 x 8 x 3 cm" |
| technical_specifications | Extra Long Text | Technical paragraph |
| image_file | Text | File name only, one per category |
| installation_info | Extra Long Text | How to install |
| maintenance_recommendations | Long Text (4,000) | How to look after the part |
| is_active | Boolean | True = on sale. All 100 products are true. |
| created_date | Date and Time | |
| updated_date | Date and Time | |

**Row-size lesson:** the first save failed with "Row size too large… 65535" because four paragraph fields were all Long Text (VARCHAR 4000). Fix: description, technical_specifications and installation_info became Extra Long Text (TEXT); maintenance_recommendations stayed Long Text because Appian allows at most **three** Extra Long Text fields per record type.

## APH_VehicleCompatibility — table APH_VEHICLE_COMPATIBILITY

One row = this part fits this vehicle model, from this year to that year. Relationship "product" → APH_Product.id. **Table exists; no rows seeded yet** — compatible models are written in each product's description.

| Field | Type |
|---|---|
| product_id | Number (Integer) |
| vehicle_model | Text |
| start_year | Number (Integer) |
| end_year | Number (Integer) |
| notes | Text |

## APH_User — table APH_USER

One row = one person (customer or manager).

| Field | Type | Notes |
|---|---|---|
| full_name | Text | |
| email | Text | |
| role | Text | Customer or Manager |
| phone | Text | Text, not Number — keeps + and leading 0 |
| address | Long Text (4,000) | |
| created_date | Date and Time | |

## APH_CartItem — table APH_CART_ITEM

One row = one line in one person's cart. Relationships: "user" → APH_User.id, "product" → APH_Product.id.

| Field | Type |
|---|---|
| user_id | Number (Integer) |
| product_id | Number (Integer) |
| quantity | Number (Integer) |
| created_date | Date and Time |

## APH_Order — table APH_ORDER

One row = one order. Relationship "customer" → APH_User.id (renamed from the wizard's auto-name "user").

| Field | Type | Notes |
|---|---|---|
| customer_id | Number (Integer) | |
| total_amount | Number (Decimal) | Total incl. shipping |
| shipping_charges | Number (Decimal) | |
| shipping_address | Long Text (4,000) | |
| payment_method | Text | Demo / Cash on Delivery only |
| payment_status | Text | e.g. Pending, Paid |
| order_status | Text | Pending, Confirmed, Processing, Shipped, Delivered, Cancelled |
| order_date | Date and Time | |

## APH_OrderItem — table APH_ORDER_ITEM

One row = one line inside one order. Relationships: "order" → APH_Order.id, "product" → APH_Product.id.

| Field | Type | Notes |
|---|---|---|
| order_id | Number (Integer) | |
| product_id | Number (Integer) | |
| product_name_snapshot | Text | Name copied at order time — never changes, even if the product is renamed or archived |
| quantity | Number (Integer) | |
| unit_price | Number (Decimal) | Price at order time (snapshot) |
| subtotal | Number (Decimal) | unit_price × quantity (see `APH_calculateLineTotal`) |

## APH_Notification — table APH_NOTIFICATION

One row = one message to a manager, usually a low-stock alert. Relationship "product" → APH_Product.id.

| Field | Type | Notes |
|---|---|---|
| product_id | Number (Integer) | |
| message | Long Text (4,000) | e.g. "LOW STOCK ALERT: Product stock is low. Please restock this product." |
| alert_severity | Text | Low (stock 1–2) or Critical (stock 0) |
| is_read | Boolean | False at first — drives the unread counter |
| is_resolved | Boolean | False at first; true when restocked to 3+ |
| created_date | Date and Time | |
| resolved_date | Date and Time | Empty until resolved |

## APH_InventoryHistory — table APH_INVENTORY_HISTORY

One row = one change to one product's stock (the audit trail). Relationship "product" → APH_Product.id.

| Field | Type | Notes |
|---|---|---|
| product_id | Number (Integer) | |
| previous_quantity | Number (Integer) | Stock before |
| updated_quantity | Number (Integer) | Stock after |
| transaction_type | Text | Order, Restock, Manual Adjustment, Cancellation |
| reference_id | Text | Id of the order/thing that caused the change (Text, can hold letters) |
| updated_by | Text | Who made the change |
| timestamp | Date and Time | |

## Limit that applies to all 9 tables

The data-model wizard offers no Required / Unique toggle and no default value. So name required, SKU required + unique, and `is_active` default true could **not** be set in the tables — they must be enforced in record actions/forms. The generated Create forms mark all fields required; SKU uniqueness still needs a check before saving.
