# HAQ: National Legal Empowerment for Indian Gig Workers

HAQ is a nationally scalable legal infrastructure designed to protect India's 1.2 crore gig workers from algorithmic injustice. By leveraging a multi-service Google AI architecture, HAQ automates grievance filing, cites state-specific labor laws (Karnataka, Rajasthan, Bihar), and provides accessible legal aid in regional languages.

## Technical Architecture (Google AI Stack)

The platform integrates 8 distinct Google services to provide a production-ready legal utility:

1.  **Gemini 1.5 Flash (Multimodal)**: Used for high-speed OCR and semantic analysis of platform document screenshots and contract fine-print.
2.  **Gemini 1.5 Live API**: Powers the voice-first intake system, allowing workers to describe complex labor incidents in their native dialect.
3.  **Vertex AI Search**: Managed RAG (Retrieval-Augmented Generation) over the national legal corpus to ensure 100% accurate citations without hallucinations.
4.  **Cloud Speech-to-Text (Chirp v2)**: Optimized for Indian-accented, code-switched speech (e.g., Kannada-English) in noisy traffic environments.
5.  **Cloud Text-to-Speech (WaveNet)**: Reads grievance summaries back to workers in natural-sounding Kannada, Hindi, Tamil, and Telugu (kn-IN-Wavenet-A).
6.  **Gemini Nano (On-Device)**: Targeted for Phase 2 behavioral analytics to detect unfair algorithmic deactivation patterns locally.
7.  **Document AI**: Used for structured field extraction (Order IDs, Timestamps, Earnings) from platform invoices and earnings reports.
8.  **Firebase Realtime DB + Cloud Messaging**: Manages the 14-day statutory response clock and triggers automated escalation notifications.

## Project Scope

HAQ expands the focus from state-specific pilots to a national framework:
- **Scalability**: Config-driven architecture using platform_registry.json and state_law_matrix.json.
- **Language Support**: Comprehensive support for Kannada, Hindi, Tamil, Telugu, Bengali, and Marathi.
- **Liability Guardrails**: Integrated AI Legal Guardrail system with volunteer legal cell oversight.

## Getting Started

### Backend (FastAPI)
The backend requires a Google Cloud Project with the Discovery Engine (Vertex AI Search), Speech-to-Text, and Text-to-Speech APIs enabled.

```bash
cd backend
pip install -r requirements.txt
python -m app.db.seed_legal_corpus
uvicorn app.main:app --reload
```

### Mobile Application (Flutter)
Ensure the Flutter environment is set up and the .env file is configured with your GEMINI_API_KEY.

```bash
cd app
flutter pub get
flutter run
```

## Strategic Roadmap

### Phase 1: Pilot
Deployment in Karnataka focused on deactivation and payment grievances for delivery riders.

### Phase 2: National Expansion
Expansion to Rajasthan, Bihar, and Telangana covering cab drivers, domestic workers, and beauty workers.

### Phase 3: Institutional Integration
Direct API integration with State Welfare Boards and national gig worker unions for collective grievance tracking.

## Legal Disclaimer
HAQ provides AI-assisted legal drafting. It does not replace formal legal advice. All filings are reviewed by the HAQ Legal Cell in collaboration with partner trade unions.

## License
MIT License - Developed for the Google Solution Challenge 2025.
