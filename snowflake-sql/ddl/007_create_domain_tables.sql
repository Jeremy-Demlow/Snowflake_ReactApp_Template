-- ============================================================
-- File: 007_create_domain_tables.sql
-- Purpose: Create field service management domain tables
-- Author: JDEMLOW
-- Date: 2026-03-28
-- Requirement: ServiceTitan Parity + AI/Cortex Architecture
-- ============================================================
-- Run as REACT_APP_ADMIN to own all objects

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;
USE WAREHOUSE REACT_APP_WH;

-- ============================================================
-- CUSTOMER
-- ============================================================
CREATE TABLE IF NOT EXISTS CUSTOMER (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    name            VARCHAR(255) NOT NULL,
    address         VARCHAR(500),
    city            VARCHAR(100),
    state           VARCHAR(2),
    zip             VARCHAR(10),
    phone           VARCHAR(20),
    email           VARCHAR(255),
    segment         VARCHAR(50),       -- RESIDENTIAL, COMMERCIAL, INDUSTRIAL
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- TECHNICIAN
-- ============================================================
CREATE TABLE IF NOT EXISTS TECHNICIAN (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    name            VARCHAR(255) NOT NULL,
    specialty       VARCHAR(100),      -- HVAC, PLUMBING, ELECTRICAL, GENERAL
    hourly_rate     FLOAT NOT NULL,
    status          VARCHAR(20) DEFAULT 'ACTIVE',  -- ACTIVE, INACTIVE, ON_LEAVE
    hire_date       DATE,
    phone           VARCHAR(20),
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- PROJECT
-- ============================================================
CREATE TABLE IF NOT EXISTS PROJECT (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    customer_id     NUMBER NOT NULL,
    name            VARCHAR(255) NOT NULL,
    description     VARCHAR(1000),
    status          VARCHAR(20) DEFAULT 'ACTIVE',  -- PLANNING, ACTIVE, COMPLETED, ON_HOLD, CANCELLED
    budget          FLOAT,
    actual_cost     FLOAT DEFAULT 0,
    start_date      DATE,
    end_date        DATE,
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- PROJECT_PHASE
-- ============================================================
CREATE TABLE IF NOT EXISTS PROJECT_PHASE (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    project_id      NUMBER NOT NULL,
    name            VARCHAR(255) NOT NULL,
    budget          FLOAT,
    actual_cost     FLOAT DEFAULT 0,
    status          VARCHAR(20) DEFAULT 'PENDING',  -- PENDING, IN_PROGRESS, COMPLETED
    start_date      DATE,
    end_date        DATE,
    sort_order      NUMBER DEFAULT 0
);

-- ============================================================
-- JOB
-- ============================================================
CREATE TABLE IF NOT EXISTS JOB (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    project_id      NUMBER,
    tech_id         NUMBER NOT NULL,
    customer_id     NUMBER NOT NULL,
    phase_id        NUMBER,
    job_type        VARCHAR(50) NOT NULL,  -- INSTALL, REPAIR, MAINTENANCE, INSPECTION, WARRANTY
    status          VARCHAR(20) DEFAULT 'SCHEDULED',  -- SCHEDULED, IN_PROGRESS, COMPLETED, CANCELLED, CALLBACK
    priority        VARCHAR(10) DEFAULT 'NORMAL',  -- LOW, NORMAL, HIGH, EMERGENCY
    scheduled_date  DATE NOT NULL,
    completed_date  DATE,
    estimated_hours FLOAT,
    actual_hours    FLOAT,
    revenue         FLOAT DEFAULT 0,
    labor_cost      FLOAT DEFAULT 0,
    material_cost   FLOAT DEFAULT 0,
    notes           VARCHAR(2000),
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- JOB_EVENT
-- ============================================================
CREATE TABLE IF NOT EXISTS JOB_EVENT (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    job_id          NUMBER NOT NULL,
    event_type      VARCHAR(30) NOT NULL,  -- DISPATCHED, EN_ROUTE, ARRIVED, STARTED, PAUSED, COMPLETED, RESCHEDULED, CALLBACK
    event_timestamp TIMESTAMP_NTZ NOT NULL,
    notes           VARCHAR(1000),
    created_by      VARCHAR(100)
);

-- ============================================================
-- TIMESHEET_ENTRY
-- ============================================================
CREATE TABLE IF NOT EXISTS TIMESHEET_ENTRY (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    tech_id         NUMBER NOT NULL,
    job_id          NUMBER,
    entry_date      DATE NOT NULL,
    hours           FLOAT NOT NULL,
    code            VARCHAR(20) NOT NULL,  -- WRENCH, DRIVE, VENDOR_RUN, ADMIN, TRAINING, PTO
    is_overtime     BOOLEAN DEFAULT FALSE,
    cost            FLOAT NOT NULL,
    signed_off      BOOLEAN DEFAULT FALSE,
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- INVENTORY_ITEM
-- ============================================================
CREATE TABLE IF NOT EXISTS INVENTORY_ITEM (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    sku             VARCHAR(50) NOT NULL,
    name            VARCHAR(255) NOT NULL,
    category        VARCHAR(100),      -- PARTS, EQUIPMENT, CONSUMABLES, TOOLS
    unit_cost       FLOAT NOT NULL,
    qty_on_hand     NUMBER DEFAULT 0,
    reorder_point   NUMBER DEFAULT 10,
    location        VARCHAR(100),      -- WAREHOUSE, TRUCK_01, TRUCK_02, etc.
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- INVENTORY_TXN
-- ============================================================
CREATE TABLE IF NOT EXISTS INVENTORY_TXN (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    item_id         NUMBER NOT NULL,
    job_id          NUMBER,
    txn_type        VARCHAR(20) NOT NULL,  -- CONSUME, RECEIVE, TRANSFER, ADJUST, RETURN
    quantity        NUMBER NOT NULL,
    unit_cost       FLOAT,
    txn_timestamp   TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    notes           VARCHAR(500)
);

-- ============================================================
-- PRICEBOOK_ITEM
-- ============================================================
CREATE TABLE IF NOT EXISTS PRICEBOOK_ITEM (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    name            VARCHAR(255) NOT NULL,
    category        VARCHAR(100),      -- LABOR, EQUIPMENT, MATERIAL, SERVICE_FEE
    description     VARCHAR(1000),
    unit_price      FLOAT NOT NULL,
    cost            FLOAT NOT NULL,
    markup_pct      FLOAT,
    tier            VARCHAR(20) DEFAULT 'STANDARD',  -- ECONOMY, STANDARD, PREMIUM
    active          BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- INVOICE
-- ============================================================
CREATE TABLE IF NOT EXISTS INVOICE (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    project_id      NUMBER,
    job_id          NUMBER,
    customer_id     NUMBER NOT NULL,
    invoice_number  VARCHAR(20) NOT NULL,
    amount          FLOAT NOT NULL,
    tax_amount      FLOAT DEFAULT 0,
    total_amount    FLOAT NOT NULL,
    status          VARCHAR(20) DEFAULT 'DRAFT',  -- DRAFT, SENT, PAID, OVERDUE, VOID
    issued_date     DATE,
    due_date        DATE,
    paid_date       DATE,
    created_at      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================
-- INVOICE_LINE
-- ============================================================
CREATE TABLE IF NOT EXISTS INVOICE_LINE (
    id              NUMBER AUTOINCREMENT PRIMARY KEY,
    invoice_id      NUMBER NOT NULL,
    description     VARCHAR(500) NOT NULL,
    quantity        FLOAT DEFAULT 1,
    unit_price      FLOAT NOT NULL,
    amount          FLOAT NOT NULL,
    line_type       VARCHAR(20)  -- LABOR, MATERIAL, EQUIPMENT, SERVICE_FEE, DISCOUNT
);
