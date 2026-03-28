# REQ-009: Inventory Management

**Status:** Not Started
**Phase:** 3 (Frontend) + 2 (Backend API)
**Depends on:** REQ-011 (Domain API), Phase 1 data

## Description
Parts and materials inventory with stock tracking, reorder alerts, and transaction history. CRUD for stock adjustments.

## Acceptance Criteria

- [ ] Inventory grid: SKU, name, category, qty on hand, reorder point, location, unit cost
- [ ] Stock alert highlighting: red row if qty_on_hand < reorder_point
- [ ] Expandable row → transaction history for that item
- [ ] Filter by category: PARTS, EQUIPMENT, CONSUMABLES, TOOLS
- [ ] Search by SKU or name
- [ ] CRUD actions: add new item, adjust stock (manual), receive PO, transfer between locations
- [ ] Transaction form: quantity, type (CONSUME, RECEIVE, TRANSFER, ADJUST, RETURN), linked job (optional)

## Data Sources
- `GET /api/inventory?category=&search=&below_reorder=true` → filtered list
- `GET /api/inventory/{id}` → item detail
- `GET /api/inventory/{id}/transactions` → txn history
- `POST /api/inventory` → create item
- `PUT /api/inventory/{id}` → update item
- `POST /api/inventory/{id}/transactions` → record stock movement
- V_INVENTORY_HEALTH view for aggregate metrics

## AI Actions
- "Which items will stock out this week?" → Agent analyzes consumption rate vs on-hand
- "Show me slow-moving inventory" → Agent queries items with low txn volume
