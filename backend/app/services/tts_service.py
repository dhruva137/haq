"""
Cloud Text-to-Speech service using Google Cloud TTS WaveNet voices.
Reads grievances and AI analysis back to the worker in their native language.
Supports: Kannada, Hindi, Tamil, Telugu, Bengali, Marathi.
"""
import base64
from google.cloud import texttospeech
from app.config import settings
from pydantic import BaseModel


# WaveNet voice map for supported Indian languages
VOICE_MAP = {
    "kn": texttospeech.VoiceSelectionParams(
        language_code="kn-IN",
        name="kn-IN-Wavenet-A",
        ssml_gender=texttospeech.SsmlVoiceGender.FEMALE,
    ),
    "hi": texttospeech.VoiceSelectionParams(
        language_code="hi-IN",
        name="hi-IN-Wavenet-D",
        ssml_gender=texttospeech.SsmlVoiceGender.MALE,
    ),
    "ta": texttospeech.VoiceSelectionParams(
        language_code="ta-IN",
        name="ta-IN-Wavenet-C",
        ssml_gender=texttospeech.SsmlVoiceGender.FEMALE,
    ),
    "te": texttospeech.VoiceSelectionParams(
        language_code="te-IN",
        name="te-IN-Wavenet-A",
        ssml_gender=texttospeech.SsmlVoiceGender.FEMALE,
    ),
    "bn": texttospeech.VoiceSelectionParams(
        language_code="bn-IN",
        name="bn-IN-Wavenet-A",
        ssml_gender=texttospeech.SsmlVoiceGender.FEMALE,
    ),
    "en": texttospeech.VoiceSelectionParams(
        language_code="en-IN",
        name="en-IN-Wavenet-D",
        ssml_gender=texttospeech.SsmlVoiceGender.MALE,
    ),
}

# Template sentences for key demo moments (translated)
READBACK_TEMPLATES = {
    "kn": {
        "violation_found": "ನಿಮ್ಮ ಹಕ್ಕುಗಳನ್ನು ಉಲ್ಲಂಘಿಸಲಾಗಿದೆ. {section} ಅನ್ವಯ, ಪ್ಲಾಟ್‌ಫಾರ್ಮ್ 14 ದಿನಗಳ ಒಳಗೆ ಉತ್ತರ ನೀಡಬೇಕು.",
        "filing_confirmed": "ನಿಮ್ಮ ದೂರು ಸಲ್ಲಿಸಲಾಗಿದೆ. 14 ದಿನಗಳ ಗಡಿಯಾರ ಈಗ ಪ್ರಾರಂಭವಾಗಿದೆ.",
        "victory": "ಅಭಿನಂದನೆಗಳು! ನಿಮ್ಮ ಖಾತೆಯನ್ನು ಮರುಸ್ಥಾಪಿಸಲಾಗಿದೆ. HAQ ನಿಮ್ಮ ಪರವಾಗಿದೆ.",
    },
    "hi": {
        "violation_found": "आपके अधिकारों का उल्लंघन हुआ है। {section} के तहत, प्लेटफ़ॉर्म को 14 दिनों में जवाब देना होगा।",
        "filing_confirmed": "आपकी शिकायत दर्ज हो गई है। 14 दिन की घड़ी अभी शुरू हुई है।",
        "victory": "बधाई हो! आपका खाता बहाल कर दिया गया है। HAQ आपके साथ है।",
    },
    "en": {
        "violation_found": "Your rights have been violated. Under {section}, the platform must respond within 14 days.",
        "filing_confirmed": "Your grievance has been filed. The 14-day clock has started.",
        "victory": "Congratulations! Your account has been reinstated. HAQ is on your side.",
    },
}


class TTSRequest(BaseModel):
    text: str
    language: str = "kn"
    event_type: str | None = None  # "violation_found", "filing_confirmed", "victory"
    section: str | None = None     # e.g. "§16"


class TTSResponse(BaseModel):
    audio_b64: str  # base64-encoded MP3
    language: str
    voice_name: str


class CloudTTSService:
    def __init__(self):
        self.client = texttospeech.TextToSpeechClient()
        self.audio_config = texttospeech.AudioConfig(
            audio_encoding=texttospeech.AudioEncoding.MP3,
            speaking_rate=0.9,   # Slightly slower for legal clarity
            pitch=0.0,
            effects_profile_id=["handset-class-device"],
        )

    async def synthesize(self, req: TTSRequest) -> TTSResponse:
        lang = req.language if req.language in VOICE_MAP else "en"
        voice = VOICE_MAP[lang]

        # Use event templates if provided, else speak raw text
        text = req.text
        if req.event_type and req.event_type in READBACK_TEMPLATES.get(lang, {}):
            template = READBACK_TEMPLATES[lang][req.event_type]
            text = template.format(section=req.section or "§16")

        synthesis_input = texttospeech.SynthesisInput(text=text)

        response = self.client.synthesize_speech(
            input=synthesis_input,
            voice=voice,
            audio_config=self.audio_config,
        )

        audio_b64 = base64.b64encode(response.audio_content).decode("utf-8")
        return TTSResponse(audio_b64=audio_b64, language=lang, voice_name=voice.name)
