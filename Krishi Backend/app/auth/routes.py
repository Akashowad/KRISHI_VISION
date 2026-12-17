from fastapi import APIRouter, HTTPException, Depends, Body, BackgroundTasks
from fastapi.security import OAuth2PasswordRequestForm
from pydantic import BaseModel
from jose import jwt, JWTError
from datetime import datetime
import os

from app.models.user_model import UserRegister
from app.database.mongodb import get_db
from app.config import SECRET_KEY, ALGORITHM

from app.utils.security import (
    hash_password,
    verify_password,
    get_current_user
)

# ✅ TOKEN SERVICE
from app.auth.token_service import (
    create_access_token,
    create_refresh_token,
)

# OTP system
from app.auth.otp_store import generate_otp, verify_otp, _send_sms_blocking
from app.auth.firebase_admin import verify_firebase_token


router = APIRouter(tags=["Auth"])

# =====================================================
# REQUEST MODELS
# =====================================================

class SendOTPRequest(BaseModel):
    name: str
    phone: str


class VerifyOTPRequest(BaseModel):
    phone: str
    otp: str


# =====================================================
# REGISTER
# =====================================================

@router.post("/register")
def register(user: UserRegister):
    db = get_db()
    users = db["users"]

    if users.find_one({"email": user.email}):
        raise HTTPException(status_code=400, detail="Email already registered")

    users.insert_one({
        "name": user.name,
        "email": user.email,
        "phone": user.phone or "",
        "password": hash_password(user.password),
        "location": "",
        "picture": "",
        "crops": [],
        "language": "English",
        "auth_type": "email",
        "created_at": datetime.utcnow()
    })

    return {
        "message": "User registered successfully",
        "email": user.email
    }


# =====================================================
# LOGIN (EMAIL + PASSWORD)
# =====================================================

@router.post("/login")
def login(form_data: OAuth2PasswordRequestForm = Depends()):

    db = get_db()
    users = db["users"]

    db_user = users.find_one({"email": form_data.username})

    if not db_user:
        raise HTTPException(status_code=401, detail="Invalid credentials")

    if not verify_password(form_data.password, db_user["password"]):
        raise HTTPException(status_code=401, detail="Invalid credentials")

    access_token = create_access_token({"sub": db_user["email"]})
    refresh_token = create_refresh_token({"sub": db_user["email"]})

    # ✅ STORE REFRESH TOKEN SESSION
    db["refresh_tokens"].insert_one({
        "user": db_user["email"],
        "token": refresh_token,
        "created_at": datetime.utcnow()
    })

    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer"
    }


# =====================================================
# SEND OTP
# =====================================================

@router.post("/send-otp")
async def send_otp(data: SendOTPRequest, background_tasks: BackgroundTasks):
    db = get_db()
    users = db["users"]

    users.update_one(
        {"phone": data.phone},
        {
            "$set": {
                "name": data.name,
                "phone": data.phone,
                "auth_type": "otp",
                "updated_at": datetime.utcnow()
            },
            "$setOnInsert": {
                "email": "",
                "location": "",
                "picture": "",
                "crops": [],
                "language": "English",
                "created_at": datetime.utcnow()
            }
        },
        upsert=True
    )

    otp = generate_otp(data.phone)
    
    # Send SMS in background (non-blocking)
    background_tasks.add_task(_send_sms_blocking, data.phone, otp)

    if os.getenv("APP_ENV", "development").strip().lower() != "production":
        print(f"[OK] OTP generated for {data.phone}: {otp}")

    return {
        "message": "OTP sent successfully",
        "phone": data.phone
    }


# =====================================================
# VERIFY OTP LOGIN
# =====================================================

