# Project Rules for Cortex Code

## Identity
- Project Name: Atlas Field Service Platform
- Owner: JDEMLOW
- Created: 2026-03-27
- Status: In Progress

## What This Project Is
A Cortex-powered field service management application deployed on Snowpark Container Services (SPCS). It demonstrates ServiceTitan-level feature parity with AI as a first-class feature, all running inside Snowflake.

**Architecture:**
- **Frontend:** React (Vite + TypeScript + Tailwind CSS) served via Nginx — multi-page app with dashboard, job management, project tracking, inventory, scheduling, and AI chat
- **Backend:** Python FastAPI — REST API for domain data + proxy to Cortex Agents REST API for AI features
- **AI Layer:** Snowflake Cortex Agent with Semantic Views for natural-language analytics, powered by Cortex Analyst (text-to-SQL)
- **Data:** 12 domain tables modeling field service operations (~1M+ rows), analytics views, AI telemetry

## Domain Model
The app models a field service business (HVAC, plumbing, electrical):

| Entity | Purpose |
|--------|---------|
| CUSTOMER | Residential, commercial, industrial clients |
| TECHNICIAN | Field techs with specialties and hourly rates |
| PROJECT | Multi-phase customer engagements with budgets |
| PROJECT_PHASE | Budget-tracked phases within projects |
| JOB | Individual work orders assigned to techs |
| JOB_EVENT | Lifecycle events (dispatched, arrived, completed, callback) |
| TIMESHEET_ENTRY | Tech time tracking (wrench, drive, admin, OT) |
| INVENTORY_ITEM | Parts, equipment, consumables with stock levels |
| INVENTORY_TXN | Stock movements (consume, receive, transfer) |
| PRICEBOOK_ITEM | Standard pricing with cost/markup tiers |
| INVOICE / INVOICE_LINE | Billing tied to jobs and projects |
| AI_QUERY_LOG / AI_FEEDBACK | AI usage telemetry and user ratings |

## AI Architecture

### Cortex Agent
- A Snowflake **Cortex Agent** (`FIELD_SERVICE_AGENT`) orchestrates all AI interactions
- The agent uses **Cortex Analyst** (text-to-SQL) over a **Semantic View** that maps business questions to the domain tables
- The agent decides which tools to use based on the question — no routing logic needed in app code
- Agent is created via `CREATE AGENT ... FROM SPECIFICATION` in Snowflake

### Semantic View
- `FIELD_SERVICE_SEMANTIC_VIEW` defines TABLES, FACTS, DIMENSIONS, METRICS with rich COMMENTs and SYNONYMS
- This is the data dictionary the AI reads to write correct SQL
- COMMENTs must be explicit: aggregation rules ("CUMULATIVE: SUM() is valid"), enum values, date ranges

### API Pattern (from ex_cortex_agent_widget)
- FastAPI backend **proxies** to Cortex Agents REST API: `https://{host}/api/v2/databases/{db}/schemas/{schema}/agents/{name}:run`
- Auth: SPCS OAuth token passed as `Authorization: Snowflake Token="{token}"`
- Responses stream via SSE (Server-Sent Events)
- Frontend renders streaming text, SQL, data tables, and suggestion chips

## Core Principles
1. Read `requirements/` before writing any code — every feature must trace to a requirement
2. Read `tests/test_cases.md` before implementing — know what "done" looks like
3. Check `docs/architecture.md` for patterns and conventions before adding new components
4. Check `docs/data_dictionary.md` before creating or referencing any data objects
5. Update `docs/dev_notes.md` with decisions, gotchas, and progress as you work
6. **Semantic View quality determines AI accuracy** — treat COMMENTs as instructions to the agent, not documentation for humans

## Workflow
1. **Understand** — Read the relevant requirement and user stories first
2. **Plan** — Use the todo tool to break work into steps; confirm ambiguous items with user
3. **Implement** — Follow conventions in this file and `docs/architecture.md`
4. **Test** — Run tests from `tests/test_cases.md`; add regression entries for bugs fixed
5. **Document** — Update data dictionary, dev notes, and architecture docs as needed

