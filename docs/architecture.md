# Architecture

## Overview
Atlas Field Service Platform — a Cortex-powered field service management app deployed on Snowpark Container Services (SPCS). Two-container architecture: React frontend (Nginx) + Python FastAPI backend, with Snowflake Cortex Agent for AI-powered analytics.

## Tech Stack
| Layer | Technology | Notes |
|-------|-----------|-------|
| Frontend | React 18 + Vite + TypeScript + Tailwind CSS | SPA with sidebar layout, react-router-dom for pages |
| Web Server | Nginx | Serves static React build, proxies /api/* to backend |
| Backend | Python 3.11 + FastAPI | Domain API + Cortex Agent proxy, Pydantic models |
| AI | Snowflake Cortex Agent + Semantic View | NL→SQL via Cortex Analyst, orchestrated by Agent |
| Data | Snowflake | 12 domain tables + analytics views (~1M+ rows) |
| Auth | SPCS OAuth | Token at /snowflake/session/token, Sf-Context-Current-User header |
| Compute | SPCS (CPU_X64_XS) | Compute pool: REACT_APP_POOL |
| Container | Docker (linux/amd64) | Multi-stage builds |

## Architecture Diagram
```
┌─────────────────────────────────────────────────────────────────┐
│                        SPCS Service                              │
│                                                                  │
│  ┌────────────────────┐         ┌─────────────────────────────┐ │
│  │  Frontend (Nginx)   │         │  Backend (FastAPI)           │ │
│  │  React + Tailwind   │──/api/──│                              │ │
│  │  Sidebar layout     │         │  domain_router.py            │ │
│  │  Floating AI widget │         │  → /api/jobs, /projects, etc │ │
│  │  Full-page AI chat  │         │                              │ │
│  │  Dashboard + CRUD   │         │  ai_router.py                │ │
│  │  :8080              │         │  → /api/ai/agents/*/messages │ │
│  └────────────────────┘         │  → proxies to Cortex REST    │ │
│                                  │  :8000                       │ │
│                                  └──────────────┬──────────────┘ │
│                                                  │                │
└──────────────────────────────────────────────────┼────────────────┘
                                                   │
                              ┌─────────────────────┴────────────────┐
                              │            Snowflake                  │
                              │                                       │
                              │  Domain Tables (12)   Analytics Views  │
                              │  Semantic View        Cortex Agent     │
                              │  AI Telemetry         REACT_APP_WH     │
                              └───────────────────────────────────────┘
```

## Key Design Decisions

### Cortex Agent (not raw Analyst)
- **Decision:** Use CREATE AGENT with Cortex Analyst as a tool, not call Analyst REST API directly
- **Rationale:** Agent handles orchestration, tool selection, multi-turn reasoning. We just proxy requests. Can add Cortex Search and custom tools later without app code changes.

### Semantic View (not YAML on stage)
- **Decision:** Use CREATE SEMANTIC VIEW in Snowflake rather than YAML file on stage
- **Rationale:** First-class Snowflake object, versioned, discoverable via SHOW/DESCRIBE. COMMENTs and SYNONYMS teach the AI to write correct SQL.

### FastAPI as Cortex Proxy
- **Decision:** FastAPI proxies to Cortex Agents REST API (pattern from ex_cortex_agent_widget)
- **Rationale:** SPCS OAuth token must be injected server-side. Frontend can't call Cortex directly. SSE streaming proxied through FastAPI.
- **API:** POST /api/ai/agents/{name}/messages → https://{host}/api/v2/databases/{db}/schemas/{schema}/agents/{name}:run

### Sidebar + Content Layout
- **Decision:** Left sidebar nav with collapsible navigation
- **Pages:** Dashboard, Jobs, Projects, Inventory, Schedule, Technicians, AI Chat

### AI Chat: Floating Widget + Dedicated Page
- **Decision:** Both surfaces — floating button (every page) + full /ai-chat page
- **Rationale:** Quick questions from any page via widget, deep analysis via full page

### Table UX: CRUD + AI Actions
- **Decision:** Mix of read-only tables, interactive CRUD forms, and AI action buttons
- **AI Actions:** "Explain this", "Why is this late?", "Compare to average" — buttons that invoke the Cortex Agent with context

### Two-Container Architecture
- **Date:** 2026-03-27
- **Decision:** Separate React frontend (Nginx) and Python FastAPI backend in one SPCS service
- **Rationale:** Python is stronger for Snowflake + Cortex integration. Nginx serves static files efficiently. Shared network in SPCS = localhost proxy.

### FastAPI over Flask
- **Rationale:** Async support, SSE streaming, Pydantic validation, auto OpenAPI docs, type hints

### Vite over Next.js
- **Rationale:** Pure SPA, no SSR needed, no Node runtime in prod. Lighter, faster.

## Data Flow

### Domain API
```
Browser → Nginx → FastAPI domain_router → snowflake_client.py → Snowflake tables/views
```

### AI Chat
```
Browser → Nginx → FastAPI ai_router → cortex_client.py → Cortex Agents REST API → Cortex Agent → Semantic View → Snowflake warehouse → SQL results → streamed back via SSE
```

### Auth
```
SPCS auto-mounts OAuth token at /snowflake/session/token
Nginx forwards Sf-Context-Current-User header to FastAPI
FastAPI uses token for all Snowflake + Cortex API calls
```

## Patterns and Conventions
- **RBAC:** Three-tier (ADMIN > DEVELOPER > VIEWER), all chain to SYSADMIN
- **API:** /api/ prefix, routers for domain and AI, Pydantic request/response models
- **Config:** Environment variables for all connection params, no hardcoded values
- **Docker:** Multi-stage builds, linux/amd64, non-root users
- **Naming:** lowercase SQL identifiers, snake_case Python, PascalCase React
- **AI:** Rich COMMENTs in Semantic View = instructions to the agent. SYNONYMS for business terms. Verified queries for accuracy.

## Environment
- Connection: myconnection
- Database: REACT_APP_DB
- Schema: PUBLIC
- Warehouse: REACT_APP_WH (XSMALL, auto-suspend 60s)
- Compute Pool: REACT_APP_POOL (CPU_X64_XS, 1-2 nodes)
- Image Repository: REACT_APP_DB.PUBLIC.REACT_APP_REPO
- Roles: REACT_APP_ADMIN (owner) → REACT_APP_DEVELOPER → REACT_APP_VIEWER
- Cortex Agent: FIELD_SERVICE_AGENT
- Semantic View: FIELD_SERVICE_SEMANTIC_VIEW
