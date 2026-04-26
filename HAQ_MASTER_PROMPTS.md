# RAKSHAK — Master Build Prompts
### Paste each prompt sequentially into Claude / Cursor / Gemini Code. Do not skip steps.
### Run them in a single project folder: `rakshak/`

---

## HOW TO USE THIS FILE

1. Create a folder called `rakshak/` on your machine
2. Open it in Cursor (recommended) or VS Code with an AI plugin
3. Paste **Prompt 1** into the AI chat. Let it run completely before moving to Prompt 2.
4. Each prompt builds on the previous one — order matters.
5. At the very end of this file: the only things you need to provide yourself (API keys etc.)

---

---

# PROMPT 1 — Full Repo Scaffold + All Data Models + Config

```
You are building RAKSHAK, an AI-powered legal rights tool for India's gig workers.
It uses the Karnataka Platform Based Gig Workers Act 2025 (Karnataka Act No. 72 of 2025)
to automatically file grievances on behalf of delivery workers who get algorithmically
deactivated without due process.

Create the COMPLETE project scaffold with the following exact structure.
Write every file fully — no placeholders, no "add your logic here" comments.

PROJECT ROOT: rakshak/

─── DIRECTORY STRUCTURE TO CREATE ───

rakshak/
├── .env.example
├── .gitignore
├── README.md
├── LICENSE  (MIT)
│
├── backend/
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py         (FastAPI app skeleton — routes imported, CORS set)
│   │   ├── config.py       (pydantic-settings: all env vars)
│   │   ├── deps.py         (DI: get_db, get_gemini_client)
│   │   ├── models/
│   │   │   ├── __init__.py
│   │   │   ├── incident.py
│   │   │   ├── grievance.py
│   │   │   ├── citation.py
│   │   │   ├── worker.py
│   │   │   └── timer.py
│   │   ├── api/
│   │   │   ├── __init__.py
│   │   │   ├── intake.py
│   │   │   ├── extract_evidence.py
│   │   │   ├── draft_grievance.py
│   │   │   ├── file_grievance.py
│   │   │   ├── escalate.py
│   │   │   ├── timeline.py
│   │   │   └── shadow_alert.py
│   │   ├── services/
│   │   │   └── __init__.py
│   │   └── db/
│   │       └── __init__.py
│
├── prompts/
│   ├── intake_voice_kn.txt
│   ├── intake_voice_hi.txt
│   ├── evidence_extraction_schema.json
│   ├── grievance_draft_schema.json
│   └── legal_reasoning_prompt.md
│
├── data/
│   ├── seed/
│   │   ├── platform_idrc_emails.json
│   │   └── welfare_board_contacts.json
│   └── synthetic/
│       └── 50_demo_incidents.jsonl
│
└── legal_corpus/
    └── plain_language/
        ├── act_in_kannada.md
        ├── act_in_hindi.md
        └── act_in_english.md

─── FILE CONTENTS ───

**.env.example** — include all these variables:
```
GOOGLE_API_KEY=
GEMINI_MODEL_FLASH=gemini-2.5-flash
GEMINI_MODEL_PRO=gemini-2.5-pro
FIREBASE_PROJECT_ID=
FIREBASE_SERVICE_ACCOUNT_JSON=
VERTEX_AI_PROJECT=
VERTEX_AI_LOCATION=asia-south1
SENDGRID_API_KEY=
SENDGRID_FROM_EMAIL=grievances@rakshak.in
TWILIO_ACCOUNT_SID=
TWILIO_AUTH_TOKEN=
TWILIO_WHATSAPP_NUMBER=
QDRANT_URL=
QDRANT_API_KEY=
ENVIRONMENT=development
BACKEND_CORS_ORIGINS=http://localhost:3000,http://localhost:8080
```

**backend/requirements.txt:**
```
fastapi==0.115.0
uvicorn[standard]==0.30.6
pydantic==2.9.2
pydantic-settings==2.5.2
google-generativeai==0.8.3
google-cloud-aiplatform==1.68.0
firebase-admin==6.5.0
qdrant-client==1.11.3
sendgrid==6.11.0
python-multipart==0.0.12
aiofiles==24.1.0
httpx==0.27.2
pillow==11.0.0
python-jose[cryptography]==3.3.0
langchain==0.3.7
langchain-google-genai==2.0.4
langchain-community==0.3.5
pypdf==5.1.0
```

**backend/app/models/incident.py** — Pydantic models:
```python
# Write complete Pydantic v2 models for:

class IncidentType(str, Enum):
    DEACTIVATION = "deactivation"
    PAYMENT_DEDUCTION = "payment_deduction"
    WORKING_HOURS_VIOLATION = "working_hours_violation"
    CONTRACT_CHANGE = "contract_change"
    DISCRIMINATION = "discrimination"
    OTHER = "other"

class Platform(str, Enum):
    ZOMATO = "zomato"
    SWIGGY = "swiggy"
    UBER = "uber"
    OLA = "ola"
    BLINKIT = "blinkit"
    DUNZO = "dunzo"
    OTHER = "other"

class IncidentStatus(str, Enum):
    INTAKE = "intake"
    EVIDENCE_COLLECTED = "evidence_collected"
    GRIEVANCE_DRAFTED = "grievance_drafted"
    FILED = "filed"
    PENDING_RESPONSE = "pending_response"
    ESCALATED_BOARD = "escalated_board"
    ESCALATED_COURT = "escalated_court"
    RESOLVED = "resolved"
    CLOSED = "closed"

