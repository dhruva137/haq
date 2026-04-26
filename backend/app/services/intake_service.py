import json
import logging
from typing import Optional
from app.models.incident import IncidentCreate, IncidentType, Platform
from app.config import settings
import google.generativeai as genai

class IntakeService:
    def __init__(self, gemini_client, config):
        self.client = gemini_client
        self.config = config
        self.model = genai.GenerativeModel(settings.gemini_model_flash)

    async def process_voice_transcript(self, transcript: str, language: str) -> IncidentCreate:
        prompt = self._load_prompt(language)
        response = await self.model.generate_content_async(
            f"{prompt}\n\nTranscript: {transcript}"
        )
        facts = self._parse_gemini_response(response.text)
        return self._create_incident_obj(facts)

    async def process_text_input(self, text: str, language: str) -> IncidentCreate:
        return await self.process_voice_transcript(text, language)

    def _load_prompt(self, language: str) -> str:
        path = f"prompts/intake_voice_{language}.txt"
        try:
            with open(path, "r", encoding="utf-8") as f:
                return f.read()
        except FileNotFoundError:
            with open("prompts/intake_voice_kn.txt", "r", encoding="utf-8") as f:
                return f.read()

    def _parse_gemini_response(self, response_text: str) -> dict:
        try:
            # Clean possible markdown code blocks
            clean_text = response_text.replace("```json", "").replace("```", "").strip()
            return json.loads(clean_text)
        except Exception as e:
            logging.error(f"Failed to parse Gemini response: {e}")
            return {}

    def _create_incident_obj(self, facts: dict) -> IncidentCreate:
        # Default fallback logic
        incident_type = self._detect_incident_type(facts)
        platform = self._detect_platform(facts)
        
        return IncidentCreate(
            worker_id=facts.get("worker_id", "unknown"),
            incident_type=incident_type,
            platform=platform,
            description_raw=facts.get("description_raw", ""),
            incident_date=facts.get("incident_date", "2025-01-01T00:00:00"),
            notice_given_days=facts.get("notice_given_days", 0),
            pending_amount_inr=facts.get("pending_amount_inr"),
            platform_reason_stated=facts.get("platform_reason_stated")
        )

    def _detect_incident_type(self, facts: dict) -> IncidentType:
        val = facts.get("incident_type", "other").lower()
        for it in IncidentType:
            if it.value in val:
                return it
        return IncidentType.OTHER

    def _detect_platform(self, facts: dict) -> Platform:
        val = facts.get("platform", "other").lower()
        for p in Platform:
            if p.value in val:
                return p
        return Platform.OTHER
