const API_BASE = '/api';

export interface HealthResponse {
  status: string;
  environment: string;
  snowflake_connected: boolean;
}

// ── Generic fetcher ──────────────────────────────────────────

async function apiFetch<T>(path: string): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json();
}

// ── Health ────────────────────────────────────────────────────

export const fetchHealth = () => apiFetch<HealthResponse>('/health');

// ── Dashboard ─────────────────────────────────────────────────

export interface KPIs {
  TOTAL_REVENUE: number;
  ACTIVE_JOBS: number;
  AVG_MARGIN_PCT: number;
  OPEN_INVOICES: number;
}

export const fetchKPIs = () => apiFetch<KPIs[]>('/dashboard/kpis');
export const fetchRevenueTrend = (days = 30) => apiFetch<any[]>(`/dashboard/revenue-trend?days=${days}`);
export const fetchJobsByStatus = () => apiFetch<any[]>('/dashboard/jobs-by-status');

// ── Jobs ──────────────────────────────────────────────────────

export interface Job {
  ID: number;
  JOB_TYPE: string;
  STATUS: string;
  PRIORITY: string;
  SCHEDULED_DATE: string;
  COMPLETED_DATE: string | null;
  REVENUE: number;
  LABOR_COST: number;
  MATERIAL_COST: number;
  ESTIMATED_HOURS: number;
  ACTUAL_HOURS: number;
  TECH_NAME: string;
  CUSTOMER_NAME: string;
  [key: string]: any;
}

export const fetchJobs = (params?: Record<string, string>) => {
  const qs = params ? '?' + new URLSearchParams(params).toString() : '';
  return apiFetch<Job[]>(`/jobs${qs}`);
};
export const fetchJob = (id: number) => apiFetch<any>(`/jobs/${id}`);
export const fetchJobEvents = (id: number) => apiFetch<any[]>(`/jobs/${id}/events`);

// ── Projects ──────────────────────────────────────────────────

export interface Project {
  ID: number;
  NAME: string;
  CUSTOMER_NAME: string;
  STATUS: string;
  BUDGET: number;
  ACTUAL_COST: number;
  BUDGET_REMAINING: number;
  MARGIN_PCT: number;
  START_DATE: string;
  END_DATE: string;
}

export const fetchProjects = (params?: Record<string, string>) => {
  const qs = params ? '?' + new URLSearchParams(params).toString() : '';
  return apiFetch<Project[]>(`/projects${qs}`);
};
export const fetchProject = (id: number) => apiFetch<any>(`/projects/${id}`);

// ── Inventory ─────────────────────────────────────────────────

export interface InventoryItem {
  ID: number;
  SKU: string;
  NAME: string;
  CATEGORY: string;
  UNIT_COST: number;
  QTY_ON_HAND: number;
  REORDER_POINT: number;
  LOCATION: string;
  BELOW_REORDER: boolean;
}

export const fetchInventory = (params?: Record<string, string>) => {
  const qs = params ? '?' + new URLSearchParams(params).toString() : '';
  return apiFetch<InventoryItem[]>(`/inventory${qs}`);
};

// ── Technicians ───────────────────────────────────────────────

export interface Technician {
  TECH_ID: number;
  TECH_NAME: string;
  SPECIALTY: string;
  HOURLY_RATE: number;
  TECH_STATUS: string;
  TOTAL_JOBS: number;
  COMPLETED_JOBS: number;
  CALLBACK_RATE_PCT: number;
  TOTAL_REVENUE: number;
  AVG_REVENUE_PER_JOB: number;
  AVG_HOURS_PER_JOB: number;
  TOTAL_TIMESHEET_HOURS: number;
  OVERTIME_PCT: number;
}

export const fetchTechnicians = () => apiFetch<Technician[]>('/technicians');
export const fetchTechnician = (id: number) => apiFetch<any>(`/technicians/${id}`);

// ── Schedule ──────────────────────────────────────────────────

export const fetchSchedule = (params?: Record<string, string>) => {
  const qs = params ? '?' + new URLSearchParams(params).toString() : '';
  return apiFetch<any[]>(`/schedule${qs}`);
};

// ── Invoices ──────────────────────────────────────────────────

export const fetchInvoices = (params?: Record<string, string>) => {
  const qs = params ? '?' + new URLSearchParams(params).toString() : '';
  return apiFetch<any[]>(`/invoices${qs}`);
};

// ── AI Chat ───────────────────────────────────────────────────

export interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
}

export async function* streamChat(
  agentName: string,
  messages: ChatMessage[],
): AsyncGenerator<string, void, unknown> {
  const res = await fetch(`${API_BASE}/ai/agents/${agentName}/messages`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ messages }),
  });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const reader = res.body?.getReader();
  if (!reader) return;
  const decoder = new TextDecoder();
  let buffer = '';
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    buffer += decoder.decode(value, { stream: true });
    const lines = buffer.split('\n');
    buffer = lines.pop() || '';
    for (const line of lines) {
      if (line.startsWith('data:')) {
        yield line.slice(5).trim();
      }
    }
  }
}

export const submitFeedback = (queryLogId: number, rating: number, comment?: string) =>
  fetch(`${API_BASE}/ai/feedback`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ query_log_id: queryLogId, rating, comment }),
  });
