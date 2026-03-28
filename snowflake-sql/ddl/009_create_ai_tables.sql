-- ============================================================
-- File: 009_create_ai_tables.sql
-- Purpose: AI telemetry tables for query logging and feedback
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

CREATE OR REPLACE TABLE AI_QUERY_LOG (
    id INTEGER AUTOINCREMENT,
    user_name VARCHAR(255) NOT NULL,
    question TEXT NOT NULL,
    agent_name VARCHAR(100),
    response_text TEXT,
    sql_generated TEXT,
    latency_ms INTEGER,
    success BOOLEAN DEFAULT TRUE,
    error_message TEXT,
    created_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Logs every AI query for telemetry and debugging';

CREATE OR REPLACE TABLE AI_FEEDBACK (
    id INTEGER AUTOINCREMENT,
    query_log_id INTEGER NOT NULL,
    rating INTEGER,
    comment TEXT,
    created_at TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'User feedback on AI responses (1-5 rating)';
