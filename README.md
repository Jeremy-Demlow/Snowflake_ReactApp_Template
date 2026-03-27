# Snowflake React App Template

> A production-ready template for deploying a React web application on **Snowpark Container Services (SPCS)**. Clone it, configure your account, and `make deploy`.

## What You Get

| Layer | Tech | Purpose |
|-------|------|---------|
| **Frontend** | React + Vite + TypeScript + Tailwind CSS | SPA served by Nginx on port 8080 |
| **Backend** | Python FastAPI | REST API querying Snowflake via OAuth on port 8000 |
| **Proxy** | Nginx | Serves static files, reverse-proxies `/api/*` to FastAPI |
| **Auth** | SPCS OAuth | Auto-mounted token at `/snowflake/session/token` — zero config |
| **RBAC** | 3-tier Snowflake roles | ADMIN > DEVELOPER > VIEWER with least-privilege grants |
| **Infra** | Snowflake SQL DDL | Database, roles, compute pool, image repo, stage, sample data |

Both containers run inside a single SPCS service. Nginx forwards the `Sf-Context-Current-User` header from SPCS to the backend so FastAPI always knows who's calling.

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                    SPCS Service                      │
│                                                      │
│   ┌──────────────┐       ┌───────────────────────┐  │
│   │   Frontend    │       │      Backend          │  │
│   │  Nginx:8080   │──────>│   FastAPI:8000        │  │
│   │  React SPA    │ /api/ │   Snowflake OAuth     │  │
│   └──────────────┘       └───────────────────────┘  │
│         │                          │                 │
│     public:8080          /snowflake/session/token    │
└─────────┼──────────────────────────┼─────────────────┘
          │                          │
     Browser (HTTPS)         Snowflake Warehouse
```

## Prerequisites

- **Snowflake account** with ACCOUNTADMIN (or a role with `CREATE COMPUTE POOL`, `CREATE DATABASE`, `BIND SERVICE ENDPOINT`)
- **Snow CLI** (`snow`) installed — [docs.snowflake.com/en/developer-guide/snowflake-cli](https://docs.snowflake.com/en/developer-guide/snowflake-cli)
- **Docker Desktop** running
- A Snow CLI connection configured (e.g., `myconnection`)

## Quick Start

### 1. Clone and configure

```bash
git clone <this-repo>
cd Snowflake_ReactApp_Template
```

Edit these files and replace the `<placeholder>` values with your Snowflake account info:

| File | What to set |
|------|-------------|
| `Makefile` line 18 | `REGISTRY` — your registry URL (run `snow spcs image-registry url`) |
| `Makefile` line 19 | `CONNECTION` — your Snow CLI connection name |
| `spcs/service-spec.yaml` line 22 | `SNOWFLAKE_ACCOUNT` — your `ORG-ACCOUNT` identifier |
| `python/.env` | Copy from `python/.env.example`, fill in for local dev only |

### 2. Create Snowflake objects

Run the DDL scripts in order. These create the database, roles, compute pool, image repository, grants, and sample data:

```sql
-- Execute in Snowsight, SnowSQL, or via Snow CLI
-- Run each file in snowflake-sql/ddl/ in order (001 through 006)
-- Then run snowflake-sql/dml/001_load_sample_data.sql
```

Or use Snow CLI:
```bash
snow sql -f snowflake-sql/ddl/001_create_database.sql --connection myconnection
snow sql -f snowflake-sql/ddl/002_create_roles.sql --connection myconnection
snow sql -f snowflake-sql/ddl/003_create_compute_pool.sql --connection myconnection
snow sql -f snowflake-sql/ddl/004_create_image_repo_and_stage.sql --connection myconnection
snow sql -f snowflake-sql/ddl/005_grant_privileges.sql --connection myconnection
snow sql -f snowflake-sql/ddl/006_create_sample_table.sql --connection myconnection
snow sql -f snowflake-sql/dml/001_load_sample_data.sql --connection myconnection
```

### 3. Build, push, and deploy

```bash
make build    # Build both Docker images (linux/amd64)
make push     # Login to registry, tag, and push images
make upload   # Upload service-spec.yaml to Snowflake stage
make deploy   # Create the SPCS service
```

Or all at once:
```bash
make deploy   # Runs push + upload + create service
```

### 4. Check status and access

```bash
make status   # Shows service status and endpoint URL
```

The endpoint URL will look like:
```
https://<hash>-<org>-<account>.snowflakecomputing.app
```

Open it in your browser. SPCS handles authentication — you'll be prompted to log in with your Snowflake credentials.

## Project Structure

```
├── .gitignore
├── AGENTS.md                       # AI assistant rules (Cortex Code reads this first)
├── README.md                       # This file
├── Makefile                        # build, login, push, upload, deploy, status, logs, teardown
├── docker-compose.yaml             # Local dev: both containers with hot reload
│
├── frontend/                       # React SPA
│   ├── src/
│   │   ├── main.tsx                # Entry point
│   │   ├── App.tsx                 # Main component — data table + health status
│   │   ├── api.ts                  # Typed fetch wrappers for /api/* endpoints
│   │   └── index.css               # Tailwind imports
│   ├── nginx.conf                  # SPA routing + /api/* reverse proxy
│   ├── Dockerfile                  # Multi-stage: node:20 build → nginx:alpine serve
│   ├── package.json
│   ├── vite.config.ts
│   └── tailwind.config.js
│
├── python/                         # FastAPI backend
│   ├── src/
│   │   ├── main.py                 # App entry: /health, /api/health, /api/data
│   │   ├── snowflake_client.py     # Connection logic (OAuth in SPCS, env vars local)
│   │   └── config.py               # Pydantic settings from env vars
│   ├── Dockerfile                  # python:3.11-slim + uvicorn
│   ├── requirements.txt
│   └── .env.example                # Template for local development
│
├── spcs/                           # SPCS deployment
│   ├── service-spec.yaml           # Two-container spec (frontend + backend)
│   ├── deploy.sql                  # CREATE SERVICE + grant endpoint access
│   └── teardown.sql                # DROP SERVICE cleanup
│
├── snowflake-sql/
│   ├── ddl/                        # Infrastructure DDL (run in order: 001-006)
│   │   ├── 001_create_database.sql
│   │   ├── 002_create_roles.sql    # ADMIN > DEVELOPER > VIEWER hierarchy
│   │   ├── 003_create_compute_pool.sql
│   │   ├── 004_create_image_repo_and_stage.sql
│   │   ├── 005_grant_privileges.sql
│   │   └── 006_create_sample_table.sql
│   ├── dml/
│   │   └── 001_load_sample_data.sql  # 15 sample rows
│   └── queries/                    # Utility queries
│
├── docs/
│   ├── architecture.md             # Design decisions and tech stack rationale
│   ├── data_dictionary.md          # All Snowflake objects and columns
│   └── dev_notes.md                # Running log of decisions and progress
│
├── requirements/                   # Feature requirements (REQ-001 through REQ-005)
│   └── user_stories.md             # 11 user stories
│
└── tests/
    └── test_cases.md               # 29 test cases linked to requirements
