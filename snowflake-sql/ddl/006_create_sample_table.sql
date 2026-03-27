-- ============================================================
-- File: 006_create_sample_table.sql
-- Purpose: Create sample table to demonstrate React app querying native data
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-001
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

CREATE OR REPLACE TABLE REACT_APP_DB.PUBLIC.SAMPLE_DATA (
    id NUMBER AUTOINCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    value FLOAT NOT NULL,
    created_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);
