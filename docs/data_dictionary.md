# Data Dictionary

All data objects in the Atlas Field Service Platform. Keep updated as objects are created.

## Domain Tables

| Table | Description | Key Columns | Row Scale |
|-------|-------------|-------------|-----------|
| CUSTOMER | Clients (residential, commercial, industrial) | id (PK), name, segment, city, state | ~500 |
| TECHNICIAN | Field techs with specialties and rates | id (PK), name, specialty, hourly_rate, status | ~25 |
| PROJECT | Multi-phase customer engagements | id (PK), customer_id (FK), name, status, budget, actual_cost | ~200 |
| PROJECT_PHASE | Budget-tracked phases within projects | id (PK), project_id (FK), name, budget, actual_cost, status | ~600 |
| JOB | Individual work orders | id (PK), project_id (FK), tech_id (FK), customer_id (FK), job_type, status, revenue, labor_cost, material_cost | ~50,000 |
| JOB_EVENT | Job lifecycle events | id (PK), job_id (FK), event_type, event_timestamp | ~200,000 |
| TIMESHEET_ENTRY | Tech time tracking | id (PK), tech_id (FK), job_id (FK), entry_date, hours, code, is_overtime, cost | ~500,000 |
| INVENTORY_ITEM | Parts, equipment, consumables | id (PK), sku, name, category, unit_cost, qty_on_hand, reorder_point, location | ~150 |
| INVENTORY_TXN | Stock movements | id (PK), item_id (FK), job_id (FK), txn_type, quantity, unit_cost | ~200,000 |
| PRICEBOOK_ITEM | Standard pricing with tiers | id (PK), name, category, unit_price, cost, markup_pct, tier | ~100 |
| INVOICE | Billing tied to jobs/projects | id (PK), project_id (FK), job_id (FK), customer_id (FK), invoice_number, amount, total_amount, status | ~30,000 |
| INVOICE_LINE | Line items on invoices | id (PK), invoice_id (FK), description, quantity, unit_price, amount, line_type | ~90,000 |

## AI Telemetry Tables (to be created)

| Table | Description | Key Columns |
|-------|-------------|-------------|
| AI_QUERY_LOG | Tracks every AI query | id, user, question, agent_name, latency_ms, success, timestamp |
| AI_FEEDBACK | User ratings on AI responses | id, query_log_id (FK), rating, comment, timestamp |

## Analytics Views (to be created)

| View | Description | Source Tables |
|------|-------------|---------------|
| V_PROJECT_FINANCIALS | Budget vs actual, margin %, WIP | PROJECT, PROJECT_PHASE, JOB |
| V_JOB_COSTING | Per-job labor + material + overhead breakdown | JOB, TECHNICIAN, CUSTOMER |
| V_TECH_SCORECARD | Revenue, jobs completed, avg duration, callback rate | JOB, TECHNICIAN, TIMESHEET_ENTRY |
| V_INVENTORY_HEALTH | Stock vs reorder point, consumption rate | INVENTORY_ITEM, INVENTORY_TXN |
| V_REVENUE_DAILY | Daily revenue rollup by category | JOB, INVOICE |
| V_SCHEDULE_BOARD | Upcoming jobs with tech assignments | JOB, TECHNICIAN, CUSTOMER |

## Cortex Objects (to be created)

| Object | Type | Description |
|--------|------|-------------|
| FIELD_SERVICE_SEMANTIC_VIEW | Semantic View | Maps business questions to domain tables for Cortex Analyst |
| FIELD_SERVICE_AGENT | Cortex Agent | Orchestrates Analyst + tools for NL analytics |

## Legacy Table

| Table | Description | Notes |
|-------|-------------|-------|
| SAMPLE_DATA | Original 15-row sample from basic-demo | Can be dropped once domain data is loaded |

## Infrastructure Objects

| Object | Type | Description |
|--------|------|-------------|
| REACT_APP_DB | Database | Main database |
| REACT_APP_POOL | Compute Pool | CPU_X64_XS, 1-2 nodes, auto-suspend 600s |
| REACT_APP_REPO | Image Repository | Docker images for SPCS |
| REACT_APP_STAGE | Stage | Service spec and semantic model files |
| REACT_APP_WH | Warehouse | XSMALL, auto-suspend 60s |
| REACT_APP_SERVICE | Service | Two-container SPCS service |

## Roles

| Role | Purpose | Key Privileges |
|------|---------|----------------|
| REACT_APP_ADMIN | Owns all objects, manages services | ALL on DB, CREATE SERVICE, MANAGE COMPUTE POOL |
| REACT_APP_DEVELOPER | Builds and deploys, CRUD on tables | READ/WRITE on tables, USAGE on compute pool |
| REACT_APP_VIEWER | Read-only access, service endpoint | SELECT on tables, SERVICE ROLE endpoint, USAGE on agent |

## Enum Values Reference

| Column | Table(s) | Valid Values |
|--------|----------|-------------|
| segment | CUSTOMER | RESIDENTIAL, COMMERCIAL, INDUSTRIAL |
| specialty | TECHNICIAN | HVAC, PLUMBING, ELECTRICAL, GENERAL |
| status (tech) | TECHNICIAN | ACTIVE, INACTIVE, ON_LEAVE |
| status (project) | PROJECT | PLANNING, ACTIVE, COMPLETED, ON_HOLD, CANCELLED |
| status (phase) | PROJECT_PHASE | PENDING, IN_PROGRESS, COMPLETED |
| job_type | JOB | INSTALL, REPAIR, MAINTENANCE, INSPECTION, WARRANTY |
| status (job) | JOB | SCHEDULED, IN_PROGRESS, COMPLETED, CANCELLED, CALLBACK |
| priority | JOB | LOW, NORMAL, HIGH, EMERGENCY |
| event_type | JOB_EVENT | DISPATCHED, EN_ROUTE, ARRIVED, STARTED, PAUSED, COMPLETED, RESCHEDULED, CALLBACK |
| code | TIMESHEET_ENTRY | WRENCH, DRIVE, VENDOR_RUN, ADMIN, TRAINING, PTO |
| category (inv) | INVENTORY_ITEM | PARTS, EQUIPMENT, CONSUMABLES, TOOLS |
| txn_type | INVENTORY_TXN | CONSUME, RECEIVE, TRANSFER, ADJUST, RETURN |
| category (price) | PRICEBOOK_ITEM | LABOR, EQUIPMENT, MATERIAL, SERVICE_FEE |
| tier | PRICEBOOK_ITEM | ECONOMY, STANDARD, PREMIUM |
| status (invoice) | INVOICE | DRAFT, SENT, PAID, OVERDUE, VOID |
| line_type | INVOICE_LINE | LABOR, MATERIAL, EQUIPMENT, SERVICE_FEE, DISCOUNT |
