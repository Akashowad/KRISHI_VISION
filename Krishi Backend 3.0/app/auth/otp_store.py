# app/auth/otp_store.py

import random
import time
from twilio.rest import Client
from app.config import (
    TWILIO_ACCOUNT_SID,
    TWILIO_AUTH_TOKEN,
    TWILIO_PHONE_NUMBER
)

# In-memory OTP storage
otp_db = {}

OTP_EXPIRY_SECONDS = 300  # 5 minutes


def generate_otp(phone: str):
    """Generate and store OTP, then send via SMS"""
    otp = str(random.randint(100000, 999999))

    otp_db[phone] = {
        "otp": otp,
        "time": time.time()
    }

    # Send OTP via SMS
    try:
        if TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN and TWILIO_PHONE_NUMBER:
            client = Client(TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN)
            message = client.messages.create(
                body=f"Your Krishi Vision OTP is: {otp}. Valid for 5 minutes.",
                from_=TWILIO_PHONE_NUMBER,
                to=phone
            )
            print(f"✅ OTP sent to {phone}: {message.sid}")
        else:
            print(f"⚠️  Twilio not configured. OTP for {phone}: {otp}")
    except Exception as e:
        print(f"❌ Failed to send OTP to {phone}: {str(e)}")
        print(f"📝 OTP for {phone}: {otp} (fallback - check console)")

    return otp


def verify_otp(phone: str, otp: str):
    """Verify OTP"""
    data = otp_db.get(phone)

    if not data:
        return False

    # expiry check
    if time.time() - data["time"] > OTP_EXPIRY_SECONDS:
        del otp_db[phone]
        return False

    if data["otp"] == otp:
        del otp_db[phone]
        return True

    return False