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
    try:
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)
        print("✅ Database connection successful - tables created")
    except Exception as e:
        print(f"⚠️  Database not available: {e}")
        print("ℹ️  API will start without database connection")
        print("ℹ️  Configure DATABASE_URL in .env to enable database features")
    yield
    # Shutdown: close connections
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
