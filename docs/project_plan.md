# Project Plan: Atlas Field Service Platform

> **Status:** In Progress — Phase 1 (Data Foundation)
> **Owner:** JDEMLOW
> **Created:** 2026-03-28
> **Branch:** `main` (template baseline preserved on `basic-demo`)

---

## Vision

Build a production-quality field service management app inside Snowflake that:
1. Matches ServiceTitan's core capabilities (job costing, scheduling, inventory, WIP, timesheets, invoicing)
2. Goes beyond with **Cortex AI as a first-class feature** — natural-language analytics, contextual "Explain this" actions, and a persistent AI assistant
3. Runs entirely on **Snowpark Container Services** — React frontend + FastAPI backend + Cortex Agent, all inside Snowflake
4. Serves as a **reference architecture** for building Cortex-powered apps on SPCS

---

## Architecture Summary

```
┌─────────────────────────────────────────────────────────────────┐
│                        SPCS Service                              │
│                                                                  │
│  ┌────────────────────┐         ┌─────────────────────────────┐ │
│  │  Frontend (Nginx)   │         │  Backend (FastAPI)           │ │
│  │  React + Tailwind   │──/api/──│  Domain API + AI Proxy      │ │
│  │  Sidebar layout     │         │  ┌───────────────────────┐  │ │
│  │  Floating AI widget │         │  │ cortex_client.py       │  │ │
│  │  Full-page AI chat  │         │  │ → Cortex Agents REST   │  │ │
│  │  Dashboard + CRUD   │         │  └───────────────────────┘  │ │
│  └────────────────────┘         └─────────────────────────────┘ │
│                                           │                      │
│                                    OAuth token                   │
│                                    (auto-mounted)                │
└───────────────────────────────────────────┼──────────────────────┘
                                            │
                              ┌─────────────┴──────────────┐
                              │   Snowflake                 │
                              │                             │
                              │   12 domain tables (~1M+)   │
                              │   6 analytics views          │
                              │   Semantic View              │
                              │   Cortex Agent               │
                              │   AI telemetry tables        │
                              └─────────────────────────────┘
```

---

## UI Design

### Layout: Sidebar + Content
- **Left sidebar** (collapsible): Navigation links with icons
  - Dashboard
  - Jobs
  - Projects
  - Inventory
  - Schedule
  - Technicians
  - AI Chat (dedicated page)
- **Top header**: App name, health indicator, "Ask Atlas" quick input bar
- **Main content area**: Page-specific content

### AI Surfaces
1. **Floating widget** (bottom-right, every page): Quick questions, minimizes to button
2. **Dedicated /ai-chat page**: Full-width chat with message history, streaming responses, data tables, SQL display, feedback
3. **Contextual AI actions** on data pages: "Explain this project", "Why is this job late?", "Suggest schedule changes" — buttons that open the AI widget with context pre-loaded

### Page Designs

**Dashboard**
- KPI cards row: Total Revenue, Active Jobs, Avg Margin %, Open Invoices
- Charts: Revenue trend (7/30/90 days), Jobs by status (pie/donut), Tech utilization
- Tables: Recent jobs (last 10), Projects needing attention (at-risk/over-budget)

**Jobs**
- Filterable table: status, tech, type, priority, date range
- Click row → detail panel (slide-out or modal) with:
  - Job info, customer, tech assignment
  - Costing breakdown (labor + material + overhead = margin)
  - Event timeline (dispatched → arrived → completed)
  - AI action: "Explain this job's cost breakdown"
- Create/edit job form (modal)

**Projects**
- Project list with budget/actual/margin columns
- Click → project detail page with:
  - Phase breakdown with budget vs actual per phase
  - WIP summary
  - Linked jobs list
  - AI action: "Why is this project over budget?"

**Inventory**
- Grid view: item, category, qty on hand, reorder point, location
- Stock alert highlighting (red if below reorder point)
- Transaction history per item (expandable row)
- Basic CRUD: add item, adjust stock, receive PO

**Schedule**
- Table/calendar view by date and tech
- Job cards showing customer, type, status
- Tech availability indicators
- AI action: "Which jobs should be rescheduled?"

**Technicians**
- Tech list with scorecard metrics (jobs completed, revenue, avg duration, callback rate)
- Click → tech detail with:
  - Recent jobs
  - Timesheet summary
  - AI action: "How does this tech compare to the team average?"

**AI Chat (Full Page)**
- Agent selector (if multiple agents)
- Chat input with voice input option (future)
- Message history with:
  - User questions
  - Agent responses (streaming text)
  - Inline data tables from SQL results
  - Collapsible SQL display
  - Suggestion chips for follow-up questions
