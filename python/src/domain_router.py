"""Domain router — REST endpoints for field service entities.

Jobs, projects, inventory, technicians, schedule, dashboard, invoices.
"""

from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel
from typing import Optional

from .snowflake_client import execute_query, snowflake_cursor

router = APIRouter(prefix="/api", tags=["domain"])


# ── Dashboard ──────────────────────────────────────────────────

@router.get("/dashboard/kpis")
async def dashboard_kpis():
    """Aggregated KPI metrics for dashboard."""
    return execute_query("""
        SELECT
            SUM(revenue) AS total_revenue,
            COUNT(CASE WHEN status IN ('SCHEDULED','IN_PROGRESS') THEN 1 END) AS active_jobs,
            ROUND(AVG(CASE WHEN revenue > 0
                THEN (revenue - labor_cost - material_cost) / revenue * 100
                ELSE 0 END), 1) AS avg_margin_pct,
            (SELECT SUM(total_amount) FROM INVOICE WHERE status IN ('SENT','OVERDUE')) AS open_invoices
        FROM JOB
    """)


@router.get("/dashboard/revenue-trend")
async def revenue_trend(days: int = 30):
    """Daily revenue for the last N days."""
    return execute_query(f"""
        SELECT scheduled_date AS date, SUM(revenue) AS revenue,
               SUM(labor_cost) AS labor_cost, SUM(material_cost) AS material_cost,
               COUNT(*) AS job_count
        FROM JOB
        WHERE scheduled_date >= DATEADD(day, -{int(days)}, CURRENT_DATE())
        GROUP BY scheduled_date ORDER BY scheduled_date
    """)


@router.get("/dashboard/jobs-by-status")
async def jobs_by_status():
    """Job counts grouped by status."""
    return execute_query("""
        SELECT status, COUNT(*) AS cnt FROM JOB GROUP BY status ORDER BY cnt DESC
    """)


# ── Jobs ───────────────────────────────────────────────────────

@router.get("/jobs")
async def list_jobs(
    status: Optional[str] = None,
    tech_id: Optional[int] = None,
    job_type: Optional[str] = None,
    priority: Optional[str] = None,
    limit: int = 50,
    offset: int = 0,
):
    """List jobs with optional filters."""
    where = []
    if status:
        where.append(f"j.status = '{status}'")
    if tech_id:
        where.append(f"j.tech_id = {int(tech_id)}")
    if job_type:
        where.append(f"j.job_type = '{job_type}'")
    if priority:
        where.append(f"j.priority = '{priority}'")
    where_clause = "WHERE " + " AND ".join(where) if where else ""

    return execute_query(f"""
        SELECT j.id, j.job_type, j.status, j.priority, j.scheduled_date,
               j.completed_date, j.revenue, j.labor_cost, j.material_cost,
               j.estimated_hours, j.actual_hours,
               t.name AS tech_name, c.name AS customer_name
        FROM JOB j
        LEFT JOIN TECHNICIAN t ON j.tech_id = t.id
        LEFT JOIN CUSTOMER c ON j.customer_id = c.id
        {where_clause}
        ORDER BY j.scheduled_date DESC
        LIMIT {int(limit)} OFFSET {int(offset)}
    """)


@router.get("/jobs/{job_id}")
async def get_job(job_id: int):
    """Job detail with costing."""
    results = execute_query(f"""
        SELECT j.*, t.name AS tech_name, t.specialty AS tech_specialty,
               c.name AS customer_name, c.segment AS customer_segment,
               ROUND(j.labor_cost * 0.15, 2) AS overhead_cost,
               ROUND(j.revenue - j.labor_cost - j.material_cost - (j.labor_cost * 0.15), 2) AS gross_profit
        FROM JOB j
        LEFT JOIN TECHNICIAN t ON j.tech_id = t.id
        LEFT JOIN CUSTOMER c ON j.customer_id = c.id
        WHERE j.id = {int(job_id)}
    """)
    if not results:
        raise HTTPException(status_code=404, detail="Job not found")
    return results[0]


