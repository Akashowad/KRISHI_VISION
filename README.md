# 🌾 Krishi Vision 3.0 - AI-Powered Agricultural Assistant

**An intelligent mobile application that empowers Indian farmers with AI-driven disease detection, weather forecasting, chatbot support, and personalized agricultural recommendations.**

![Status](https://img.shields.io/badge/Status-Active%20Development-green)
![Python](https://img.shields.io/badge/Backend-Python%203.9+-blue)
![Flutter](https://img.shields.io/badge/Frontend-Flutter%203.0+-blue)
![MongoDB](https://img.shields.io/badge/Database-MongoDB-green)

---

## 🎯 Features

### 🔍 Leaf Disease Diagnosis
- AI-powered leaf image analysis using deep learning
- Identifies 38+ plant diseases
- Provides treatment recommendations

### 🌤️ Weather Integration
- Real-time weather data by location
- Agricultural weather alerts
- Crop-specific recommendations

### 🌱 Fertilizer Recommendations
- Personalized fertilizer suggestions
- Crop-specific guidance
- Dosage and application tips

### 💬 AI Chatbot
- Ask farming-related questions
- Get instant agricultural advice
- Multi-language support

### 👤 User Management
- Firebase Google authentication
- OTP-based phone verification
- User profile with crop tracking

---

## 🛠️ Tech Stack

### Backend
- **Framework**: FastAPI (Python)
- **Database**: MongoDB
- **ML/AI**: TensorFlow, Keras
- **Authentication**: JWT + Firebase
- **APIs**: OpenWeather API

### Frontend
- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **Authentication**: Firebase Auth
- **API Communication**: HTTP Client

### DevOps
- RESTful API architecture
- Docker-ready (coming soon)
- Environment-based configuration

---

## 📁 Project Structure

```
krishi-vision/
├── Krishi Backend/          # FastAPI backend server
│   ├── app/
│   │   ├── auth/            # Authentication & user management
│   │   ├── diagnosis/       # Leaf disease diagnosis
│   │   ├── chatbox/         # AI chatbot
│   │   ├── recommendation/  # Fertilizer recommendations
│   │   ├── weather/         # Weather API integration
│   │   ├── database/        # MongoDB connection
│   │   ├── models/          # Pydantic data models
│   │   ├── utils/           # Helper functions
│   │   └── config.py        # Environment configuration
│   ├── model/               # ML model (leaf disease)
│   └── requirements.txt
│
├── krishi frontend/         # Flutter mobile app
│   ├── lib/
│   │   ├── config/          # API configuration
│   │   ├── services/        # API services
│   │   ├── providers/       # State management
│   │   ├── screens/         # UI screens
│   │   ├── widgets/         # Reusable components
│   │   └── main.dart
│   ├── android/             # Android configuration
│   ├── ios/                 # iOS configuration
│   └── pubspec.yaml
│
├── SETUP_GUIDE.md          # Detailed setup instructions
├── README.md               # This file
└── .env.example            # Environment variables template
```

---

## 🚀 Quick Start

### Prerequisites
- Python 3.9+
- Flutter 3.0+
- MongoDB
- Git

### Backend Setup

```bash
# 1. Navigate to backend directory
cd "Krishi Backend"

# 2. Create virtual environment
python -m venv venv
venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Setup environment variables
cp .env.example .env
# Edit .env with your configuration

# 5. Start MongoDB
mongod

# 6. Run backend server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Backend API will be available at: `http://localhost:8000`
API Documentation: `http://localhost:8000/docs`

### Frontend Setup

```bash
# 1. Navigate to frontend directory
cd "krishi frontend"

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

---

## 📋 API Endpoints

### Authentication (`/auth`)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/register` | Register new user |
| POST | `/login` | Email/password login |
| POST | `/google-login` | Firebase Google login |
| POST | `/send-otp` | Send OTP to phone |
| POST | `/verify-otp` | Verify OTP login |
| POST | `/refresh` | Refresh access token |
| POST | `/logout` | Logout user |
| GET | `/profile` | Get user profile (protected) |

### Disease Diagnosis (`/diagnosis`)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/scan-leaf` | Analyze leaf image |

### Recommendations (`/recommend`)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/fertilizer` | Get fertilizer recommendations |

### Weather (`/weather`)
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/{city}` | Get weather data for city |

### Chatbot (`/chatbot`)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/ask` | Ask farming question |

---

## 🔐 Environment Variables

Create a `.env` file in the `Krishi Backend` directory:

```env
# MongoDB
MONGO_URL=mongodb://127.0.0.1:27017
DATABASE_NAME=krishi_vision

# Security
SECRET_KEY=your-strong-secret-key-here-min-32-chars
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# External APIs
WEATHER_API_KEY=your_openweather_api_key
FIREBASE_PROJECT_ID=your_firebase_project_id

# Frontend
FRONTEND_URL=http://localhost:3000
```

---

## 🧠 AI Models

### Leaf Disease Detection
- **Model**: Trained deep neural network (TensorFlow/Keras)
- **Diseases Detected**: 38+ plant diseases
- **Training Data**: 70,295+ images
- **Accuracy**: [To be updated]
- **Location**: `Krishi Backend/model/leaf_model.h5`

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📚 Documentation

- **Setup Guide**: See [SETUP_GUIDE.md](./SETUP_GUIDE.md)
- **Backend API Docs**: http://localhost:8000/docs (when running)
- **FastAPI**: https://fastapi.tiangolo.com/
- **Flutter**: https://flutter.dev/docs
- **MongoDB**: https://docs.mongodb.com/
- **Firebase**: https://firebase.google.com/docs

---

## 🐛 Troubleshooting

### MongoDB Connection Error
```
❌ MongoDB Connection Error
```
- Ensure MongoDB is running: `mongod`
- Check `MONGO_URL` in `.env`
- Verify connection string format

### API Connection Failed
```
Failed to connect to x.x.x.x
```
- Check backend URL in frontend config
- Ensure backend is running on port 8000
- Check firewall settings

### Firebase Token Invalid
```
400 Invalid Firebase token
```
- Verify Firebase project ID in `.env`
- Check `id_token` is valid JWT from Firebase
- Regenerate Firebase credentials if needed

---

## 📊 Project Status

### ✅ Completed
- Backend API structure (FastAPI)
- Authentication system (JWT + Firebase)
- MongoDB integration
- Disease diagnosis endpoints
- Weather API integration
- User profile management
- Environment configuration system

### 🚧 In Progress
- ML model training (38 diseases, 70k+ images)
- Mobile app UI/UX refinement
- Chatbot implementation

### 📋 Planned
- Crop management endpoints
- Soil analysis feature
- Push notifications
- Performance optimization
- Docker containerization
- CI/CD pipeline

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 👥 Team

**Developer**: Akash Owad

---

## 📧 Support

For issues, questions, or suggestions, please open an [issue](https://github.com/Akashowad/KRISHI_VISION/issues) on GitHub.

---

**Last Updated**: April 11, 2026  
**Repository**: https://github.com/Akashowad/KRISHI_VISION
