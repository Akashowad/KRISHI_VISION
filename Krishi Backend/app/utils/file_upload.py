import os
from uuid import uuid4
from PIL import Image
import io

UPLOAD_DIR = "uploads/leaf_images"

os.makedirs(UPLOAD_DIR, exist_ok=True)

def save_image(file):
    """Compress and optimize image for faster processing"""
    file_name = f"leaf_{uuid4()}.jpg"
    file_path = os.path.join(UPLOAD_DIR, file_name)

    # Read the uploaded file
    image_data = file.file.read()
    
    # Open image and optimize
    image = Image.open(io.BytesIO(image_data))
    
    # Convert to RGB if needed (handles PNG with transparency, etc.)
    if image.mode != 'RGB':
        image = image.convert('RGB')
    
    # Compress: resize to max 800x800 and reduce quality to 70%
    image.thumbnail((800, 800), Image.Resampling.LANCZOS)
    
    # Save optimized image
    image.save(file_path, format='JPEG', quality=70, optimize=True)

    return file_path