class Incident(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    worker_id: str
    incident_type: IncidentType
    platform: Platform
    description_raw: str  # worker's words verbatim
    description_kn: Optional[str] = None
    description_hi: Optional[str] = None
    incident_date: datetime
    reported_date: datetime = Field(default_factory=datetime.utcnow)
    notice_given_days: int = 0  # how many days notice platform gave
    pending_amount_inr: Optional[float] = None
    order_ids: list[str] = []
    platform_reason_stated: Optional[str] = None
    evidence_urls: list[str] = []
    status: IncidentStatus = IncidentStatus.INTAKE
    act_sections_violated: list[str] = []
    grievance_id: Optional[str] = None
    filed_at: Optional[datetime] = None
    deadline_response: Optional[datetime] = None  # 14 days from filing
    escalation_deadline: Optional[datetime] = None  # 30 days
    resolution_date: Optional[datetime] = None
    resolution_notes: Optional[str] = None
    metadata: dict = {}

class IncidentCreate(BaseModel):
    worker_id: str
    incident_type: IncidentType
    platform: Platform
    description_raw: str
    incident_date: datetime
    notice_given_days: int = 0
    pending_amount_inr: Optional[float] = None
    platform_reason_stated: Optional[str] = None
```

**backend/app/models/grievance.py:**
```python
# Write complete Pydantic v2 models for the formal legal document:

class GrievanceStatus(str, Enum):
    DRAFT = "draft"
    CONFIRMED = "confirmed"
    FILED = "filed"
    ACKNOWLEDGED = "acknowledged"
    RESPONDED = "responded"
    APPEALING = "appealing"
    CLOSED = "closed"

class ActSection(BaseModel):
    section_number: str  # e.g. "§22(4)"
    section_title: str
    section_text_excerpt: str
    how_violated: str
    confidence: float  # 0.0–1.0

class GrievanceDraft(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    incident_id: str
    worker_name: str
    worker_id_platform: str
    platform: str
    incident_date: str
    incident_description: str
    notice_given_days: int
    act_sections_violated: list[ActSection]
    relief_sought: str
    penalty_applicable_inr: int  # per §17
    draft_text_en: str
    draft_text_kn: Optional[str] = None
    draft_text_hi: Optional[str] = None
    confidence_score: float
    generated_at: datetime = Field(default_factory=datetime.utcnow)
    status: GrievanceStatus = GrievanceStatus.DRAFT
    filing_reference: Optional[str] = None
    idrc_email_used: Optional[str] = None
```

**backend/app/models/worker.py:**
```python
class Language(str, Enum):
    KANNADA = "kn"
    HINDI = "hi"
    TAMIL = "ta"
    TELUGU = "te"
    ENGLISH = "en"

class Worker(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    phone_hash: str  # SHA-256 of phone number — no PII stored raw
    preferred_language: Language = Language.KANNADA
    platforms: list[Platform] = []
    welfare_board_id: Optional[str] = None  # Karnataka Welfare Board registration
    union_member: bool = False
    union_name: Optional[str] = None
    registered_at: datetime = Field(default_factory=datetime.utcnow)
    total_incidents: int = 0
    total_resolved: int = 0
```

**backend/app/models/timer.py:**
```python
class TimerType(str, Enum):
    IDRC_RESPONSE = "idrc_response"         # 14 days §22(4)
    WELFARE_BOARD = "welfare_board"         # 30 days
    APPELLATE = "appellate"                 # 90 days §22(10)

class EscalationTimer(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid4()))
    incident_id: str
    grievance_id: str
    timer_type: TimerType
    started_at: datetime
    deadline: datetime
    completed: bool = False
    auto_escalate: bool = True
    escalation_executed_at: Optional[datetime] = None
```

**prompts/evidence_extraction_schema.json** — write the complete JSON schema that Gemini Flash
must return when analysing a platform screenshot:
```json
{
  "type": "object",
  "properties": {
    "platform_detected": {"type": "string"},
    "incident_type": {"type": "string", "enum": ["deactivation","payment_deduction","contract_change","other"]},
    "worker_id": {"type": "string"},
    "incident_timestamp": {"type": "string", "format": "datetime"},
    "stated_reason": {"type": "string", "nullable": true},
    "order_ids": {"type": "array", "items": {"type": "string"}},
    "amount_mentioned_inr": {"type": "number", "nullable": true},
    "notice_days_given": {"type": "integer"},
    "raw_text_extracted": {"type": "string"},
    "confidence": {"type": "number", "minimum": 0, "maximum": 1},
    "language_detected": {"type": "string"}
  },
  "required": ["platform_detected","incident_type","confidence","raw_text_extracted"]
}
```

**prompts/grievance_draft_schema.json** — complete JSON schema for the grievance output.
**prompts/intake_voice_kn.txt** — complete Gemini system prompt for Kannada voice intake.
Must extract: incident type, platform, date, notice given, amount pending, worker's own words.
**prompts/intake_voice_hi.txt** — same for Hindi.
**prompts/legal_reasoning_prompt.md** — few-shot prompt with 3 worked examples mapping
incident facts to Karnataka Act sections. Include real section text for §13, §14, §15, §16, §22.

**data/seed/platform_idrc_emails.json:**
```json
{
  "zomato": {
    "idrc_email": "grievance@zomato.com",
    "legal_notice_email": "legal@zomato.com",
    "cc_labour_officer": "labour.bengaluru@kar.gov.in",
    "idrc_address": "Zomato Ltd, Ground Floor, Tower D, Unitech Cyber Park, Gurgaon 122002"
  },
  "swiggy": {
    "idrc_email": "worker.grievance@swiggy.in",
    "legal_notice_email": "legal@swiggy.in",
    "cc_labour_officer": "labour.bengaluru@kar.gov.in",
    "idrc_address": "Bundl Technologies Pvt Ltd, 3rd Floor, Maruthi Infotech Centre, Bengaluru 560016"
  },
  "uber": {
    "idrc_email": "india-worker-support@uber.com",
    "legal_notice_email": "india-legal@uber.com",
    "cc_labour_officer": "labour.bengaluru@kar.gov.in",
    "idrc_address": "Uber India Systems Pvt Ltd, Tower G, Embassy Tech Village, Bengaluru 560103"
  },
  "ola": {
    "idrc_email": "drivergrievance@olacabs.com",
    "legal_notice_email": "legal@olacabs.com",
    "cc_labour_officer": "labour.bengaluru@kar.gov.in",
    "idrc_address": "ANI Technologies Pvt Ltd, Regent Insignia, 3rd Floor, Bengaluru 560034"
  }
}
```

**data/synthetic/50_demo_incidents.jsonl** — write 10 complete demo incidents in JSONL format
(each line is a valid JSON Incident object). Cover: 5 deactivations, 2 payment deductions,
2 working hours violations, 1 contract change. Use realistic Bengaluru worker names,
realistic Kannada descriptions, realistic dates in Jan 2025.

**legal_corpus/plain_language/act_in_english.md** — Write a complete plain-language summary
of the Karnataka Platform Based Gig Workers Act 2025, covering §10, §12, §13, §14, §15,
§16, §17, §22 in simple language. Format as: section number → plain English → "What this
means for you" → "If violated, you can..."

**legal_corpus/plain_language/act_in_kannada.md** — Same but in Kannada script. Simple,
non-legal Kannada that a delivery rider would understand.

**legal_corpus/plain_language/act_in_hindi.md** — Same in Hindi.

Write all files completely. Start with the directory structure creation commands, then each file.
```

---

---

# PROMPT 2 — Complete FastAPI Backend (All Endpoints, All Services)

```
Continue building the RAKSHAK backend in rakshak/backend/. All models exist from Prompt 1.
Now write every service and every API endpoint completely — no stubs.

─── SERVICE 1: backend/app/services/intake_service.py ───

Complete implementation. This service:
- Accepts either a voice transcript (string) OR raw text from the worker
- Calls Gemini 2.5 Flash with the intake prompt (loaded from prompts/intake_voice_kn.txt or hi.txt
  based on detected language)
- Returns a structured IncidentCreate object
- Must handle code-switching (Kannada + English mixed in same sentence)
- Must handle common Bengaluru delivery worker vocabulary:
  "deactivate", "block", "suspend", "account band kar diya", "account close"
- Falls back gracefully if Gemini returns unexpected output
- Logs confidence score

```python
# Write the complete class IntakeService with:
# - __init__(self, gemini_client, config)
# - async def process_voice_transcript(self, transcript: str, language: str) -> IncidentCreate
# - async def process_text_input(self, text: str, language: str) -> IncidentCreate
# - def _load_prompt(self, language: str) -> str
# - def _parse_gemini_response(self, response: str) -> dict
# - def _detect_incident_type(self, facts: dict) -> IncidentType
```

─── SERVICE 2: backend/app/services/evidence_extractor.py ───

Accepts a base64-encoded image of a platform screenshot.
Calls Gemini 2.5 Flash multimodal with the evidence_extraction_schema.json.
Handles:
- Dark mode / light mode Zomato/Swiggy UI variants
- Hindi-English code-switched text in notifications
- Blurry / low-light photos (₹9,000 phone cameras)
- Partial screenshots (worker may capture only part of the screen)
Returns an EvidenceExtraction pydantic model.

```python
# Write complete class EvidenceExtractor with:
# - async def extract_from_image(self, image_b64: str, platform_hint: Optional[str]) -> EvidenceExtraction
# - def _build_multimodal_prompt(self, platform_hint: str) -> str
# - def _validate_extraction(self, raw: dict) -> EvidenceExtraction
```

─── SERVICE 3: backend/app/services/legal_reasoner.py ───

This is the core intelligence. It:
1. Takes an Incident object (facts already extracted)
2. Queries the vector database (Qdrant) for relevant Karnataka Act sections
3. Calls Gemini 2.5 Pro with the retrieved sections + incident facts + few-shot examples
4. Returns a list of ActSection objects (which sections are violated, how, confidence)
5. Also returns the applicable penalty under §17

The RAG retrieval must:
- Use semantic search on the legal corpus (already embedded in Qdrant)
- Always include §22 in results (it's always relevant for grievance redressal)
- Boost §16 if incident_type is DEACTIVATION
- Boost §15 if incident_type is PAYMENT_DEDUCTION

```python
# Write complete class LegalReasoner with:
# - __init__(self, gemini_client, qdrant_client, config)
# - async def identify_violations(self, incident: Incident) -> list[ActSection]
# - async def _retrieve_relevant_sections(self, incident: Incident) -> list[dict]
# - async def _reason_with_gemini(self, incident: Incident, sections: list[dict]) -> list[ActSection]
# - def _calculate_penalty(self, violations: list[ActSection], is_repeat: bool) -> int
```

─── SERVICE 4: backend/app/services/grievance_drafter.py ───

Takes an Incident + list[ActSection] and produces a formal GrievanceDraft.
This is schema-constrained generation — Gemini fills slots, never invents law.

The formal grievance structure (always):
1. Header: To, The Internal Dispute Resolution Committee / Karnataka Welfare Board
2. From: Worker name, ID, contact
3. Subject: Formal Grievance under Karnataka Platform Based Gig Workers Act 2025
4. Facts: date, what happened, notice given (days)
5. Legal violations: each ActSection listed with section text
6. Relief sought: reinstatement / payment / explanation
7. Penalty notice: ₹5,000 first violation / ₹1,00,000 repeat per §17
8. Timeline: platform has 14 days per §22(4)
9. Signature + date

Generate in English AND Kannada. The Kannada version is read back to the worker before filing.
Confidence score is the minimum confidence across all cited ActSections.

```python
# Write complete class GrievanceDrafter with:
# - async def draft(self, incident: Incident, violations: list[ActSection]) -> GrievanceDraft
# - async def translate_to_kannada(self, draft_en: str) -> str
# - async def translate_to_hindi(self, draft_en: str) -> str  
# - def _build_relief_sought(self, incident: Incident) -> str
# - def _build_prompt(self, incident: Incident, violations: list[ActSection]) -> str
```

─── SERVICE 5: backend/app/services/filing_service.py ───

Handles the actual sending of the grievance to the platform's IDRC.
Uses SendGrid for email. Attaches:
- The formal grievance PDF (generated via reportlab — add to requirements.txt)
- Any evidence images the worker photographed
CC: the Karnataka labour department officer email.
BCC: a RAKSHAK oversight address (for audit trail).

Also creates the EscalationTimer in Firestore (14-day clock starts NOW).

```python
# Write complete class FilingService with:
# - async def file_grievance(self, grievance: GrievanceDraft, incident: Incident, worker: Worker) -> FilingResult
# - def _get_idrc_email(self, platform: str) -> str
# - async def _generate_pdf(self, grievance: GrievanceDraft) -> bytes
# - async def _send_email(self, to: str, cc: list, subject: str, body: str, attachments: list) -> str
# - async def _start_timer(self, incident_id: str, grievance_id: str) -> EscalationTimer
```

─── SERVICE 6: backend/app/services/escalation_orchestrator.py ───

Runs as a background job (Cloud Scheduler triggers POST /internal/check-timers every hour).
Checks all EscalationTimers in Firestore.
If deadline passed and no platform response recorded:
- Tier 1 (14 days): Auto-drafts escalation letter to Karnataka Welfare Board
- Tier 2 (30 days): Prepares writ petition skeleton for Karnataka HC
- Sends push notification to worker via FCM
- Updates incident status

```python
# Write complete class EscalationOrchestrator with:
# - async def check_all_timers(self) -> list[EscalationResult]
# - async def _escalate_to_welfare_board(self, incident: Incident, grievance: GrievanceDraft)
# - async def _prepare_writ_skeleton(self, incident: Incident, grievance: GrievanceDraft) -> str
# - async def _notify_worker(self, worker_id: str, message: str)
# - async def _record_escalation(self, timer: EscalationTimer, result: str)
```

─── SERVICE 7: backend/app/db/firestore.py ───

Complete Firestore wrapper. Collections:
- workers/ — Worker documents
- incidents/ — Incident documents
- grievances/ — GrievanceDraft documents
- timers/ — EscalationTimer documents
- shadow_alerts/ — On-device Nano alerts

```python
# Write complete class FirestoreDB with async CRUD methods for each collection.
# Include: create, get, update, list_by_worker, list_overdue_timers
# Use firebase_admin with service account from env
```

─── SERVICE 8: backend/app/db/seed_legal_corpus.py ───

One-time script to:
1. Load all PDFs from legal_corpus/ directory
2. Chunk at 800 tokens with 100-token overlap
3. Embed each chunk with text-embedding-005 via Vertex AI
4. Upsert into Qdrant collection "karnataka_act"
5. Tag each chunk with: source_doc, section_number, section_title

Run as: `python -m app.db.seed_legal_corpus`
Print progress. Handle PDF parsing errors gracefully.

─── ALL API ENDPOINTS ───

Write complete FastAPI routers for:

**backend/app/api/intake.py:**
POST /api/v1/intake/voice — accepts multipart audio OR transcript text + language
POST /api/v1/intake/text — accepts JSON {text, language, worker_id}
Returns: IncidentCreate + suggested_next_step

**backend/app/api/extract_evidence.py:**
POST /api/v1/evidence/extract — accepts {image_b64: str, platform_hint: str, incident_id: str}
Returns: EvidenceExtraction

**backend/app/api/draft_grievance.py:**
POST /api/v1/grievance/draft — accepts incident_id, triggers full pipeline
GET /api/v1/grievance/{grievance_id} — returns GrievanceDraft
POST /api/v1/grievance/{grievance_id}/confirm — worker confirms, marks ready to file

**backend/app/api/file_grievance.py:**
POST /api/v1/grievance/{grievance_id}/file — files to IDRC, starts 14-day timer
Returns: FilingResult with reference number, timer deadline

**backend/app/api/timeline.py:**
GET /api/v1/timeline/{incident_id} — full incident history with timer status
GET /api/v1/timeline/worker/{worker_id} — all incidents for a worker

**backend/app/api/escalate.py:**
POST /api/v1/internal/check-timers — Cloud Scheduler webhook (requires internal API key header)
POST /api/v1/escalate/{incident_id} — manual escalation trigger

**backend/app/api/shadow_alert.py:**
POST /api/v1/shadow/alert — receives Gemini Nano detection from device
{worker_id, patterns_detected: list[str], severity: str, timestamp}
Saves to Firestore, triggers proactive notification

─── backend/app/main.py ───

Complete FastAPI app:
- CORS configured for Flutter web + mobile
- All routers included with /api/v1 prefix
- Startup event: verify Firestore connection, verify Qdrant collection exists
- Health check endpoint GET /health
- Global exception handler returning consistent error format
- Request logging middleware

Write everything. Every file. Every function body. No stubs.
```

---

---

# PROMPT 3 — Legal Corpus Seeding + RAG Evaluation

```
Continue in rakshak/. Set up the complete RAG pipeline for the Karnataka Act legal corpus.

─── PART A: Corpus preparation ───

Create backend/app/db/corpus_processor.py:

This module does intelligent chunking of legal PDFs. Legal text is special:
- Section boundaries are hard delimiters — never chunk across a section
- Subsections (§22(1), §22(2)...) are atomic units
- Include the section heading in EVERY chunk (for retrieval context)
- Target: 600-900 tokens per chunk
- Overlap: repeat the last sentence of the previous chunk at the start of the next

```python
class LegalCorpusProcessor:
    def process_pdf(self, pdf_path: str, source_doc: str) -> list[LegalChunk]:
        # Parse PDF using pypdf
        # Detect section boundaries using regex patterns for Indian legal text:
        # Patterns: "(\d+)\." at start of line, "(\d+[A-Z]?)\." for subsections
        # Write complete implementation
    
    def chunk_section(self, section_text: str, section_num: str, section_title: str) -> list[LegalChunk]:
        # Smart chunking that preserves section context
        # Write complete implementation

class LegalChunk(BaseModel):
    text: str
    source_doc: str
    section_number: str   # e.g. "22"
    subsection: str       # e.g. "22(4)"
    section_title: str    # e.g. "Grievance redressal"
    chunk_index: int
    token_count: int
    embedding: Optional[list[float]] = None
```

─── PART B: seed_legal_corpus.py ───

Write the complete seeding script:

```python
# backend/app/db/seed_legal_corpus.py
# Run: python -m app.db.seed_legal_corpus

async def main():
    processor = LegalCorpusProcessor()
    qdrant = QdrantClient(url=config.qdrant_url, api_key=config.qdrant_api_key)
    
    # Create collection if not exists
    # Dimension: 768 (text-embedding-005)
    # Distance: COSINE
    
    legal_docs = [
        ("legal_corpus/karnataka_act_2025.pdf", "karnataka_act_2025"),
        ("legal_corpus/karnataka_rules_2025.pdf", "karnataka_rules_2025"),
        ("legal_corpus/ss_code_2020.pdf", "ss_code_2020"),
        # ... all docs
    ]
    
    for pdf_path, source_doc in legal_docs:
        chunks = processor.process_pdf(pdf_path, source_doc)
        # Embed in batches of 20 using Vertex AI text-embedding-005
        # Upsert to Qdrant with payload: {text, source_doc, section_number, subsection, section_title}
        # Print progress per document
    
    print(f"Seeded {total_chunks} chunks across {len(legal_docs)} documents")
```

─── PART C: RAG retrieval tests ───

Create ml/eval/retrieval_test_set.jsonl with 20 test queries. Each line:
```json
{"query": "worker deactivated without notice", "expected_sections": ["§16", "§22(4)"], "expected_source": "karnataka_act_2025"}
{"query": "payment deduction without explanation", "expected_sections": ["§15", "§22(1)"], "expected_source": "karnataka_act_2025"}
{"query": "14 days notice before termination", "expected_sections": ["§16"], "expected_source": "karnataka_act_2025"}
{"query": "IDRC composition gig worker members", "expected_sections": ["§22(2)"], "expected_source": "karnataka_act_2025"}
{"query": "penalty first contravention amount", "expected_sections": ["§17"], "expected_source": "karnataka_act_2025"}
```
(Write all 20 queries covering all major Act sections)

Create ml/notebooks/02_rag_eval.ipynb:
- Loads the 20 test queries
- Runs each through the Qdrant retrieval
- Checks if expected_sections appear in top-3 results
- Reports: Recall@3, Mean Reciprocal Rank
- Target: Recall@3 > 0.85

─── PART D: Grievance quality test set ───

Create ml/eval/grievance_test_set.jsonl with 10 test incidents. Each line:
```json
{
  "incident": {complete Incident object},
  "expected_violations": ["§16", "§22(4)"],
  "expected_relief": "reinstatement + ₹2400 pending payment",
  "expected_penalty": 5000,
  "quality_criteria": ["cites_real_section_text", "states_14_day_deadline", "names_platform_correctly"]
}
```

Create ml/notebooks/03_grievance_quality.ipynb:
- Runs each test incident through the full pipeline (LegalReasoner + GrievanceDrafter)
- Auto-grades each grievance against quality_criteria using Gemini as judge
- Reports: % criteria met, avg confidence score

Write everything completely.
```

---

---

# PROMPT 4 — Flutter App: Design System + Theme (Unusual UI)

```
Create the Flutter app in rakshak/app/. 

This app needs an UNUSUAL, STRIKING design that NO other legal or civic app uses.
The design concept is: "CASE FILE NOIR" — the aesthetic of a physical legal case folder,
documentary-film typography, and the raw urgency of a newspaper front page.
Workers should feel powerful when they open it, not intimidated.

─── DESIGN LANGUAGE ───

Color Palette (dark-first, high contrast):
- Background primary: #0C1A0E (near-black with a hint of forest green)  
- Background elevated: #162018 (cards, surfaces)
- Background card: #1E2D20 (higher elevation)
- Accent primary: #E8A020 (deep amber/gold — justice, urgency)
- Accent secondary: #4CAF72 (muted green — success, resolved)
- Text primary: #F0EBE0 (warm off-white — like aged court paper)
- Text secondary: #9EA89F (muted sage)
- Text accent: #E8A020 (amber for citations, highlights)
- Danger: #D64232 (deactivation alerts)
- Border: #2C3E2E (subtle dark border)
- Citation bg: #1A2A1C (legal citation cards)
- Timer active: #E8A020
- Timer critical: #D64232

Typography (use Google Fonts):
- Display/Headlines: Bebas Neue (condensed, newspaper impact)
- Body: DM Sans (humanist, readable)
- Legal citations: JetBrains Mono (monospace for section numbers)
- Sub-labels: DM Sans at weight 300

─── pubspec.yaml ───

Write complete pubspec.yaml with:
- google_fonts: ^6.2.1
- go_router: ^14.2.7
- riverpod: ^2.5.1 + flutter_riverpod: ^2.5.1
- freezed: ^2.5.2 + freezed_annotation: ^2.4.1
- json_serializable: ^6.8.0
- dio: ^5.7.0
- firebase_core: ^3.6.0
- cloud_firestore: ^5.4.3
- firebase_auth: ^5.3.1
- firebase_messaging: ^15.1.3
- camera: ^0.11.0+2
- record: ^5.1.2
- permission_handler: ^11.3.1
- flutter_animate: ^4.5.0
- lottie: ^3.1.2
- image_picker: ^1.1.2
- share_plus: ^10.0.2
- flutter_localizations (built-in)
- intl: ^0.19.0

─── app/lib/app/theme.dart ───

Write the COMPLETE ThemeData for the CASE FILE NOIR design.
Must include:
- Custom ColorScheme with all colors above
- Custom TextTheme using Bebas Neue for displayLarge/displayMedium/headlineLarge,
  DM Sans for everything else, JetBrains Mono for labelSmall
- AppBarTheme: dark background, no elevation, Bebas Neue title, amber accent
- CardTheme: elevated card bg, 2px amber left border (NOT full border — like a legal file tab)
- ElevatedButtonTheme: amber background, dark text, Bebas Neue label, slightly rectangular (rx=4, not pill)
- InputDecorationTheme: dark filled background, amber focus border, warm white text
- BottomNavigationBarTheme: dark background, amber selected icon
- DividerTheme: very subtle
- ChipTheme: for legal citation pills — monospace font, amber outline, dark fill

Write the complete ThemeData object. Every property specified.

─── app/lib/app/theme_extensions.dart ───

Create custom ThemeExtension classes:
```dart
class RakshakColors extends ThemeExtension<RakshakColors> {
  final Color caseFileBorder;     // amber left-border on cards
  final Color citationBackground; // dark green for legal citation cards
  final Color timerActive;        // amber when timer running
  final Color timerCritical;      // red when <2 days remain
  final Color evidenceCard;       // photo card background
  final Color resolvedGlow;       // subtle green glow on resolved cases
  // implement copyWith, lerp
}
```

─── app/lib/widgets/citation_pill.dart ───

A widget that renders a legal citation like "§22(4)" as a styled pill:
- JetBrains Mono font
- Amber text
- Dark green background
- Thin amber border
- Slight padding
- Tappable — opens a bottom sheet explaining what §22(4) means in plain Kannada
```dart
class CitationPill extends StatelessWidget {
  // Complete implementation including the bottom sheet explanation
}
```

─── app/lib/widgets/case_timer.dart ───

THE most important widget — the 14-day countdown.
Design: NOT a progress bar. Design it like an analog clock face merged with a legal countdown.
- Large circular arc (270 degrees) showing days remaining
- Center: large number in Bebas Neue, e.g. "9" — then "DAYS" below in small DM Sans
- Arc is amber when >7 days, transitions to red when <3 days
- Subtle pulsing animation when <3 days remain
- Below the circle: "Platform must respond by [DATE]" in small DM Sans
- Outer ring: tick marks for each day
- Animation: arc depletes clockwise as days pass

```dart
class CaseTimer extends StatefulWidget {
  final DateTime deadline;
  final int totalDays; // 14 for IDRC, 30 for Welfare Board
  // Complete implementation with CustomPainter for the arc
}
```

─── app/lib/widgets/evidence_card.dart ───

A widget that displays a photographed screenshot as evidence.
Design: looks like a Polaroid pinned to a corkboard.
- Slight rotation (-1.5 to +1.5 degrees, randomized)
- Dark border
- Small "EVIDENCE" stamp text in top right (Bebas Neue, amber, rotated)
- Tap to see full screen
- "Extracted facts" summary shown below the photo

─── app/lib/widgets/grievance_card.dart ───

Displays a drafted/filed grievance summary.
Design: mimics a manila folder tab — left amber border, "CASE NO." in Bebas Neue,
status badge (DRAFTED/FILED/RESOLVED) in top right.

─── app/lib/widgets/voice_wave.dart ───

Recording indicator widget.
Design: NOT a simple red circle. Three vertical bars that animate like an audio waveform
when recording. Amber color. Bars oscillate independently with slight phase offset.
Shows real-time transcript appearing word by word below the waveform.

─── app/lib/widgets/trust_meter.dart ───

Shows AI confidence score for the generated grievance.
Design: horizontal bar divided into segments. 
0–0.6: "Needs review" (gray)
0.6–0.8: "Good" (amber)  
0.8–1.0: "High confidence" (green)
Always shows: "Verified against Karnataka Act 2025" below

Write all of these completely with full Flutter/Dart code.
Import structure must be consistent. Use const constructors where possible.
```

---

---

# PROMPT 5 — Flutter Screens: Home + Onboarding

```
Continue in rakshak/app/lib/screens/.

─── app/lib/app/router.dart ───

Complete go_router setup:
Routes:
/ → HomeScreen (worker dashboard)
/onboarding → OnboardingScreen (first launch only)
/language → LanguageSelectScreen
/intake → IntakeScreen (start a new case)
/intake/voice → VoiceIntakeScreen
/intake/photo → PhotoEvidenceScreen (camera)
/grievance/:id → GrievanceReviewScreen
/grievance/:id/filed → GrievanceFiledScreen
/timeline/:incident_id → TimelineScreen
/rights → EducationScreen (Know your rights)
/rights/:section → SectionDetailScreen
/union → UnionDashboardScreen

Use ShellRoute for the bottom navigation bar (persists across main screens).
Main screens with bottom nav: Home, New Case (/intake), Timeline, Rights.

─── app/lib/screens/onboarding_screen.dart ───

First launch onboarding. 3 pages, swipeable.

Page 1: "RAKSHAK" — large Bebas Neue title, amber color, fills 60% of screen.
Below: "Your rights. Your language. One tap." in DM Sans.
Subtext: "Karnataka Platform Workers Act 2025 — now in your hands."
Bottom: "Select your language →"

Page 2: Language selection.
4 large buttons in a 2×2 grid:
- ಕನ್ನಡ (Kannada) — with Kannada script in large type
- हिंदी (Hindi)
- தமிழ் (Tamil)  
- తెలుగు (Telugu)
Each button: dark card, flag emoji, script name in native font, language name below.
Selected: amber border glows.

Page 3: "How RAKSHAK works" — 3-step visual:
Step 1: Speak or type what happened (microphone icon, stylised)
Step 2: We prepare your legal case (scales icon)
Step 3: Filed in minutes, tracked for 14 days (calendar icon)
Each step: icon in amber circle, label in Bebas Neue, brief description in DM Sans.
CTA: "BEGIN" button — large, amber, full width, Bebas Neue.

─── app/lib/screens/home_screen.dart ───

The worker's main dashboard. This is what they see every time they open the app.

LAYOUT (scroll view, top to bottom):

1. TOP BAR (not an AppBar — custom):
   Left: "RAKSHAK" in Bebas Neue, amber, 32px
   Right: worker's platform icon (small Zomato/Swiggy chip) + settings gear

2. STATUS CARD (most prominent element):
   If no active case: shows "ALL CLEAR" in large Bebas Neue (green)
   with subtext "No active grievances. Tap + to start a case if something goes wrong."
   
   If active case: shows the CaseTimer widget + incident summary.
   Design: full-width card with amber left border (3px), case number top right in mono font.

3. SHADOW WATCH STATUS (Gemini Nano):
   Small horizontal card.
   Left: animated green dot (pulsing) + "SHADOW WATCH ACTIVE"
   Right: "Monitoring your account" in small DM Sans secondary
   If warning detected: card turns amber with "ALERT: Acceptance rate dropping" 

4. QUICK ACTIONS:
   Two large buttons side by side:
   [+ NEW CASE] — amber fill, dark text, Bebas Neue
   [KNOW YOUR RIGHTS] — outlined amber, Bebas Neue
   
5. RECENT CASES (if any):
   Section header: "YOUR CASES" in Bebas Neue, small, letter-spaced, amber
   List of GrievanceCard widgets (max 3 shown, "View all →" link)

6. RIGHTS REMINDER (bottom):
   Rotating tip from Karnataka Act.
   Card with amber left border, "DID YOU KNOW?" in small Bebas Neue amber label,
   then the tip in DM Sans. E.g.: "Platforms must give 14 days notice before deactivation (§16)."
   Tap to learn more.

Write the complete HomeScreen with all providers, all state, animations.
The status card transitions smoothly between "ALL CLEAR" and active case states using
flutter_animate. Use Riverpod providers for:
- activeIncidentProvider
- shadowWatchStatusProvider
- rightsReminderProvider (rotates daily)
```

---

---

# PROMPT 6 — Flutter Screens: Voice Intake + Camera Evidence

```
Continue in rakshak/app/lib/screens/. These are the two most important screens.

─── app/lib/screens/intake_screen.dart ───

Entry screen for starting a new case. Two options:

LAYOUT:
Large header: "WHAT HAPPENED?" in Bebas Neue, 48px, amber
Subtext: "Speak in your language. We'll handle the rest." in DM Sans

Two large choice cards (tap to navigate):

Card 1: [🎙️ SPEAK] — VoiceIntakeScreen
Dark card, full width. Microphone icon (custom SVG-like widget — three lines forming a mic shape).
"Speak in Kannada, Hindi, Tamil or Telugu" — DM Sans secondary text.
"Fastest option" — small amber chip label.

Card 2: [✍️ TYPE] — text input directly on this screen
Shows an expanded text area below when tapped.
"Describe what happened in your own words" — placeholder in secondary text.
Language selector chips: ಕ | हि | த | తె — small pills, tap to switch.

After either input: shows IncidentTypeSuggestion — a row of chips that Gemini suggests
based on what was described. e.g. [Deactivation ✓] [Payment Issue] [Working Hours]
Worker can tap to confirm or change.

─── app/lib/screens/voice_intake_screen.dart ───

THIS IS THE DEMO'S HERO MOMENT. Design it perfectly.

Full-screen dark background (#0C1A0E).

LAYOUT (centered, vertical):

1. TOP: Platform selector — small horizontal chips: Zomato / Swiggy / Uber / Ola / Other
   Selected chip gets amber border and logo color fill.

2. MIDDLE (main visual): 
   The VoiceWave widget (from Prompt 4) centered. Large — 200px diameter.
   
   States:
   - IDLE: Three static gray bars. Text below: "Tap to speak" in DM Sans secondary.
   - RECORDING: Bars animate. Amber color. Text: "Listening..." 
   - PROCESSING: Bars slow to gentle pulse. Amber. Text: "Understanding your case..."
   - DONE: Bars stop. Green. Text: "Got it. Reviewing..."

3. BELOW WAVEFORM: Real-time transcript appears word by word.
   Design: text appears on dark cards that slide in from bottom.
   Kannada/Hindi text in larger size (language-appropriate).
   English translation appears smaller below in italic.
   
   Example visual:
   [ನಾನು deactivate ಆಗಿದ್ದೇನೆ...]  ← large, primary text
   [I got deactivated...]  ← small, secondary, italic

4. BOTTOM: 
   Large circular record button (80px diameter).
   IDLE: solid amber circle, microphone icon.
   RECORDING: amber ring pulsing outward (CSS-like animation using flutter_animate).
   Tap to stop. Long press to cancel.

5. After processing:
   Extracted facts slide up in a "case summary card":
   ┌────────────────────────────────┐
   │ CASE DETECTED                  │  ← Bebas Neue, green
   │ Platform: ZOMATO               │  ← DM Sans
   │ Type: Deactivation             │
   │ Notice given: 0 days           │  ← if 0, show in amber
   │ Pending: ₹2,400                │
   │ Date: 11 Jan 2025              │
   └────────────────────────────────┘
   Two buttons: [LOOKS RIGHT ✓] and [EDIT]

6. If Gemini needs clarification: 
   App asks a follow-up in the worker's language.
   Shows as a "chat bubble" appearing at bottom — amber border, RAKSHAK avatar (scales icon).
   Worker taps mic to answer.

Write the complete VoiceIntakeScreen using:
- record package for audio capture
- Dio to POST the transcript to /api/v1/intake/voice
- Riverpod for state management (recording state, transcript state, extracted facts)
- flutter_animate for all transitions (slide, fade)
- Proper error handling: network failure shows "We'll try again" with retry button
- Permission handling for microphone

─── app/lib/screens/photo_evidence_screen.dart ───

Camera screen for photographing the platform screenshot.

LAYOUT:
Top bar: "PHOTOGRAPH THE MESSAGE" — Bebas Neue, amber
Subtext: "Show us what Zomato/Swiggy sent you"

CAMERA VIEWFINDER:
NOT a full-screen camera. The viewfinder is framed with a visual guide:
- Semi-transparent overlay with a "phone screen" shaped cutout
- Corner alignment marks (like a scanner) in amber
- Text inside the guide: "Align the deactivation message here"
- The guide pulses gently when camera detects text content

Bottom controls:
- [CAPTURE] — amber circular button, 72px
- [FROM GALLERY] — secondary option, small text link
- [TIPS] — small button that shows overlay: "Make sure text is readable. Include the date. Include your rider name/ID."

After capture: 
Shows the captured image in the "Polaroid" EvidenceCard widget.
Below: animated processing state while Gemini Flash analyses it.
Shows extracted facts in a "EXTRACTED FROM IMAGE" card:
Same format as voice intake summary card.
Confidence shown as TrustMeter widget.

If confidence < 0.6: "Image unclear. Try again?" with retake button.
If confidence > 0.6: [LOOKS RIGHT ✓] and [RETAKE] buttons.

Multiple photos: worker can add up to 5 photos. Shown as a horizontal scroll of EvidenceCards.
"Add more evidence →" button appends another.

Write the complete PhotoEvidenceScreen using the camera package.
Handle permissions gracefully. Handle front/back camera toggle.
POST to /api/v1/evidence/extract after each capture.
```

---

---

# PROMPT 7 — Flutter Screens: Grievance Review + Filing + Timeline

```
Continue in rakshak/app/lib/screens/.

─── app/lib/screens/grievance_review_screen.dart ───

The worker sees their auto-generated legal grievance before filing.
This must feel both powerful and reassuring — the worker should feel the weight of a
real legal document, but understand every word.

LAYOUT:

1. HEADER CARD:
"YOUR GRIEVANCE IS READY" — Bebas Neue, amber, 36px
"Review before we file" — DM Sans secondary
TrustMeter widget showing confidence

2. ACT VIOLATIONS CARD:
Header: "VIOLATIONS FOUND" — Bebas Neue
For each violation:
- CitationPill for the section (e.g. §22(4))
- "Zomato violated: [section title]" — bold DM Sans
- Brief plain-language explanation in DM Sans secondary
- "Because: [how_violated]" — italic DM Sans

3. RELIEF REQUESTED CARD:
"WE ARE ASKING FOR" — Bebas Neue header
List items with amber bullet points:
- "Reinstatement of your account within 14 days"
- "Payment of ₹2,400 pending orders"
- "Written explanation of deactivation reason"

4. PENALTY NOTICE CARD (amber left border, darker amber bg):
"⚠ PLATFORM LIABILITY" — Bebas Neue, amber
"If Zomato ignores this grievance, they face:"
"₹5,000 fine for first violation (§17)" — mono font for the amount

5. READBACK SECTION:
"HEAR IT IN YOUR LANGUAGE" — Bebas Neue
Large button: [🔊 READ IN KANNADA] — plays Gemini TTS of the Kannada grievance
Small text: "We read your grievance to you before you sign it"

6. THE FORMAL TEXT (collapsible):
"SEE FULL LEGAL DOCUMENT" — expandable section
When expanded: shows the actual draft_text_en in a styled document view
- Courier-style formatting using JetBrains Mono
- Section numbers highlighted amber
- Worker's name and date highlighted amber
- Like reading a real typed legal letter

7. BOTTOM BAR (sticky):
[EDIT DETAILS] — secondary button (outlined)
[FILE NOW →] — large amber button, Bebas Neue, full width

─── app/lib/screens/grievance_filed_screen.dart ───

THE PAYOFF SCREEN. Worker has just filed their grievance.
This should feel TRIUMPHANT.

Full-screen design:

1. TOP: Lottie animation — a stamp being pressed down (find free Lottie "stamp" or "checkmark" animation)
   Amber colored. 3 seconds. Then freezes.

2. FILED CONFIRMATION:
"FILED." — Bebas Neue, 72px, amber. Yes, just the word. Period.
Below: "Your grievance has been sent to Zomato's IDRC"
Small mono text: "Reference: RKS-2025-0042"

3. WHAT HAPPENS NEXT (3-step timeline preview):
Day 0: "Filed ✓" — green, today's date
Day 14: "Platform must respond" — amber, future date  
Day 30: "Auto-escalation to Welfare Board if no response" — gray, future date

4. THE COUNTDOWN BEGINS:
CaseTimer widget — starts at 14 days, full arc.
"14 DAYS" in large Bebas Neue. "Platform must respond by [DATE]"

5. OPTIONS:
[SHARE WITH UNION] — shares a formatted summary via WhatsApp/share_plus
[SET REMINDER] — sets a phone calendar reminder for Day 12 (2 days before deadline)
[BACK TO HOME] — secondary text link

─── app/lib/screens/timeline_screen.dart ───

The worker's case tracking screen. Like a detective's case board.

HEADER:
"CASE TRACKER" — Bebas Neue, 32px, amber
Case reference number in mono font below.

MAIN TIMELINE (vertical):
Custom painted timeline — NOT a standard ListTile.
Each event on an amber vertical line (2px stroke) with:
- Circle node (filled amber = completed, outlined amber = pending, outlined gray = future)
- Event title in Bebas Neue (e.g. "CASE FILED", "TIMER STARTED", "AWAITING RESPONSE")
- Date/time in mono font secondary
- Description in DM Sans body

Events shown:
✓ Intake recorded — [date]
✓ Evidence captured — [date] — tap to see photos
✓ Grievance drafted — [date] — tap to see document
✓ Filed to IDRC — [date] + reference number
⏳ Awaiting platform response — due [date] ← amber, CaseTimer
○ Auto-escalation to Welfare Board ← gray (future)
○ 90-day appellate window ← gray (future)

PLATFORM RESPONSE SECTION:
"HAS THE PLATFORM RESPONDED?"
[YES — RECORD RESPONSE] and [NO — THEY IGNORED US] buttons
If response recorded: shows response summary + "RESOLVED" or "ESCALATING" badge

ESCALATION CARD (shown when <3 days remain):
Amber card, pulsing.
"⚡ DEADLINE APPROACHING"
"If Zomato hasn't responded by [DATE], we will automatically escalate to the 
Karnataka Welfare Board."
[ESCALATE NOW MANUALLY] button

Write all screens completely with Riverpod providers, proper error states,
loading states, and empty states. All text in the DM Sans + Bebas Neue + JetBrains Mono system.
```

---

---

# PROMPT 8 — Flutter Screens: Education + Union Dashboard

```
Continue in rakshak/app/lib/screens/.

─── app/lib/screens/education_screen.dart ───

"Know Your Rights" — the Karnataka Act explained in plain language, in the worker's language.

This screen is NOT a wall of text. It's designed like a newspaper front page.

HEADER:
"YOUR RIGHTS" — Bebas Neue, 40px, amber
"Karnataka Platform Workers Act 2025" — DM Sans secondary
"Active law since May 30, 2025" — small amber chip

RIGHTS CARDS (vertical scroll):
Each section of the Act is a card. Design: horizontal card with amber LEFT border (4px).

For each section (§10, §12, §13, §14, §15, §16, §17, §22):
┌──────────────────────────────────────┐
│ §16  ← CitationPill (monospace)      │
│ DEACTIVATION NOTICE ← Bebas Neue    │
│                                      │
│ "You must receive 14 days written    │
│ notice before being deactivated."    │  ← DM Sans body in worker's language
│                                      │
│ IF VIOLATED:          [FILE NOW →]   │
│ ₹5,000 fine          ← small amber  │
└──────────────────────────────────────┘

Tapping [FILE NOW →] navigates directly to /intake with the section pre-selected.

REAL CASE SECTION:
"WHAT WORKERS WON" — Bebas Neue header
Card: Khaleel vs Zomato case summary. 
"Telangana HC issued notice to Zomato. Account restored." 
Small print: "Nov 2025"

SEARCH:
Search bar at top: "Search your rights..." 
Searches across all section content in the loaded language.
Results highlight the matching terms.

─── app/lib/screens/union_dashboard_screen.dart ───

For union organisers (requires union_member: true in worker profile).
Different visual — feels more like an admin dashboard.

HEADER:
"UNION COMMAND" — Bebas Neue, 32px, amber
Worker's union name below. Date range selector (last 7 / 30 / 90 days).

KEY METRICS (2×2 grid of stat cards):
Each card: dark bg, large number in Bebas Neue amber, label in DM Sans secondary.

[  47  ]  [  12  ]
[CASES ]  [RESOLVED]

[  ₹84K ]  [  92%  ]
[PENDING]  [SUCCESS ]

PLATFORM BREAKDOWN:
Horizontal bar chart (simple custom paint — do NOT use a chart library):
Zomato    ████████████  34 cases
Swiggy    ██████        12 cases
Uber      ████          8 cases

Each bar in amber, label in DM Sans.

ACTIVE CASES TABLE:
"LIVE CASES" — Bebas Neue header
Scrollable list. Each row:
- Worker name (anonymised: "Worker #047")
- Platform icon chip
- Days remaining on timer (color coded: green→amber→red)
- Status badge
Tap row → opens that worker's TimelineScreen

DEACTIVATION HEATMAP PLACEHOLDER:
A card with "COMING SOON — Geographic heatmap of deactivations in Bengaluru"
Dark placeholder with a simple map outline of Bengaluru in amber stroke.
(Real Google Maps integration is Phase 2)

EXPORT:
[EXPORT REPORT] button — generates a PDF summary of the period's cases
Uses the same reportlab pipeline as the grievance PDFs.

─── app/lib/screens/section_detail_screen.dart ───

Deep-dive on a specific Karnataka Act section.
Reached by tapping a CitationPill anywhere in the app.

Layout:
- Large section number: "§22" in Bebas Neue, 64px, amber — fills top 30% of screen
- "GRIEVANCE REDRESSAL" — section title in Bebas Neue below
- Plain language explanation in the worker's language (loaded from act_in_kannada.md)
- "WHAT THIS MEANS FOR YOU" — practical numbered steps
- "WHAT TO DO IF VIOLATED" — links to /intake
- "ACTUAL LAW TEXT" — collapsible, shows verbatim Act text in JetBrains Mono
- Related sections as CitationPill row at bottom

Write all screens completely. All strings must be in the localisation arb files —
do not hardcode display strings. Create app/lib/l10n/app_en.arb with all strings,
and app/lib/l10n/app_kn.arb with Kannada translations for every string.
```

---

---

# PROMPT 9 — Gemini Live Voice Integration + Gemini Nano On-Device

```
Continue in rakshak/app/lib/services/.

─── app/lib/services/gemini_live_service.dart ───

Gemini 2.5 Live API integration for real-time voice intake.
This is the most technically complex service in the app.

```dart
class GeminiLiveService {
  // WebSocket connection to Gemini Live API
  // Manages: connection lifecycle, audio streaming, transcript streaming, turn detection
  
  final String _apiKey;
  WebSocketChannel? _channel;
  StreamController<String> _transcriptController = StreamController.broadcast();
  StreamController<GeminiLiveStatus> _statusController = StreamController.broadcast();
  
  Stream<String> get transcript => _transcriptController.stream;
  Stream<GeminiLiveStatus> get status => _statusController.stream;
  
  // Connect to Gemini Live with Kannada/Hindi system prompt
  Future<void> connect({required String language, required String platformHint}) async {
    // Write complete WebSocket connection setup
    // System prompt: loaded from prompts/intake_voice_kn.txt or hi.txt
    // Audio config: LINEAR16, 16kHz, mono
    // Response modalities: TEXT (for transcript), AUDIO (for readback)
  }
  
  // Stream audio chunks from device microphone to Gemini Live
  Future<void> sendAudioChunk(Uint8List audioData) async {
    // Encode to base64, send as realtime_input message
  }
  
  // Receive transcript chunks and structured output
  void _handleServerMessage(dynamic message) {
    // Parse server_content messages
    // Extract text parts for transcript display
    // Detect turn_complete to know when worker stopped speaking
    // Detect structured output (the incident schema)
  }
  
  // Close connection cleanly
  Future<void> disconnect() async { ... }
  
  // Send a follow-up question to the worker (text → audio)
  Future<void> askFollowUp(String questionText) async { ... }
}

enum GeminiLiveStatus { connecting, connected, listening, processing, done, error }
```

Include complete error handling:
- Network disconnection during intake → save partial transcript, offer to retry
- API rate limit → fall back to Dio HTTP call to backend /intake/text
- Language not detected → prompt worker to switch language

─── app/lib/services/gemini_nano_service.dart ───

Gemini Nano on-device via ML Kit GenAI Prompt API.
Runs locally. No data leaves the phone.
Uses Android Accessibility API to observe the worker's platform app interactions.

```dart
class GeminiNanoService {
  // Uses: com.google.ai.edge.aicore (Android AICore / ML Kit GenAI)
  // Platform channel to native Android code
  
  static const _channel = MethodChannel('rakshak/gemini_nano');
  
  // Initialise on app start — downloads Gemini Nano model if not present
  Future<bool> initialise() async {
    // Check if AICore is available on device (Android 10+ Pixel / Samsung)
    // Graceful degradation: if Nano not available, service is silently disabled
    // Never crashes the app if Nano unavailable
  }
  
  // Analyse a snapshot of the worker's recent platform interactions
  // Called every 4 hours by a background isolate
  Future<ShadowAnalysis?> analyseWorkPatterns(WorkerSnapshot snapshot) async {
    // 5 patterns we detect:
    // 1. ACCEPTANCE_RATE_DROP: rate < 70% and declining over 7 days
    // 2. CONSECUTIVE_LOW_RATINGS: 3+ ratings below 3.5 in past week
    // 3. GEOGRAPHIC_CLUSTERING: orders only in low-demand areas (platform routing bias)
    // 4. TIME_DISCRIMINATION: order offers dropping in worker's typical hours
    // 5. PAYOUT_DISCREPANCY: amount received consistently < expected by >5%
    
    // Send snapshot to Gemini Nano via method channel
    // Nano classifies which patterns are present
    // Returns ShadowAnalysis with detected patterns + risk score
  }
  
  // Parse Nano output to structured ShadowAnalysis
  ShadowAnalysis _parseNanoResponse(String nanoOutput) { ... }
}

class WorkerSnapshot {
  final double acceptanceRateThisWeek;
  final double acceptanceRatePrevWeek;
  final List<double> recentRatings;
  final List<String> orderLocations;
  final Map<int, int> ordersPerHour; // hour → count, last 7 days
  final double expectedPayoutInr;
  final double actualPayoutInr;
}

class ShadowAnalysis {
  final List<String> patternsDetected;
  final double riskScore; // 0.0–1.0
  final String recommendedAction; // e.g. "Accept next 5 orders to stabilize rate"
  final bool shouldAlert;
}
```

Write the complete Dart service AND the Android native implementation:

**android/app/src/main/kotlin/in/rakshak/app/GeminiNanoPlugin.kt:**
```kotlin
// Complete FlutterPlugin implementation
// Handles: method channel setup, AICore initialisation, inference calls
// Uses: com.google.android.gms:play-services-mlkit-text-recognition dependency
// Prompt template for Nano (must be <512 tokens — Nano context limit):
// "You are analysing gig worker risk patterns. Given these metrics: [snapshot]
//  Which of these 5 patterns are present? Reply with JSON only:
//  {patterns: [], risk_score: 0.0, action: 'string'}"
```

─── android/app/src/main/AndroidManifest.xml ───

Write the complete manifest including:
- FOREGROUND_SERVICE permission (for background Nano monitoring)
- QUERY_ALL_PACKAGES for platform app detection
- POST_NOTIFICATIONS
- CAMERA, RECORD_AUDIO, READ_EXTERNAL_STORAGE
- Internet
- RECEIVE_BOOT_COMPLETED (to restart background service after reboot)
- The GeminiNanoPlugin service declaration

─── app/lib/providers/shadow_watch_provider.dart ───

Riverpod provider that:
- Initialises GeminiNanoService on app startup
- Runs analysis every 4 hours via a Timer
- Exposes the latest ShadowAnalysis
- Sends local notification if shouldAlert is true
- POSTs the alert to backend /api/v1/shadow/alert for aggregation

Write complete implementation.
```

---

---

# PROMPT 10 — Backend: Gemini Live Proxy + Audio Pipeline

```
Continue in rakshak/backend/.

The Flutter app cannot directly connect to Gemini Live from the device
(API key would be exposed). Create a backend proxy that:
1. Authenticates the worker (Firebase JWT)
2. Opens a Gemini Live WebSocket connection server-side
3. Proxies audio from device → Gemini, transcript from Gemini → device
4. Also handles the text-only intake path

─── backend/app/api/voice_proxy.py ───

WebSocket endpoint that acts as a Gemini Live proxy:

```python
from fastapi import WebSocket, WebSocketDisconnect
import websockets
import json
import asyncio

@router.websocket("/api/v1/ws/voice-intake")
async def voice_intake_ws(websocket: WebSocket, token: str, language: str = "kn"):
    await websocket.accept()
    
    # Verify Firebase JWT token
    # Load appropriate system prompt based on language
    # Connect to Gemini Live API
    # Set up bidirectional proxy:
    #   - device audio → Gemini Live
    #   - Gemini transcript → device (as JSON: {type: "transcript", text: "..."})
    #   - Gemini structured output → device (as JSON: {type: "incident", data: {...}})
    # Handle disconnections from both sides gracefully
    # On complete: save transcript + structured incident to Firestore
```

Also write the text-fallback endpoint:
```python
@router.post("/api/v1/intake/text-fallback")
async def text_intake_fallback(request: TextIntakeRequest, worker=Depends(get_current_worker)):
    # For when voice fails
    # Same pipeline but input is already text
    # Returns IncidentCreate
```

─── backend/app/services/tts_service.py ───

Text-to-speech for reading back the grievance in Kannada/Hindi.
Use Google Cloud TTS with WaveNet voices:
- Kannada: kn-IN-Wavenet-A (female) or kn-IN-Wavenet-B (male)  
- Hindi: hi-IN-Wavenet-C

```python
class TTSService:
    async def speak_grievance(self, text: str, language: str) -> bytes:
        # Returns MP3 bytes
        # Splits long text at sentence boundaries (grievance is ~600 words)
        # Returns streaming audio via FastAPI StreamingResponse
    
    async def speak_question(self, question_text: str, language: str) -> bytes:
        # For follow-up questions during intake
```

API endpoint:
```python
@router.post("/api/v1/tts/speak")
async def speak(request: TTSRequest):
    # {text: str, language: str, voice_gender: str}
    # Returns StreamingResponse of MP3
```

─── backend/app/services/pdf_generator.py ───

Generates a professional PDF version of the grievance for email attachment.
Uses reportlab.

```python
class GrievancePDFGenerator:
    def generate(self, grievance: GrievanceDraft, incident: Incident, worker: Worker) -> bytes:
        # Layout the formal grievance document:
        # - Header with RAKSHAK logo text (no image needed — text-based)
        # - "FORMAL GRIEVANCE" in large caps
        # - "Under Karnataka Platform Based Gig Workers Act, 2025" 
        # - To: [IDRC details]
        # - From: [Worker details]
        # - Date + Reference number
        # - Facts section
        # - Legal violations table (section | title | violation | penalty)
        # - Relief sought
        # - Closing paragraph invoking §22(4) 14-day response requirement
        # - Signature line
        # Fonts: Helvetica-Bold for headings, Helvetica for body (standard PDF fonts)
        # Black and white — formal legal document aesthetics
```

Write all files completely with working code.
```

---

---

# PROMPT 11 — Demo Data, Seed Scripts + End-to-End Test

```
Continue in rakshak/.

─── data/synthetic/generate_demo_data.py ───

Script to generate realistic demo data for Phase 1 demo.

Generate and write to data/synthetic/50_demo_incidents.jsonl:
50 realistic incidents from Bengaluru gig workers.
Distribute:
- 25 deactivations (Zomato: 12, Swiggy: 8, Uber: 3, Ola: 2)
- 12 payment deductions 
- 8 working hours violations
- 5 contract changes

For each incident, include:
- Realistic Kannada worker names (Pradeep Kumar, Ravi Shankar, Mohammed Irfan, etc.)
- Realistic Bengaluru locations (Koramangala, Indiranagar, HSR Layout, Whitefield)
- Realistic incident descriptions in both English and Kannada
- Realistic amounts (₹800 – ₹8,400)
- Realistic order IDs in platform formats (ZMT-YYYYMMDD-XXXXX, etc.)
- Dates across Jan–Mar 2025

─── backend/app/db/seed_demo_data.py ───

Loads the 50 demo incidents into Firestore with:
- 3 workers seeded (Pradeep, Ravi, Mohammed)
- 10 incidents distributed across them
- 3 complete with filed grievances (for timeline demo)
- 1 showing the "resolved" state (reinstatement happened)
- Realistic timer states (some expired, some active)

Run as: python -m app.db.seed_demo_data

─── backend/tests/test_end_to_end.py ───

Complete pytest end-to-end test that simulates the Pradeep demo flow:

```python
@pytest.mark.asyncio
async def test_pradeep_deactivation_flow(client: AsyncClient, mock_gemini, mock_firestore):
    
    # Step 1: Voice intake
    response = await client.post("/api/v1/intake/text-fallback", json={
        "text": "Naanu deactivate aagidini, Zomato nanna account block maadide, hechu notice illa",
        "language": "kn",
        "worker_id": "test-pradeep-001"
    })
    assert response.status_code == 200
    incident = response.json()
    assert incident["incident_type"] == "deactivation"
    assert incident["platform"] == "zomato"
    assert incident["notice_given_days"] == 0
    
    # Step 2: Evidence extraction (mock image)
    with open("tests/fixtures/zomato_deactivation_screenshot.jpg", "rb") as f:
        import base64
        img_b64 = base64.b64encode(f.read()).decode()
    response = await client.post("/api/v1/evidence/extract", json={
        "image_b64": img_b64,
        "platform_hint": "zomato",
        "incident_id": incident["id"]
    })
    assert response.status_code == 200
    evidence = response.json()
    assert evidence["confidence"] > 0.7
    
    # Step 3: Draft grievance
    response = await client.post(f"/api/v1/grievance/draft", json={"incident_id": incident["id"]})
    assert response.status_code == 200
    grievance = response.json()
    assert "§16" in str(grievance["act_sections_violated"])
    assert "§22" in str(grievance["act_sections_violated"])
    assert grievance["confidence_score"] > 0.75
    
    # Step 4: Confirm + File
    response = await client.post(f"/api/v1/grievance/{grievance['id']}/confirm")
    assert response.status_code == 200
    
    response = await client.post(f"/api/v1/grievance/{grievance['id']}/file")
    assert response.status_code == 200
    result = response.json()
    assert result["filed"] == True
    assert result["timer_deadline"] is not None  # 14-day clock started
    
    # Step 5: Timeline shows all events
    response = await client.get(f"/api/v1/timeline/{incident['id']}")
    assert response.status_code == 200
    timeline = response.json()
    assert len(timeline["events"]) >= 4
    assert timeline["days_remaining"] <= 14
```

Also write:
- tests/fixtures/ — create a fake Zomato deactivation screenshot (just a text file that mocks the base64)
- tests/conftest.py — complete pytest fixtures for AsyncClient, mock Gemini, mock Firestore
- A bash script: scripts/run_demo.sh that:
  1. Seeds demo data
  2. Starts the FastAPI server
  3. Opens the Flutter web app
  4. Prints: "Demo ready. Navigate to http://localhost:8080 and click 'Demo as Pradeep'"

Write everything completely.
```

---

---

# PROMPT 12 — Deploy Config + Firebase Setup + Final Wiring

```
Continue in rakshak/. Write all deployment configuration.

─── backend/Dockerfile ───
```dockerfile
FROM python:3.12-slim

WORKDIR /app

# Install system deps for reportlab PDF generation
RUN apt-get update && apt-get install -y \
    libfreetype6-dev \
    libjpeg-dev \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8080

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
```

─── backend/render.yaml (Cloud Run config) ───
```yaml
# Complete Cloud Run service definition
# Service name: rakshak-backend
# Region: asia-south1 (Mumbai — lowest latency for India)
# Memory: 512Mi
# CPU: 1
# Min instances: 0 (scales to zero)
# Max instances: 10
# Concurrency: 80
# All environment variables referenced from Secret Manager
```

─── firebase.json ───
```json
{
  "hosting": {
    "target": "rakshak-web",
    "public": "app/build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [{"source": "**", "destination": "/index.html"}],
    "headers": [{
      "source": "**/*.@(js|css)",
      "headers": [{"key": "Cache-Control", "value": "max-age=31536000"}]
    }]
  },
  "firestore": {
    "rules": "firestore.rules",
    "indexes": "firestore.indexes.json"
  }
}
```

─── firestore.rules ───
Complete security rules:
- Workers can only read/write their own documents
- Grievances: worker can read their own, write only via backend service account
- Timers: read-only for workers, write only for backend service account
- Shadow alerts: worker write own, read only for backend + union admin
- Union admins can read aggregated stats (not individual worker PII)

─── firestore.indexes.json ───
Composite indexes for:
- timers: (completed ASC, deadline ASC) — for overdue timer queries
- incidents: (worker_id ASC, reported_date DESC) — worker's case history
- grievances: (status ASC, filed_at DESC) — union dashboard queries
- shadow_alerts: (worker_id ASC, timestamp DESC)

─── scripts/deploy.sh ───
```bash
#!/bin/bash
# Complete deployment script:
# 1. Build Flutter web: flutter build web --release
# 2. Deploy to Firebase Hosting: firebase deploy --only hosting
# 3. Build Docker image: docker build -t gcr.io/$PROJECT_ID/rakshak-backend .
# 4. Push to GCR: docker push gcr.io/$PROJECT_ID/rakshak-backend
# 5. Deploy to Cloud Run: gcloud run deploy rakshak-backend ...
# 6. Run Firestore rules deploy
# 7. Print all live URLs
```

─── scripts/setup_dev.sh ───
```bash
#!/bin/bash
# Complete local dev setup:
# 1. Check Python 3.12+, Flutter 3.24+, Firebase CLI, gcloud CLI
# 2. python -m venv venv && pip install -r requirements.txt
# 3. flutter pub get
# 4. flutter pub run build_runner build
# 5. Copy .env.example to .env
# 6. Start Firebase emulators (Firestore + Auth)
# 7. python -m app.db.seed_legal_corpus (after user sets up Qdrant)
# 8. python -m app.db.seed_demo_data
# 9. Start uvicorn in reload mode
# 10. Print setup complete message with next steps
```

─── README.md ───
Write a complete README with:
- Project overview (2 paragraphs)
- Architecture diagram (ASCII art — the 4-component diagram from the spec)
- Quick start (copy .env, run setup_dev.sh, open browser)
- What each Gemini model does in this project
- Karnataka Act §22 plain English (3 lines)
- SDG alignment
- Team section placeholder
- Acknowledgements: Karnataka Act 2025, IFAT, Telangana Gig Workers Union
- License: MIT
- Demo video link: [PENDING — add after filming]

Write all files completely.
```

---

---

# PROMPT 13 — Flutter: State Management, API Client + Localisation

```
Continue in rakshak/app/lib/. Write the complete state layer and API client.

─── app/lib/services/api_client.dart ───

Complete Dio-based API client with:
- Base URL from environment config
- Firebase Auth JWT interceptor (attaches token to every request)
- Retry interceptor (3 retries with exponential backoff for network errors)
- Error interceptor (converts HTTP errors to RakshakError sealed class)
- Logging interceptor (only in debug mode)

```dart
class ApiClient {
  late final Dio _dio;
  
  ApiClient({required String baseUrl, required FirebaseAuth auth}) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 30),
    ));
    _dio.interceptors.addAll([
      AuthInterceptor(auth),
      RetryInterceptor(dio: _dio, retries: 3),
      ErrorInterceptor(),
      if (kDebugMode) LogInterceptor(),
    ]);
  }
  
  // Complete methods for every backend endpoint:
  Future<IncidentResponse> submitTextIntake(String text, String language) async { ... }
  Future<EvidenceResponse> extractEvidence(String imageB64, String platformHint) async { ... }
  Future<GrievanceResponse> draftGrievance(String incidentId) async { ... }
  Future<GrievanceResponse> confirmGrievance(String grievanceId) async { ... }
  Future<FilingResult> fileGrievance(String grievanceId) async { ... }
  Future<TimelineResponse> getTimeline(String incidentId) async { ... }
  Future<List<TimelineResponse>> getWorkerTimeline(String workerId) async { ... }
  Future<void> recordShadowAlert(ShadowAlert alert) async { ... }
}

