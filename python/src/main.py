from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .snowflake_client import execute_query, check_connection, _is_spcs

app = FastAPI(title="React App Backend", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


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


@app.get("/api/data")
async def get_data():
    """Query sample data from Snowflake."""
    results = execute_query(
        "SELECT id, name, category, value, created_at "
        "FROM REACT_APP_DB.PUBLIC.SAMPLE_DATA "
        "ORDER BY id"
    )
    return results
