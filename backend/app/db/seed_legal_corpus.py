"""
seed_legal_corpus.py
--------------------
Seeds the Karnataka Act 2025 plain-language text into Qdrant
using real Gemini text-embedding-004 embeddings.

Usage:
    cd backend
    python -m app.db.seed_legal_corpus

Expected output:
    Seeded X chunks from legal_corpus/plain_language/act_in_english.md
    Done. Total chunks: X
"""
import asyncio
import os
import sys
import re
import google.generativeai as genai
from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams, PointStruct

# ── Config ──────────────────────────────────────────────────────────────────
QDRANT_URL = os.getenv("QDRANT_URL", "")
QDRANT_API_KEY = os.getenv("QDRANT_API_KEY", "")
GOOGLE_API_KEY = os.getenv("GOOGLE_API_KEY", "")
COLLECTION_NAME = "karnataka_act"
EMBEDDING_MODEL = "models/text-embedding-004"
VECTOR_SIZE = 768

SOURCE_FILES = [
    "legal_corpus/plain_language/act_in_english.md",
]

# Map section headings to section numbers for rich payloads
SECTION_PATTERN = re.compile(r"##\s*(Section\s+\d+[A-Za-z]?|§\d+[A-Za-z]?)", re.IGNORECASE)


def chunk_markdown(text: str, source: str) -> list[dict]:
    """Split markdown by ### headers into labelled chunks."""
    chunks = []
    parts = re.split(r"(?=###\s)", text)
    for part in parts:
        part = part.strip()
        if not part or len(part) < 40:
            continue

        # Try to extract a section number from the chunk
        section_match = re.search(r"[§Ss]ection?\s*(\d+[A-Za-z]?)", part)
        section_number = f"§{section_match.group(1)}" if section_match else None

        # Get heading as title
        heading_match = re.match(r"###\s*(.+)", part)
        title = heading_match.group(1).strip() if heading_match else "General"

        chunks.append({
            "text": part,
            "source": source,
            "section_number": section_number,
            "title": title,
        })
    return chunks


def embed_batch(texts: list[str]) -> list[list[float]]:
    """Embed a list of strings using Gemini text-embedding-004."""
    result = genai.embed_content(
        model=EMBEDDING_MODEL,
        content=texts,
        task_type="retrieval_document",
    )
    return result["embedding"]


def seed():
    if not GOOGLE_API_KEY:
        print("ERROR: GOOGLE_API_KEY not set. Run: export GOOGLE_API_KEY=...")
        sys.exit(1)
    if not QDRANT_URL:
        print("ERROR: QDRANT_URL not set.")
        sys.exit(1)

    genai.configure(api_key=GOOGLE_API_KEY)
    qdrant = QdrantClient(url=QDRANT_URL, api_key=QDRANT_API_KEY)

    # (Re)create collection
    try:
        qdrant.delete_collection(COLLECTION_NAME)
        print(f"Deleted existing collection: {COLLECTION_NAME}")
    except Exception:
        pass

    qdrant.create_collection(
        collection_name=COLLECTION_NAME,
        vectors_config=VectorParams(size=VECTOR_SIZE, distance=Distance.COSINE),
    )
    print(f"Created collection: {COLLECTION_NAME}")

    total = 0
    point_id = 0

    for source_path in SOURCE_FILES:
        if not os.path.exists(source_path):
            print(f"WARNING: {source_path} not found — skipping.")
            continue

        with open(source_path, "r", encoding="utf-8") as f:
            content = f.read()

        chunks = chunk_markdown(content, source_path)
        print(f"Processing {source_path}: {len(chunks)} chunks")

        # Embed in batches of 10 to stay within API limits
        BATCH = 10
        for i in range(0, len(chunks), BATCH):
            batch = chunks[i:i + BATCH]
            texts = [c["text"] for c in batch]

            try:
                vectors = embed_batch(texts)
            except Exception as e:
                print(f"  Embedding failed for batch {i}: {e}")
                continue

            points = [
                PointStruct(
                    id=point_id + j,
                    vector=vectors[j],
                    payload={
                        "text": batch[j]["text"],
                        "source": batch[j]["source"],
                        "section_number": batch[j]["section_number"],
                        "title": batch[j]["title"],
                    },
                )
                for j in range(len(batch))
            ]
            qdrant.upsert(collection_name=COLLECTION_NAME, points=points)
            point_id += len(batch)
            total += len(batch)
            print(f"  Upserted {total} chunks so far...")

        print(f"Seeded {len(chunks)} chunks from {source_path}")

    print(f"\nDone. Total chunks seeded: {total}")
    print("Run `python -m app.db.seed_legal_corpus` again to refresh.")

    # Quick verification
    count = qdrant.count(collection_name=COLLECTION_NAME).count
    print(f"Qdrant reports {count} vectors in '{COLLECTION_NAME}'.")
    if count == 0:
        print("WARNING: 0 vectors seeded. Check your source file paths.")
    else:
        print("✓ RAG corpus ready.")


if __name__ == "__main__":
    # Load .env if present
    env_path = os.path.join(os.path.dirname(__file__), "../../../../.env")
    if os.path.exists(env_path):
        from dotenv import load_dotenv
        load_dotenv(env_path)
        # Reload env vars after dotenv
        globals()["QDRANT_URL"] = os.getenv("QDRANT_URL", "")
        globals()["QDRANT_API_KEY"] = os.getenv("QDRANT_API_KEY", "")
        globals()["GOOGLE_API_KEY"] = os.getenv("GOOGLE_API_KEY", "")

    seed()