// Sealed error class
sealed class RakshakError {
  final String message;
  const RakshakError(this.message);
}
class NetworkError extends RakshakError { ... }
class AuthError extends RakshakError { ... }
class ServerError extends RakshakError { final int statusCode; ... }
class GeminiError extends RakshakError { ... }
```

─── app/lib/providers/ — Complete Riverpod providers ───

Write ALL providers:

```dart
// app/lib/providers/worker_provider.dart
final workerProvider = StateNotifierProvider<WorkerNotifier, AsyncValue<Worker>>((ref) { ... });

// app/lib/providers/active_incident_provider.dart
final activeIncidentProvider = StateNotifierProvider<IncidentNotifier, AsyncValue<Incident?>>((ref) { ... });
// Must expose: startNewIncident(), updateWithEvidence(), confirmGrievance(), fileGrievance()

// app/lib/providers/timeline_provider.dart
final timelineProvider = StreamProvider.family<Timeline, String>((ref, incidentId) {
  // Streams from Firestore in real-time — CaseTimer updates live
});

// app/lib/providers/shadow_watch_provider.dart
final shadowWatchProvider = StateNotifierProvider<ShadowWatchNotifier, ShadowAnalysis?>((ref) { ... });

// app/lib/providers/language_provider.dart
final languageProvider = StateNotifierProvider<LanguageNotifier, Language>((ref) {
  // Persists to SharedPreferences
  // Updates app locale when changed
});

