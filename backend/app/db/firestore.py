import firebase_admin
from firebase_admin import credentials, firestore
from app.config import settings

class FirestoreDB:
    def __init__(self):
        if not firebase_admin._apps:
            cred = credentials.Certificate(settings.firebase_service_account_json)
            firebase_admin.initialize_app(cred)
        self.db = firestore.client()

    async def get_incident(self, incident_id: str):
        doc = self.db.collection("incidents").document(incident_id).get()
        return doc.to_dict() if doc.exists else None

    async def create_incident(self, incident_data: dict):
        doc_ref = self.db.collection("incidents").document(incident_data["id"])
        doc_ref.set(incident_data)
        return incident_data["id"]

    async def update_incident(self, incident_id: str, updates: dict):
        self.db.collection("incidents").document(incident_id).update(updates)
