-- ============================================================
-- File: [filename].sql
-- Purpose: [what this script does]
-- Author: [name]
-- Date: [YYYY-MM-DD]
-- Requirement: [REQ-NNN]
-- ============================================================

-- Replace placeholders with your actual database/schema/object names

CREATE OR REPLACE TABLE ${DATABASE}.${SCHEMA}.example_table (
    id NUMBER AUTOINCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);
