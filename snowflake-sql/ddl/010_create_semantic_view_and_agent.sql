-- ============================================================
-- File: 010_create_semantic_view_and_agent.sql
-- Purpose: Semantic View + Cortex Agent for AI-powered analytics
-- ============================================================

USE ROLE REACT_APP_ADMIN;
USE DATABASE REACT_APP_DB;
USE SCHEMA PUBLIC;
USE WAREHOUSE REACT_APP_WH;

-- ============================================================
-- SEMANTIC VIEW
-- Rich COMMENTs and SYNONYMS teach Cortex Analyst to write correct SQL
-- ============================================================
CREATE OR REPLACE SEMANTIC VIEW FIELD_SERVICE_SEMANTIC_VIEW

  TABLES (
    jobs AS REACT_APP_DB.PUBLIC.JOB
      PRIMARY KEY (ID)
      WITH SYNONYMS ('work orders', 'service calls', 'dispatches', 'tickets')
      COMMENT = 'Individual work orders with revenue and cost breakdown',

    customers AS REACT_APP_DB.PUBLIC.CUSTOMER
      PRIMARY KEY (ID)
      WITH SYNONYMS ('clients', 'accounts', 'property owners')
      COMMENT = 'Clients who receive field service',

    technicians AS REACT_APP_DB.PUBLIC.TECHNICIAN
      PRIMARY KEY (ID)
      WITH SYNONYMS ('techs', 'workers', 'field techs', 'employees')
      COMMENT = 'Field technicians who perform jobs',

    projects AS REACT_APP_DB.PUBLIC.PROJECT
      PRIMARY KEY (ID)
      WITH SYNONYMS ('engagements', 'contracts')
      COMMENT = 'Multi-phase customer engagements with budgets',

    invoices AS REACT_APP_DB.PUBLIC.INVOICE
      PRIMARY KEY (ID)
      WITH SYNONYMS ('bills', 'statements', 'AR')
      COMMENT = 'Billing documents tied to jobs and projects',

    timesheets AS REACT_APP_DB.PUBLIC.TIMESHEET_ENTRY
      PRIMARY KEY (ID)
      WITH SYNONYMS ('time entries', 'labor hours', 'hours logged')
      COMMENT = 'Time tracking entries for technicians',

    inventory AS REACT_APP_DB.PUBLIC.INVENTORY_ITEM
      PRIMARY KEY (ID)
      WITH SYNONYMS ('parts', 'materials', 'stock', 'supplies')
      COMMENT = 'Parts, equipment, and consumables in stock'
  )

  RELATIONSHIPS (
    jobs_to_customers AS jobs (CUSTOMER_ID) REFERENCES customers,
    jobs_to_technicians AS jobs (TECH_ID) REFERENCES technicians,
    jobs_to_projects AS jobs (PROJECT_ID) REFERENCES projects,
    invoices_to_jobs AS invoices (JOB_ID) REFERENCES jobs,
    invoices_to_customers AS invoices (CUSTOMER_ID) REFERENCES customers,
    invoices_to_projects AS invoices (PROJECT_ID) REFERENCES projects,
    timesheets_to_technicians AS timesheets (TECH_ID) REFERENCES technicians,
    timesheets_to_jobs AS timesheets (JOB_ID) REFERENCES jobs
  )

  FACTS (
    jobs.job_revenue AS REVENUE
      COMMENT = 'Job revenue in dollars',
    jobs.job_labor_cost AS LABOR_COST
      COMMENT = 'Labor cost for the job',
    jobs.job_material_cost AS MATERIAL_COST
      COMMENT = 'Material/parts cost for the job',
    jobs.job_estimated_hours AS ESTIMATED_HOURS
      COMMENT = 'Estimated hours to complete',
    jobs.job_actual_hours AS ACTUAL_HOURS
      COMMENT = 'Actual hours worked',
    invoices.inv_amount AS AMOUNT
      COMMENT = 'Pre-tax invoice amount',
    invoices.inv_total_amount AS TOTAL_AMOUNT
      COMMENT = 'Invoice total including tax',
    timesheets.ts_hours AS HOURS
      COMMENT = 'Hours in a timesheet entry',
    timesheets.ts_cost AS COST
      COMMENT = 'Dollar cost of timesheet entry',
    inventory.inv_qty_on_hand AS QTY_ON_HAND
      COMMENT = 'Current quantity in stock',
    inventory.inv_reorder_point AS REORDER_POINT
      COMMENT = 'Minimum stock level before reorder',
    projects.proj_budget AS BUDGET
      COMMENT = 'Approved budget amount',
    projects.proj_actual_cost AS ACTUAL_COST
      COMMENT = 'Actual cost incurred'
  )

  DIMENSIONS (
    jobs.job_type_dim AS JOB_TYPE
      WITH SYNONYMS ('type', 'service type', 'work type')
      COMMENT = 'Type: INSTALL, REPAIR, MAINTENANCE, INSPECTION, WARRANTY',
    jobs.job_status_dim AS STATUS
      WITH SYNONYMS ('state', 'job status')
      COMMENT = 'Status: SCHEDULED, IN_PROGRESS, COMPLETED, CANCELLED, CALLBACK',
    jobs.job_priority_dim AS PRIORITY
      COMMENT = 'Priority: LOW, NORMAL, HIGH, EMERGENCY',
    jobs.scheduled_date_dim AS SCHEDULED_DATE
      WITH SYNONYMS ('job date', 'service date')
      COMMENT = 'Date the job is scheduled for',
    jobs.completed_date_dim AS COMPLETED_DATE
      COMMENT = 'Date job was completed',
    customers.customer_name_dim AS NAME
      WITH SYNONYMS ('client name', 'account name')
      COMMENT = 'Customer or company name',
    customers.customer_segment_dim AS SEGMENT
      WITH SYNONYMS ('customer type', 'category')
      COMMENT = 'Segment: RESIDENTIAL, COMMERCIAL, INDUSTRIAL',
    customers.customer_city_dim AS CITY
      COMMENT = 'Customer city',
    technicians.tech_name_dim AS NAME
      WITH SYNONYMS ('tech name', 'worker name')
      COMMENT = 'Technician full name',
    technicians.tech_specialty_dim AS SPECIALTY
      WITH SYNONYMS ('trade', 'skill', 'discipline')
      COMMENT = 'Trade: HVAC, PLUMBING, ELECTRICAL, GENERAL',
    technicians.tech_status_dim AS technicians.STATUS
      COMMENT = 'Employment status: ACTIVE, INACTIVE, ON_LEAVE',
    invoices.inv_status_dim AS invoices.STATUS
      WITH SYNONYMS ('payment status', 'AR status')
      COMMENT = 'Invoice status: DRAFT, SENT, PAID, OVERDUE, VOID',
    invoices.issued_date_dim AS ISSUED_DATE
      COMMENT = 'Date invoice was issued',
    timesheets.time_code_dim AS CODE
      WITH SYNONYMS ('labor code', 'time code')
      COMMENT = 'Time code: WRENCH, DRIVE, VENDOR_RUN, ADMIN, TRAINING, PTO',
    timesheets.is_overtime_dim AS IS_OVERTIME
      COMMENT = 'TRUE if overtime',
    timesheets.entry_date_dim AS ENTRY_DATE
      COMMENT = 'Date of time entry',
    inventory.item_name_dim AS NAME
      WITH SYNONYMS ('part name')
      COMMENT = 'Inventory item name',
    inventory.item_category_dim AS CATEGORY
      COMMENT = 'Category: PARTS, EQUIPMENT, CONSUMABLES, TOOLS',
    inventory.item_location_dim AS LOCATION
      COMMENT = 'Storage location: WAREHOUSE or TRUCK_XX',
    projects.project_name_dim AS NAME
      COMMENT = 'Project name',
    projects.project_status_dim AS projects.STATUS
      COMMENT = 'Status: PLANNING, ACTIVE, COMPLETED, ON_HOLD, CANCELLED'
  )

  METRICS (
    jobs.total_revenue AS SUM(jobs.job_revenue)
      WITH SYNONYMS ('total sales', 'total income')
      COMMENT = 'Total revenue across all jobs',
    jobs.total_labor_cost AS SUM(jobs.job_labor_cost)
      COMMENT = 'Total labor cost across all jobs',
    jobs.total_material_cost AS SUM(jobs.job_material_cost)
      COMMENT = 'Total material cost across all jobs',
    jobs.gross_profit AS SUM(jobs.job_revenue) - SUM(jobs.job_labor_cost) - SUM(jobs.job_material_cost)
      COMMENT = 'Revenue minus labor and material costs',
    jobs.job_count AS COUNT(jobs.ID)
      WITH SYNONYMS ('number of jobs', 'total jobs')
      COMMENT = 'Count of jobs',
    jobs.avg_revenue_per_job AS AVG(jobs.job_revenue)
      COMMENT = 'Average revenue per job',
    jobs.avg_job_duration AS AVG(jobs.job_actual_hours)
      COMMENT = 'Average actual hours per job',
    invoices.total_billed AS SUM(invoices.inv_total_amount)
      WITH SYNONYMS ('total invoiced', 'total AR')
      COMMENT = 'Total invoiced amount including tax',
    invoices.invoice_count AS COUNT(invoices.ID)
      COMMENT = 'Number of invoices',
    timesheets.total_hours AS SUM(timesheets.ts_hours)
      WITH SYNONYMS ('total labor hours')
      COMMENT = 'Total hours logged in timesheets',
    timesheets.overtime_hours AS SUM(IFF(timesheets.is_overtime_dim, timesheets.ts_hours, 0))
      COMMENT = 'Total overtime hours'
  )

  COMMENT = 'Atlas Field Service Platform - jobs, projects, inventory, technicians, invoicing analytics';


