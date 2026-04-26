import base64
import json
from typing import Optional
import google.generativeai as genai
from app.config import settings

class EvidenceExtractor:
    def __init__(self):
        self.model = genai.GenerativeModel(settings.gemini_model_flash)
        with open("prompts/evidence_extraction_schema.json", "r") as f:
            self.schema = f.read()

    async def extract_from_image(self, image_b64: str, platform_hint: Optional[str] = None) -> dict:
        prompt = self._build_multimodal_prompt(platform_hint)
        image_data = base64.b64decode(image_b64)
        
        response = await self.model.generate_content_async([
            prompt,
            {"mime_type": "image/jpeg", "data": image_data}
        ])
        
        return self._validate_extraction(response.text)

    def _build_multimodal_prompt(self, platform_hint: Optional[str]) -> str:
        hint = f" This is likely from {platform_hint}." if platform_hint else ""
        return f"Analyze this platform screenshot. Extract facts according to this schema: {self.schema}.{hint}"

    def _validate_extraction(self, raw_text: str) -> dict:
        try:
            clean_text = raw_text.replace("```json", "").replace("```", "").strip()
            return json.loads(clean_text)
        except:
            return {"confidence": 0.0, "raw_text_extracted": raw_text}
