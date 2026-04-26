from pydantic import BaseModel

class Citation(BaseModel):
    section_number: str
    section_title: str
    relevance_score: float
    excerpt: str
