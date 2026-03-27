# User Stories

All user stories for the project, organized by requirement.

## How to Use
- Add stories here as you define requirements
- Each story must link back to a requirement ID
- Each story should have at least one test case in `tests/test_cases.md`

---

## REQ-001: SPCS Infrastructure

| Story ID | As a... | I want to... | So that... | Priority | Status |
|----------|---------|-------------|------------|----------|--------|
| US-001 | developer | a dedicated database and schema | SPCS app objects are isolated | High | To Do |
| US-002 | developer | a compute pool | I can run container services | High | To Do |
| US-003 | developer | an image repository | I can push Docker images | High | To Do |

---

## REQ-002: Role-Based Access Control

| Story ID | As a... | I want to... | So that... | Priority | Status |
|----------|---------|-------------|------------|----------|--------|
| US-004 | admin | a role hierarchy | access is governed by least privilege | High | To Do |
| US-005 | viewer | to access the React app endpoint | I can use the application without elevated privileges | High | To Do |

---

## REQ-003: React Frontend

| Story ID | As a... | I want to... | So that... | Priority | Status |
|----------|---------|-------------|------------|----------|--------|
| US-006 | user | a responsive web interface | I can interact with Snowflake data visually | High | To Do |
| US-007 | developer | the frontend to be a static SPA | it can be served efficiently via Nginx | Medium | To Do |

---

## REQ-004: FastAPI Backend

| Story ID | As a... | I want to... | So that... | Priority | Status |
|----------|---------|-------------|------------|----------|--------|
| US-008 | frontend | a REST API that returns Snowflake data as JSON | I can render it in the UI | High | To Do |
| US-009 | developer | the backend to auto-detect SPCS vs local env | I can develop locally and deploy seamlessly | High | To Do |

---

## REQ-005: Docker & SPCS Deployment

| Story ID | As a... | I want to... | So that... | Priority | Status |
|----------|---------|-------------|------------|----------|--------|
| US-010 | developer | a one-command deployment | I can deploy the app to SPCS quickly | High | To Do |
| US-011 | operator | service status and log commands | I can monitor the running application | Medium | To Do |