- Thumbs up/down feedback per response
- Thread management (future)

---

## Feature Scope — ServiceTitan Parity + AI

| # | Feature Area | Parity With | AI Enhancement |
|---|-------------|-------------|----------------|
| 1 | Job Costing | Job cost flyouts with labor/material/overhead | "Explain this cost breakdown" |
| 2 | Timesheets | Drive/wrench/admin time, OT, sign-off | "Show me overtime trends this month" |
| 3 | Scheduling | Tech assignment, job lifecycle, schedule board | "Which jobs should be moved to tomorrow?" |
| 4 | Inventory | Stock tracking, receive/consume/transfer, alerts | "Which items will stock out this week?" |
| 5 | Project Tracking | Phased budgets, budget vs actual, WIP | "Why is this project over budget?" |
| 6 | Pricebook | Tiered pricing, cost/markup | (read-only for now) |
| 7 | Invoicing | Line-item invoices, AR status | "Which customers are systematically late?" |
| 8 | Dashboards | Revenue, KPIs, tech scorecards | "What's driving margin decline this quarter?" |
| 9 | AI Chat | N/A (beyond parity) | Full natural-language analytics over all data |

---

## Phased Roadmap

### Phase 1: Data Foundation (Current)
- [x] Domain tables created (12 tables)
- [x] AGENTS.md updated for field service domain
- [ ] Load ~1M+ rows of realistic demo data
- [ ] Create analytics views
- [ ] Create AI telemetry tables
- [ ] Create Semantic View + Cortex Agent
- [ ] Grant privileges

### Phase 2: Backend API
- [ ] Cortex client (agent proxy)
- [ ] AI router (agents, messages, feedback, history)
- [ ] Domain router (jobs, projects, techs, inventory, schedule, dashboard KPIs)
- [ ] Mount routers, update dependencies

### Phase 3: Frontend
- [ ] React Router + Sidebar Layout
- [ ] Dashboard page (KPIs, charts, tables)
- [ ] AI Chat page (streaming, tables, feedback)
- [ ] Jobs page (list, detail, costing, CRUD)
- [ ] Projects page (list, detail, WIP)
- [ ] Inventory page (grid, alerts, CRUD)
- [ ] Schedule page (board view)
- [ ] Technicians page (scorecards)
- [ ] Floating AI widget (every page)
- [ ] Contextual AI action buttons

### Phase 4: Deploy & Polish
- [ ] Update all docs (architecture, data dictionary)
- [ ] Build, push, deploy to SPCS
- [ ] End-to-end verification
- [ ] Commit and push

### Future (Not in Scope Now)
- Thread management for AI conversations
- Voice input for AI chat
- iOS/mobile app
- Accounting integration export
- GPS/routing for dispatch
- Offline mode for field techs
- Ingress Gateway for stable URLs

---

## Technical Decisions

| Decision | Choice | Why |
|----------|--------|-----|
| AI approach | Cortex Agent (not raw Analyst) | Agent handles orchestration, tool selection, multi-turn — we just proxy |
| Semantic model | Semantic View (not YAML on stage) | First-class Snowflake object, versioned, discoverable |
| Chat pattern | Adapted from ex_cortex_agent_widget | Proven pattern: FastAPI proxy → Cortex REST API with SSE streaming |
| UI framework | Tailwind CSS (not Material-UI) | Consistent with existing template, lighter, no extra dependency |
| Data scale | ~1M+ rows via GENERATOR | Realistic for demo; proves the app works at scale |
| Table UX | CRUD + AI actions + read-only mix | Wow factor from AI, real utility from CRUD, clean read-only for dashboards |

---

## Requirements Mapping

| Old Req | Status | New Coverage |
|---------|--------|-------------|
| REQ-001 SPCS Infrastructure | DONE | Still valid |
| REQ-002 RBAC | DONE | Still valid, extend grants |
| REQ-003 React Frontend | OUTDATED | Replace with REQ-006 through REQ-009 |
| REQ-004 FastAPI Backend | OUTDATED | Replace with REQ-010 through REQ-012 |
| REQ-005 Docker Deployment | DONE | Still valid |
| (new) REQ-006 | — | Dashboard + KPIs |
| (new) REQ-007 | — | Job Management + Costing |
| (new) REQ-008 | — | Project Tracking + WIP |
| (new) REQ-009 | — | Inventory Management |
| (new) REQ-010 | — | AI Chat + Cortex Agent |
| (new) REQ-011 | — | Domain API (FastAPI) |
| (new) REQ-012 | — | Schedule + Technicians |
