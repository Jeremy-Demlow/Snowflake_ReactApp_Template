-- ============================================================
-- File: 003_create_compute_pool.sql
-- Purpose: Create dedicated compute pool for React app SPCS service
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-001
-- ============================================================

USE ROLE ACCOUNTADMIN;

CREATE COMPUTE POOL IF NOT EXISTS REACT_APP_POOL
    MIN_NODES = 1
    MAX_NODES = 2
    INSTANCE_FAMILY = CPU_X64_XS
    AUTO_RESUME = TRUE
    AUTO_SUSPEND_SECS = 600
    COMMENT = 'Compute pool for React App Template SPCS service';
