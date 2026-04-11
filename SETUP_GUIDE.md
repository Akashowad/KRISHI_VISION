# Krishi Vision 3.0 - Setup & Configuration Guide

## ✅ CHANGES COMPLETED

### Backend Fixes (Krishi Backend 3.0)

#### 1. **Fixed Critical Syntax Errors**
- ✅ Fixed `app/diagnosis/routes.py` - corrected malformed endpoint
  - Removed module-level code that was breaking imports
  - Fixed error handling and response structure
  - Added try-catch for ML prediction calls

#### 2. **Registered Missing Routers**
- ✅ Updated `app/main.py` to include all feature routes:
  - `auth_router` - Authentication & user management
  - `diagnosis_router` - Leaf disease diagnosis
  - `chatbox_router` - AI chatbot
  - `recommendation_router` - Fertilizer recommendations
  - `weather_router` - Weather data

#### 3. **Environment Configuration System**
- ✅ Created `app/config.py` - Centralized configuration
- ✅ Created `.env.example` - Template for environment variables
- ✅ All hardcoded values moved to environment variables
  - MongoDB URL
  - JWT SECRET_KEY
  - API Keys (OpenWeather, Firebase)
  - Database name

#### 4. **Fixed Security Issues**
- ✅ Unified SECRET_KEY management (was duplicated in 2 files)
- ✅ Updated `app/utils/security.py` to use config
- ✅ Updated `app/auth/token_service.py` to use config
- ✅ Added `get_current_user()` function for protected routes

#### 5. **Firebase Integration**
- ✅ Implemented Firebase token verification in `google_login` endpoint
- ✅ Added user creation on first Google login
- ✅ Stores firebase_uid for future authentication

#### 6. **User Profile Enhancement**
- ✅ Updated `app/models/user_model.py` with expanded fields:
  - phone, location, picture, crops, language, avatar
- ✅ Enhanced `/auth/profile` endpoint to return full user data
- ✅ Updated registration to store additional user info

#### 7. **Database Configuration**
- ✅ Updated `app/database/mongodb.py` to use config system
- ✅ Added connection validation
- ✅ Better error handling for connection failures

#### 8. **Disease Database Expansion**
- ✅ Expanded `app/knowledge/disease_db.py` from 2 to 13 diseases:
  - Tomato Leaf Spot, Early Blight, Late Blight
  - Powdery Mildew, Leaf Curl, Bacterial Spot
  - Septoria Leaf Spot, Anthracnose
  - Blossom End Rot, Yellow Leaf Curl
  - Verticillium Wilt, Fusarium Wilt
  - Healthy, Unknown Disease

#### 9. **Weather API Configuration**
- ✅ Updated `app/weather/routes.py` to use config
- ✅ Added proper error handling
- ✅ Returns formatted weather data

### Frontend Fixes (krishi_vision_3)

#### 1. **API Configuration**
- ✅ Updated `lib/config/api_config.dart` - Multiple environment support
  - Development (ngrok for testing)
  - Android emulator (10.0.2.2)
  - Real device configuration
  - Production configuration (placeholder)

#### 2. **API Service Update**
- ✅ Updated `lib/services/api_service.dart` to use `ApiConfig`
- ✅ Removed hardcoded ngrok URL
- ✅ Can now easily switch between environments

#### 3. **Dependencies**
- ✅ Updated `requirements.txt` - Added `python-dotenv` and `pydantic-settings`

---

## 🚀 GETTING STARTED

### Backend Setup

#### 1. Create Virtual Environment
```bash
cd "a:\krishi vision\Krishi Backend 3.0"
python -m venv venv
venv\Scripts\activate
```

#### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

#### 3. Setup Environment Variables
Copy `.env.example` to `.env` and configure:
```bash
cp .env.example .env
```

Edit `.env` with your values:
```env
# MongoDB
MONGO_URL=mongodb://127.0.0.1:27017
DATABASE_NAME=krishi_vision

# Security (Change these!)
SECRET_KEY=your-strong-secret-key-here-min-32-chars
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# External APIs
WEATHER_API_KEY=your_openweather_api_key
FIREBASE_PROJECT_ID=your_firebase_project_id

# Frontend
FRONTEND_URL=http://localhost:3000
```

#### 4. Start MongoDB
```bash
# If you have MongoDB installed locally
mongod

# Or use MongoDB Atlas - update MONGO_URL in .env
```

#### 5. Run Backend
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Backend will be available at: `http://localhost:8000`
API docs: `http://localhost:8000/docs`

---