## Folder Structure
```
├── AGENTS.md                      # AI rules — Cortex Code reads this first
├── README.md                      # Project overview and quick start
│
├── requirements/                  # What to build (one file per feature)
├── docs/                          # architecture.md, data_dictionary.md, dev_notes.md
├── tests/                         # test_cases.md, regression.md, test_data/
├── models/                        # Data model definitions
│
├── frontend/                      # React app (Vite + TypeScript + Tailwind)
│   ├── src/
│   │   ├── main.tsx               # Entry point
│   │   ├── App.tsx                # Router setup
│   │   ├── api.ts                 # Typed API client (domain + AI endpoints)
│   │   ├── components/            # Reusable components (Layout, AiChat, KPICard, etc.)
│   │   └── pages/                 # Route pages (Dashboard, Jobs, Projects, Inventory, Schedule, AiChat)
│   ├── nginx.conf                 # SPA routing + /api/* reverse proxy
│   ├── Dockerfile                 # Multi-stage: node build → nginx serve
│   └── package.json
│
├── python/                        # FastAPI backend
│   ├── src/
│   │   ├── main.py                # App entry + router mounting
│   │   ├── config.py              # Pydantic settings
│   │   ├── snowflake_client.py    # Snowflake connection (OAuth in SPCS, env vars local)
│   │   ├── cortex_client.py       # Cortex Agents REST API client (list, run, stream)
│   │   ├── ai_router.py           # AI endpoints (/api/ai/agents, /messages, /feedback)
│   │   └── domain_router.py       # Domain endpoints (/api/jobs, /projects, /techs, etc.)
│   ├── Dockerfile
│   └── requirements.txt
│
├── snowflake-sql/                 # All Snowflake DDL/DML
│   ├── ddl/
│   │   ├── 001-006                # Infrastructure (database, roles, pool, repo, grants, sample)
│   │   ├── 007_create_domain_tables.sql    # Field service domain model (12 tables)
│   │   ├── 008_create_analytics_views.sql  # V_PROJECT_FINANCIALS, V_JOB_COSTING, etc.
│   │   ├── 009_create_ai_tables.sql        # AI_QUERY_LOG, AI_FEEDBACK
│   │   ├── 010_create_semantic_view.sql    # FIELD_SERVICE_SEMANTIC_VIEW
│   │   ├── 011_create_cortex_agent.sql     # FIELD_SERVICE_AGENT
│   │   └── 012_grant_domain_privileges.sql # Grants on all new objects
│   ├── dml/
│   │   ├── 001_load_sample_data.sql        # Original 15-row sample
│   │   └── 002_load_domain_data.sql        # ~1M+ rows of realistic field service data
│   └── queries/
│
├── semantic_models/               # Cortex Analyst semantic model definitions
│
├── spcs/                          # SPCS deployment artifacts
│   ├── service-spec.yaml
│   ├── deploy.sql
│   └── teardown.sql
│
├── docker-compose.yaml
└── Makefile
```

## Code Conventions
- SQL: uppercase keywords, lowercase identifiers, fully qualified object names (db.schema.object)
- Python: snake_case, type hints, docstrings on public functions
- React/TypeScript: PascalCase components, camelCase functions/variables, `.tsx` for JSX
- FastAPI: Pydantic models for request/response, async endpoints, dependency injection, routers for modularity
- Cortex: rich COMMENTs with aggregation rules, SYNONYMS for business terminology, verified queries for accuracy
- All code: no comments unless explaining *why* (not *what*), no hardcoded secrets

## File Conventions
- Requirements go in `requirements/` — one file per feature or epic
- Test cases go in `tests/test_cases.md` — linked to requirement IDs
- Test data goes in `tests/test_data/` — CSV or SQL scripts, never production data
- Models/schemas go in `models/` — one file per logical data model
- SQL DDL files: `NNN_create_[object].sql` (e.g., `007_create_domain_tables.sql`)
- SQL DML files: `NNN_load_[object].sql`

## Snowflake Environment
- **Connection:** myconnection
- **Account:** <your-account-locator>
- **Database:** REACT_APP_DB
- **Schema:** PUBLIC
- **Warehouse:** REACT_APP_WH (XSMALL, auto-suspend 60s)
- **Compute Pool:** REACT_APP_POOL (CPU_X64_XS)
- **Image Repo:** REACT_APP_DB.PUBLIC.REACT_APP_REPO
- **Roles:** REACT_APP_ADMIN → REACT_APP_DEVELOPER → REACT_APP_VIEWER (hierarchy)
- **Cortex Agent:** FIELD_SERVICE_AGENT
- **Semantic View:** FIELD_SERVICE_SEMANTIC_VIEW

## Snowflake-Specific Rules
- Always use `snowflake_sql_execute` for SQL — never assume objects exist, verify first
- Use connection name from environment, never hardcode credentials
- Check `docs/data_dictionary.md` for table/view definitions before querying
- Validate SQL compiles before executing destructive DDL
- SPCS auth: read OAuth token from `/snowflake/session/token`, user from `Sf-Context-Current-User` header
- Cortex Agent calls: use REST API via `https://{host}/api/v2/databases/{db}/schemas/{schema}/agents/{name}:run`
- Semantic View COMMENTs: always include aggregation rules, enum values, and date ranges

## ServiceTitan Feature Parity
This app covers the following ServiceTitan capabilities:
1. **Job Costing** — labor + material + overhead breakdown per job and project
2. **Timesheets** — drive, wrench, vendor, admin time with OT and digital sign-off
3. **Scheduling & Dispatch** — tech assignment, job status lifecycle, schedule board
4. **Inventory** — stock tracking, POs, consume/receive/transfer, reorder alerts
5. **Project Tracking & WIP** — phased budgets, budget vs actual, progress billing
6. **Pricebook** — tiered pricing with cost/markup for estimates
7. **Invoicing** — line-item invoices tied to jobs and projects, AR aging
8. **Field Reporting** — tech scorecards, revenue dashboards, KPI cards
9. **AI (Beyond Parity)** — natural-language analytics via Cortex Agent + Semantic Views

## Quality Gates
- Every requirement must have at least one test case
- Every bug fix must have a regression test entry
- No feature is "done" until tests pass and docs are updated
- Semantic View must have verified queries for common business questions

## What NOT to Do
- Do not create files outside the defined folder structure
- Do not add dependencies without noting them in `docs/dev_notes.md`
- Do not skip the testing step — ever
- Do not over-engineer: build what's required, nothing more
- Do not hardcode Snowflake credentials or account identifiers in application code
- Do not call Cortex Analyst directly — use the Cortex Agent which orchestrates tools
- Do not put aggregation logic in FACTS — store cumulative measures, compute derived metrics at query time
