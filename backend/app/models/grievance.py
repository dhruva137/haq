from enum import Enum
from typing import Optional, List
from datetime import datetime
from uuid import uuid4
from pydantic import BaseModel, Field

class GrievanceStatus(str, Enum):
    DRAFT = "draft"
    CONFIRMED = "confirmed"
    FILED = "filed"
    ACKNOWLEDGED = "acknowledged"
    RESPONDED = "responded"
    APPEALING = "appealing"
    CLOSED = "closed"

class ActSection(BaseModel):
    section_number: str  # e.g. "§22(4)"
    section_title: str
    section_text_excerpt: str
    how_violated: str
    confidence: float  # 0.0–1.0

class GrievanceDraft(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    incident_id: str
    worker_name: str
    worker_id_platform: str
    platform: str
    incident_date: str
    incident_description: str
    notice_given_days: int
    act_sections_violated: List[ActSection]
    relief_sought: str
    penalty_applicable_inr: int  # per §17
    draft_text_en: str
    draft_text_kn: Optional[str] = None
    draft_text_hi: Optional[str] = None
    confidence_score: float
    generated_at: datetime = Field(default_factory=datetime.utcnow)
    status: GrievanceStatus = GrievanceStatus.DRAFT
    filing_reference: Optional[str] = None
    idrc_email_used: Optional[str] = None