// app/lib/providers/rights_reminder_provider.dart
final rightsReminderProvider = Provider<ActSection>((ref) {
  // Returns today's "did you know" tip
  // Cycles through all 8 major sections, one per day
});
```

─── app/lib/l10n/app_en.arb ───

Write complete English localisations for EVERY string in the app.
Must include all screen titles, button labels, error messages, hint texts,
legal explanations, status messages, notification texts.
Minimum 80 string keys.

─── app/lib/l10n/app_kn.arb ───

Write complete Kannada localisations for ALL 80+ strings.
Use simple, conversational Kannada (not formal legal Kannada).
The kind of Kannada a Bengaluru delivery rider would speak.

─── app/lib/l10n/app_hi.arb ───

Write complete Hindi localisations for ALL 80+ strings.
Hindustani register, not formal Hindi.

Write all files completely. The ARB files must be valid JSON.
Every key in app_en.arb must appear in app_kn.arb and app_hi.arb.
```

---

---

# PROMPT 14 — Final Polish: Animations, Notifications + Demo Mode

```
Continue in rakshak/app/lib/. Final layer — this is what makes the demo sing.

─── DEMO MODE ───

Add a "Demo as Pradeep" button on the home screen (only visible in debug builds).
When tapped:
1. Loads Pradeep's pre-seeded incident from Firestore
2. Walks through the intake screen with PRE-RECORDED voice (plays audio file, shows fake waveform)
3. Shows the evidence screen with a pre-loaded Zomato screenshot image
4. Runs the REAL Gemini extraction and grievance drafting pipeline (not mocked)
5. Shows the real grievance review screen
6. "Files" to a controlled demo inbox
7. Shows the 14-day timer
8. After 5 seconds: triggers the "reinstatement" push notification (local notification)

This means the CORE AI (steps 4) is real, everything else is staged for reliability.
Add to app/lib/screens/home_screen.dart:

```dart
if (kDebugMode)
  TextButton(
    onPressed: () => ref.read(demoProvider.notifier).runPradeepDemo(),
    child: Text("▶ DEMO AS PRADEEP", style: TextStyle(color: Colors.amber, fontSize: 10)),
  ),
