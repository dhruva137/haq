"""
TTS API endpoint — reads grievance drafts back in the worker's language.
Google Cloud TTS WaveNet voices: Kannada, Hindi, Tamil, Telugu, Bengali.
"""
from fastapi import APIRouter
from app.services.tts_service import CloudTTSService, TTSRequest, TTSResponse

router = APIRouter()
_tts = CloudTTSService()


@router.post("/speak", response_model=TTSResponse)
async def speak_text(req: TTSRequest):
    """
    Convert text to natural-sounding speech in the worker's language.
    Supports event-driven templates for key demo moments:
    - "violation_found": tells worker their rights were violated
    - "filing_confirmed": confirms 14-day clock has started
    - "victory": celebrates account reinstatement
    """
    return await _tts.synthesize(req)
