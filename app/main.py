from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.items import router as items_router
from app.core.config import settings
from app.core.database import engine
from app.models.item import Base


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup: create tables (only if database is configured)
    if not settings.database_url:
        print("⚠️  DATABASE_URL not configured")
        print("ℹ️  API will start without database connection")
        print("ℹ️  Options:")
        print("   1. Copy .env.sqlite to .env for local SQLite")
        print("   2. Copy .env.docker to .env for Docker PostgreSQL")
        print("   3. Copy .env.azure to .env for Azure Database for PostgreSQL")
    else:
        try:
            async with engine.begin() as conn:
                await conn.run_sync(Base.metadata.create_all)
            print(f"✅ Database connection successful - tables created")
            print(f"   Using: {settings.database_url.split('@')[0].split('://')[0]}://...")
        except Exception as e:
            print(f"⚠️  Database connection failed: {e}")
            print("ℹ️  API will start without database connection")
            print("ℹ️  Check your DATABASE_URL in .env file")

    yield

    # Shutdown: close connections
    if settings.database_url:
        try:
            await engine.dispose()
        except Exception:
            pass


app = FastAPI(
    title=settings.app_name,
    description="API REST with FastAPI & Azure Cosmos DB for PostgreSQL",
    version="1.0.0",
    lifespan=lifespan,
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routers
app.include_router(items_router)


@app.get("/", tags=["health"])
async def root():
    return {
        "message": "API FastAPI with Azure Cosmos DB for PostgreSQL and CI/CD for Azure Container Apps",
        "status": "running",
        "docs": "/docs",
    }


@app.get("/health", tags=["health"])
async def health_check():
    return {"status": "healthy"}