```

Create app/lib/providers/demo_provider.dart:
Complete DemoNotifier that orchestrates the entire demo flow programmatically.

─── NOTIFICATIONS ───

app/lib/services/notification_service.dart:
Complete local + FCM notification service.

Local notifications (using flutter_local_notifications):
- "Day 12 reminder": "Platform must respond in 2 days. We will escalate automatically."
- "Timer expired": "Zomato hasn't responded. Escalating to Karnataka Welfare Board now."
- "Shadow watch alert": "Your acceptance rate is dropping. Tap to see what to do."
- "Case resolved": "🎉 Your account has been reinstated. ₹2,400 has been released."

Notification design:
- All notifications have the RAKSHAK brand — amber icon
- Action buttons: [VIEW CASE] on most notifications
- Large text format showing the case reference number

─── MICRO-ANIMATIONS ───

Add to each screen using flutter_animate:

1. Home screen → active case card: subtle amber pulse on the case timer (every 3 seconds)
2. Voice intake screen → waveform bars: each bar animates independently with 
   random frequency between 0.3–0.8s, amplitude 0.3–1.0
3. Grievance review → citation pills: slide in from left with stagger (50ms between each)
4. Grievance filed → the stamp animation: scale from 0→1.2→1.0 with bounce
5. Timeline → events: slide in from left as user scrolls, stagger 80ms between events
6. Shadow watch card on home: the green dot pulses with scale 1.0→1.3→1.0 every 2s

All animations use flutter_animate. No Lottie for the waveform or dot — custom.

─── LOADING STATES ───

Create app/lib/widgets/rakshak_loading.dart:
Custom loading widget. NOT a spinner.
Three amber rectangles that appear and disappear like a "typing" indicator.
Each rectangle 20×6px with 8px gap. They sequence: 1 appears, 2 appears, 3 appears, 
1 disappears... etc. Continuous loop.
Used everywhere instead of CircularProgressIndicator.

─── ERROR STATES ───

Create app/lib/widgets/error_card.dart:
Error display widget. Design: dark card, RED left border (4px), "!" in amber circle.
Title in Bebas Neue. Message in DM Sans. Retry button at bottom.

All error messages must be in the worker's language (loaded from l10n arb files).
Common errors:
- No internet: "Internet nahi hai. Retry karo." (Hindi) / "Internet illa. Prayas maadi." (Kannada)
- Gemini error: "System busy. Thoda ruk ke try karo." 
- Filing failed: "File nahi hua. Reference number save kar diya hai — manually try kar sakte ho."

─── app/lib/main.dart ───

Write the complete main.dart:
- Firebase initialisation
- Riverpod ProviderScope
- MaterialApp.router with go_router
- Locale setup (reads from languageProvider)
- Notification service initialisation
- Shadow watch service initialisation (async, doesn't block startup)
- Error boundary widget at top level
- Orientation: portrait only (lock)

Write all files completely. At the end, print the full list of files that now exist
in the rakshak/ directory tree.
```

