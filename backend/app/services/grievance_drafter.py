import google.generativeai as genai
from app.config import settings
from app.models.incident import Incident
from app.models.grievance import ActSection, GrievanceDraft, GrievanceStatus
import json

class GrievanceDrafter:
    def __init__(self):
        self.model = genai.GenerativeModel(settings.gemini_model_pro)

    async def draft(self, incident: Incident, violations: list[ActSection]) -> GrievanceDraft:
        prompt = self._build_prompt(incident, violations)
        response = await self.model.generate_content_async(prompt)
        
        # In real life, we use the schema-constrained generation feature
        draft_data = json.loads(response.text.replace("```json", "").replace("```", "").strip())
        
        draft = GrievanceDraft(
            incident_id=incident.id,
            worker_name=draft_data.get("worker_name", "Worker"),
            worker_id_platform=incident.worker_id,
            platform=incident.platform.value,
            incident_date=incident.incident_date.strftime("%Y-%m-%d"),
            incident_description=incident.description_raw,
            notice_given_days=incident.notice_given_days,
            act_sections_violated=violations,
            relief_sought=self._build_relief_sought(incident),
            penalty_applicable_inr=5000,
            draft_text_en=draft_data.get("draft_text_en", ""),
            draft_text_kn=draft_data.get("draft_text_kn", ""),
            confidence_score=min([v.confidence for v in violations]) if violations else 0.0
        )
        return draft

    async def translate_to_kannada(self, draft_en: str) -> str:
        response = await self.model.generate_content_async(f"Translate this legal grievance to Kannada: {draft_en}")
        return response.text

    def _build_relief_sought(self, incident: Incident) -> str:
        if incident.incident_type == "deactivation":
            return "Immediate reinstatement of account and compensation for lost days."
        return "Refund of unauthorised deductions."

    def _build_prompt(self, incident: Incident, violations: list[ActSection]) -> str:
        return f"Draft a formal grievance for this incident: {incident.model_dump_json()} citing sections: {[v.section_number for v in violations]}"
