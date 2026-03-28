# Development Notes

Running log of decisions, findings, and progress. Newest entries at the top.

---

## 2026-03-28 — Documentation Update for Field Service Scope

- Rewrote `architecture.md` with full Cortex Agent + Semantic View architecture
- Rewrote `data_dictionary.md` with all 12 domain tables, planned views, AI tables, enums
- Updated `AGENTS.md` as the central project rules file for the field service domain
- Created `project_plan.md` with phased roadmap, UI designs, feature scope
- Created requirements REQ-006 through REQ-012 for expanded scope
- Updated `dev_notes.md` (this file) with full project history

---

## 2026-03-28 — Domain Data Generation Script Written

- Created `snowflake-sql/dml/002_load_domain_data.sql` — generates ~1M+ rows using GENERATOR
- Row targets: 500 customers, 25 techs, 100 pricebook items, 200 projects, ~600 phases, 150 inventory items, 50K jobs, ~200K job events, ~500K timesheets, ~200K inventory txns, ~30K invoices, ~90K invoice lines
- Uses realistic distributions: 60/30/10 residential/commercial/industrial, seasonal revenue patterns, OT on weekends, proper FK relationships
- **Status: Script on disk, NOT YET EXECUTED in Snowflake. Tables exist but are empty (0 rows).**

---

## 2026-03-28 — Domain Tables Created (Phase 1A Complete)

- Created `snowflake-sql/ddl/007_create_domain_tables.sql` with 12 tables
- All 12 tables successfully created in REACT_APP_DB.PUBLIC:
  - CUSTOMER, TECHNICIAN, PROJECT, PROJECT_PHASE, JOB, JOB_EVENT
  - TIMESHEET_ENTRY, INVENTORY_ITEM, INVENTORY_TXN, PRICEBOOK_ITEM
  - INVOICE, INVOICE_LINE
- Uses CREATE OR REPLACE with COMMENT on each table
- VARCHAR lengths are generous (200-500) for realistic data
- All FKs use INTEGER references (no constraints enforced — Snowflake convention for analytics)

---

## 2026-03-28 — Project Evolved to Atlas Field Service Platform

- User scope expanded from basic template to full field service management app
- ServiceTitan feature parity targets: job costing, timesheets, scheduling, inventory, WIP, pricebook, invoicing
- Cortex AI as first-class feature — not an add-on but core to the experience
- Two AI surfaces: floating widget (every page) + dedicated /ai-chat page
- Contextual AI actions: "Explain this", "Why is this late?", "Compare to average"

### Key AI Architecture Decisions
- **Cortex Agent (not raw Analyst):** Agent orchestrates tools, handles multi-turn. We proxy requests.
- **Semantic View (not YAML on stage):** First-class Snowflake object with COMMENTs, SYNONYMS, METRICS.
- **FastAPI as proxy:** SPCS OAuth token injected server-side. Pattern from ex_cortex_agent_widget.
- **SSE streaming:** Agent responses streamed through FastAPI to frontend for real-time UX.

### Key UI Decisions
- **Sidebar + content layout** with collapsible nav
- **Pages:** Dashboard, Jobs, Projects, Inventory, Schedule, Technicians, AI Chat
- **Mix of CRUD + AI + read-only** — Jobs/Inventory have forms, Dashboard is read-only, all have AI actions

---

## 2026-03-28 — basic-demo Branch Created

- Pushed initial 60 files to GitHub at `https://github.com/Jeremy-Demlow/Snowflake_ReactApp_Template`
- Created `basic-demo` branch to preserve the working baseline template
- Main branch continues with field service evolution
- Security audit confirmed: zero secrets, all account-specific values replaced with `<placeholder>` tokens

---

## 2026-03-27 — HTTP 500 Fix on Deployed App

- **Root cause:** `SNOWFLAKE_HOST: ""` in service-spec.yaml overrode the SPCS auto-injected env var
- **Fix 1:** Removed the empty `SNOWFLAKE_HOST` from service-spec.yaml
- **Fix 2:** Added `SNOWFLAKE_ACCOUNT: <YOUR_ORG>-<YOUR_ACCOUNT>` to service-spec.yaml
- **Fix 3:** Changed `snowflake_client.py` to read `os.getenv()` first, then fall back to settings:
  ```python
  host = os.getenv("SNOWFLAKE_HOST", settings.snowflake_host)
  account = os.getenv("SNOWFLAKE_ACCOUNT", settings.snowflake_account)
  ```
