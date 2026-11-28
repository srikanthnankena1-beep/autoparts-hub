# APH_CheckLowStock — Process Model

- **Process model ID:** 493739
- **Version:** 1.0
- **Location:** APH Process Models folder, AutoParts_Hub app
- **Validated:** "This process model contains no errors." (design-time validation only — see Status below)

## What it does

Given a product id and its current stock quantity, the process checks the stock. If stock is less than 3 (low stock 1–2, or out of stock 0), it writes a low-stock notification into `APH_Notification` so a manager can see it and restock. If stock is 3 or more, it writes nothing and ends quietly.

## Flowchart

```
Start Node
    |
    v
Check Stock Status (Script Task)
  rule!APH_getStockStatus(pv!stockQuantity) -> pv!stockStatus
    |
    v
Is Stock Low or Out? (XOR Gateway)
  If pv!stockQuantity < 3 is True -> Build Notification
  Else -> End Node
    |
    v
Build Notification (Script Task)
  six Custom Outputs, one per field -> pv!notification
    |
    v
Create Low Stock Notification (Write Records)
  Records Input: pv!notification
    |
    v
End Event
```

## Process variables

| Variable | Type | Parameter | Holds |
|---|---|---|---|
| `productId` | Number (Integer) | Yes | Which product is being checked, e.g. 3 |
| `stockQuantity` | Number (Integer) | Yes | That product's current stock, e.g. 2 |
| `stockStatus` | Text | No | Answer from the stock-status rule: "In Stock", "Low Stock" or "Out of Stock" |
| `notification` | APH_Notification (Record Type) | No | The notification being built, filled in by "Build Notification" and written by Write Records |

## Nodes

### 1. Start Node (default)
Marks the beginning. Nothing to configure.

### 2. Script Task — "Check Stock Status"
Custom Output expression, stored as `pv!stockStatus`:

```
rule!APH_getStockStatus(pv!stockQuantity)
```

Calls the `APH_getStockStatus` expression rule with this run's stock quantity and stores the answer ("Low Stock", for example) in `pv!stockStatus`. The threshold (3) lives in the rule, not in the process, so it can only change in one place.

### 3. XOR Gateway — "Is Stock Low or Out?"
Condition on the gateway's **Decision tab** (not on the flow line):

```
If pv!stockQuantity < 3 is True, go to Create Low Stock Notification;
Else if no rules are TRUE, go to End Node.
```

XOR means exactly one branch is taken, never both. Stock < 3 covers both low stock (1–2) and out of stock (0) in a single check.

### 4. Script Task — "Build Notification" (added 28 Nov 2026, on the low-stock branch between the gateway and Write Records)
Builds the notification record **field by field**, with six Custom Outputs, each "is stored as" a field of the `notification` process variable. No record constructor is used anywhere — see "The defect and the fix" below for why.

```
pv!productId → notification.product_id
"LOW STOCK ALERT: Product stock is low. Please restock this product." → notification.message
"Low" → notification.alert_severity
false → notification.is_read
false → notification.is_resolved
now() → notification.created_date
```

### 5. Write Records — "Create Low Stock Notification"
Writes one row into `APH_Notification`. Its Records Input is just the process variable `notification` — the same pattern Appian's own generated models use (their Write Records node writes a process variable, never an inline constructor expression). Record Type for Events is `APH_Notification`.

### 6. End Node / End Event
The default End Node ends the normal-stock flow; a second End Event ends the flow after the notification step. Neither was renamed.

## The defect and the fix (read this before reusing the model)

**The defect (found 28 Nov 2026 in testing).** The Write Records node was first built with an inline `recordType!` constructor expression. Design-time Validate reported no errors. But at runtime the node paused by exception. **Validate checks the shape of the model, not whether its expressions work at runtime.**

**What was tried, and what each form did.** Bare field-name keys (`product_id:`, ...) failed at runtime with: "Keys must be record field references or record relationship references". Field-reference keys (`recordType!APH_Notification.fields.product_id:`) failed at runtime with the opposite error: "Record Type constructor must use keywords". The same two errors appeared whether the constructor sat in Write Records or in a Script Task, and two `a!update` variants failed as well. No inline constructor form satisfies both sides in this Appian version.

**The fix (28 Nov 2026).** Stop building the record with a constructor. Add a process variable of the record type (`notification`, APH_Notification), fill its fields one by one in a Script Task's Custom Outputs ("is stored as"), and let Write Records write just the variable. This is exactly the pattern Appian's own generated models use — their Write Records node writes a process variable supplied by the calling form, never a constructor expression.

**Status: PROVEN at runtime, 28 Nov 2026 1:13 PM.** A fresh debug run (productId 3, stockQuantity 2) ran end-to-end with zero errors: Check Stock Status returned "Low Stock", the gateway took the notification branch, Build Notification filled all six fields, and Write Records created notification id 3 for the Toyota Corolla Air Filter (severity "Low", is_read false, is_resolved false, created 1:13 PM). The Notifications list went from 0 to 1. One input constraint: `productId` must be a real product row — a run with productId 0 fails at Write Records with a database foreign-key error, because no product with ID 0 exists. That is an input problem, not a model defect.

**Proven 28 Nov 2026 5:26 PM:** the normal-stock branch too — a debug run with productId 3, stockQuantity 12 computed stockStatus "In Stock", the gateway took the End Node branch, Build Notification and Write Records did not run, zero errors, and the notification count stayed at 1. Defaults reverted to 0/0 and re-validated clean. **Both gateway branches are now proven at runtime.**