---

---

# FINAL STEP — What You Need To Provide

After running all 14 prompts, the only things you need to supply:

## API Keys & Services (15–30 minutes to set up)

### 1. Google AI Studio API Key
- Go to: https://aistudio.google.com/app/apikey
- Create key → copy into `.env` as `GOOGLE_API_KEY`
- Free tier covers all Phase 1 usage

### 2. Firebase Project
- Go to: https://console.firebase.google.com
- Create project: `rakshak-demo`
- Enable: Firestore, Auth (Anonymous), Cloud Messaging, Hosting
- Download service account JSON → set path in `.env` as `FIREBASE_SERVICE_ACCOUNT_JSON`
- Copy Project ID → `FIREBASE_PROJECT_ID`

### 3. Vertex AI (for text-embedding-005)
- Same Google Cloud project as Firebase
- Enable Vertex AI API: https://console.cloud.google.com/apis/library/aiplatform.googleapis.com
- Set `VERTEX_AI_PROJECT` = your GCP project ID
- `VERTEX_AI_LOCATION` = asia-south1 (already set in .env.example)

### 4. Qdrant Vector DB
- Go to: https://cloud.qdrant.io
- Create free cluster (1GB — enough for the legal corpus)
- Copy URL + API key → `QDRANT_URL` and `QDRANT_API_KEY`