- **Fix 4:** Created missing `REACT_APP_WH` warehouse and granted USAGE to roles
- App confirmed working at: `https://j6c4a6ot-sfsenorthamerica-demo-jdemlow.snowflakecomputing.app`

---

## 2026-03-27 — .gitignore and Security

- Created `.gitignore` covering: .env, node_modules, __pycache__, dist, .DS_Store, IDE files
- Found account-specific values in 4 files: Makefile, service-spec.yaml, dev_notes.md, AGENTS.md
- All replaced with `<placeholder>` tokens before first commit

---

## 2026-03-27 — Snowflake Infrastructure Deployed

- All Snowflake objects created and verified:
  - Database: REACT_APP_DB (owned by REACT_APP_ADMIN)
  - Compute Pool: REACT_APP_POOL (CPU_X64_XS, 1-2 nodes, auto-suspend 600s)
  - Image Repository: REACT_APP_DB.PUBLIC.REACT_APP_REPO
  - Stage: REACT_APP_DB.PUBLIC.REACT_APP_STAGE
  - Table: REACT_APP_DB.PUBLIC.SAMPLE_DATA (15 rows — legacy, can be dropped)
  - Warehouse: REACT_APP_WH (XSMALL, auto-suspend 60s)
- RBAC hierarchy confirmed: SYSADMIN > REACT_APP_ADMIN > REACT_APP_DEVELOPER > REACT_APP_VIEWER
- Service role: REACT_APP_SERVICE!APP_USER granted to REACT_APP_VIEWER
- JDEMLOW granted REACT_APP_ADMIN role
- Registry URL: `<your-org>-<your-account>.registry.snowflakecomputing.com/react_app_db/public/react_app_repo`

---

## 2026-03-27 — Architecture Decisions (Original Template)

- **Two-container architecture:** React frontend (Nginx) + Python FastAPI backend in one SPCS service
- **Why not Next.js fullstack:** User prefers Python for data work; FastAPI is stronger for Snowflake integration
- **Why Vite over Next.js:** Pure SPA served as static files via Nginx; no SSR needed
- **Why FastAPI over Flask:** Async support, SSE streaming, Pydantic validation, auto OpenAPI docs
- **SPCS auth model:** OAuth token at /snowflake/session/token, Sf-Context-Current-User header
- **Single service, two containers:** Containers share network in SPCS, Nginx proxies /api/* to localhost:8000

---

## 2026-03-27 — Project Kickoff

- Initialized from _Template scaffold
- Removed Streamlit references; replaced with React frontend at frontend/
- Added spcs/ directory for service specification and deployment SQL
- Added Makefile and docker-compose.yaml at project root
- Dependencies:
  - Frontend: react, react-dom, vite, typescript, tailwindcss
  - Backend: fastapi, uvicorn, snowflake-connector-python, pydantic-settings
  - Docker: node:20-alpine (build), nginx:alpine (serve), python:3.11-slim (backend)

---

## Lessons Learned

1. **SPCS env var gotcha:** Never set empty string overrides for SPCS auto-injected variables (SNOWFLAKE_HOST, SNOWFLAKE_ACCOUNT). The empty string wins over the platform default.
2. **SPCS Ingress Gateway:** Use `CREATE GATEWAY` for stable URLs that survive service recreation. Without it, the URL changes on every `CREATE SERVICE`.
3. **Registry auth expires:** Re-run `snow spcs image-registry login` if Docker push fails with auth errors.
4. **Cortex Agent vs Analyst:** Agent wraps Analyst as a tool. Call the Agent REST API, not the Analyst API directly. The Agent handles multi-turn context and tool orchestration.
5. **Semantic View > YAML:** Semantic Views are first-class objects with DESCRIBE/SHOW support. COMMENTs and SYNONYMS directly improve Analyst accuracy.

---

<!-- Add new entries above this line. Format: ## [YYYY-MM-DD] — [Topic] -->
