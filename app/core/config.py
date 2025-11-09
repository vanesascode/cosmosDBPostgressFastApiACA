from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # Database settings
    # Must be set via .env file or environment variable
    # Examples:
    # - SQLite: sqlite+aiosqlite:///./fastapi.db
    # - PostgreSQL Local: postgresql+psycopg://postgres:postgres@localhost:5432/fastapi_db
    # - Azure PostgreSQL: postgresql+psycopg://user:pass@server.postgres.database.azure.com:5432/db?sslmode=require
    database_url: str = ""

    # App settings
    app_name: str = "FastAPI with Azure Database for PostgreSQL"
    debug: bool = False

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore"  # Ignore extra fields in .env
    )


settings = Settings()
