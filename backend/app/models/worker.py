from enum import Enum
from typing import Optional, List
from datetime import datetime
from uuid import uuid4
from pydantic import BaseModel, Field
from .incident import Platform

class Language(str, Enum):
    KANNADA = "kn"
    HINDI = "hi"
    TAMIL = "ta"
    TELUGU = "te"
    ENGLISH = "en"

class Worker(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    phone_hash: str  # SHA-256 of phone number — no PII stored raw
    preferred_language: Language = Language.KANNADA
    platforms: List[Platform] = []
    welfare_board_id: Optional[str] = None  # Karnataka Welfare Board registration
    union_member: bool = False
    union_name: Optional[str] = None
    registered_at: datetime = Field(default_factory=datetime.utcnow)
    total_incidents: int = 0
    total_resolved: int = 0
