# Development Notes

Running log of decisions, findings, and progress. Newest entries at the top.

---

## 2026-03-27 — Snowflake Infrastructure Deployed

- All Snowflake objects created and verified:
  - Database: REACT_APP_DB (owned by REACT_APP_ADMIN)
  - Compute Pool: REACT_APP_POOL (CPU_X64_XS, 1-2 nodes, auto-suspend 600s, currently IDLE)
  - Image Repository: REACT_APP_DB.PUBLIC.REACT_APP_REPO
  - Stage: REACT_APP_DB.PUBLIC.REACT_APP_STAGE
  - Table: REACT_APP_DB.PUBLIC.SAMPLE_DATA (15 rows)
- RBAC hierarchy confirmed: SYSADMIN > REACT_APP_ADMIN > REACT_APP_DEVELOPER > REACT_APP_VIEWER
- JDEMLOW granted REACT_APP_ADMIN role
- Registry URL: <your-org>-<your-account>.registry.snowflakecomputing.com/react_app_db/public/react_app_repo

---

## 2026-03-27 — Architecture Decisions

- **Two-container architecture chosen:** React frontend (Nginx) + Python FastAPI backend in one SPCS service
- **Why not Next.js fullstack:** User prefers Python for data work; FastAPI is stronger for Snowflake integration, type safety, and scalability than Node.js
- **Why Vite over Next.js:** Pure SPA served as static files via Nginx; no SSR needed; avoids Node runtime in production container
- **Why FastAPI over Flask:** Async support, Pydantic validation, automatic OpenAPI docs, better type hints
- **SPCS auth model:** OAuth token read from /snowflake/session/token volume mount; Sf-Context-Current-User header forwarded by Nginx
- **Single service, two containers:** Containers share network interface in SPCS, so Nginx proxies /api/* to localhost:8000 (no CSRF issues)

---

## 2026-03-27 — Project Kickoff

- Initialized from _Template scaffold
- Removed Streamlit references; replaced with React frontend at frontend/
- Added spcs/ directory for service specification and deployment SQL
- Added Makefile and docker-compose.yaml at project root
- Dependencies noted:
  - Frontend: react, react-dom, vite, typescript, tailwindcss
  - Backend: fastapi, uvicorn, snowflake-connector-python, pydantic-settings
  - Docker: node:20-alpine (build), nginx:alpine (serve), python:3.11-slim (backend)

---

<!-- Add new entries above this line. Format: ## [YYYY-MM-DD] — [Topic] -->
