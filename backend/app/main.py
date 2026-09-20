from fastapi import FastAPI , Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from sqlalchemy import text
#Import the database engine and Base class
from app.database.connection import Base, engine
from app.database.connection import get_db
from app.api.routes.exctract import router as extract_router

from app.api.routes.users import router as users_router
from app.api.routes.documents import router as documents_router
from app.api.routes.auth import router as auth_router
from app.api.routes.summary import router as summary_router
from app.api.routes.chat import router as chat_router
from app.api.routes.admin.router import router as admin_router
# Import all API routers
#from api.routes import users, products, categories


# ==========================================================
# Create database tables
# ==========================================================
# Creates all tables defined in your SQLAlchemy models.
# In production, Alembic migrations are recommended instead.
Base.metadata.create_all(bind=engine)

# ==========================================================
# Create the FastAPI application
# ==========================================================
app = FastAPI(
    title="AI Document Analyzer ",
    description="REST API built with FastAPI",
    version="1.0.0"
)


# ==========================================================
# Configure CORS
# ==========================================================
# Allows the frontend (Flutter, React, etc.) to communicate
# with the backend.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],        # Allowed frontend URLs
    allow_credentials=True,
    allow_methods=["*"],        # GET, POST, PUT, PATCH, DELETE...
    allow_headers=["*"],        # Allow all headers
)


# ==========================================================
# Register API routes
# ==========================================================
# Every router corresponds to one resource/module.

app.include_router(users_router)
app.include_router(documents_router)
app.include_router(auth_router)
app.include_router(extract_router)
app.include_router(summary_router)
app.include_router(chat_router)
app.include_router(admin_router)

# ==========================================================
# Root endpoint
# ==========================================================
# Simple endpoint to verify the API is running.
@app.get("/")
def home():
    return {
        "message": "Welcome to the read documents by ai "
    }

@app.get("/health")
def health_check(db: Session = Depends(get_db)):

    db.execute(text("SELECT 1"))

    return {
        "status": "Database connected"
    }