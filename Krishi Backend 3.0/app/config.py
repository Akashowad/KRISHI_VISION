import os
from dotenv import load_dotenv

# Load environment variables from .env file
load_dotenv()

# ========== DATABASE ==========
MONGO_URL = os.getenv("MONGO_URL", "mongodb://127.0.0.1:27017")
DATABASE_NAME = os.getenv("DATABASE_NAME", "krishi_vision")

# ========== SECURITY ==========
SECRET_KEY = os.getenv("SECRET_KEY", "your-secret-key-change-in-production")
ALGORITHM = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "30"))

# ========== EXTERNAL APIs ==========
WEATHER_API_KEY = os.getenv("WEATHER_API_KEY", "")
OPENWEATHER_BASE_URL = "http://api.openweathermap.org/data/2.5"

# ========== FIREBASE ==========
FIREBASE_PROJECT_ID = os.getenv("FIREBASE_PROJECT_ID", "")

# ========== TWILIO (OTP SMS) ==========
TWILIO_ACCOUNT_SID = os.getenv("TWILIO_ACCOUNT_SID", "")
TWILIO_AUTH_TOKEN = os.getenv("TWILIO_AUTH_TOKEN", "")
TWILIO_PHONE_NUMBER = os.getenv("TWILIO_PHONE_NUMBER", "")

# ========== FRONTEND ==========
FRONTEND_URL = os.getenv("FRONTEND_URL", "http://localhost:3000")

# ========== LOGGING ==========
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