### 5. SendGrid (email filing)
- Go to: https://sendgrid.com (free 100 emails/day)
- Create API key → `SENDGRID_API_KEY`
- Verify sender: `grievances@rakshak.in` (or any email you own)
- Set `SENDGRID_FROM_EMAIL`

### 6. Twilio WhatsApp (Phase 1.5 — optional for demo)
- Go to: https://console.twilio.com
- Sandbox WhatsApp number (free for testing)
- `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_WHATSAPP_NUMBER`

---

## Manual Steps (human work, cannot be prompted)

### Legal Corpus PDFs — Download these yourself:
| File | URL |
|---|---|
| Karnataka Act No. 72 of 2025 | https://kla.kar.nic.in (Karnataka Legislature) |
| Karnataka Rules Nov 2025 | https://comply360.in or Google "Karnataka platform gig workers rules 2025 pdf" |
| Code on Social Security 2020 | https://labour.gov.in/sites/default/files/SS-Code2020.pdf |
| Rajasthan Act 2023 | https://labour.rajasthan.gov.in |

Place them in `legal_corpus/` then run:
```bash
python -m app.db.seed_legal_corpus
```

### Kannada Plain Language Files
The prompts generate placeholder Kannada text. Before launch:
- Hire a Kannada translator on Fiverr for the `act_in_kannada.md` file (~₹2,000)
- Or use a Kannada-speaking friend to review what Gemini generated
- The TTS (Gemini/Google Cloud TTS) handles spoken Kannada fine — it's the written UI strings that need review

