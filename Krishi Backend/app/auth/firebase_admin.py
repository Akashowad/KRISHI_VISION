import json
import os

import firebase_admin
from firebase_admin import auth, credentials
from fastapi import HTTPException
from loguru import logger

from app.config import (
    APP_ENV,
    FIREBASE_PROJECT_ID,
    FIREBASE_SERVICE_ACCOUNT_JSON,
    FIREBASE_SERVICE_ACCOUNT_PATH,
)


_firebase_initialized = bool(firebase_admin._apps)
if not _firebase_initialized:
    try:
        if FIREBASE_SERVICE_ACCOUNT_JSON:
            credential = credentials.Certificate(json.loads(FIREBASE_SERVICE_ACCOUNT_JSON))
            firebase_admin.initialize_app(credential, {"projectId": FIREBASE_PROJECT_ID})
            _firebase_initialized = True
        elif FIREBASE_SERVICE_ACCOUNT_PATH and os.path.exists(FIREBASE_SERVICE_ACCOUNT_PATH):
            credential = credentials.Certificate(FIREBASE_SERVICE_ACCOUNT_PATH)
            firebase_admin.initialize_app(credential, {"projectId": FIREBASE_PROJECT_ID})
            _firebase_initialized = True
        else:
            logger.warning("Firebase service account is not configured")
    except Exception as exc:
        logger.error(f"Firebase Admin initialization failed: {exc}")


def verify_firebase_token(id_token: str):
    """Verify a Firebase ID token with Firebase Admin; never trust decoded claims."""
    if not _firebase_initialized:
        if APP_ENV == "production":
            raise HTTPException(status_code=503, detail="Firebase authentication is not configured")
        raise HTTPException(status_code=401, detail="Firebase authentication is not configured")

    try:
        return auth.verify_id_token(id_token)
    except Exception as exc:
        logger.warning(f"Firebase token verification failed: {exc}")
        raise HTTPException(status_code=401, detail="Invalid Firebase token") from exc