@router.post("/verify-otp")
def verify_otp_api(data: VerifyOTPRequest):

    if not verify_otp(data.phone, data.otp):
        raise HTTPException(status_code=400, detail="Invalid OTP")

    db = get_db()
    users = db["users"]

    if not users.find_one({"phone": data.phone}):
        users.insert_one({
            "name": "Farmer",
            "email": "",
            "phone": data.phone,
            "location": "",
            "picture": "",
            "crops": [],
            "language": "English",
            "auth_type": "otp",
            "created_at": datetime.utcnow()
        })

    access_token = create_access_token({"sub": data.phone})
    refresh_token = create_refresh_token({"sub": data.phone})

    db["refresh_tokens"].insert_one({
        "user": data.phone,
        "token": refresh_token,
        "created_at": datetime.utcnow()
    })

    return {
        "message": "Login successful",
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer"
    }


# =====================================================
# GOOGLE LOGIN
# =====================================================

# Removed insecure verify_firebase_token - now in firebase_admin.py with proper verification

@router.post("/google-login")
def google_login(data: dict = Body(...)):
    id_token = data.get("id_token")
    
    if not id_token:
        raise HTTPException(status_code=400, detail="Token missing")
    
    # Verify Firebase token and extract user info (secure)
    firebase_user = verify_firebase_token(id_token)
    user_id = firebase_user["uid"]
    
    db = get_db()
    users = db["users"]
    
    # Check if user exists, if not create new user
    existing_user = users.find_one({"firebase_uid": user_id})
    
    if not existing_user:
        users.insert_one({
            "firebase_uid": user_id,
            "email": firebase_user.get("email", ""),
            "name": firebase_user.get("name", "Farmer"),
            "picture": firebase_user.get("picture", ""),
            "auth_type": "google",
            "created_at": datetime.utcnow()
        })
    
    # Create tokens
    access_token = create_access_token({"sub": user_id, "email": firebase_user.get("email")})
    refresh_token = create_refresh_token({"sub": user_id})
    
    # Store refresh token session
    db["refresh_tokens"].insert_one({
        "user": user_id,
        "token": refresh_token,
        "created_at": datetime.utcnow()
    })
    
    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer",
        "user": {
            "uid": user_id,
            "email": firebase_user.get("email"),
            "name": firebase_user.get("name"),
            "picture": firebase_user.get("picture")
        }
    }


# =====================================================
# REFRESH TOKEN (🔥 SILENT LOGIN)
# =====================================================

@router.post("/refresh")
def refresh_token_api(data: dict = Body(...)):

    refresh_token = data.get("refresh_token")

    if not refresh_token:
        raise HTTPException(status_code=400, detail="Token missing")

    try:
        payload = jwt.decode(
            refresh_token,
            SECRET_KEY,
            algorithms=[ALGORITHM]
        )

        if payload.get("type") != "refresh":
            raise HTTPException(status_code=401, detail="Invalid token type")

        user = payload.get("sub")

    except JWTError:
        raise HTTPException(status_code=401, detail="Invalid refresh token")

    db = get_db()

    saved = db["refresh_tokens"].find_one({"token": refresh_token})

    if not saved:
        raise HTTPException(status_code=401, detail="Token revoked")

    new_access = create_access_token({"sub": user})

    return {
        "access_token": new_access,
        "token_type": "bearer"
    }


# =====================================================
# LOGOUT (SESSION REVOKE)
# =====================================================

@router.post("/logout")
def logout(data: dict = Body(...)):

    refresh_token = data.get("refresh_token")

    if not refresh_token:
        raise HTTPException(status_code=400, detail="Token missing")

    db = get_db()

    db["refresh_tokens"].delete_one({"token": refresh_token})

    return {"message": "Logged out successfully"}


# =====================================================
# PROTECTED PROFILE
# =====================================================

@router.get("/profile")
def user_profile(current_user: str = Depends(get_current_user)):
    db = get_db()
    users = db["users"]
    
    # Try to find by firebase_uid first, then by email
    user_doc = users.find_one({"firebase_uid": current_user})
    if not user_doc:
        user_doc = users.find_one({"email": current_user})
    if not user_doc:
        user_doc = users.find_one({"phone": current_user})
    
    if not user_doc:
        raise HTTPException(status_code=404, detail="User not found")
    
    # Remove sensitive fields
    user_doc.pop("password", None)
    user_doc.pop("_id", None)
    
    return {
        "user": user_doc,
        "message": "Profile data"
    }
