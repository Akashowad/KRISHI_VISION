import requests
from fastapi import APIRouter, HTTPException
from app.config import WEATHER_API_KEY, OPENWEATHER_BASE_URL

router = APIRouter(prefix="/weather", tags=["Weather"])

@router.get("/{city}")
def get_weather(city: str):
    if not WEATHER_API_KEY:
        raise HTTPException(status_code=500, detail="Weather API key not configured")
    
    try:
        url = f"{OPENWEATHER_BASE_URL}/weather?q={city}&appid={WEATHER_API_KEY}&units=metric"
        response = requests.get(url, timeout=10)
        response.raise_for_status()
        
        data = response.json()
        
        return {
            "city": data.get("name"),
            "temperature": data["main"]["temp"],
            "feels_like": data["main"]["feels_like"],
            "humidity": data["main"]["humidity"],
            "pressure": data["main"]["pressure"],
            "weather": data["weather"][0]["main"],
            "description": data["weather"][0]["description"],
            "wind_speed": data["wind"]["speed"]
        }
    except requests.exceptions.RequestException as e:
        raise HTTPException(status_code=503, detail=f"Weather service error: {str(e)}")