# AI Document Analyzer

Upload documents, extract their text, summarize and translate them, and chat with them using a local AI model.

## Features

- User authentication and admin dashboard
- Upload of PDF, DOCX, TXT, PNG, JPG/JPEG
- Text extraction (including OCR in English, French and Arabic)
- AI summaries, translation and document chat
- User-specific document storage

## Architecture

```text
Browser
   |
   v
Flutter Web (Nginx)  :3000
   |  REST API
   v
FastAPI              :8000
   |            |
   v            v
PostgreSQL    Ollama (llama3.1)
```

## Technologies

- **Frontend:** Flutter, Dart, Riverpod, GoRouter, Dio
- **Backend:** Python, FastAPI, SQLAlchemy, Alembic, Pydantic, Uvicorn
- **Database:** PostgreSQL 16
- **AI:** Ollama, llama3.1
- **Infrastructure:** Docker, Docker Compose, Nginx

## Project structure

```text
ai_document_analyser/
├── ai_document_analyzer/   # Flutter app (Dockerfile, nginx.conf)
├── backend/                # FastAPI app (dockerfile)
├── docs/
├── .env.example
├── docker-compose.yml
└── README.md
```

## Requirements

- Git
- Docker Desktop (running)
- Several GB of free disk space and ideally 8 GB of RAM or more for the AI model

You do **not** need to install Flutter, Python, PostgreSQL or Ollama.

## Quick start

```bash
git clone <repository-url>
cd ai_document_analyser
docker compose up --build
```

This automatically:

1. Creates `.env` from `.env.example` if it does not exist
2. Starts PostgreSQL and Ollama
3. Downloads the AI model
4. Applies database migrations and seeds the users
5. Starts the API, then builds and serves the web app

The **first run is slow** (model download and Flutter build).

| Service  | URL                        |
|----------|----------------------------|
| Web app  | http://localhost:3000      |
| API docs | http://localhost:8000/docs |

## Demo accounts

| Role  | Username | Password |
|-------|----------|----------|
| Admin | admin    | admin123 |
| User  | mona     | mona1234 |

These are for local demonstration only.

## Configuration

Edit `.env`, then run `docker compose up -d --build`. Before any real deployment, change `SECRET_KEY`, all passwords and the demo accounts. Never commit `.env`.

Ports are bound to `127.0.0.1`, so the app is only reachable from this computer.

Changing `POSTGRES_PASSWORD` after the first run does not update the existing database.

## Useful commands

```bash
docker compose up -d --build     # run in the background
docker compose ps                # service status
docker compose logs -f backend   # backend logs
docker compose logs ollama-init  # model download result
docker compose exec ollama ollama list
docker compose down              # stop, keep data
docker compose down -v           # stop and DELETE database and models
```

## Data storage

- Uploaded documents: `backend/uploads/`
- Database: `postgres_data` volume
- AI models: `ollama_data` volume

## Troubleshooting

- **Port already in use:** stop any local PostgreSQL (5432) or Ollama (11434).
- **Password authentication failed:** an old database volume has another password. `docker compose down -v` fixes it but deletes the data.
- **Web app cannot reach the API:** check that CORS in the backend allows `http://localhost:3000`.

## Development without Docker (frontend)

```bash
cd ai_document_analyzer
flutter pub get
flutter run
```

## Author

PFE Project — AI Document Analyzer
