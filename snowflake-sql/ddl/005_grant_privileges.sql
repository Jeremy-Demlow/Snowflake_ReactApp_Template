-- ============================================================
-- File: 005_grant_privileges.sql
-- Purpose: Grant all privileges to the RBAC role hierarchy
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-002
-- ============================================================

-- ============================================================
-- REACT_APP_ADMIN grants (owns everything)
-- ============================================================
USE ROLE ACCOUNTADMIN;

-- Transfer database ownership to ADMIN role
GRANT OWNERSHIP ON DATABASE REACT_APP_DB TO ROLE REACT_APP_ADMIN COPY CURRENT GRANTS;
GRANT OWNERSHIP ON SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_ADMIN COPY CURRENT GRANTS;

-- Compute pool
GRANT USAGE ON COMPUTE POOL REACT_APP_POOL TO ROLE REACT_APP_ADMIN;
GRANT MONITOR ON COMPUTE POOL REACT_APP_POOL TO ROLE REACT_APP_ADMIN;

-- Service endpoint binding (required to create services with public endpoints)
GRANT BIND SERVICE ENDPOINT ON ACCOUNT TO ROLE REACT_APP_ADMIN;

-- Image repository and stage (owned via schema ownership)

-- ============================================================
-- REACT_APP_DEVELOPER grants (build and deploy)
-- ============================================================
USE ROLE REACT_APP_ADMIN;

-- Database and schema access
GRANT USAGE ON DATABASE REACT_APP_DB TO ROLE REACT_APP_DEVELOPER;
GRANT USAGE ON SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_DEVELOPER;

-- Table privileges (CRUD)
GRANT CREATE TABLE ON SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_DEVELOPER;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_DEVELOPER;
GRANT SELECT, INSERT, UPDATE, DELETE ON FUTURE TABLES IN SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_DEVELOPER;

-- Image repository (read for pulling images)
GRANT READ ON IMAGE REPOSITORY REACT_APP_DB.PUBLIC.REACT_APP_REPO TO ROLE REACT_APP_DEVELOPER;

-- Stage access (read/write for uploading specs)
GRANT READ, WRITE ON STAGE REACT_APP_DB.PUBLIC.REACT_APP_STAGE TO ROLE REACT_APP_DEVELOPER;

-- Compute pool usage
GRANT USAGE ON COMPUTE POOL REACT_APP_POOL TO ROLE REACT_APP_DEVELOPER;

-- Service management
GRANT CREATE SERVICE ON SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_DEVELOPER;

-- ============================================================
-- REACT_APP_VIEWER grants (read-only + endpoint access)
-- ============================================================

-- Database and schema access
GRANT USAGE ON DATABASE REACT_APP_DB TO ROLE REACT_APP_VIEWER;
GRANT USAGE ON SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_VIEWER;

-- Read-only on tables
GRANT SELECT ON ALL TABLES IN SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_VIEWER;
GRANT SELECT ON FUTURE TABLES IN SCHEMA REACT_APP_DB.PUBLIC TO ROLE REACT_APP_VIEWER;

-- ============================================================
-- Grant ADMIN role to current user for convenience
-- ============================================================
USE ROLE ACCOUNTADMIN;
GRANT ROLE REACT_APP_ADMIN TO USER JDEMLOW;