```

## Key Design Decisions

| Decision | Choice | Why |
|----------|--------|-----|
| Frontend framework | Vite + React | Pure SPA — no SSR needed, no Node runtime in prod |
| Backend framework | FastAPI | Async, Pydantic validation, auto OpenAPI docs, strong Snowflake connector support |
| Container strategy | 2 containers, 1 service | Shared network in SPCS — Nginx proxies to `localhost:8000` |
| Auth | SPCS OAuth (auto-mounted) | Zero-config; token at `/snowflake/session/token`, user identity via `Sf-Context-Current-User` header |
| RBAC | 3-tier role hierarchy | ADMIN (owns everything) > DEVELOPER (read/write) > VIEWER (read-only + endpoint access) |
| Health probes | Lightweight `/health` | No Snowflake call on probe — prevents connection pool exhaustion under SPCS polling |

## RBAC Roles

| Role | Can Do |
|------|--------|
| `REACT_APP_ADMIN` | Full ownership of database, compute pool, services. Deploys and manages. |
| `REACT_APP_DEVELOPER` | Read/write data, use warehouse and compute pool. Build and test. |
| `REACT_APP_VIEWER` | Read-only data access, use warehouse, access service endpoint. |

All three roles chain to `SYSADMIN` via standard Snowflake role hierarchy.

## Common Operations

```bash
make build      # Rebuild Docker images
make push       # Push images to Snowflake registry
make deploy     # Full deploy (push + upload spec + create service)
make status     # Check service status and endpoint URL
make logs-fe    # View frontend container logs
make logs-be    # View backend container logs
make teardown   # Drop the SPCS service
make local      # Run locally with docker compose
```

## Local Development

```bash
# 1. Create your .env file
cp python/.env.example python/.env
# Edit python/.env with your Snowflake credentials

# 2. Run both containers locally
make local
# Frontend: http://localhost:8080
# Backend:  http://localhost:8000/docs (FastAPI Swagger UI)
```

## Extending This Template

This is a starting point. To build a real app on top of it:

1. **Add pages** — Install `react-router-dom`, create a `pages/` directory in `frontend/src/`
2. **Add API routes** — Create route modules in `python/src/`, register with `app.include_router()`
3. **Add tables** — Create new DDL in `snowflake-sql/ddl/`, update `docs/data_dictionary.md`
4. **Stable endpoints** — Use [SPCS Ingress Gateways](https://docs.snowflake.com/en/developer-guide/snowpark-container-services/working-with-services) to get a persistent URL that survives service recreation
5. **User identity** — Read `Sf-Context-Current-User` header in FastAPI to implement per-user logic

## Endpoint Stability Note

Each time the SPCS service is recreated, the public endpoint URL changes. For production use, create an **Ingress Gateway** to get a stable hostname:

```sql
CREATE GATEWAY react_app_gateway
FROM SPECIFICATION $$
spec:
  type: traffic_split
  split_type: custom
  targets:
    - type: endpoint
      value: REACT_APP_DB.PUBLIC.REACT_APP_SERVICE!REACT_APP
      weight: 100
$$;
```

The gateway URL remains constant even when you recreate or update the underlying service.

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| `docker push` timeout/proxy error | Docker Desktop proxy blocking Snowflake registry | Add `*.snowflakecomputing.com` to Docker proxy exclusions |
| Service stuck in PENDING | Health probe hitting Snowflake on every call | Use lightweight `/health` (no DB call); `/api/health` for diagnostics |
| HTTP 500 on `/api/data` | `SNOWFLAKE_ACCOUNT` not set in service spec | Set `SNOWFLAKE_ACCOUNT: YOUR_ORG-YOUR_ACCOUNT` in `spcs/service-spec.yaml` |
| `UNAUTHORIZED` on push | Registry auth expired | Re-run `snow spcs image-registry login --connection <conn>` |
| Volume mount error on service creation | Manual mount at `/snowflake/session/*` | Remove it — SPCS auto-mounts the OAuth token; no manual volume needed |

## License

Internal template. Modify and distribute as needed within your organization.
