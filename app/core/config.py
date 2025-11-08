from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # Database settings for Azure Cosmos DB for PostgreSQL
    database_url: str = "postgresql+psycopg://user:password@localhost:5432/dbname"

    # App settings
    app_name: str = "FastAPI with Azure Cosmos DB for PostgreSQL"
    debug: bool = False

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")


settings = Settings()