-- ============================================================
-- CORTEX AGENT
-- Orchestrates Analyst tool for NL→SQL analytics
-- ============================================================
CREATE OR REPLACE AGENT FIELD_SERVICE_AGENT
  COMMENT = 'Atlas Field Service Platform AI assistant'
  FROM SPECIFICATION
$$
models:
  orchestration: claude-4-sonnet

orchestration:
  budget:
    seconds: 30
    tokens: 16000

instructions:
  system: "You are Atlas, an AI assistant for a field service management company. You help operations managers, dispatchers, and executives understand their business through data. You have access to data about jobs (work orders), customers, technicians, projects, invoices, timesheets, and inventory."
  orchestration: "Use Analyst for ALL questions about jobs, revenue, costs, margins, technicians, customers, projects, inventory, invoices, timesheets, scheduling, and any data or metrics questions. Analyst can query the full field service database."
  response: "Be concise and professional. Include specific numbers and data when available. When showing financial data, format as currency. When discussing trends, mention the direction and magnitude. If the data shows something concerning (like declining margins or overdue invoices), proactively mention it."
  sample_questions:
    - question: "What was our total revenue this month?"
      answer: "I'll query the jobs data to calculate this month's total revenue."
    - question: "Which technician has the highest callback rate?"
      answer: "I'll analyze job completion data to find callback rates by technician."
    - question: "Show me projects that are over budget"
      answer: "I'll compare project budgets to actual costs to identify overruns."
    - question: "What inventory items are below reorder point?"
      answer: "I'll check current stock levels against reorder thresholds."
    - question: "How does HVAC revenue compare to plumbing?"
      answer: "I'll break down revenue by technician specialty."

tools:
  - tool_spec:
      type: "cortex_analyst_text_to_sql"
      name: "Analyst"
      description: "Queries the field service database including jobs, customers, technicians, projects, invoices, timesheets, and inventory. Can answer questions about revenue, costs, margins, scheduling, inventory levels, technician performance, and project financials."

tool_resources:
  Analyst:
    semantic_view: "REACT_APP_DB.PUBLIC.FIELD_SERVICE_SEMANTIC_VIEW"
$$;
