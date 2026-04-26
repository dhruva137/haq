"""
Contract Explainer endpoint.
Worker photographs any platform document → Gemini Flash returns
3 plain-language bullet points in the worker's language.
"""
from fastapi import APIRouter
import google.generativeai as genai
from app.config import settings
from pydantic import BaseModel
import base64

router = APIRouter()


class ExplainRequest(BaseModel):
    image_b64: str
    language: str = "kn"  # kn, hi, en, ta, te


class ExplainResponse(BaseModel):
    bullets: list[str]
    original_type: str
    risk_level: str  # low, medium, high


LANGUAGE_MAP = {
    "kn": "Kannada",
    "hi": "Hindi",
    "en": "English",
    "ta": "Tamil",
    "te": "Telugu",
}

SYSTEM_PROMPT = """You are a legal document explainer for gig workers in India.

A worker has photographed a document from their platform (Zomato, Swiggy, Uber, Ola, etc).
This could be a contract, terms update, notice, deactivation email, payment slip, or any official communication.

Your job:
1. Identify what type of document this is (contract clause, deactivation notice, payment summary, terms update, etc).
2. Assess the risk level for the worker (low = informational, medium = requires attention, high = rights may be violated).
3. Return EXACTLY 3 bullet points explaining what this document means in simple, plain language.

Rules:
- Write in {language}. Use everyday words a delivery worker would understand.
- If a clause violates the Karnataka Platform-Based Gig Workers Act 2025, mention the specific section.
- If a clause is unfair or one-sided, say so clearly.
- Keep each bullet under 30 words.

Return ONLY valid JSON:
{{
  "original_type": "type of document",
  "risk_level": "low|medium|high",
  "bullets": ["bullet 1", "bullet 2", "bullet 3"]
}}
"""


@router.post("/explain", response_model=ExplainResponse)
async def explain_contract(req: ExplainRequest):
    genai.configure(api_key=settings.google_api_key)
    model = genai.GenerativeModel(settings.gemini_model_flash)

    lang_name = LANGUAGE_MAP.get(req.language, "Kannada")
    prompt = SYSTEM_PROMPT.replace("{language}", lang_name)

    # Decode image
    image_bytes = base64.b64decode(req.image_b64)

    response = await model.generate_content_async([
        prompt,
        {"mime_type": "image/jpeg", "data": image_bytes},
    ])

    # Parse JSON from response
    import json, re
    text = response.text.strip()
    match = re.search(r"\{.*\}", text, re.DOTALL)
    if match:
        data = json.loads(match.group())
    else:
        # Fallback
        data = {
            "original_type": "Document",
            "risk_level": "medium",
            "bullets": [
                "This appears to be a platform document.",
                "Please consult a legal advisor for details.",
                "Under §22, you can file a grievance if your rights are affected.",
            ],
        }

    return ExplainResponse(
        bullets=data.get("bullets", [])[:3],
        original_type=data.get("original_type", "Unknown"),
        risk_level=data.get("risk_level", "medium"),
    )
