from fastapi import APIRouter
router = APIRouter()
@router.get("/{incident_id}")
async def get_timeline(incident_id: str):
    return {"status": "success", "incident_id": incident_id, "timeline": []}
