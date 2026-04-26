from enum import Enum
from typing import Optional
from datetime import datetime
from uuid import uuid4
from pydantic import BaseModel, Field

class TimerType(str, Enum):
    IDRC_RESPONSE = "idrc_response"         # 14 days §22(4)
    WELFARE_BOARD = "welfare_board"         # 30 days
    APPELLATE = "appellate"                 # 90 days §22(10)

class EscalationTimer(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    incident_id: str
    grievance_id: str
    timer_type: TimerType
    started_at: datetime
    deadline: datetime
    completed: bool = False
    auto_escalate: bool = True
    escalation_executed_at: Optional[datetime] = None
