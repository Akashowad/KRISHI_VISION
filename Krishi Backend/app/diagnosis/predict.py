import os
import json
import numpy as np
from PIL import Image
from app.knowledge.disease_db import DISEASE_DATABASE
from model.config import CLASSES as MODEL_CLASSES
try:
    import tflite_runtime.interpreter as tflite
    TFLITE_AVAILABLE = True
except ImportError:
    tflite = None
    TFLITE_AVAILABLE = False

try:
    import tensorflow as tf
    TF_AVAILABLE = True
except ImportError:
    TF_AVAILABLE = False
    tf = None

# Windows TensorFlow packages include the Lite interpreter, even when the
# standalone tflite_runtime wheel is unavailable on that platform.
if not TFLITE_AVAILABLE and TF_AVAILABLE:
    tflite = tf.lite
    TFLITE_AVAILABLE = True

MODEL_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "model"))
TF_MODEL_PATH = os.path.join(MODEL_DIR, "leaf_model.h5")
# This model ships with the exact output-index map used during training.
TFLITE_MODEL_PATH = os.path.join(MODEL_DIR, "plantvillage38", "leaf_model.tflite")
LABEL_MAP_PATH = os.path.join(MODEL_DIR, "plantvillage38", "class_indices.json")

# Global model/interpreter (loaded once)
_model_type = None
_model_attempted = False
_model_error = None
tf_model = None
tflite_interpreter = None
classes = MODEL_CLASSES


def _canonical_label(label):
    """Translate upstream PlantVillage spelling to the app's disease keys."""
    if label.startswith("Cherry___"):
        label = label.replace("Cherry___", "Cherry_(including_sour)___", 1)
    if label.startswith("Corn___"):
        label = label.replace("Corn___", "Corn_(maize)___", 1)
        if label.endswith("___Common_rust"):
            label += "_"
    return label


def _load_model_labels():
    with open(LABEL_MAP_PATH, "r", encoding="utf-8") as label_file:
        label_map = json.load(label_file)
    expected_keys = [str(index) for index in range(len(label_map))]
    if list(label_map.keys()) != expected_keys:
        raise ValueError("Model label map must contain contiguous output indices starting at 0")
    model_labels = [_canonical_label(label_map[key]) for key in expected_keys]
    if len(model_labels) != len(MODEL_CLASSES) or set(model_labels) != set(MODEL_CLASSES):
        raise ValueError("Model label map does not match the configured disease classes")
    return model_labels

# Fixed duplicate-free friendly names (based on model.config.py CLASSES order)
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

def _load_models():
    global tf_model, tflite_interpreter, _model_type, _model_attempted, _model_error
    if _model_type is not None:
        return _model_type
    if _model_attempted:
        return None
    _model_attempted = True

    # Prefer TFLite for speed
    if os.path.exists(TFLITE_MODEL_PATH) and TFLITE_AVAILABLE:
        try:
            model_labels = _load_model_labels()
            interpreter = tflite.Interpreter(model_path=TFLITE_MODEL_PATH)
            interpreter.allocate_tensors()
            output_size = int(interpreter.get_output_details()[0]["shape"][-1])
            if output_size != len(model_labels):
                _model_error = (
                    f"TFLite model has {output_size} outputs for "
                    f"{len(model_labels)} mapped classes"
                )
                print(f"Incompatible {_model_error}")
            else:
                classes[:] = model_labels
                tflite_interpreter = interpreter
                _model_type = "tflite"
                print("Loaded TFLite model for faster inference")
                return _model_type
        except Exception:
            _model_error = "TFLite model failed to load"
            print("TFLite model failed to load")

    if os.path.exists(TF_MODEL_PATH) and TF_AVAILABLE:
        try:
            model = tf.keras.models.load_model(TF_MODEL_PATH)
            output_size = int(model.output_shape[-1])
            if output_size != len(classes):
                _model_error = (
                    f"TensorFlow model has {output_size} outputs for "
                    f"{len(classes)} configured classes"
                )
                print(f"Incompatible {_model_error}")
            else:
                tf_model = model
                _model_type = "tf"
                print("Loaded TensorFlow model")
                return _model_type
        except Exception:
            _model_error = "TensorFlow model failed to load"
            print("TensorFlow model failed to load")

    if _model_error is None:
        _model_error = "No model runtime or model file is available"
    print("No compatible model found or model failed to load")
    return None


