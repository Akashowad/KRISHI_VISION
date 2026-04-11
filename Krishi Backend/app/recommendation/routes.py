from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Optional

router = APIRouter(prefix="/recommend", tags=["Recommendation"])

class FertilizerRequest(BaseModel):
    crop_type: str
    land_area: float
    land_unit: str = "acre"  # acre, hectare, etc.
    soil_type: Optional[str] = None
    current_npk: Optional[dict] = None  # {"N": 0, "P": 0, "K": 0}

class SoilAnalysisRequest(BaseModel):
    ph_level: Optional[float] = None
    nitrogen: Optional[float] = None
    phosphorus: Optional[float] = None
    potassium: Optional[float] = None
    organic_matter: Optional[float] = None
    soil_type: Optional[str] = None

# Fertilizer recommendations database
FERTILIZER_RECOMMENDATIONS = {
    "wheat": {"N": 120, "P": 60, "K": 40},
    "rice": {"N": 100, "P": 50, "K": 50},
    "corn": {"N": 150, "P": 75, "K": 60},
    "cotton": {"N": 100, "P": 50, "K": 50},
    "sugarcane": {"N": 250, "P": 100, "K": 150},
    "potato": {"N": 150, "P": 100, "K": 100},
    "tomato": {"N": 100, "P": 50, "K": 100},
    "onion": {"N": 80, "P": 40, "K": 60},
    "default": {"N": 100, "P": 50, "K": 50}
}

FERTILIZER_TYPES = {
    "urea": {"N": 46, "P": 0, "K": 0, "name": "Urea"},
    "dap": {"N": 18, "P": 46, "K": 0, "name": "Diammonium Phosphate (DAP)"},
    "mop": {"N": 0, "P": 0, "K": 60, "name": "Muriate of Potash (MOP)"},
    "ssp": {"N": 0, "P": 16, "K": 0, "name": "Single Super Phosphate (SSP)"},
    "npk_20_20_20": {"N": 20, "P": 20, "K": 20, "name": "NPK 20-20-20"},
    "npk_10_26_26": {"N": 10, "P": 26, "K": 26, "name": "NPK 10-26-26"}
}

@router.post("/fertilizer-calculator")
async def calculate_fertilizer(request: FertilizerRequest):
    try:
        # Get crop requirements
        crop_req = FERTILIZER_RECOMMENDATIONS.get(
            request.crop_type.lower(),
            FERTILIZER_RECOMMENDATIONS["default"]
        )

        # Convert to kg per unit area
        if request.land_unit.lower() == "hectare":
            multiplier = 1
        elif request.land_unit.lower() == "acre":
            multiplier = 0.4047  # 1 acre = 0.4047 hectare
        else:
            multiplier = request.land_area  # assume direct kg

        # Calculate total requirements
        total_n = crop_req["N"] * request.land_area * multiplier
        total_p = crop_req["P"] * request.land_area * multiplier
        total_k = crop_req["K"] * request.land_area * multiplier

        # Calculate fertilizer quantities
        recommendations = []
        for fert_key, fert_info in FERTILIZER_TYPES.items():
            n_needed = total_n / (fert_info["N"] / 100) if fert_info["N"] > 0 else 0
            p_needed = total_p / (fert_info["P"] / 100) if fert_info["P"] > 0 else 0
            k_needed = total_k / (fert_info["K"] / 100) if fert_info["K"] > 0 else 0

            max_needed = max(n_needed, p_needed, k_needed)
            if max_needed > 0:
                recommendations.append({
                    "fertilizer": fert_info["name"],
                    "quantity_kg": round(max_needed, 2),
                    "quantity_bags": round(max_needed / 50, 2),  # assuming 50kg bags
                    "npk_ratio": f"{fert_info['N']}-{fert_info['P']}-{fert_info['K']}"
                })

        return {
            "crop": request.crop_type,
            "land_area": request.land_area,
            "land_unit": request.land_unit,
            "total_requirements": {
                "nitrogen_kg": round(total_n, 2),
                "phosphorus_kg": round(total_p, 2),
                "potassium_kg": round(total_k, 2)
            },
            "recommendations": recommendations[:3],  # Top 3 recommendations
            "application_schedule": [
                {"stage": "Basal", "percentage": 50, "timing": "At sowing/planting"},
                {"stage": "Top dressing", "percentage": 25, "timing": "30-45 days after sowing"},
                {"stage": "Final", "percentage": 25, "timing": "60-75 days after sowing"}
            ]
        }

    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.post("/soil-analysis")
async def analyze_soil(request: SoilAnalysisRequest):
    try:
        analysis = {
            "soil_health_score": 0,
            "recommendations": [],
            "deficiencies": [],
            "excesses": []
        }

        # pH Analysis
        if request.ph_level is not None:
            if request.ph_level < 5.5:
                analysis["recommendations"].append("Apply lime to increase soil pH")
                analysis["deficiencies"].append("Acidic soil - needs liming")
            elif request.ph_level > 8.0:
                analysis["recommendations"].append("Apply gypsum or sulfur to decrease soil pH")
                analysis["excesses"].append("Alkaline soil - needs acidification")
            else:
                analysis["soil_health_score"] += 25

        # Nutrient Analysis
        if request.nitrogen is not None:
            if request.nitrogen < 0.1:
                analysis["deficiencies"].append("Low nitrogen - apply nitrogen fertilizers")
            elif request.nitrogen > 0.5:
                analysis["excesses"].append("High nitrogen - reduce nitrogen application")
            else:
                analysis["soil_health_score"] += 20

        if request.phosphorus is not None:
            if request.phosphorus < 20:
                analysis["deficiencies"].append("Low phosphorus - apply phosphorus fertilizers")
            elif request.phosphorus > 100:
                analysis["excesses"].append("High phosphorus - reduce phosphorus application")
            else:
                analysis["soil_health_score"] += 20

        if request.potassium is not None:
            if request.potassium < 100:
                analysis["deficiencies"].append("Low potassium - apply potassium fertilizers")
            elif request.potassium > 300:
                analysis["excesses"].append("High potassium - reduce potassium application")
            else:
                analysis["soil_health_score"] += 20

        # Organic Matter
        if request.organic_matter is not None:
            if request.organic_matter < 1.0:
                analysis["recommendations"].append("Add organic matter (compost, manure)")
                analysis["deficiencies"].append("Low organic matter")
            elif request.organic_matter > 5.0:
                analysis["soil_health_score"] += 15
            else:
                analysis["soil_health_score"] += 10

        # Soil Type Recommendations
        if request.soil_type:
            soil_type = request.soil_type.lower()
            if "clay" in soil_type:
                analysis["recommendations"].append("Improve drainage, add organic matter")
            elif "sand" in soil_type:
                analysis["recommendations"].append("Improve water retention, add organic matter")
            elif "loam" in soil_type:
                analysis["recommendations"].append("Maintain good soil structure")

        # Overall assessment
        if analysis["soil_health_score"] >= 80:
            analysis["overall_status"] = "Excellent"
        elif analysis["soil_health_score"] >= 60:
            analysis["overall_status"] = "Good"
        elif analysis["soil_health_score"] >= 40:
            analysis["overall_status"] = "Fair"
        else:
            analysis["overall_status"] = "Poor"

        return analysis

    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.get("/fertilizer")
def fertilizer():
    return {
        "fertilizer": "NPK 20-20-20",
        "usage": "Spray every 15 days"
    }