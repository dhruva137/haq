from fastapi import APIRouter, Depends
from pydantic import BaseModel
from app.services.evidence_extractor import EvidenceExtractor
from app.deps import get_evidence_extractor

router = APIRouter()

class ExtractRequest(BaseModel):
    image_b64: str
    platform_hint: str
    incident_id: str

@router.post("/extract")
async def extract_evidence(request: ExtractRequest, service: EvidenceExtractor = Depends(get_evidence_extractor)):
    return await service.extract_from_image(request.image_b64, request.platform_hint)
