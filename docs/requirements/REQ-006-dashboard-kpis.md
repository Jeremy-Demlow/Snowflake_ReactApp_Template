# REQ-006: Dashboard & KPIs

**Status:** Not Started
**Phase:** 3 (Frontend)
**Depends on:** REQ-011 (Domain API)

## Description
Build an executive dashboard as the landing page with KPI cards, charts, and summary tables.

## Acceptance Criteria

- [ ] KPI cards row: Total Revenue (MTD), Active Jobs, Avg Margin %, Open Invoices ($)
- [ ] Revenue trend chart (toggle: 7 / 30 / 90 days)
- [ ] Jobs by status breakdown (pie or donut chart)
- [ ] Technician utilization summary
- [ ] Recent jobs table (last 10, clickable to job detail)
- [ ] Projects needing attention table (over-budget or at-risk)
- [ ] All data sourced from backend API, not direct SQL
- [ ] Responsive layout (sidebar collapses on mobile)

## Data Sources
- `GET /api/dashboard/kpis` → aggregated metrics
- `GET /api/dashboard/revenue-trend?days=30` → time series
- `GET /api/dashboard/jobs-by-status` → status counts
- `GET /api/jobs?limit=10&sort=-scheduled_date` → recent jobs
- `GET /api/projects?status=ACTIVE&sort=margin_pct` → at-risk projects

## AI Enhancement
- "Ask Atlas" bar in header can answer dashboard-level questions
- Example: "What's driving margin decline this quarter?"
