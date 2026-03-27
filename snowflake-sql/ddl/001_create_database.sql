-- ============================================================
-- File: 001_create_database.sql
-- Purpose: Create the database and schema for the React app
-- Author: JDEMLOW
-- Date: 2026-03-27
-- Requirement: REQ-001
-- ============================================================

USE ROLE ACCOUNTADMIN;

CREATE DATABASE IF NOT EXISTS REACT_APP_DB;

USE DATABASE REACT_APP_DB;

CREATE SCHEMA IF NOT EXISTS REACT_APP_DB.PUBLIC;
