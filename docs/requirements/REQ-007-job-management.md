# REQ-007: Job Management & Costing

**Status:** Not Started
**Phase:** 3 (Frontend) + 2 (Backend API)
**Depends on:** REQ-011 (Domain API), Phase 1 data

## Description
Full job lifecycle management with ServiceTitan-parity cost breakdowns. List, filter, detail view, create/edit, and costing flyout.

## Acceptance Criteria

- [ ] Filterable job list: status, technician, job type, priority, date range
- [ ] Click row → detail panel (slide-out or modal)
- [ ] Detail shows: job info, customer, tech assignment, scheduled/completed dates
- [ ] Costing breakdown: labor cost + material cost + overhead → margin ($ and %)
- [ ] Job event timeline: dispatched → en_route → arrived → started → completed
- [ ] Create new job form (modal): customer, tech, type, priority, scheduled date, revenue estimate
- [ ] Edit job: reassign tech, change status, update dates
- [ ] Status transitions enforce valid workflows (e.g., can't go from COMPLETED to SCHEDULED)

## Data Sources
- `GET /api/jobs?status=&tech_id=&type=&priority=&from=&to=` → filtered list
- `GET /api/jobs/{id}` → job detail with costing
- `GET /api/jobs/{id}/events` → event timeline
- `POST /api/jobs` → create job
- `PUT /api/jobs/{id}` → update job
- `GET /api/jobs/{id}/costing` → labor + material + overhead breakdown

## AI Actions
- "Explain this job's cost breakdown" → sends job context to Cortex Agent
- "Why is this job late?" → Agent analyzes events and schedule
- "Compare to average for this job type" → Agent queries aggregate stats
