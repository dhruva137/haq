from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from app.api import intake, extract_evidence, draft_grievance, file_grievance, timeline, escalate, shadow_alert, explain_contract, speak
from app.config import settings
import logging

app = FastAPI(title="HAQ API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.backend_cors_origins.split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include Routers
app.include_router(intake.router, prefix="/api/v1/intake", tags=["Intake"])
app.include_router(extract_evidence.router, prefix="/api/v1/evidence", tags=["Evidence"])
app.include_router(draft_grievance.router, prefix="/api/v1/grievance", tags=["Grievance"])
app.include_router(file_grievance.router, prefix="/api/v1/grievance", tags=["Filing"])
app.include_router(timeline.router, prefix="/api/v1/timeline", tags=["Timeline"])
app.include_router(escalate.router, prefix="/api/v1/internal", tags=["Internal"])
app.include_router(shadow_alert.router, prefix="/api/v1/shadow", tags=["Safety"])
app.include_router(explain_contract.router, prefix="/api/v1/contract", tags=["Contract Explainer"])
app.include_router(speak.router, prefix="/api/v1/tts", tags=["Text-to-Speech"])

@app.on_event("startup")
async def startup_event():
    logging.info("HAQ Backend starting up...")
    # Verify connections to Firestore and Qdrant would happen here

@app.get("/health")
async def health_check():
    return {"status": "healthy", "version": "1.0.0"}

@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    logging.error(f"Global error: {exc}")
    return {"error": "Internal Server Error", "message": str(exc)}