@router.get("/jobs/{job_id}/events")
async def get_job_events(job_id: int):
    """Event timeline for a job."""
    return execute_query(f"""
        SELECT id, event_type, event_timestamp, notes, created_by
        FROM JOB_EVENT WHERE job_id = {int(job_id)}
        ORDER BY event_timestamp
    """)


# ── Projects ───────────────────────────────────────────────────

@router.get("/projects")
async def list_projects(status: Optional[str] = None, limit: int = 50, offset: int = 0):
    """List projects with financials."""
    where_clause = f"WHERE p.status = '{status}'" if status else ""
    return execute_query(f"""
        SELECT p.id, p.name, c.name AS customer_name, p.status,
               p.budget, p.actual_cost,
               ROUND(p.budget - p.actual_cost, 2) AS budget_remaining,
               ROUND(CASE WHEN p.budget > 0 THEN (p.budget - p.actual_cost) / p.budget * 100 ELSE 0 END, 1) AS margin_pct,
               p.start_date, p.end_date
        FROM PROJECT p
        LEFT JOIN CUSTOMER c ON p.customer_id = c.id
        {where_clause}
        ORDER BY p.start_date DESC
        LIMIT {int(limit)} OFFSET {int(offset)}
    """)


@router.get("/projects/{project_id}")
async def get_project(project_id: int):
    """Project detail with phases and linked jobs."""
    project = execute_query(f"""
        SELECT p.*, c.name AS customer_name, c.segment AS customer_segment
        FROM PROJECT p
        LEFT JOIN CUSTOMER c ON p.customer_id = c.id
        WHERE p.id = {int(project_id)}
    """)
    if not project:
        raise HTTPException(status_code=404, detail="Project not found")
    phases = execute_query(f"""
        SELECT id, name, budget, actual_cost, status, start_date, end_date, sort_order
        FROM PROJECT_PHASE WHERE project_id = {int(project_id)}
        ORDER BY sort_order
    """)
    jobs = execute_query(f"""
        SELECT id, job_type, status, revenue, labor_cost, material_cost, scheduled_date
        FROM JOB WHERE project_id = {int(project_id)}
        ORDER BY scheduled_date DESC LIMIT 20
    """)
    result = project[0]
    result["phases"] = phases
    result["jobs"] = jobs
    return result


# ── Inventory ──────────────────────────────────────────────────

@router.get("/inventory")
async def list_inventory(
    category: Optional[str] = None,
    search: Optional[str] = None,
    below_reorder: bool = False,
    limit: int = 50,
    offset: int = 0,
):
    """List inventory items."""
    where = []
    if category:
        where.append(f"category = '{category}'")
    if search:
        where.append(f"(LOWER(name) LIKE '%{search.lower()}%' OR sku LIKE '%{search.upper()}%')")
    if below_reorder:
        where.append("qty_on_hand < reorder_point")
    where_clause = "WHERE " + " AND ".join(where) if where else ""

    return execute_query(f"""
        SELECT id, sku, name, category, unit_cost, qty_on_hand, reorder_point, location,
               CASE WHEN qty_on_hand < reorder_point THEN TRUE ELSE FALSE END AS below_reorder
        FROM INVENTORY_ITEM
        {where_clause}
        ORDER BY name
        LIMIT {int(limit)} OFFSET {int(offset)}
    """)


@router.get("/inventory/{item_id}/transactions")
async def get_inventory_transactions(item_id: int, limit: int = 50):
    """Transaction history for an inventory item."""
    return execute_query(f"""
        SELECT id, txn_type, quantity, unit_cost, txn_timestamp, notes,
               j.id AS job_id
        FROM INVENTORY_TXN t
        LEFT JOIN JOB j ON t.job_id = j.id
        WHERE t.item_id = {int(item_id)}
        ORDER BY t.txn_timestamp DESC
        LIMIT {int(limit)}
    """)


# ── Technicians ────────────────────────────────────────────────

@router.get("/technicians")
async def list_technicians():
    """Technician list with scorecard metrics."""
    return execute_query("""
        SELECT * FROM V_TECH_SCORECARD ORDER BY total_revenue DESC
    """)


