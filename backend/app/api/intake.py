from fastapi import APIRouter, Depends, HTTPException
from app.models.incident import Incident, IncidentCreate
from app.services.intake_service import IntakeService
from app.deps import get_intake_service

router = APIRouter()

@router.post("/voice")
async def process_voice(transcript: str, language: str = "kn", service: IntakeService = Depends(get_intake_service)):
    return await service.process_voice_transcript(transcript, language)

@router.post("/text")
async def process_text(incident: IncidentCreate, service: IntakeService = Depends(get_intake_service)):
    # In real life, we'd save to DB here
    return {"status": "received", "data": incident}
