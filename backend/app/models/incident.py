from enum import Enum
from typing import Optional, List
from datetime import datetime
from uuid import uuid4
from pydantic import BaseModel, Field

class IncidentType(str, Enum):
    DEACTIVATION = "deactivation"
    PAYMENT_DEDUCTION = "payment_deduction"
    WORKING_HOURS_VIOLATION = "working_hours_violation"
    CONTRACT_CHANGE = "contract_change"
    DISCRIMINATION = "discrimination"
    OTHER = "other"

class Platform(str, Enum):
    ZOMATO = "zomato"
    SWIGGY = "swiggy"
    UBER = "uber"
    OLA = "ola"
    BLINKIT = "blinkit"
    DUNZO = "dunzo"
    OTHER = "other"

class IncidentStatus(str, Enum):
    INTAKE = "intake"
    EVIDENCE_COLLECTED = "evidence_collected"
    GRIEVANCE_DRAFTED = "grievance_drafted"
    FILED = "filed"
    PENDING_RESPONSE = "pending_response"
    ESCALATED_BOARD = "escalated_board"
    ESCALATED_COURT = "escalated_court"
    RESOLVED = "resolved"
    CLOSED = "closed"

class Incident(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    worker_id: str
    incident_type: IncidentType
    platform: Platform
    description_raw: str  # worker's words verbatim
    description_kn: Optional[str] = None
    description_hi: Optional[str] = None
    incident_date: datetime
    reported_date: datetime = Field(default_factory=datetime.utcnow)
    notice_given_days: int = 0  # how many days notice platform gave
    pending_amount_inr: Optional[float] = None
    order_ids: List[str] = []
    platform_reason_stated: Optional[str] = None
    evidence_urls: List[str] = []
    status: IncidentStatus = IncidentStatus.INTAKE
    act_sections_violated: List[str] = []
    grievance_id: Optional[str] = None
    filed_at: Optional[datetime] = None
    deadline_response: Optional[datetime] = None  # 14 days from filing
    escalation_deadline: Optional[datetime] = None  # 30 days
    resolution_date: Optional[datetime] = None
    resolution_notes: Optional[str] = None
    metadata: dict = {}

class IncidentCreate(BaseModel):
    worker_id: str
    incident_type: IncidentType
    platform: Platform
    description_raw: str
    incident_date: datetime
    notice_given_days: int = 0
    pending_amount_inr: Optional[float] = None
    platform_reason_stated: Optional[str] = None
