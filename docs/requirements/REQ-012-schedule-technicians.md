# REQ-012: Schedule & Technicians

**Status:** Not Started
**Phase:** 3 (Frontend)
**Depends on:** REQ-011 (Domain API)

## Description
Schedule board for job dispatch and technician management with performance scorecards.

## Acceptance Criteria

### Schedule Page
- [ ] Table or calendar view by date and technician
- [ ] Job cards showing: customer name, job type, status, priority
- [ ] Tech availability indicators (ACTIVE, ON_LEAVE, etc.)
- [ ] Date navigation (prev/next day, date picker)
- [ ] Filter by technician, job status

### Technicians Page
- [ ] Tech list with scorecard columns: jobs completed, revenue generated, avg job duration, callback rate
- [ ] Click row → tech detail page
- [ ] Detail shows: recent jobs (last 20), timesheet summary (hours by code), specialty, hourly rate
- [ ] Performance comparison to team average (visual indicator)

## Data Sources
- `GET /api/schedule?date=2026-03-28&tech_id=` → schedule board
- `GET /api/technicians` → tech list with metrics
- `GET /api/technicians/{id}` → detail with jobs and timesheets
- V_TECH_SCORECARD view for aggregated metrics
- V_SCHEDULE_BOARD view for schedule data

## AI Actions
- "Which jobs should be rescheduled?" → Agent analyzes schedule conflicts and priorities
- "How does this tech compare to the team average?" → Agent queries V_TECH_SCORECARD
- "Show me overtime trends for this tech" → Agent queries TIMESHEET_ENTRY
