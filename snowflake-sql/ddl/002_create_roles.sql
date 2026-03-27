-- ============================================================
-- File: 002_create_roles.sql
-- Purpose: Create three-tier RBAC role hierarchy for React app
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-002
-- ============================================================
-- Hierarchy: SYSADMIN → REACT_APP_ADMIN → REACT_APP_DEVELOPER → REACT_APP_VIEWER
-- ============================================================

USE ROLE SECURITYADMIN;

-- Create roles
CREATE ROLE IF NOT EXISTS REACT_APP_ADMIN
    COMMENT = 'Admin role for React App Template - owns all objects';

CREATE ROLE IF NOT EXISTS REACT_APP_DEVELOPER
    COMMENT = 'Developer role for React App Template - CRUD on tables, deploy services';

CREATE ROLE IF NOT EXISTS REACT_APP_VIEWER
    COMMENT = 'Viewer role for React App Template - read-only access, service endpoint access';

-- Build hierarchy: VIEWER → DEVELOPER → ADMIN → SYSADMIN
GRANT ROLE REACT_APP_VIEWER TO ROLE REACT_APP_DEVELOPER;
GRANT ROLE REACT_APP_DEVELOPER TO ROLE REACT_APP_ADMIN;
GRANT ROLE REACT_APP_ADMIN TO ROLE SYSADMIN;
