# ALICE — The Vet Station (dogs & cats)
# Cloned from the proven DAVE service Dockerfile. All the hard-won lessons are
# already baked in (CPU-only torch via requirements, model pre-download,
# persistent volume for the knowledge base).
#
# Alice's brain (her pet-knowledge ChromaDB) is DATA, not code — it lives on a
# PERSISTENT VOLUME at /data/alice_pet_db so it survives redeploys and reboots.
#
# Coolify setup:
#   - Persistent Storage: mount a volume at  /data
#   - Env vars: ANTHROPIC_API_KEY, CREDENTIALS_FILE, CHROMA_DB_PATH, (opt) CLAUDE_MODEL, RAG_SERVICE_URL
#   - Credentials: mount service-account JSON at /data/credentials.json
#   - Port Exposes: 5006   (Dave is 5005; Alice gets the next slot)

FROM python:3.11-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Pre-download the embedding model at build time (fast first request, no runtime net need)
RUN python -c "from sentence_transformers import SentenceTransformer; SentenceTransformer('all-MiniLM-L6-v2')"

COPY alice_vet_api.py .
COPY alice_vet_ingest.py .
COPY pet_sources.txt .

# Alice reads her knowledge base from the persistent volume.
ENV CHROMA_DB_PATH=/data/alice_pet_db
ENV CREDENTIALS_FILE=/data/credentials.json
ENV PORT=5006

EXPOSE 5006

CMD ["python", "alice_vet_api.py"]
