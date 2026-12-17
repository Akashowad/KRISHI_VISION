from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware
from loguru import logger
from contextlib import asynccontextmanager
import os

from app.auth.routes import router as auth_router
from app.diagnosis.routes import router as diagnosis_router
from app.chatbox.routes import router as chatbox_router
from app.recommendation.routes import router as recommendation_router
from app.crops.routes import router as crops_router
from app.database.mongodb import get_db
from app.config import CORS_ORIGINS, REDIS_URL, WEATHER_API_KEY

# Configure logging
logger.add("krishi_backend.log", rotation="1 MB", level="INFO", format="{time:YYYY-MM-DD HH:mm:ss} | {level} | {name}:{function}:{line} | {message}")

# Rate limiter (in-memory for simplicity; use Redis for prod)
# Production configuration is validated by app.config before the app starts.
limiter = Limiter(
    key_func=get_remote_address,
    default_limits=["200/minute", "1000/hour"],
    storage_uri=REDIS_URL or "memory://",
)
APP_ENV = os.getenv("APP_ENV", "development").strip().lower()
app = FastAPI(
    title="Krishi Vision Backend 3.0 (Improved)",
    docs_url=None if APP_ENV == "production" else "/docs",
    redoc_url=None if APP_ENV == "production" else "/redoc",
    openapi_url=None if APP_ENV == "production" else "/openapi.json",
)

# Lifespan events
@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("🚀 Krishi Vision Backend starting...")
    yield
    logger.info("🛑 Backend shutting down...")

app.router.lifespan_context = lifespan
app.state.limiter = limiter
app.add_middleware(SlowAPIMiddleware)

app.add_middleware(
    CORSMiddleware,
    allow_origins=list(CORS_ORIGINS),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ROUTERS
app.include_router(auth_router, prefix="/auth", tags=["Auth"])
app.include_router(diagnosis_router, prefix="/diagnosis", tags=["Diagnosis"])
app.include_router(chatbox_router, prefix="/chatbot", tags=["Chatbot"])
app.include_router(recommendation_router, prefix="/recommend", tags=["Recommendation"])
app.include_router(crops_router, prefix="/crops", tags=["Crops"])

from app.weather.routes import router as weather_router
app.include_router(weather_router, prefix="/weather", tags=["Weather"])

from app.community.routes import router as community_router
app.include_router(community_router, prefix="/community", tags=["Community"])

# Preload (lazy now in predict.py)
from app.diagnosis import predict
logger.info("✅ All routers mounted; model status is checked lazily")

# ROOT
@app.get("/")
async def root():
    return {"status": "running", "version": "3.1-improved", "message": "Krishi Vision backend enhanced: TFLite, Chat fallback, Security"}

# HEALTH with limits
@app.get("/health")
@limiter.limit("10/second")
async def health_check(request: Request):
    diagnosis_status = predict.get_model_status()
    try:
        get_db().command("ping")
        database_available = True
    except Exception:
        logger.warning("Database health check failed")
        database_available = False
    payload = {
        "service": "krishi-vision",
        "backend": "fastapi 3.1",
        "ready": database_available,
        "rate_limit_storage": "redis" if REDIS_URL else "process_memory",
        "features": {
            "leaf_diagnosis": diagnosis_status,
            "weather": {"configured": bool(WEATHER_API_KEY)},
            "database": {"available": database_available},
        },
    }
    if not database_available:
        return JSONResponse(status_code=503, content=payload)
    return payload

# DB TEST
@app.get("/test-db")
@limiter.limit("5/minute")
async def test_db(request: Request):
    try:
        db = get_db()
        collections = list(db.list_collection_names())
        return {"db_connected": True, "collections": collections}
    except Exception:
        logger.warning("Database test failed")
        raise HTTPException(status_code=503, detail="Database service is unavailable")

# Exception handlers
@app.exception_handler(RateLimitExceeded)
async def rate_limit_handler(request: Request, exc: RateLimitExceeded):
    logger.warning(f"Rate limit exceeded for {get_remote_address(request)}")
    raise HTTPException(status_code=429, detail="Rate limit exceeded. Try again later.")

@app.exception_handler(ValueError)
async def value_error_handler(request: Request, exc: ValueError):
    logger.error(f"Config error: {exc}")
    raise HTTPException(status_code=500, detail="Server configuration error. Contact admin.")
