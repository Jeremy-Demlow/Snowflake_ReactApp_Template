# REQ-011: Domain API (FastAPI Backend)

**Status:** Not Started
**Phase:** 2 (Backend)
**Depends on:** Phase 1 (tables + data loaded)

## Description
RESTful API layer in FastAPI providing CRUD and read endpoints for all domain entities. Includes Pydantic models for request/response validation.

## Acceptance Criteria

### Routers
- [ ] `domain_router.py` mounted at `/api/` with sub-routes for each entity
- [ ] `ai_router.py` mounted at `/api/ai/` for Cortex proxy and telemetry

### Endpoints

**Jobs**
- [ ] GET /api/jobs — list with filters (status, tech_id, type, priority, date range), pagination
- [ ] GET /api/jobs/{id} — detail with costing data
- [ ] GET /api/jobs/{id}/events — event timeline
- [ ] GET /api/jobs/{id}/costing — labor + material + overhead breakdown
- [ ] POST /api/jobs — create job
- [ ] PUT /api/jobs/{id} — update job

**Projects**
- [ ] GET /api/projects — list with filters (status, customer_id)
- [ ] GET /api/projects/{id} — detail with phases, WIP, linked jobs
- [ ] GET /api/projects/{id}/phases — phase breakdown

**Inventory**
- [ ] GET /api/inventory — list with filters (category, search, below_reorder)
- [ ] GET /api/inventory/{id} — item detail
- [ ] GET /api/inventory/{id}/transactions — txn history
- [ ] POST /api/inventory — create item
- [ ] PUT /api/inventory/{id} — update item
- [ ] POST /api/inventory/{id}/transactions — record stock movement

**Technicians**
- [ ] GET /api/technicians — list with scorecard metrics
- [ ] GET /api/technicians/{id} — detail with recent jobs, timesheet summary

**Schedule**
- [ ] GET /api/schedule?date=&tech_id= — schedule board data

**Dashboard**
- [ ] GET /api/dashboard/kpis — aggregated KPI metrics
- [ ] GET /api/dashboard/revenue-trend?days=30 — time series
- [ ] GET /api/dashboard/jobs-by-status — status counts

**Invoices**
- [ ] GET /api/invoices — list with filters (status, customer_id, date range)
- [ ] GET /api/invoices/{id} — detail with line items

### Technical Requirements
- [ ] Pydantic models for all request/response bodies
- [ ] Snowflake connection via `snowflake_client.py` (SPCS OAuth)
- [ ] Proper error handling with HTTP status codes
- [ ] Pagination support (limit/offset) on list endpoints
- [ ] CORS configured for SPCS (same-origin, no issues)
