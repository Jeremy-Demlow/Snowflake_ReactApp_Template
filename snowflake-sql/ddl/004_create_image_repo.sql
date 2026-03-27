-- ============================================================
-- File: 004_create_image_repo.sql
-- Purpose: Create image repository and internal stage for SPCS
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-001
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

-- Image repository for Docker images
CREATE IMAGE REPOSITORY IF NOT EXISTS REACT_APP_DB.PUBLIC.REACT_APP_REPO
    COMMENT = 'Container image repository for React App Template';

-- Internal stage for service specification files
CREATE STAGE IF NOT EXISTS REACT_APP_DB.PUBLIC.REACT_APP_STAGE
    COMMENT = 'Internal stage for SPCS service specification YAML files';