### Demo Video — Film this yourself:
You need:
- 1 real friend on a Zomato/Swiggy delivery bike (or with a delivery bag)
- A phone running the app (yours)
- Bengaluru street background, golden hour preferred
- The friend speaks Kannada into the phone: "Naanu deactivate aagidini"
- The rest is the real app running

### One Kannada Speaker for Testing
Before the demo video: do a live test with a real Kannada speaker.
The voice intake MUST work reliably before filming.
Common failure: mic permission not granted. Check this on the actual device first.

---

## Cost for Phase 1 Demo

| Service | Cost |
|---|---|
| Google AI Studio (Gemini) | Free (within quota) |
| Firebase (Firestore + Hosting + FCM) | Free |
| Qdrant Cloud | Free (1GB cluster) |
| SendGrid | Free (100 emails/day) |
| Cloud Run | Free ($300 credit on new GCP account) |
| Twilio WhatsApp | Free (sandbox) |
| Kannada translation | ~₹2,000 |
| **TOTAL** | **~₹2,000** |

---

## Running Order After All Prompts Complete

```bash
# Terminal 1: Backend
cd rakshak/backend
source venv/bin/activate
python -m app.db.seed_legal_corpus   # one time only
python -m app.db.seed_demo_data      # one time only
uvicorn app.main:app --reload --port 8000

# Terminal 2: Flutter
cd rakshak/app
flutter run -d chrome   # for web demo
# OR
flutter run             # for connected Android device
```

Then open the app, tap "▶ DEMO AS PRADEEP" and you're ready to record.

---

*RAKSHAK. Algorithms shouldn't have the last word.*
