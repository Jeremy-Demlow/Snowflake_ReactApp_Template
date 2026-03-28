"""AI router — Cortex Agent proxy + telemetry endpoints.

POST /api/ai/agents/{name}/messages — SSE streaming proxy to Cortex Agent
POST /api/ai/feedback — store user feedback
GET  /api/ai/history — recent AI queries
"""

import json
from datetime import datetime

from fastapi import APIRouter, HTTPException, Request
from fastapi.responses import StreamingResponse
from pydantic import BaseModel

from .cortex_client import stream_agent_response
from .snowflake_client import execute_query, snowflake_cursor

router = APIRouter(prefix="/api/ai", tags=["ai"])


class ChatMessage(BaseModel):
    role: str = "user"
    content: str


class ChatRequest(BaseModel):
    messages: list[ChatMessage]


class FeedbackRequest(BaseModel):
    query_log_id: int
    rating: int
    comment: str | None = None


def _get_user(request: Request) -> str:
    """Extract user from SPCS header or default."""
    return request.headers.get("Sf-Context-Current-User", "anonymous")


def _log_query(user: str, question: str, agent_name: str, success: bool = True,
               latency_ms: int | None = None, error_message: str | None = None):
    """Log AI query to telemetry table."""
    try:
        with snowflake_cursor() as cur:
            cur.execute(
                "INSERT INTO AI_QUERY_LOG (user_name, question, agent_name, latency_ms, success, error_message) "
                "VALUES (%s, %s, %s, %s, %s, %s)",
                (user, question, agent_name, latency_ms, success, error_message),
            )
    except Exception:
        pass  # Don't fail the request if telemetry logging fails


@router.post("/agents/{agent_name}/messages")
async def chat_with_agent(agent_name: str, body: ChatRequest, request: Request):
    """Stream SSE response from Cortex Agent."""
    user = _get_user(request)
    question = body.messages[-1].content if body.messages else ""

    messages = [{"role": m.role, "content": m.content} for m in body.messages]

    async def event_stream():
        try:
            async for chunk in stream_agent_response(agent_name, messages):
                yield chunk
            _log_query(user, question, agent_name, success=True)
        except Exception as e:
            error_data = json.dumps({"error": str(e)})
            yield f"data: {error_data}\n\n"
            _log_query(user, question, agent_name, success=False, error_message=str(e))

    return StreamingResponse(
        event_stream(),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache",
            "X-Accel-Buffering": "no",
        },
    )


@router.post("/feedback")
async def submit_feedback(body: FeedbackRequest, request: Request):
    """Store user feedback on an AI response."""
    try:
        with snowflake_cursor() as cur:
            cur.execute(
                "INSERT INTO AI_FEEDBACK (query_log_id, rating, comment) VALUES (%s, %s, %s)",
                (body.query_log_id, body.rating, body.comment),
            )
        return {"status": "ok"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/history")
async def get_history(limit: int = 20):
    """Return recent AI queries."""
    results = execute_query(
        f"SELECT id, user_name, question, agent_name, latency_ms, success, created_at "
        f"FROM AI_QUERY_LOG ORDER BY created_at DESC LIMIT {int(limit)}"
    )
    return results
