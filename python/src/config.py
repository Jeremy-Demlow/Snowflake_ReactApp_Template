from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Application settings loaded from environment variables."""

    snowflake_account: str = ""
    snowflake_user: str = ""
    snowflake_password: str = ""
    snowflake_database: str = "REACT_APP_DB"
    snowflake_schema: str = "PUBLIC"
    snowflake_warehouse: str = "REACT_APP_WH"
    snowflake_role: str = "REACT_APP_VIEWER"
    snowflake_host: str = ""

    host: str = "0.0.0.0"
    port: int = 8000

    class Config:
        env_file = ".env"
        case_sensitive = False


settings = Settings()
