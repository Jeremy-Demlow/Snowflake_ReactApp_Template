# Project Rules for Cortex Code

## Identity
- Project Name: Snowflake React App Template
- Owner: JDEMLOW
- Created: 2026-03-27
- Status: In Progress

## What This Project Is
A reusable template for deploying a React web application on Snowpark Container Services (SPCS). The app uses a two-container architecture:
- **Frontend:** React (Vite + TypeScript + Tailwind CSS) served via Nginx
- **Backend:** Python FastAPI querying native Snowflake tables via OAuth

The template includes all RBAC roles, infrastructure SQL, Dockerfiles, SPCS service specs, and deployment tooling needed to go from zero to a running app inside Snowflake.

## Core Principles
1. Read `requirements/` before writing any code — every feature must trace to a requirement
2. Read `tests/test_cases.md` before implementing — know what "done" looks like
3. Check `docs/architecture.md` for patterns and conventions before adding new components
4. Check `docs/data_dictionary.md` before creating or referencing any data objects
5. Update `docs/dev_notes.md` with decisions, gotchas, and progress as you work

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
│   ├── src/                       # React components and API client
│   ├── public/                    # Static assets
│   ├── nginx.conf                 # Serves SPA, proxies /api/* to backend
│   ├── Dockerfile                 # Multi-stage: node build → nginx serve
│   ├── package.json
│   ├── vite.config.ts
│   └── tsconfig.json
│
├── python/                        # FastAPI backend
│   ├── src/
│   │   ├── main.py                # FastAPI app entry point
│   │   ├── snowflake_client.py    # Snowflake connection (OAuth in SPCS, env vars local)
│   │   └── config.py              # Pydantic settings
│   ├── Dockerfile                 # python:3.11-slim + uvicorn
│   ├── requirements.txt
│   └── tests/
│
├── snowflake-sql/                 # All Snowflake DDL/DML
│   ├── ddl/                       # CREATE statements (database, roles, compute pool, etc.)
│   ├── dml/                       # Sample data loading
│   ├── queries/                   # Utility SELECT queries
│   └── migrations/                # Schema version changes
│
├── spcs/                          # SPCS deployment artifacts
│   ├── service-spec.yaml          # Two-container service specification
│   ├── deploy.sql                 # CREATE SERVICE command
│   └── teardown.sql               # DROP SERVICE cleanup
│
├── docker-compose.yaml            # Local development (both containers)
└── Makefile                       # build, push, deploy, status, logs, teardown
```

## Code Conventions
- SQL: uppercase keywords, lowercase identifiers, fully qualified object names (db.schema.object)
- Python: snake_case, type hints, docstrings on public functions
- React/TypeScript: PascalCase components, camelCase functions/variables, `.tsx` for JSX
- FastAPI: Pydantic models for request/response, async endpoints, dependency injection
- All code: no comments unless explaining *why* (not *what*), no hardcoded secrets

## File Conventions
- Requirements go in `requirements/` — one file per feature or epic
- Test cases go in `tests/test_cases.md` — linked to requirement IDs
- Test data goes in `tests/test_data/` — CSV or SQL scripts, never production data
- Models/schemas go in `models/` — one file per logical data model
- SQL DDL files: `NNN_create_[object].sql` (e.g., `001_create_database.sql`)
- SQL DML files: `NNN_load_[object].sql`

## Snowflake Environment
- **Connection:** myconnection
- **Account:** <your-account-locator>
- **Database:** REACT_APP_DB
- **Schema:** PUBLIC
- **Compute Pool:** REACT_APP_POOL (CPU_X64_XS)
- **Image Repo:** REACT_APP_DB.PUBLIC.REACT_APP_REPO
- **Roles:** REACT_APP_ADMIN → REACT_APP_DEVELOPER → REACT_APP_VIEWER (hierarchy)

## Snowflake-Specific Rules
- Always use `snowflake_sql_execute` for SQL — never assume objects exist, verify first
- Use connection name from environment, never hardcode credentials
- Check `docs/data_dictionary.md` for table/view definitions before querying
- Validate SQL compiles before executing destructive DDL
- SPCS auth: read OAuth token from `/snowflake/session/token`, user from `Sf-Context-Current-User` header

## Quality Gates
- Every requirement must have at least one test case
- Every bug fix must have a regression test entry
- No feature is "done" until tests pass and docs are updated

## What NOT to Do
- Do not create files outside the defined folder structure
- Do not add dependencies without noting them in `docs/dev_notes.md`
- Do not skip the testing step — ever
- Do not over-engineer: build what's required, nothing more
- Do not hardcode Snowflake credentials or account identifiers in application code