@router.get("/technicians/{tech_id}")
async def get_technician(tech_id: int):
    """Technician detail with recent jobs and timesheet summary."""
    tech = execute_query(f"""
        SELECT * FROM V_TECH_SCORECARD WHERE tech_id = {int(tech_id)}
    """)
    if not tech:
        raise HTTPException(status_code=404, detail="Technician not found")
    recent_jobs = execute_query(f"""
        SELECT id, job_type, status, revenue, scheduled_date, customer_id
        FROM JOB WHERE tech_id = {int(tech_id)}
        ORDER BY scheduled_date DESC LIMIT 20
    """)
    timesheet_summary = execute_query(f"""
        SELECT code, SUM(hours) AS total_hours, SUM(cost) AS total_cost,
               SUM(CASE WHEN is_overtime THEN hours ELSE 0 END) AS overtime_hours
        FROM TIMESHEET_ENTRY WHERE tech_id = {int(tech_id)}
        GROUP BY code ORDER BY total_hours DESC
    """)
    result = tech[0]
    result["recent_jobs"] = recent_jobs
    result["timesheet_summary"] = timesheet_summary
    return result


# ── Schedule ───────────────────────────────────────────────────

@router.get("/schedule")
async def get_schedule(date: Optional[str] = None, tech_id: Optional[int] = None):
    """Schedule board — upcoming jobs by date and tech."""
    where = []
    if date:
        where.append(f"scheduled_date = '{date}'")
    if tech_id:
        where.append(f"tech_id = {int(tech_id)}")
    where_clause = "WHERE " + " AND ".join(where) if where else ""

    return execute_query(f"""
        SELECT * FROM V_SCHEDULE_BOARD
        {where_clause}
        ORDER BY scheduled_date, tech_name
        LIMIT 200
    """)


# ── Invoices ───────────────────────────────────────────────────

@router.get("/invoices")
async def list_invoices(
    status: Optional[str] = None,
    customer_id: Optional[int] = None,
    limit: int = 50,
    offset: int = 0,
):
    """List invoices."""
    where = []
    if status:
        where.append(f"i.status = '{status}'")
    if customer_id:
        where.append(f"i.customer_id = {int(customer_id)}")
    where_clause = "WHERE " + " AND ".join(where) if where else ""

    return execute_query(f"""
        SELECT i.id, i.invoice_number, i.amount, i.tax_amount, i.total_amount,
               i.status, i.issued_date, i.due_date, i.paid_date,
               c.name AS customer_name
        FROM INVOICE i
        LEFT JOIN CUSTOMER c ON i.customer_id = c.id
        {where_clause}
        ORDER BY i.issued_date DESC
        LIMIT {int(limit)} OFFSET {int(offset)}
    """)


@router.get("/invoices/{invoice_id}")
async def get_invoice(invoice_id: int):
    """Invoice detail with line items."""
    invoice = execute_query(f"""
        SELECT i.*, c.name AS customer_name
        FROM INVOICE i
        LEFT JOIN CUSTOMER c ON i.customer_id = c.id
        WHERE i.id = {int(invoice_id)}
    """)
    if not invoice:
        raise HTTPException(status_code=404, detail="Invoice not found")
    lines = execute_query(f"""
        SELECT id, description, quantity, unit_price, amount, line_type
        FROM INVOICE_LINE WHERE invoice_id = {int(invoice_id)}
        ORDER BY id
    """)
    result = invoice[0]
    result["lines"] = lines
    return result


# ── Customers ──────────────────────────────────────────────────

@router.get("/customers")
async def list_customers(segment: Optional[str] = None, limit: int = 50, offset: int = 0):
    """List customers."""
    where_clause = f"WHERE segment = '{segment}'" if segment else ""
    return execute_query(f"""
        SELECT id, name, city, state, segment, phone, email
        FROM CUSTOMER
        {where_clause}
        ORDER BY name
        LIMIT {int(limit)} OFFSET {int(offset)}
    """)
