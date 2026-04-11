from fastapi import APIRouter, UploadFile, HTTPException
from app.utils.file_upload import save_image
from app.knowledge.disease_db import DISEASE_DATABASE
from app.diagnosis.predict import predict_leaf

router = APIRouter(prefix="/diagnosis", tags=["Diagnosis"])

@router.post("/scan-leaf")
async def scan_leaf(file: UploadFile):
    try:
        image_path = save_image(file)
        result = predict_leaf(image_path)
        
        # If model is not loaded, return fallback
        if isinstance(result, tuple):
            disease_code, disease_name, confidence = result
            data = DISEASE_DATABASE.get(disease_code, {
                "description": f"Model not available. Detected: {disease_name}",
                "solution": "Please ensure the ML model is properly trained and loaded.",
                "medicine": "N/A",
                "prevention": "N/A"
            })
            return {
                "disease_code": disease_code,
                "disease": disease_name,
                "plant_type": disease_code.split("___")[0] if "___" in disease_code else "Unknown",
                "confidence": confidence,
                "description": data["description"],
                "solution": data["solution"],
                "medicine": data["medicine"],
                "prevention": data["prevention"]
            }
        
        # New format with detailed info
        return result
        
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))