-- ============================================================
-- File: deploy.sql
-- Purpose: Deploy React app service to SPCS
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-005
-- ============================================================
-- Prerequisites:
--   1. Run all DDL scripts in snowflake-sql/ddl/ (001-006)
--   2. Run DML script snowflake-sql/dml/001_load_sample_data.sql
--   3. Push Docker images to REACT_APP_DB.PUBLIC.REACT_APP_REPO
--   4. Upload service-spec.yaml to @REACT_APP_DB.PUBLIC.REACT_APP_STAGE
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

CREATE SERVICE IF NOT EXISTS REACT_APP_DB.PUBLIC.REACT_APP_SERVICE
    IN COMPUTE POOL REACT_APP_POOL
    FROM @REACT_APP_DB.PUBLIC.REACT_APP_STAGE
    SPECIFICATION_FILE = 'service-spec.yaml'
    MIN_INSTANCES = 1
    MAX_INSTANCES = 1
    AUTO_RESUME = TRUE
    COMMENT = 'React App Template - two-container service (React frontend + FastAPI backend)';

-- Grant service endpoint access to VIEWER role
GRANT SERVICE ROLE REACT_APP_DB.PUBLIC.REACT_APP_SERVICE!APP_USER TO ROLE REACT_APP_VIEWER;

-- Check service status
SELECT SYSTEM$GET_SERVICE_STATUS('REACT_APP_DB.PUBLIC.REACT_APP_SERVICE');

-- Get public endpoint URL
SHOW ENDPOINTS IN SERVICE REACT_APP_DB.PUBLIC.REACT_APP_SERVICE;
