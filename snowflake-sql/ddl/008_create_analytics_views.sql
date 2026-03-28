-- ============================================================
-- File: 008_create_analytics_views.sql
-- Purpose: Analytics views for dashboard, reporting, and Cortex Analyst
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;

-- V_PROJECT_FINANCIALS: Budget vs actual, margin, WIP
CREATE OR REPLACE VIEW V_PROJECT_FINANCIALS AS
SELECT
    p.id AS project_id,
    p.name AS project_name,
    c.name AS customer_name,
    c.segment AS customer_segment,
    p.status,
    p.budget,
    p.actual_cost,
    ROUND(p.budget - p.actual_cost, 2) AS budget_remaining,
    ROUND(CASE WHEN p.budget > 0 THEN (p.budget - p.actual_cost) / p.budget * 100 ELSE 0 END, 1) AS margin_pct,
    COALESCE(j.job_count, 0) AS job_count,
    COALESCE(j.total_revenue, 0) AS total_revenue,
    COALESCE(j.total_labor_cost, 0) AS total_labor_cost,
    COALESCE(j.total_material_cost, 0) AS total_material_cost,
    ROUND(COALESCE(j.total_labor_cost, 0) + COALESCE(j.total_material_cost, 0) - COALESCE(inv.billed_amount, 0), 2) AS wip_amount,
    p.start_date,
    p.end_date,
    ph.phase_count,
    ph.completed_phases
FROM PROJECT p
LEFT JOIN CUSTOMER c ON p.customer_id = c.id
LEFT JOIN (
    SELECT project_id,
           COUNT(*) AS job_count,
           SUM(revenue) AS total_revenue,
           SUM(labor_cost) AS total_labor_cost,
           SUM(material_cost) AS total_material_cost
    FROM JOB WHERE project_id IS NOT NULL GROUP BY project_id
) j ON p.id = j.project_id
LEFT JOIN (
    SELECT project_id, SUM(total_amount) AS billed_amount
    FROM INVOICE WHERE project_id IS NOT NULL AND status IN ('PAID','SENT') GROUP BY project_id
) inv ON p.id = inv.project_id
LEFT JOIN (
    SELECT project_id, COUNT(*) AS phase_count,
           SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_phases
    FROM PROJECT_PHASE GROUP BY project_id
) ph ON p.id = ph.project_id;

-- V_JOB_COSTING: Per-job cost breakdown
CREATE OR REPLACE VIEW V_JOB_COSTING AS
SELECT
    j.id AS job_id, j.job_type, j.status, j.priority,
    j.scheduled_date, j.completed_date,
    c.name AS customer_name, c.segment AS customer_segment,
    t.name AS tech_name, t.specialty AS tech_specialty,
    j.revenue, j.labor_cost, j.material_cost,
    ROUND(j.labor_cost * 0.15, 2) AS overhead_cost,
    ROUND(j.labor_cost + j.material_cost + (j.labor_cost * 0.15), 2) AS total_cost,
    ROUND(j.revenue - (j.labor_cost + j.material_cost + (j.labor_cost * 0.15)), 2) AS gross_profit,
    ROUND(CASE WHEN j.revenue > 0 
          THEN (j.revenue - (j.labor_cost + j.material_cost + (j.labor_cost * 0.15))) / j.revenue * 100 
          ELSE 0 END, 1) AS margin_pct,
    j.estimated_hours, j.actual_hours,
    ROUND(CASE WHEN j.estimated_hours > 0 THEN j.actual_hours / j.estimated_hours * 100 ELSE 0 END, 1) AS hours_efficiency_pct,
    j.project_id, j.notes
FROM JOB j
LEFT JOIN CUSTOMER c ON j.customer_id = c.id
LEFT JOIN TECHNICIAN t ON j.tech_id = t.id;

-- V_TECH_SCORECARD: Tech performance metrics
CREATE OR REPLACE VIEW V_TECH_SCORECARD AS
SELECT
    t.id AS tech_id, t.name AS tech_name, t.specialty, t.hourly_rate, t.status AS tech_status, t.hire_date,
    COALESCE(j.total_jobs, 0) AS total_jobs,
    COALESCE(j.completed_jobs, 0) AS completed_jobs,
    COALESCE(j.callback_jobs, 0) AS callback_jobs,
    ROUND(CASE WHEN j.completed_jobs > 0 THEN j.callback_jobs / j.completed_jobs::FLOAT * 100 ELSE 0 END, 1) AS callback_rate_pct,
    COALESCE(j.total_revenue, 0) AS total_revenue,
    ROUND(COALESCE(j.avg_revenue_per_job, 0), 2) AS avg_revenue_per_job,
    ROUND(COALESCE(j.avg_actual_hours, 0), 1) AS avg_hours_per_job,
    COALESCE(ts.total_hours, 0) AS total_timesheet_hours,
    COALESCE(ts.overtime_hours, 0) AS overtime_hours,
    ROUND(CASE WHEN ts.total_hours > 0 THEN ts.overtime_hours / ts.total_hours * 100 ELSE 0 END, 1) AS overtime_pct
