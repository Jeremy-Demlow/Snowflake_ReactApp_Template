-- ============================================================
-- File: 001_load_sample_data.sql
-- Purpose: Load sample data into SAMPLE_DATA table for demo purposes
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-001
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

INSERT INTO REACT_APP_DB.PUBLIC.SAMPLE_DATA (name, category, value)
VALUES
    ('Widget Alpha', 'Hardware', 29.99),
    ('Widget Beta', 'Hardware', 49.99),
    ('Widget Gamma', 'Hardware', 19.99),
    ('Service Plan Basic', 'Services', 9.99),
    ('Service Plan Pro', 'Services', 29.99),
    ('Service Plan Enterprise', 'Services', 99.99),
    ('License Standard', 'Software', 149.99),
    ('License Premium', 'Software', 299.99),
    ('License Ultimate', 'Software', 499.99),
    ('Accessory Pack A', 'Accessories', 14.99),
    ('Accessory Pack B', 'Accessories', 24.99),
    ('Accessory Pack C', 'Accessories', 34.99),
    ('Training Intro', 'Training', 199.99),
    ('Training Advanced', 'Training', 399.99),
    ('Training Certification', 'Training', 599.99);
