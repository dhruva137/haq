"""
Cloud Speech-to-Text using Chirp v2 (chirp_2) model.
Optimized for:
- Indian-accented speech (Kannada, Hindi, Tamil, Telugu)
- Noisy environments (roadside, traffic, vehicle)
- Code-switching (Kannada-English mid-sentence)
"""
from google.cloud import speech
from app.config import settings
import base64
from pydantic import BaseModel


# Chirp v2 language code map
CHIRP_LANGUAGE_MAP = {
    "kn": "kn-IN",
    "hi": "hi-IN",
    "ta": "ta-IN",
    "te": "te-IN",
    "bn": "bn-IN",
    "en": "en-IN",
}


class STTRequest(BaseModel):
    audio_b64: str       # base64-encoded WAV/WEBM audio
    language: str = "kn"
    sample_rate_hz: int = 16000
    encoding: str = "WEBM_OPUS"  # Browser MediaRecorder default


class STTResponse(BaseModel):
    transcript: str
    confidence: float
    language_detected: str
    words: list[dict]   # Word-level timestamps


class ChirpSTTService:
    """
    Wraps Cloud Speech-to-Text v2 with Chirp v2 model for Indian language
    code-switched voice transcription. Feeds transcript into Gemini for
    legal reasoning — best-of-both-worlds architecture.
    """
    def __init__(self):
        self.client = speech.SpeechClient()

    async def transcribe(self, req: STTRequest) -> STTResponse:
        audio_bytes = base64.b64decode(req.audio_b64)
        language_code = CHIRP_LANGUAGE_MAP.get(req.language, "kn-IN")

        # Map encoding string to enum
        encoding_map = {
            "WEBM_OPUS": speech.RecognitionConfig.AudioEncoding.WEBM_OPUS,
            "LINEAR16": speech.RecognitionConfig.AudioEncoding.LINEAR16,
            "FLAC": speech.RecognitionConfig.AudioEncoding.FLAC,
            "OGG_OPUS": speech.RecognitionConfig.AudioEncoding.OGG_OPUS,
        }
        encoding = encoding_map.get(req.encoding, speech.RecognitionConfig.AudioEncoding.WEBM_OPUS)

        config = speech.RecognitionConfig(
            # Chirp v2 — best for Indian-accented, noisy, code-switched speech
            model="chirp_2",
            language_code=language_code,
            # Alternative language codes for code-switching (e.g. Kanglish)
            alternative_language_codes=["en-IN"],
            audio_channel_count=1,
            encoding=encoding,
            sample_rate_hertz=req.sample_rate_hz,
            enable_word_time_offsets=True,
            enable_automatic_punctuation=True,
        )

        audio = speech.RecognitionAudio(content=audio_bytes)
        response = self.client.recognize(config=config, audio=audio)

        if not response.results:
            return STTResponse(
                transcript="",
                confidence=0.0,
                language_detected=language_code,
                words=[],
            )

        best = response.results[0].alternatives[0]
        words = [
            {
                "word": w.word,
                "start_time": w.start_time.total_seconds(),
                "end_time": w.end_time.total_seconds(),
                "confidence": getattr(w, "confidence", 1.0),
            }
            for w in best.words
        ]

        return STTResponse(
            transcript=best.transcript,
            confidence=best.confidence,
            language_detected=language_code,
            words=words,
        )
