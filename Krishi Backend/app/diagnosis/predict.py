import os
import tensorflow as tf
import numpy as np
from PIL import Image
from app.knowledge.disease_db import DISEASE_DATABASE
from model.config import CLASSES as MODEL_CLASSES

MODEL_PATH = os.path.join("model", "leaf_model.h5")

model = None
if os.path.exists(MODEL_PATH):
    model = tf.keras.models.load_model(MODEL_PATH)
    if model.output_shape[-1] != len(MODEL_CLASSES):
        print(f"WARNING: Loaded model output size {model.output_shape[-1]} does not match class count {len(MODEL_CLASSES)}")

# Use the same class order as the trained model
classes = MODEL_CLASSES

# Friendly names for display
class_names_display = {
    "Apple___Apple_scab": "Apple Scab",
    "Apple___Black_rot": "Apple Black Rot",
    "Apple___Cedar_apple_rust": "Apple Cedar Apple Rust",
    "Apple___healthy": "Apple Healthy",
    "Blueberry___healthy": "Blueberry Healthy",
    "Cherry_(including_sour)___healthy": "Cherry Healthy",
    "Cherry_(including_sour)___Powdery_mildew": "Cherry Powdery Mildew",
    "Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot": "Corn Cercospora Leaf Spot",
    "Corn_(maize)___Common_rust_": "Corn Common Rust",
    "Corn_(maize)___healthy": "Corn Healthy",
    "Corn_(maize)___Northern_Leaf_Blight": "Corn Northern Leaf Blight",
    "Grape___Black_rot": "Grape Black Rot",
    "Grape___Esca_(Black_Measles)": "Grape Esca (Black Measles)",
    "Grape___healthy": "Grape Healthy",
    "Grape___Leaf_blight_(Isariopsis_Leaf_Spot)": "Grape Leaf Blight",
    "Orange___Haunglongbing_(Citrus_greening)": "Orange Citrus Greening",
    "Peach___Bacterial_spot": "Peach Bacterial Spot",
    "Peach___healthy": "Peach Healthy",
    "Pepper,_bell___Bacterial_spot": "Bell Pepper Bacterial Spot",
    "Pepper,_bell___Bacterial_spot": "Bell Pepper Bacterial Spot",
    "Pepper,_bell___healthy": "Bell Pepper Healthy",
    "Potato___Early_blight": "Potato Early Blight",
    "Potato___healthy": "Potato Healthy",
    "Potato___Late_blight": "Potato Late Blight",
    "Raspberry___healthy": "Raspberry Healthy",
    "Soybean___healthy": "Soybean Healthy",
    "Squash___Powdery_mildew": "Squash Powdery Mildew",
    "Strawberry___healthy": "Strawberry Healthy",
    "Strawberry___Leaf_scorch": "Strawberry Leaf Scorch",
    "Tomato___Bacterial_spot": "Tomato Bacterial Spot",
    "Tomato___Early_blight": "Tomato Early Blight",
    "Tomato___healthy": "Tomato Healthy",
    "Tomato___Late_blight": "Tomato Late Blight",
    "Tomato___Leaf_Mold": "Tomato Leaf Mold",
    "Tomato___Septoria_leaf_spot": "Tomato Septoria Leaf Spot",
    "Tomato___Spider_mites Two-spotted_spider_mite": "Tomato Spider Mites",
    "Tomato___Target_Spot": "Tomato Target Spot",
    "Tomato___Tomato_mosaic_virus": "Tomato Mosaic Virus",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus": "Tomato Yellow Leaf Curl Virus"
}


def predict_leaf(image_path):
    if model is None:
        # Fallback if the ML model is not available
        return "Tomato___healthy", "Healthy", 0.0

    # Load and preprocess image
    image = Image.open(image_path)
    
    # Convert to RGB if necessary
    if image.mode != 'RGB':
        image = image.convert('RGB')
    
    # Resize with fast algorithm
    image = image.resize((224, 224), Image.Resampling.BILINEAR)
    
    # Convert to numpy and normalize
    img = np.array(image, dtype=np.float32) / 255.0
    img = np.expand_dims(img, axis=0)

    # Run prediction with verbose=0 to reduce logging overhead
    prediction = model.predict(img, verbose=0)
    index = prediction.argmax()
    disease_code = classes[index]
    disease_display = class_names_display.get(disease_code, disease_code)
    confidence = float(prediction.max())

    # Extract plant type from disease code
    plant_type = disease_code.split("___")[0] if "___" in disease_code else "Unknown"
    
    # Get detailed information from database
    disease_info = DISEASE_DATABASE.get(disease_code, {
        "description": f"This appears to be a {plant_type} leaf. The model detected: {disease_display}",
        "solution": "Consult a local agricultural expert for specific treatment recommendations.",
        "medicine": "Not specified for this plant type",
        "prevention": "Maintain good plant health practices and regular monitoring."
    })

    return {
        "disease_code": disease_code,
        "disease": disease_display,
        "plant_type": plant_type,
        "confidence": confidence,
        "description": disease_info.get("description", ""),
        "solution": disease_info.get("solution", ""),
        "medicine": disease_info.get("medicine", ""),
        "prevention": disease_info.get("prevention", "")
    }