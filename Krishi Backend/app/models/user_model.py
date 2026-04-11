from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import datetime


class UserRegister(BaseModel):
    name: str
    email: EmailStr
    password: str
    phone: Optional[str] = None


class UserLogin(BaseModel):
    email: EmailStr
    password: str


class UserProfile(BaseModel):
    """Complete user profile model"""
    name: str
    email: EmailStr
    phone: Optional[str] = None
    location: Optional[str] = None
    picture: Optional[str] = None
    crops: Optional[List[str]] = []
    language: Optional[str] = "English"
    avatar: Optional[str] = None
    
    class Config:
        from_attributes = True


class UserDBModel(UserProfile):
    """Database user model with metadata"""
    firebase_uid: Optional[str] = None
    auth_type: Optional[str] = "email"  # email, google, otp
    created_at: datetime
    updated_at: Optional[datetime] = None