FROM TECHNICIAN t
LEFT JOIN (
    SELECT tech_id, COUNT(*) AS total_jobs,
           SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_jobs,
           SUM(CASE WHEN status = 'CALLBACK' THEN 1 ELSE 0 END) AS callback_jobs,
           SUM(revenue) AS total_revenue, AVG(revenue) AS avg_revenue_per_job, AVG(actual_hours) AS avg_actual_hours
    FROM JOB GROUP BY tech_id
) j ON t.id = j.tech_id
LEFT JOIN (
    SELECT tech_id, SUM(hours) AS total_hours,
           SUM(CASE WHEN is_overtime THEN hours ELSE 0 END) AS overtime_hours
    FROM TIMESHEET_ENTRY GROUP BY tech_id
) ts ON t.id = ts.tech_id;

-- V_INVENTORY_HEALTH: Stock status with consumption rates
CREATE OR REPLACE VIEW V_INVENTORY_HEALTH AS
SELECT
    i.id AS item_id, i.sku, i.name AS item_name, i.category, i.unit_cost,
    i.qty_on_hand, i.reorder_point, i.location,
    CASE WHEN i.qty_on_hand < i.reorder_point THEN TRUE ELSE FALSE END AS below_reorder,
    CASE WHEN i.qty_on_hand = 0 THEN 'OUT_OF_STOCK'
         WHEN i.qty_on_hand < i.reorder_point THEN 'LOW_STOCK'
         WHEN i.qty_on_hand < i.reorder_point * 2 THEN 'ADEQUATE'
         ELSE 'WELL_STOCKED'
    END AS stock_status,
    COALESCE(txn.total_consumed_30d, 0) AS consumed_last_30d,
    COALESCE(txn.total_received_30d, 0) AS received_last_30d,
    COALESCE(txn.total_consumed_90d, 0) AS consumed_last_90d,
    ROUND(CASE WHEN txn.total_consumed_30d > 0 THEN i.qty_on_hand / (txn.total_consumed_30d / 30.0) ELSE 999 END, 0) AS days_of_stock
FROM INVENTORY_ITEM i
LEFT JOIN (
    SELECT item_id,
           SUM(CASE WHEN txn_type = 'CONSUME' AND txn_timestamp >= DATEADD(day, -30, CURRENT_TIMESTAMP()) THEN quantity ELSE 0 END) AS total_consumed_30d,
           SUM(CASE WHEN txn_type = 'RECEIVE' AND txn_timestamp >= DATEADD(day, -30, CURRENT_TIMESTAMP()) THEN quantity ELSE 0 END) AS total_received_30d,
           SUM(CASE WHEN txn_type = 'CONSUME' AND txn_timestamp >= DATEADD(day, -90, CURRENT_TIMESTAMP()) THEN quantity ELSE 0 END) AS total_consumed_90d
    FROM INVENTORY_TXN GROUP BY item_id
) txn ON i.id = txn.item_id;

-- V_REVENUE_DAILY: Daily revenue rollup
CREATE OR REPLACE VIEW V_REVENUE_DAILY AS
SELECT
    j.scheduled_date AS revenue_date,
    COUNT(*) AS job_count,
    SUM(j.revenue) AS total_revenue,
    SUM(j.labor_cost) AS total_labor_cost,
    SUM(j.material_cost) AS total_material_cost,
    SUM(j.revenue) - SUM(j.labor_cost) - SUM(j.material_cost) AS gross_profit,
    ROUND(CASE WHEN SUM(j.revenue) > 0 
          THEN (SUM(j.revenue) - SUM(j.labor_cost) - SUM(j.material_cost)) / SUM(j.revenue) * 100 
          ELSE 0 END, 1) AS margin_pct,
    SUM(CASE WHEN j.job_type = 'INSTALL' THEN j.revenue ELSE 0 END) AS install_revenue,
    SUM(CASE WHEN j.job_type = 'REPAIR' THEN j.revenue ELSE 0 END) AS repair_revenue,
    SUM(CASE WHEN j.job_type = 'MAINTENANCE' THEN j.revenue ELSE 0 END) AS maintenance_revenue,
    SUM(CASE WHEN j.job_type = 'INSPECTION' THEN j.revenue ELSE 0 END) AS inspection_revenue,
    SUM(CASE WHEN j.job_type = 'WARRANTY' THEN j.revenue ELSE 0 END) AS warranty_revenue
FROM JOB j
WHERE j.scheduled_date IS NOT NULL
GROUP BY j.scheduled_date;

-- V_SCHEDULE_BOARD: Upcoming schedule view
CREATE OR REPLACE VIEW V_SCHEDULE_BOARD AS
SELECT
    j.id AS job_id, j.scheduled_date, j.status, j.priority, j.job_type,
    j.estimated_hours, j.actual_hours,
    t.id AS tech_id, t.name AS tech_name, t.specialty AS tech_specialty, t.status AS tech_status,
    c.id AS customer_id, c.name AS customer_name, c.address AS customer_address, c.city AS customer_city,
    j.notes
FROM JOB j
LEFT JOIN TECHNICIAN t ON j.tech_id = t.id
LEFT JOIN CUSTOMER c ON j.customer_id = c.id
WHERE j.status IN ('SCHEDULED','IN_PROGRESS');
