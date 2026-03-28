"""Cortex Agent client for SPCS.

Proxies requests to the Cortex Agents REST API using SPCS OAuth.
Supports SSE streaming for real-time responses.
"""

import json
import os
import time
from pathlib import Path
from typing import AsyncGenerator

import httpx

from .config import settings

SPCS_TOKEN_PATH = "/snowflake/session/token"


def _get_token() -> str:
    """Read OAuth token from SPCS volume mount."""
    path = Path(SPCS_TOKEN_PATH)
    if path.exists():
        return path.read_text().strip()
    raise RuntimeError("No SPCS OAuth token found at /snowflake/session/token")


def _get_host() -> str:
    """Get Snowflake host for REST API calls."""
    return os.getenv("SNOWFLAKE_HOST", settings.snowflake_host)


def _agent_url(agent_name: str) -> str:
    """Build the Cortex Agents REST API URL."""
    host = _get_host()
    db = settings.snowflake_database
    schema = settings.snowflake_schema
    return f"https://{host}/api/v2/databases/{db}/schemas/{schema}/agents/{agent_name}:run"


async def stream_agent_response(
    agent_name: str,
    messages: list[dict],
) -> AsyncGenerator[str, None]:
    """Stream SSE response from Cortex Agent.

    Yields SSE-formatted strings (event + data lines).
    """
    token = _get_token()
    url = _agent_url(agent_name)

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
        "Accept": "text/event-stream",
    }

    body = {
        "messages": messages,
    }

    start_time = time.monotonic()

    async with httpx.AsyncClient(timeout=60.0, verify=False) as client:
        async with client.stream("POST", url, headers=headers, json=body) as resp:
            resp.raise_for_status()
            async for line in resp.aiter_lines():
                if line.strip():
                    yield line + "\n"

    elapsed_ms = int((time.monotonic() - start_time) * 1000)
    yield f"data: {json.dumps({'latency_ms': elapsed_ms})}\n\n"


async def call_agent(
    agent_name: str,
    messages: list[dict],
) -> dict:
    """Non-streaming call to Cortex Agent. Returns full response."""
    token = _get_token()
    url = _agent_url(agent_name)

    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }

    body = {
        "messages": messages,
    }

    start_time = time.monotonic()

    async with httpx.AsyncClient(timeout=60.0, verify=False) as client:
        resp = await client.post(url, headers=headers, json=body)
        resp.raise_for_status()

    elapsed_ms = int((time.monotonic() - start_time) * 1000)
    result = resp.json()
    result["latency_ms"] = elapsed_ms
    return result
