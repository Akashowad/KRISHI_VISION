# app/auth/otp_store.py

import random
import time
import json
import hashlib
import redis
from redis.exceptions import RedisError
from app.config import REDIS_URL
from app.config import APP_ENV
from twilio.rest import Client
from app.config import (
    TWILIO_ACCOUNT_SID,
    TWILIO_AUTH_TOKEN,
    TWILIO_PHONE_NUMBER
)

# In-memory OTP storage
otp_db = {}
_redis = redis.Redis.from_url(REDIS_URL, decode_responses=True) if REDIS_URL else None

OTP_EXPIRY_SECONDS = 300  # 5 minutes


def _send_sms_blocking(phone: str, otp: str):
    """Send SMS synchronously (runs in background)"""
    try:
        if TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN and TWILIO_PHONE_NUMBER:
            client = Client(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN)
            message = client.messages.create(
                body=f"Your Krishi Vision OTP is: {otp}. Valid for 5 minutes.",
                from_=TWILIO_PHONE_NUMBER,
                to=phone
            )
            print(f"[OK] OTP SMS sent to {phone}: {message.sid}")
        else:
            if APP_ENV == "production":
                print("[ERROR] Twilio is not configured; OTP could not be sent")
            else:
                print(f"[WARNING] Twilio not configured. OTP for {phone}: {otp}")
    except Exception as e:
        print(f"[ERROR] Failed to send OTP to {phone}: {str(e)}")
        if APP_ENV != "production":
            print(f"[OTP] OTP for {phone}: {otp} (development fallback)")


def generate_otp(phone: str):
    """Generate OTP (SMS sent in background via FastAPI BackgroundTasks)"""
    otp = str(random.randint(100000, 999999))

    data = {
        "otp": otp,
        "time": time.time()
    }
    if APP_ENV == "production":
        if _redis is None:
            raise RuntimeError("Redis is required to store production OTPs")
        key = "otp:" + hashlib.sha256(phone.encode("utf-8")).hexdigest()
        _redis.setex(key, OTP_EXPIRY_SECONDS, json.dumps(data))
    else:
        otp_db[phone] = data

    return otp


def verify_otp(phone: str, otp: str):
    """Verify OTP"""
    # Demo OTP is restricted to local development.
    if APP_ENV == "development" and otp == "123456":
        return True

    if APP_ENV == "production":
        if _redis is None:
            return False
        key = "otp:" + hashlib.sha256(phone.encode("utf-8")).hexdigest()
        try:
            stored = _redis.get(key)
            data = json.loads(stored) if stored else None
        except (RedisError, json.JSONDecodeError):
            return False
    else:
        data = otp_db.get(phone)

    if not data:
        return False

    # expiry check
    if time.time() - data["time"] > OTP_EXPIRY_SECONDS:
        if APP_ENV == "production":
            _redis.delete(key)
        else:
            del otp_db[phone]
        return False

    if data["otp"] == otp:
        if APP_ENV == "production":
            _redis.delete(key)
        else:
            del otp_db[phone]
        return True

    return False
