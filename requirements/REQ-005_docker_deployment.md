# REQ-005: Docker & SPCS Deployment

## Summary
Create SPCS service specification and deployment tooling for the two-container React + FastAPI application.

## Business Context
Enables the containerized application to run inside Snowflake with proper networking, auth, and endpoint exposure.

## Acceptance Criteria
- [ ] Service spec YAML defines two containers (frontend on 8080, backend on 8000)
- [ ] Public endpoint on port 8080 (Nginx/React)
- [ ] OAuth token volume mounted for backend Snowflake auth
- [ ] Readiness probes configured for both containers
- [ ] deploy.sql creates the service in REACT_APP_POOL
- [ ] teardown.sql drops the service cleanly
- [ ] Makefile with targets: build, push, deploy, status, logs, teardown
- [ ] docker-compose.yaml for local development

## User Stories
| Story ID | As a... | I want to... | So that... |
|----------|---------|-------------|------------|
| US-010   | developer | a one-command deployment | I can deploy the app to SPCS quickly |
| US-011   | operator | service status and log commands | I can monitor the running application |

## Dependencies
- REQ-001 (SPCS infrastructure)
- REQ-002 (role-based access control)
- REQ-003 (React frontend)
- REQ-004 (FastAPI backend)

## Out of Scope
- CI/CD pipeline
- Blue-green deployments
- External access integrations

## Notes
- None
