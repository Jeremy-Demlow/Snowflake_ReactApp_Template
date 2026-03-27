# Architecture

## Overview
A template React application deployed on Snowpark Container Services (SPCS). The app uses a two-container architecture: a React frontend served via Nginx and a Python FastAPI backend that queries native Snowflake tables. The entire stack runs inside Snowflake's compute infrastructure with OAuth-based authentication.

## Tech Stack
| Layer        | Technology              | Notes                                      |
|-------------|------------------------|--------------------------------------------|
| Frontend    | React + Vite + TypeScript | Single-page app, Tailwind CSS for styling |
| Web Server  | Nginx                   | Serves static React build, proxies /api/* to backend |
| Backend     | Python 3.11 + FastAPI   | Async API, Pydantic models, Uvicorn server |
| Data        | Snowflake               | Native tables, queried via snowflake-connector-python |
| Auth        | SPCS OAuth              | Token at /snowflake/session/token, Sf-Context-Current-User header |
| Compute     | SPCS (CPU_X64_XS)       | Compute pool: REACT_APP_POOL              |
| Container   | Docker (linux/amd64)    | Multi-stage builds for both containers     |
| AI Agent    | Cortex Code             | Development and deployment automation      |

## Key Design Decisions

### Two-Container Architecture
- **Date:** 2026-03-27
- **Decision:** Separate React frontend (Nginx) and Python FastAPI backend as two containers in one SPCS service
- **Rationale:** Python ecosystem is stronger for data work and Snowflake integration. Nginx handles static file serving efficiently. Both containers share a network interface in SPCS, so internal communication uses localhost (no CSRF issues).
- **Alternatives considered:** Single Next.js container (simpler but locks into JS for backend), three-container with reverse proxy (unnecessary since Nginx already proxies)

### FastAPI over Flask
- **Date:** 2026-03-27
- **Decision:** Use FastAPI instead of Flask for the Python backend
- **Rationale:** Async support, automatic OpenAPI docs, Pydantic validation, type hints, better performance with Uvicorn
- **Alternatives considered:** Flask (simpler but lacks async and auto-docs), Django REST (too heavy for this use case)

### Vite over Next.js for Frontend
- **Date:** 2026-03-27
- **Decision:** Use Vite + React for the frontend instead of Next.js
- **Rationale:** The frontend is a pure SPA served as static files via Nginx. No SSR needed. Vite is lighter, faster to build, and the backend is Python (not Node). Next.js would add unnecessary Node runtime complexity.
- **Alternatives considered:** Next.js (adds SSR capability but requires Node runtime in the container), Create React App (deprecated)

## Data Flow
```
User Browser
    |
    v
SPCS Public Endpoint (port 8080)
    |
    v
Nginx (frontend container)
    |-- Static files (React SPA) --> served directly
    |-- /api/* requests --> proxy_pass to localhost:8000
                                |
                                v
                    FastAPI (backend container, port 8000)
                                |
                                v
                    Snowflake (via OAuth token)
                        |
                        v
                    REACT_APP_DB.PUBLIC.* tables
```

## Patterns and Conventions
- **RBAC:** Three-tier role hierarchy (ADMIN > DEVELOPER > VIEWER), all granted up to SYSADMIN
- **API:** All endpoints under `/api/` prefix, versioned if needed (`/api/v1/`)
- **Config:** Environment variables for all Snowflake connection params, no hardcoded values
- **Docker:** Multi-stage builds, linux/amd64 platform, non-root users in production
- **Naming:** lowercase identifiers in SQL, snake_case in Python, PascalCase React components

## Environment Setup
- Snowflake connection: myconnection
- Database: REACT_APP_DB
- Schema: PUBLIC
- Warehouse: REACT_APP_WH (or existing warehouse)
- Role: REACT_APP_ADMIN (owner), REACT_APP_DEVELOPER, REACT_APP_VIEWER
- Compute Pool: REACT_APP_POOL (CPU_X64_XS, 1-2 nodes)
- Image Repository: REACT_APP_DB.PUBLIC.REACT_APP_REPO

## Container Details

### Frontend Container
- **Image:** react-app-frontend
- **Base:** nginx:alpine
- **Port:** 8080
- **Build:** Multi-stage (node:20-alpine for build, nginx:alpine for serve)
- **Readiness:** HTTP GET / on port 8080

### Backend Container
- **Image:** react-app-backend
- **Base:** python:3.11-slim
- **Port:** 8000
- **Runtime:** Uvicorn with FastAPI
- **Readiness:** HTTP GET /health on port 8000
- **Auth:** Reads OAuth token from /snowflake/session/token (SPCS volume mount)
