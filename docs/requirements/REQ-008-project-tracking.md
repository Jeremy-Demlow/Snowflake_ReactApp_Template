# REQ-008: Project Tracking & WIP

**Status:** Not Started
**Phase:** 3 (Frontend) + 2 (Backend API)
**Depends on:** REQ-011 (Domain API), Phase 1 data

## Description
Multi-phase project management with budget vs actual tracking and work-in-progress (WIP) reporting. ServiceTitan parity for project financial visibility.

## Acceptance Criteria

- [ ] Project list with columns: name, customer, status, budget, actual cost, margin %
- [ ] Click row → project detail page
- [ ] Phase breakdown table: phase name, budget, actual, remaining, status
- [ ] WIP summary: unbilled labor + unbilled materials = total WIP
- [ ] Linked jobs list with status and cost per job
- [ ] Visual budget bar (green = under, yellow = near, red = over)
- [ ] Filter by status: PLANNING, ACTIVE, COMPLETED, ON_HOLD, CANCELLED

## Data Sources
- `GET /api/projects?status=&customer_id=` → filtered list
- `GET /api/projects/{id}` → detail with phases, WIP, linked jobs
- `GET /api/projects/{id}/phases` → phase breakdown
- V_PROJECT_FINANCIALS view for aggregated metrics

## AI Actions
- "Why is this project over budget?" → Agent analyzes phases and job costs
- "Forecast completion date and final cost" → Agent uses historical patterns
- "Which phase is causing the overrun?" → Agent compares phase actuals to budgets
