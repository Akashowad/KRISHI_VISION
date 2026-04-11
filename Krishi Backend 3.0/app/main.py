from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from app.auth.routes import router as auth_router
from app.diagnosis.routes import router as diagnosis_router
from app.chatbox.routes import router as chatbox_router
from app.recommendation.routes import router as recommendation_router
from app.database.mongodb import get_db

app = FastAPI(title="Krishi Vision Backend 3.0")


# ==============================
# CORS
# ==============================

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ==============================
# ROUTERS
# ==============================

app.include_router(auth_router)
app.include_router(diagnosis_router)
app.include_router(chatbox_router)
app.include_router(recommendation_router)


# ==============================
# ROOT
# ==============================

@app.get("/")
def root():
    return {
        "status": "running",
        "message": "Krishi Vision backend is live"
    }


# ==============================
# HEALTH
# ==============================

@app.get("/health")
def health_check():
    return {
        "service": "krishi-vision",
        "backend": "fastapi",
        "ready": True
    }


# ==============================
# TEST DATABASE
# ==============================

@app.get("/test-db")
def test_db():

    try:
        db = get_db()

        collections = list(db.list_collection_names())

        return {
            "db_connected": True,
            "collections": collections
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))