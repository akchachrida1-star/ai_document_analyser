# AI Document Analyzer — Backend

FastAPI backend: authentication, document processing, OCR, summaries, translation and chat.
Uses PostgreSQL and Ollama (llama3.1).

## Run

All commands run from the **project root** (where `docker-compose.yml` is):

```bash
docker compose up --build
```

`.env` is created automatically from `.env.example`. Migrations and user seeding run at startup.
The first run is slow because the model is downloaded.

API documentation: http://localhost:8000/docs

## Demo accounts (local use only)

| Role  | Username | Password |
|-------|----------|----------|
| Admin | admin    | admin123 |
| User  | mona     | mona1234 |

## Configuration (`.env`)

| Variable | Default |
|---|---|
| POSTGRES_USER / POSTGRES_PASSWORD | postgres / postgres |
| POSTGRES_DB | ai_document_analyzer |
| SECRET_KEY | change it |
| ALGORITHM | HS256 |
| ACCESS_TOKEN_EXPIRE_MINUTES | 30 |
| UPLOAD_DIR | uploads |
| MAX_FILE_SIZE | 20971520 (20 MB) |
| OLLAMA_MODEL | llama3.1 |
| OLLAMA_TIMEOUT | 600 |

Inside Docker, `OLLAMA_BASE_URL` is always `http://ollama:11434`.

## Commands

```bash
docker compose logs -f backend
docker compose exec backend alembic upgrade head
docker compose exec backend python -m app.scripts.seed_db
docker compose down        # keeps data
docker compose down -v     # DELETES database and models
```
