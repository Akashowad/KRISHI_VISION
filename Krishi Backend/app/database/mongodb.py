from pymongo import MongoClient
from app.config import MONGO_URL, DATABASE_NAME

try:
    client = MongoClient(MONGO_URL, serverSelectionTimeoutMS=5000)
    # Verify connection
    client.admin.command('ping')
    db = client[DATABASE_NAME]
    print(f"✅ MongoDB Connected to {DATABASE_NAME}")
except Exception as e:
    print(f"❌ MongoDB Connection Error: {str(e)}")
    db = None


def get_db():
    if db is None:
        raise RuntimeError("Database connection not established")
    return db