from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from typing import List, Optional
import openai
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

router = APIRouter(prefix="/chatbot")

class ChatMessage(BaseModel):
    role: str  # "user" or "assistant"
    content: str

class ChatRequest(BaseModel):
    message: str
    conversation_history: Optional[List[ChatMessage]] = []

class ChatResponse(BaseModel):
    answer: str
    conversation_id: Optional[str] = None

# Agricultural system prompt
SYSTEM_PROMPT = """
You are Krishi AI, an expert agricultural assistant specializing in farming, crop management, and plant health. You help farmers with:

1. **Crop Disease Diagnosis**: Identify symptoms and suggest treatments
2. **Farming Best Practices**: Provide advice on planting, irrigation, fertilization
3. **Pest Management**: Recommend organic and chemical pest control methods
4. **Soil Health**: Advise on soil testing, pH management, nutrient deficiencies
5. **Weather Impact**: Help understand weather effects on crops
6. **Sustainable Farming**: Promote eco-friendly agricultural practices
7. **Market Information**: General advice on crop pricing and market trends
8. **Equipment & Technology**: Recommend farming tools and modern agricultural tech

Guidelines:
- Always provide practical, actionable advice
- Emphasize sustainable and organic methods when possible
- Be friendly, professional, and supportive
- If you don't know something specific, suggest consulting local agricultural experts
- Encourage preventive measures over reactive treatments
- Use simple, clear language that farmers can understand

Remember: You're helping real farmers who depend on your advice for their livelihood.
"""

@router.post("/ask", response_model=ChatResponse)
async def ask_chatbot(request: ChatRequest):
    """
    Process user questions and provide AI-powered agricultural assistance
    """
    try:
        # Check if OpenAI API key is configured
        api_key = os.getenv("OPENAI_API_KEY")
        if not api_key:
            # Fallback to basic responses if no API key
            return ChatResponse(
                answer="I'm currently in basic mode. Please configure OpenAI API key for full AI assistance. For now, I can help with basic farming questions.",
                conversation_id="basic_mode"
            )

        # Initialize OpenAI client
        client = openai.OpenAI(api_key=api_key)

        # Prepare conversation messages
        messages = [
            {"role": "system", "content": SYSTEM_PROMPT}
        ]

        # Add conversation history if provided
        if request.conversation_history:
            for msg in request.conversation_history[-10:]:  # Keep last 10 messages
                messages.append({
                    "role": msg.role,
                    "content": msg.content
                })

        # Add current user message
        messages.append({
            "role": "user",
            "content": request.message
        })

        # Get response from OpenAI
        response = client.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=messages,
            max_tokens=500,
            temperature=0.7,
            top_p=0.9
        )

        answer = response.choices[0].message.content.strip()

        return ChatResponse(
            answer=answer,
            conversation_id=f"chat_{len(request.conversation_history) + 1}"
        )

    except Exception as e:
        # Fallback for errors
        return ChatResponse(
            answer="I apologize, but I'm experiencing technical difficulties. Please try again later or contact support.",
            conversation_id="error_fallback"
        )

@router.get("/health")
async def chatbot_health():
    """
    Check if chatbot service is operational
    """
    api_key = os.getenv("OPENAI_API_KEY")
    if api_key:
        return {"status": "operational", "mode": "AI-powered"}
    else:
        return {"status": "limited", "mode": "basic_fallback"}