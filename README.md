# AI Document Analyzer

An AI-powered document analysis application that allows users to upload documents, extract their content, generate AI-powered summaries, translate documents, and interact with them through an AI chat.

## Features

- User authentication
- Document upload
- Text extraction from:
  - PDF
  - DOCX
  - TXT
  - PNG
  - JPG / JPEG
- AI-powered document analysis and summarization
- Document translation
- AI chat for asking questions about documents
- User-specific document storage
- Admin dashboard
- PostgreSQL database
- Dockerized backend, PostgreSQL, and Ollama
- Document processing and error handling

## Architecture

The application is composed of three main parts:

```text
┌─────────────────────┐
│   Flutter Frontend   │
│                       │
│  Mobile / Desktop     │
└──────────┬────────────┘
           │ HTTP / REST API
           ▼
┌───────────────────────┐
│    FastAPI Backend     │
│                        │
│  Authentication        │
│  Document Processing   │
│  AI Operations         │
│  Chat                  │
└──────┬────────┬────────┘
       │        │
       ▼        ▼
┌──────────┐  ┌──────────────┐
│PostgreSQL│  │    Ollama    │
│ Database │  │   llama3.1   │
└──────────┘  └──────────────┘
```

## Technologies

### Frontend
- Flutter
- Dart
- Riverpod
- GoRouter
- Dio

### Backend
- Python
- FastAPI
- SQLAlchemy
- Alembic
- Pydantic
- Uvicorn

### Database
- PostgreSQL

### AI
- Ollama
- llama3.1

### Infrastructure
- Docker
- Docker Compose

## Project Structure

```text
ai-document-analyzer/
│
├── backend/
│   ├── app/
│   ├── uploads/
│   ├── alembic/
│   ├── docker-compose.yml
│   ├── dockerfile
│   ├── requirements.txt
│   └── .env.example
│
├── frontend/
│   └── ...
│
├── .gitignore
└── README.md
```

## Requirements

Before running the project, install:

- Git
- Docker Desktop
- Flutter SDK

Docker will automatically provide:

- PostgreSQL
- Ollama
- llama3.1

You do not need to install PostgreSQL or Ollama manually.

## Backend Setup

### 1. Clone the repository

```bash
git clone <repository-url>
cd ai-document-analyzer
```

### 2. Configure environment variables

Go to the backend directory:

```bash
cd backend
```

Copy the example environment file:

```bash
cp .env.example .env
```

On Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

Open `.env` and change the values marked as necessary.

Example:

```env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_password
POSTGRES_DB=ai_document_analyzer

SECRET_KEY=change_this_to_a_random_secret_key
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

UPLOAD_DIR=uploads
MAX_FILE_SIZE=20971520

OLLAMA_MODEL=llama3.1
OLLAMA_TIMEOUT=120
```

The `.env` file contains local configuration and secrets and should not be committed to Git.

### 3. Start the backend services

From the backend directory:

```bash
# Build and start
docker compose up -d --build

docker-compose exec backend python -m app.scripts.seed_db
```
you get Admin:
username : admin
password : admin123

new normal user:
username : mona
password : mona1234


Docker Compose will start:

- PostgreSQL
- Ollama
- Ollama model initialization
- FastAPI backend

The first startup may take several minutes because the llama3.1 model needs to be downloaded.

The model is stored in a Docker volume and does not need to be downloaded again on every restart.

### 4. Check the services

```bash
docker compose ps
```

You should see the services running.

To view backend logs:

```bash
docker compose logs backend
```

To view Ollama initialization:

```bash
docker compose logs ollama-init
```

### 5. Open the API documentation

Once the backend is running, open:

```
http://localhost:8000/docs
```

This opens the FastAPI Swagger documentation.

## Frontend Setup

Open another terminal and go to the Flutter project:

```bash
cd frontend
```

Install dependencies:

```bash
flutter pub get
```

Then run the application:

```bash
flutter run
```

Make sure the frontend is configured to communicate with the backend running at:

```
http://localhost:8000
```

## Database Migrations

Database migrations are managed using Alembic.

To apply migrations inside the backend container:

```bash
docker compose exec backend alembic upgrade head
```

If migrations are already applied, no additional action is required.

## Stopping the Project

To stop the services:

```bash
docker compose down
```

This stops and removes the containers while preserving the PostgreSQL and Ollama data stored in Docker volumes.

To remove the containers and their stored data:

```bash
docker compose down -v
```

**Warning:** `docker compose down -v` deletes the PostgreSQL database and downloaded Ollama model.

## Data Storage

Uploaded documents are stored locally in:

```
backend/uploads/
```

PostgreSQL data is stored in the Docker volume:

```
postgres_data
```

Ollama models are stored in:

```
ollama_data
```

These files are not committed to the Git repository.

## API

The backend exposes a REST API.

Main API areas include:

- Authentication
- Documents
- Analysis
- Translation
- Chat
- Administration

Interactive API documentation is available at:

```
http://localhost:8000/docs
```

## Security

Sensitive configuration is stored in environment variables.

The following should never be committed to the repository:

- `.env`
- Database passwords
- Secret keys
- API keys
- Authentication tokens
- Uploaded user documents

A `.env.example` file is provided as a template.

## Troubleshooting

### Check all services

```bash
docker compose ps
```

### View backend logs

```bash
docker compose logs backend
```

### View Ollama logs

```bash
docker compose logs ollama
```

### Check installed AI models

```bash
docker exec -it ollama ollama list
```

### Restart the project

```bash
docker compose down
docker compose up -d
```

## Development

The project follows a separation between:

```
Presentation
     ↓
API / Business Logic
     ↓
Database / AI Services
```

The Flutter application handles the user interface and client-side state management, while the FastAPI backend handles authentication, document processing, database operations, AI operations, and communication with Ollama.

## Author

PFE Project — AI Document Analyzer