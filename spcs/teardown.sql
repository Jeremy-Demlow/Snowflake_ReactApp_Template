-- ============================================================
-- File: teardown.sql
-- Purpose: Drop React app SPCS service and clean up
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-005
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

-- Drop the service
DROP SERVICE IF EXISTS REACT_APP_DB.PUBLIC.REACT_APP_SERVICE;

-- Verify cleanup
SHOW SERVICES IN SCHEMA REACT_APP_DB.PUBLIC;
