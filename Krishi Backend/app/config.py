import os
import secrets
import warnings
from urllib.parse import urlsplit
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

APP_ENV = os.getenv("APP_ENV", "development").strip().lower()
if APP_ENV not in {"development", "test", "production"}:
    raise ValueError("APP_ENV must be development, test, or production")

# ========== DATABASE ==========
MONGO_URL = os.getenv("MONGO_URL", "mongodb://127.0.0.1:27017")
DATABASE_NAME = os.getenv("DATABASE_NAME", "krishi_vision")

# ========== SECURITY ==========
SECRET_KEY = os.getenv("SECRET_KEY", "")
if APP_ENV == "production" and (
    len(SECRET_KEY) < 32
    or SECRET_KEY.lower().startswith(("your_", "change-this", "replace_"))
):
    raise ValueError("Production requires a strong SECRET_KEY of at least 32 characters")
if not SECRET_KEY:
    SECRET_KEY = secrets.token_urlsafe(32)
    warnings.warn(
        "SECRET_KEY is not set; using a temporary development key. "
        "Set SECRET_KEY in the backend environment before deployment.",
        RuntimeWarning,
        stacklevel=2,
    )
ALGORITHM = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "30"))

# ========== EXTERNAL APIs ==========
WEATHER_API_KEY = os.getenv("WEATHER_API_KEY", "")
OPENWEATHER_BASE_URL = os.getenv(
    "OPENWEATHER_BASE_URL",
    "https://api.openweathermap.org/data/2.5",
)

# ========== API OPERATIONS ==========
REDIS_URL = os.getenv("REDIS_URL", "")

# ========== FIREBASE ==========
FIREBASE_PROJECT_ID = os.getenv("FIREBASE_PROJECT_ID", "")
FIREBASE_SERVICE_ACCOUNT_JSON = os.getenv("FIREBASE_SERVICE_ACCOUNT_JSON", "")
FIREBASE_SERVICE_ACCOUNT_PATH = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH", os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "krishi-vision-f294d-firebase-adminsdk-fbsvc-2d0912bd56.json"))

# ========== TWILIO (OTP SMS) ==========
TWILIO_ACCOUNT_SID = os.getenv("TWILIO_ACCOUNT_SID", "")
TWILIO_AUTH_TOKEN = os.getenv("TWILIO_AUTH_TOKEN", "")
TWILIO_PHONE_NUMBER = os.getenv("TWILIO_PHONE_NUMBER", "")

# ========== FRONTEND ==========
FRONTEND_URL = os.getenv("FRONTEND_URL", "http://localhost:3000")
DEFAULT_CORS_ORIGINS = (
    "http://localhost:3000,"
    "http://localhost:8000,"
    "http://localhost:8010,"
    "http://localhost:8080,"
    "http://localhost:8081,"
    "http://127.0.0.1:3000,"
    "http://127.0.0.1:8080,"
    "http://127.0.0.1:8081"
)
CORS_ORIGINS = tuple(
    origin.strip()
    for origin in os.getenv(
        "CORS_ORIGINS",
        f"{FRONTEND_URL},{DEFAULT_CORS_ORIGINS}",
    ).split(",")
    if origin.strip()
)
if APP_ENV == "production":
    configured_origins = os.getenv("CORS_ORIGINS", "")
    valid_origins = all(
        parsed.scheme == "https"
        and parsed.netloc
        and not parsed.username
        and not parsed.password
        and not parsed.path
        and not parsed.query
        and not parsed.fragment
        for parsed in (urlsplit(origin) for origin in CORS_ORIGINS)
    )
    if not configured_origins or not CORS_ORIGINS or not valid_origins:
        raise ValueError("Production requires explicit HTTPS CORS_ORIGINS")
    if not REDIS_URL.startswith(("redis://", "rediss://")):
        raise ValueError("Production requires REDIS_URL for shared rate limiting")
    if MONGO_URL.startswith(("mongodb://127.0.0.1", "mongodb://localhost")):
        raise ValueError("Production requires a non-local MONGO_URL")

# ========== LOGGING ==========
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
