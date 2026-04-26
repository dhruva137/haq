from qdrant_client import QdrantClient
from app.config import settings
from app.db.firestore import FirestoreDB
from app.services.intake_service import IntakeService
from app.services.evidence_extractor import EvidenceExtractor
from app.services.legal_reasoner import LegalReasoner
from app.services.grievance_drafter import GrievanceDrafter
from app.services.filing_service import FilingService

_db = FirestoreDB()
_qdrant = QdrantClient(url=settings.qdrant_url, api_key=settings.qdrant_api_key)

def get_db():
    return _db

def get_qdrant():
    return _qdrant

def get_intake_service():
    return IntakeService(None, settings)

def get_evidence_extractor():
    return EvidenceExtractor()

def get_reasoner():
    return LegalReasoner(None, _qdrant, settings)

def get_drafter():
    return GrievanceDrafter()

def get_filing_service():
    return FilingService()
