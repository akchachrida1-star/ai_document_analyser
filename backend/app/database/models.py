# models/user.py
from sqlalchemy import Column, Integer, String, Boolean, DateTime, ForeignKey, Text, func , UniqueConstraint
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
from app.database.connection import Base


class User(Base):
    __tablename__ = "users"

    # Primary Key
    id = Column(Integer, primary_key=True, index=True)

    # User Information
    username = Column(String(50), unique=True, nullable=False, index=True)
    email = Column(String(255), unique=True, nullable=False, index=True)
    full_name = Column(String(100), nullable=True)

    # Authentication
    hashed_password = Column(String(255), nullable=False)

    # Status
    is_active = Column(Boolean, default=True)
    is_verified = Column(Boolean, default=False)
    is_admin = Column(Boolean, default=False)

    # Timestamps
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now()
    )
    documents = relationship("Document", back_populates="owner", cascade="all, delete-orphan")
    chat_sessions = relationship(
    "ChatSession",
    back_populates="user"
    )

class Document(Base):
    __tablename__ = "documents"

    id = Column(Integer, primary_key=True, index=True)

    title = Column(String(255), nullable=False)
    filename = Column(String(255), nullable=False)
    path = Column(String(500), nullable=False)
    type = Column(String(50), nullable=False)
    size = Column(Integer, nullable=False)
    pages = Column(Integer, nullable=True)
    extracted_text = Column(Text, nullable=True)
    summary = Column(Text, nullable=True)
    status = Column(String(20), nullable=False, default="pending")
    error_message = Column(String(500), nullable=True)

    file_hash = Column(String(64), nullable=True, index=True)  # SHA-256 hex digest
    file_deleted = Column(Boolean, nullable=False, default=False, server_default="false")

    created_at = Column(DateTime(timezone=True), server_default=func.now())

    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    owner = relationship("User", back_populates="documents")
    chat_sessions = relationship(
        "ChatSession",
        back_populates="document",
        cascade="all, delete-orphan",  # fix from earlier in this thread
    )

    __table_args__ = (
        UniqueConstraint("user_id", "file_hash", name="uq_user_file_hash"),
    )


class ChatSession(Base):
    """
    A conversation thread scoped to a single document.
    A document can have several sessions (e.g. user starts a new thread),
    a session belongs to exactly one document and one user.
    """
    __tablename__ = "chat_sessions"
 
    id = Column(Integer, primary_key=True, index=True)
 
    title = Column(String(255), nullable=True)  # auto-generated from first message, editable later
 
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
    )
 
    document_id = Column(Integer, ForeignKey("documents.id", ondelete="CASCADE"), nullable=False, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
 
    document = relationship("Document", back_populates="chat_sessions")
    user = relationship("User", back_populates="chat_sessions")
    messages = relationship(
        "ChatMessage",
        back_populates="session",
        cascade="all, delete-orphan",
        order_by="ChatMessage.created_at",
    )
 
 
class ChatMessage(Base):
    """
    A single turn in a chat session. role is either 'user' or 'assistant'
    (kept as a plain string rather than an Enum column so we don't need a
    migration every time we add a role, e.g. 'system' for audit purposes).
    """
    __tablename__ = "chat_messages"
 
    id = Column(Integer, primary_key=True, index=True)
 
    role = Column(String(20), nullable=False)  # "user" | "assistant"
    content = Column(Text, nullable=False)
 
    # Optional bookkeeping — useful once you start caring about cost/perf
    model = Column(String(100), nullable=True)          # which ollama model answered
    prompt_tokens = Column(Integer, nullable=True)
    completion_tokens = Column(Integer, nullable=True)
    error_message = Column(String(500), nullable=True)  # set if generation failed
 
    created_at = Column(DateTime(timezone=True), server_default=func.now())
 
    session_id = Column(Integer, ForeignKey("chat_sessions.id", ondelete="CASCADE"), nullable=False, index=True)
 
    session = relationship("ChatSession", back_populates="messages")
 
 
# --- Migration note ---
# New tables: chat_sessions, chat_messages (see above for columns).
#
# You also need to add the reverse relationships on the existing models:
#
#   # models/user.py -> class User
#   chat_sessions = relationship("ChatSession", back_populates="user", cascade="all, delete-orphan")
#
#   # models/user.py -> class Document
#   chat_sessions = relationship("ChatSession", back_populates="document", cascade="all, delete-orphan")
#
# No changes needed to existing columns, so this is purely additive (CREATE TABLE x2,
# no ALTER on documents/users).