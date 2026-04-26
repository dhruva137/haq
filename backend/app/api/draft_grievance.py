from fastapi import APIRouter, Depends, HTTPException
from app.services.legal_reasoner import LegalReasoner
from app.services.grievance_drafter import GrievanceDrafter
from app.db.firestore import FirestoreDB
from app.deps import get_reasoner, get_drafter, get_db

router = APIRouter()

@router.post("/draft")
async def draft_grievance(incident_id: str, 
                          reasoner: LegalReasoner = Depends(get_reasoner),
                          drafter: GrievanceDrafter = Depends(get_drafter),
                          db: FirestoreDB = Depends(get_db)):
    incident_data = await db.get_incident(incident_id)
    if not incident_data:
        raise HTTPException(status_code=404, detail="Incident not found")
    
    # Identify violations
    violations = await reasoner.identify_violations(incident_data)
    
    # Draft grievance
    draft = await drafter.draft(incident_data, violations)
    
    return draft
