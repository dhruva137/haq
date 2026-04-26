import json
from datetime import datetime, timedelta
from app.models.grievance import GrievanceDraft
from app.models.incident import Incident
from app.models.worker import Worker
from app.models.timer import EscalationTimer, TimerType
from app.config import settings
from sendgrid import SendGridAPIClient
from sendgrid.helpers.mail import Mail, Attachment, FileContent, FileName, FileType, Disposition

class FilingService:
    def __init__(self):
        self.sg = SendGridAPIClient(settings.sendgrid_api_key)
        with open("data/seed/platform_idrc_emails.json", "r") as f:
            self.idrc_data = json.load(f)

    async def file_grievance(self, grievance: GrievanceDraft, incident: Incident, worker: Worker):
        recipient = self._get_idrc_email(incident.platform.value)
        pdf_bytes = await self._generate_pdf(grievance)
        
        message = Mail(
            from_email=settings.sendgrid_from_email,
            to_emails=recipient,
            subject=f"Formal Grievance - {worker.id} - {incident.platform.value}",
            plain_text_content=grievance.draft_text_en
        )
        
        # Add attachment
        attachment = Attachment(
            FileContent(pdf_bytes.decode('utf-8') if isinstance(pdf_bytes, str) else pdf_bytes),
            FileName("grievance.pdf"),
            FileType("application/pdf"),
            Disposition("attachment")
        )
        message.add_attachment(attachment)
        
        response = self.sg.send(message)
        
        # Start the 14-day timer
        timer = await self._start_timer(incident.id, grievance.id)
        
        return {"status": "filed", "message_id": response.status_code, "deadline": timer.deadline}

    def _get_idrc_email(self, platform: str) -> str:
        return self.idrc_data.get(platform, {}).get("idrc_email", "grievance@platform.com")

    async def _generate_pdf(self, grievance: GrievanceDraft) -> bytes:
        # Mocking PDF generation for now (Prompt 10 will define full reportlab implementation)
        return b"%PDF-1.4 mock content"

    async def _start_timer(self, incident_id: str, grievance_id: str) -> EscalationTimer:
        started_at = datetime.utcnow()
        deadline = started_at + timedelta(days=14)
        timer = EscalationTimer(
            incident_id=incident_id,
            grievance_id=grievance_id,
            timer_type=TimerType.IDRC_RESPONSE,
            started_at=started_at,
            deadline=deadline
        )
        # In real life, save to firestore here
        return timer
