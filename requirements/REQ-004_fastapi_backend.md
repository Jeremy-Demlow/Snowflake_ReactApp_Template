# REQ-004: FastAPI Backend

## Summary
Build a Python FastAPI backend that connects to Snowflake via OAuth in SPCS and serves data through REST endpoints.

## Business Context
The backend provides the data layer, querying native Snowflake tables and returning results to the React frontend.

## Acceptance Criteria
- [ ] FastAPI app with /health endpoint (returns 200)
- [ ] /api/data endpoint queries REACT_APP_DB.PUBLIC.SAMPLE_DATA and returns JSON
- [ ] Snowflake connection uses OAuth token from /snowflake/session/token when in SPCS
- [ ] Snowflake connection falls back to environment variables for local development
- [ ] Pydantic settings for all configuration (database, schema, warehouse, role)
- [ ] Dockerfile based on python:3.11-slim, runs Uvicorn on port 8000
- [ ] Docker image builds successfully for linux/amd64

## User Stories
| Story ID | As a... | I want to... | So that... |
|----------|---------|-------------|------------|
| US-008   | frontend | a REST API that returns Snowflake data as JSON | I can render it in the UI |
| US-009   | developer | the backend to auto-detect SPCS vs local environment | I can develop locally and deploy seamlessly |

## Dependencies
- REQ-001 (database and tables must exist)

## Out of Scope
- Write endpoints
- Complex business logic
- Caching layer

## Notes
- None
