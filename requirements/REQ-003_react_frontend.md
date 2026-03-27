# REQ-003: React Frontend

## Summary
Build a React SPA using Vite and TypeScript, served via Nginx, that displays data from the FastAPI backend.

## Business Context
Provides the user-facing interface for the application, served as static files through Nginx for performance.

## Acceptance Criteria
- [ ] React app built with Vite + TypeScript + Tailwind CSS
- [ ] App fetches data from /api/* endpoints (proxied to FastAPI backend)
- [ ] Nginx configuration serves static build and proxies API requests to backend on localhost:8000
- [ ] Dockerfile uses multi-stage build (node:20-alpine build, nginx:alpine serve)
- [ ] Docker image builds successfully for linux/amd64
- [ ] Readiness probe on port 8080 returns 200

## User Stories
| Story ID | As a...   | I want to...                      | So that...                                              |
|----------|-----------|-----------------------------------|---------------------------------------------------------|
| US-006   | user      | a responsive web interface        | I can interact with Snowflake data visually             |
| US-007   | developer | the frontend to be a static SPA   | it can be served efficiently via Nginx                  |

## Dependencies
- REQ-004 (backend must exist for API calls)

## Out of Scope
- Complex UI components
- Charting libraries
- Authentication UI

## Notes
- None
