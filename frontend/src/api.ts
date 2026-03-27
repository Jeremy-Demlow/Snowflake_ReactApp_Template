const API_BASE = '/api';

export interface SampleRecord {
  ID: number;
  NAME: string;
  CATEGORY: string;
  VALUE: number;
  CREATED_AT: string;
}

export interface HealthResponse {
  status: string;
  environment: string;
  snowflake_connected: boolean;
}

export async function fetchHealth(): Promise<HealthResponse> {
  const res = await fetch(`${API_BASE}/health`);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json();
}

export async function fetchData(): Promise<SampleRecord[]> {
  const res = await fetch(`${API_BASE}/data`);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json();
}