### Frontend Setup  
**For Real Device:**
```dart
// Find your PC IP (ipconfig on Windows, ifconfig on Mac/Linux)
static const String baseUrl = "http://YOUR_PC_IP:8000";
```

#### 2. Run Flutter App
```bash
cd "a:\krishi vision\krishi_vision_3"
flutter pub get
flutter run
```

---

## 📋 API Endpoints Reference

### Authentication
- `POST /auth/register` - Register new user
- `POST /auth/login` - Email/password login
- `POST /auth/google-login` - Google Firebase login
- `POST /auth/send-otp` - Send OTP to phone
- `POST /auth/verify-otp` - Verify OTP login
- `POST /auth/refresh` - Refresh access token
- `POST /auth/logout` - Logout and revoke token
- `GET /auth/profile` - Get user profile (protected)

### Disease Diagnosis
- `POST /diagnosis/scan-leaf` - Analyze leaf image

### Recommendations
- `GET /recommend/fertilizer` - Get fertilizer recommendations

### Weather
- `GET /weather/{city}` - Get weather data for city

### Chatbot
- `POST /chatbot/ask` - Ask farming question

---

## ⚠️ REMAINING WORK

### High Priority
1. **ML Model Setup** ⏳ IN PROGRESS
   - Training comprehensive ML model (38 plant diseases)
   - 70,295 training images being processed
   - **Check status**: `cd model && python check_training_status.py`
   - **Auto-complete**: System will automatically run post-training setup when done

2. **Chatbot Implementation**
   - Implement actual AI responses (currently hardcoded)
   - Integrate with NLP library

3. **SMS/Email for OTP**
   - Currently logs to console
   - Integrate Twilio or similar service

### Medium Priority
1. **Crop Management Endpoints**
   - Create `/crops` endpoints (CRUD)
   - Store user's crop information

2. **Soil Analysis**
   - Implement `/soil` endpoints

3. **Notifications**
   - Setup push notifications
   - Weather alerts based on location

### Low Priority
1. **Performance Optimization**
   - Add database indexing
   - Cache frequently accessed data

2. **Rate Limiting**
   - Implement API rate limiting

3. **Monitoring & Logging**
   - Setup error tracking (e.g., Sentry)
   - Add structured logging

### Automated Training Completion System

The system now includes automated post-training setup that runs when training completes:

**Files Created:**
- `model/post_training_setup.py` - Automated setup script
- `model/check_training_status.py` - Manual status checker
- `model/auto_complete_training.ps1` - PowerShell monitor
- `model/auto_complete_training.bat` - Batch file monitor

**What Happens Automatically:**
1. ✅ Model validation (size, loading, classes)
2. ✅ Prediction system testing
3. ✅ API endpoint verification
4. ✅ Documentation updates
5. ✅ Training summary generation
6. ✅ System readiness confirmation

**Check Training Status:**
```bash
cd "a:\krishi vision\Krishi Backend 3.0\model"
python check_training_status.py
```

**Expected Training Time:** 6-9 hours total
- Phase 1 (10 epochs): ~2-3 hours
- Phase 2 (20 epochs): ~4-6 hours

---

## 🔐 Security Notes

1. **Never commit `.env` file** - It's in `.gitignore`
2. **Change SECRET_KEY in production** - Use strong, random value
3. **Use HTTPS in production** - Update API config
4. **Rotate API keys regularly** - Especially Firebase and OpenWeather
5. **Validate all user inputs** - Already done with Pydantic models
6. **Implement CORS carefully** - Currently allows all origins (⚠️ change for production)

---

## 🐛 Troubleshooting

### MongoDB Connection Error
```
❌ MongoDB Connection Error
```
- Ensure MongoDB is running
- Check MONGO_URL in .env
- Verify connection string format

### API Key Errors
```
500 Weather service error
```
- Check WEATHER_API_KEY in .env
- Verify API key is valid from OpenWeather

### Firebase Token Errors
```
400 Invalid Firebase token
```
- Verify id_token is valid JWT from Firebase
- Check FIREBASE_PROJECT_ID in .env

### Flutter Connection Refused
```
Failed to connect to x.x.x.x
```
- Check baseUrl in `lib/config/api_config.dart`
- Ensure backend is running
- Check firewall settings

---

## 📚 Documentation

- Backend API Docs: http://localhost:8000/docs (Swagger UI)
- OpenWeather API: https://openweathermap.org/api
- Firebase Documentation: https://firebase.google.com/docs
- FastAPI: https://fastapi.tiangolo.com/
- MongoDB: https://docs.mongodb.com/

---

**Last Updated:** April 5, 2026
**Status:** ✅ Critical issues fixed, ready for feature development
