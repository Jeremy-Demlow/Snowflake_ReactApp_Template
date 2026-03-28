from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .snowflake_client import check_connection, _is_spcs
from .domain_router import router as domain_router
from .ai_router import router as ai_router

app = FastAPI(title="Atlas Field Service API", version="2.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Mount routers
app.include_router(domain_router)
app.include_router(ai_router)


@app.get("/health")
async def health():
    """Lightweight readiness probe for SPCS. No Snowflake call."""
    return {"status": "healthy"}


@app.get("/api/health")
async def api_health():
    """Detailed health check with Snowflake connectivity status."""
    connected = check_connection()
    return {
        "status": "healthy",
        "environment": "spcs" if _is_spcs() else "local",
        "snowflake_connected": connected,
    }
