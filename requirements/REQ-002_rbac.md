# REQ-002: Role-Based Access Control

## Summary
Create a three-tier role hierarchy for managing access to the React app and its Snowflake objects.

## Business Context
Proper RBAC ensures least-privilege access and enables safe multi-user access to the deployed application.

## Acceptance Criteria
- [ ] Role REACT_APP_ADMIN exists, owns all objects, granted to SYSADMIN
- [ ] Role REACT_APP_DEVELOPER exists, can CRUD tables and deploy services, granted to REACT_APP_ADMIN
- [ ] Role REACT_APP_VIEWER exists, has SELECT on tables and service endpoint access, granted to REACT_APP_DEVELOPER
- [ ] All roles have appropriate DATABASE and SCHEMA USAGE grants
- [ ] BIND SERVICE ENDPOINT granted to REACT_APP_ADMIN
- [ ] Users can be granted REACT_APP_VIEWER to access the app

## User Stories
| Story ID | As a... | I want to...        | So that...                                                          |
|----------|---------|---------------------|---------------------------------------------------------------------|
| US-004   | admin   | a role hierarchy    | access is governed by least privilege                               |
| US-005   | viewer  | to access the React app endpoint | I can use the application without elevated privileges |

## Dependencies
- REQ-001 (database must exist first)

## Out of Scope
- Row-level security
- Data masking policies

## Notes
- None
