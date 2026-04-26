from fastapi import APIRouter, Depends
from app.services.filing_service import FilingService
from app.deps import get_filing_service

router = APIRouter()

@router.post("/{grievance_id}/file")
async def file_grievance(grievance_id: str, service: FilingService = Depends(get_filing_service)):
    # In real life, fetch grievance and incident from DB
    # result = await service.file_grievance(grievance, incident, worker)
    return {"status": "filed", "reference": "RKS-2025-001"}