def get_model_status():
    model_files = {
        "tensorflow": os.path.isfile(TF_MODEL_PATH),
        "tflite": os.path.isfile(TFLITE_MODEL_PATH),
    }
    if _model_type is not None:
        status = "ready"
    elif _model_attempted:
        status = "incompatible" if _model_error and "outputs for" in _model_error else "unavailable"
    elif not any(model_files.values()):
        status = "model_missing"
    elif not TF_AVAILABLE and not TFLITE_AVAILABLE:
        status = "runtime_missing"
    else:
        status = "not_loaded"

    return {
        "status": status,
        "available": status == "ready",
        "model_type": _model_type,
        "configured_classes": len(classes),
        "error": _model_error if _model_attempted else None,
    }


def _preprocess_image(image_path):
    image = Image.open(image_path)
    if image.mode != 'RGB':
        image = image.convert('RGB')
    if _model_type == "tflite" and tflite_interpreter:
        input_details = tflite_interpreter.get_input_details()[0]
        _, height, width, _ = input_details["shape"]
        image = image.resize((int(width), int(height)), Image.Resampling.LANCZOS)
        img_array = np.expand_dims(np.asarray(image, dtype=np.float32), axis=0)
        input_dtype = input_details["dtype"]
        if np.issubdtype(input_dtype, np.integer):
            scale, zero_point = input_details["quantization"]
            if scale:
                img_array = np.round(img_array / scale + zero_point)
            img_array = np.clip(
                img_array,
                np.iinfo(input_dtype).min,
                np.iinfo(input_dtype).max,
            ).astype(input_dtype)
        else:
            img_array = img_array.astype(input_dtype)
    else:
        image = image.resize((224, 224), Image.Resampling.LANCZOS)
        img_array = np.expand_dims(np.asarray(image, dtype=np.float32) / 255.0, axis=0)

    return img_array

def predict_leaf(image_path):
    model_type = _load_models()
    if model_type is None:
        return {
            "disease_code": "unknown",
            "disease": "No Model Available",
            "plant_type": "Unknown",
            "confidence": 0.0,
            "description": "No compatible ML model is available for the configured disease classes.",
            "solution": "Replace or retrain the model so its output classes match model/config.py.",
            "medicine": "N/A",
            "prevention": "N/A"
        }

    img = _preprocess_image(image_path)

    if model_type == "tflite" and tflite_interpreter:
        tflite_interpreter.set_tensor(tflite_interpreter.get_input_details()[0]['index'], img)
        tflite_interpreter.invoke()
        prediction = tflite_interpreter.get_tensor(tflite_interpreter.get_output_details()[0]['index'])[0]
    else:  # TF
        prediction = tf_model.predict(img, verbose=0)[0]

    index = np.argmax(prediction)
    disease_code = classes[index]
    disease_display = class_names_display.get(disease_code, disease_code)
    confidence = float(prediction[index])

    # Confidence threshold: <0.4 -> low confidence/unknown (slightly lowered from 0.5)
    if confidence < 0.4:
        disease_code = "unknown"
        disease_display = "Low Confidence / Unknown"
        disease_info = DISEASE_DATABASE.get("Unknown Disease", {})
        plant_type = "Unknown"
    else:
        plant_type = disease_code.split("___")[0] if "___" in disease_code else "Unknown"
        disease_info = DISEASE_DATABASE.get(disease_code, {})

    return {
        "disease_code": disease_code,
        "disease": disease_display,
        "plant_type": plant_type,
        "confidence": round(confidence, 4),
        "description": disease_info.get("description", f"Detected symptoms of {disease_display}."),
        "solution": disease_info.get("solution", "Consult local agricultural experts for specific treatment."),
        "medicine": disease_info.get("medicine", "N/A"),
        "prevention": disease_info.get("prevention", "Maintain crop hygiene and regular monitoring.")
    }
