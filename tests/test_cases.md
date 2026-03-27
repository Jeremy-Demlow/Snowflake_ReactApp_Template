# Test Cases

All test cases, linked to requirements. Each requirement must have at least one test case.

## Status Key
- **Pass** — Test passes as expected
- **Fail** — Test does not pass
- **Blocked** — Cannot test due to dependency
- **Not Run** — Has not been executed yet

---

## REQ-001: SPCS Infrastructure

| Test ID | Description | Type | Steps | Expected Result | Actual Result | Status | Date |
|---------|-------------|------|-------|-----------------|---------------|--------|------|
| TC-001 | Database exists | SQL | `SHOW DATABASES LIKE 'REACT_APP_DB'` | Returns 1 row | | Not Run | |
| TC-002 | Compute pool exists | SQL | `SHOW COMPUTE POOLS LIKE 'REACT_APP_POOL'` | Returns 1 row with CPU_X64_XS instance family | | Not Run | |
| TC-003 | Image repository exists | SQL | `SHOW IMAGE REPOSITORIES IN SCHEMA REACT_APP_DB.PUBLIC` | Returns REACT_APP_REPO | | Not Run | |
| TC-004 | Internal stage exists | SQL | `SHOW STAGES IN SCHEMA REACT_APP_DB.PUBLIC` | Returns REACT_APP_STAGE | | Not Run | |
| TC-005 | Sample table exists with data | SQL | `SELECT COUNT(*) FROM REACT_APP_DB.PUBLIC.SAMPLE_DATA` | Returns count > 0 | | Not Run | |
| TC-006 | Sample table has correct schema | SQL | `DESCRIBE TABLE REACT_APP_DB.PUBLIC.SAMPLE_DATA` | Has columns: id, name, category, value, created_at | | Not Run | |

---

## REQ-002: Role-Based Access Control

| Test ID | Description | Type | Steps | Expected Result | Actual Result | Status | Date |
|---------|-------------|------|-------|-----------------|---------------|--------|------|
| TC-007 | REACT_APP_ADMIN role exists | SQL | `SHOW ROLES LIKE 'REACT_APP_ADMIN'` | Returns 1 row | | Not Run | |
| TC-008 | REACT_APP_DEVELOPER role exists | SQL | `SHOW ROLES LIKE 'REACT_APP_DEVELOPER'` | Returns 1 row | | Not Run | |
| TC-009 | REACT_APP_VIEWER role exists | SQL | `SHOW ROLES LIKE 'REACT_APP_VIEWER'` | Returns 1 row | | Not Run | |
| TC-010 | Role hierarchy: DEVELOPER granted to ADMIN | SQL | `SHOW GRANTS OF ROLE REACT_APP_DEVELOPER` | Shows grant to REACT_APP_ADMIN | | Not Run | |
| TC-011 | Role hierarchy: VIEWER granted to DEVELOPER | SQL | `SHOW GRANTS OF ROLE REACT_APP_VIEWER` | Shows grant to REACT_APP_DEVELOPER | | Not Run | |
| TC-012 | Role hierarchy: ADMIN granted to SYSADMIN | SQL | `SHOW GRANTS OF ROLE REACT_APP_ADMIN` | Shows grant to SYSADMIN | | Not Run | |
| TC-013 | VIEWER can SELECT sample data | SQL | `USE ROLE REACT_APP_VIEWER; SELECT * FROM REACT_APP_DB.PUBLIC.SAMPLE_DATA LIMIT 1` | Returns data without error | | Not Run | |
| TC-014 | ADMIN has BIND SERVICE ENDPOINT | SQL | `SHOW GRANTS TO ROLE REACT_APP_ADMIN` | Shows BIND SERVICE ENDPOINT on ACCOUNT | | Not Run | |

---

## REQ-003: React Frontend

| Test ID | Description | Type | Steps | Expected Result | Actual Result | Status | Date |
|---------|-------------|------|-------|-----------------|---------------|--------|------|
| TC-015 | Frontend Docker image builds | Manual | `docker build --platform linux/amd64 -t react-app-frontend:latest ./frontend` | Build succeeds without errors | | Not Run | |
| TC-016 | Nginx serves static files | Manual | Run container, curl http://localhost:8080/ | Returns HTML with React app | | Not Run | |
| TC-017 | Nginx proxies /api/ to backend | Manual | Run both containers, curl http://localhost:8080/api/health | Returns 200 from FastAPI backend | | Not Run | |
| TC-018 | React app renders data table | Manual | Open http://localhost:8080 in browser | Shows data table with Snowflake data | | Not Run | |

---

## REQ-004: FastAPI Backend

| Test ID | Description | Type | Steps | Expected Result | Actual Result | Status | Date |
|---------|-------------|------|-------|-----------------|---------------|--------|------|
| TC-019 | Backend Docker image builds | Manual | `docker build --platform linux/amd64 -t react-app-backend:latest ./python` | Build succeeds without errors | | Not Run | |
| TC-020 | Health endpoint responds | Manual | `curl http://localhost:8000/health` | Returns `{"status": "healthy"}` with 200 | | Not Run | |
| TC-021 | Data endpoint returns JSON | Manual | `curl http://localhost:8000/api/data` | Returns JSON array from SAMPLE_DATA table | | Not Run | |
| TC-022 | Backend detects SPCS environment | Manual | Mount fake token file, start backend | Logs "Connecting with OAuth token" | | Not Run | |
| TC-023 | Backend uses env vars for local dev | Manual | Set SNOWFLAKE_* env vars, start backend | Connects using env var credentials | | Not Run | |

---

## REQ-005: Docker & SPCS Deployment

| Test ID | Description | Type | Steps | Expected Result | Actual Result | Status | Date |
|---------|-------------|------|-------|-----------------|---------------|--------|------|
| TC-024 | docker-compose starts both containers | Manual | `docker compose up` | Both containers start, frontend on 8080, backend on 8000 | | Not Run | |
| TC-025 | Service spec YAML is valid | SQL | Upload to stage, CREATE SERVICE with spec | Service creates without YAML parse error | | Not Run | |
| TC-026 | SPCS service starts and becomes ready | SQL | `SELECT SYSTEM$GET_SERVICE_STATUS('REACT_APP_SERVICE')` | All containers show status READY | | Not Run | |
| TC-027 | Public endpoint accessible | Manual | `SHOW ENDPOINTS IN SERVICE REACT_APP_SERVICE` then browse ingress_url | React app loads in browser | | Not Run | |
| TC-028 | Makefile targets work | Manual | Run `make build`, `make status` | Commands execute without error | | Not Run | |
| TC-029 | Teardown cleans up | SQL | Run teardown.sql, then SHOW SERVICES | Service no longer exists | | Not Run | |

---
