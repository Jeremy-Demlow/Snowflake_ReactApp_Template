import os
from pathlib import Path
from contextlib import contextmanager
from typing import Any

import snowflake.connector

from .config import settings

SPCS_TOKEN_PATH = "/snowflake/session/token"


def _get_oauth_token() -> str | None:
    """Read OAuth token from SPCS volume mount."""
    token_path = Path(SPCS_TOKEN_PATH)
    if token_path.exists():
        return token_path.read_text().strip()
    return None


def _is_spcs() -> bool:
    """Detect if running inside Snowpark Container Services."""
    return Path(SPCS_TOKEN_PATH).exists()


def get_connection() -> snowflake.connector.SnowflakeConnection:
    """Create a Snowflake connection using OAuth (SPCS) or env vars (local)."""
    token = _get_oauth_token()

    if token:
        host = os.getenv("SNOWFLAKE_HOST", settings.snowflake_host)
        account = os.getenv("SNOWFLAKE_ACCOUNT", settings.snowflake_account)
        return snowflake.connector.connect(
            host=host,
            account=account,
            token=token,
            authenticator="oauth",
            database=settings.snowflake_database,
            schema=settings.snowflake_schema,
            warehouse=settings.snowflake_warehouse,
        )

    return snowflake.connector.connect(
        account=settings.snowflake_account,
        user=settings.snowflake_user,
        password=settings.snowflake_password,
        database=settings.snowflake_database,
        schema=settings.snowflake_schema,
        warehouse=settings.snowflake_warehouse,
        role=settings.snowflake_role,
    )


@contextmanager
def snowflake_cursor():
    """Context manager that yields a Snowflake cursor and handles cleanup."""
    conn = get_connection()
    try:
        cur = conn.cursor()
        try:
            yield cur
        finally:
            cur.close()
    finally:
        conn.close()


def execute_query(sql: str) -> list[dict[str, Any]]:
    """Execute a SQL query and return results as a list of dicts."""
    with snowflake_cursor() as cur:
        cur.execute(sql)
        columns = [col[0] for col in cur.description]
        return [dict(zip(columns, row)) for row in cur.fetchall()]


def check_connection() -> bool:
    """Test Snowflake connectivity."""
    try:
        with snowflake_cursor() as cur:
            cur.execute("SELECT 1")
            return True
    except Exception:
        return False
