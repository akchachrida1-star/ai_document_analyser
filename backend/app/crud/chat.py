from typing import Optional, Sequence
from sqlalchemy.orm import Session, selectinload
from sqlalchemy import select

from app.database.models import ChatSession, ChatMessage
from app.schemas.chat import ChatSessionCreate, ChatSessionUpdate


# ---------- ChatSession ----------

def create_session(db: Session, *, document_id: int, user_id: int, data: ChatSessionCreate) -> ChatSession:
    session = ChatSession(
        document_id=document_id,
        user_id=user_id,
        title=data.title,
    )
    db.add(session)
    db.commit()
    db.refresh(session)
    return session


def get_session(db: Session, session_id: int) -> Optional[ChatSession]:
    return db.get(ChatSession, session_id)


def get_session_with_messages(db: Session, session_id: int) -> Optional[ChatSession]:
    stmt = (
        select(ChatSession)
        .where(ChatSession.id == session_id)
        .options(selectinload(ChatSession.messages))
    )
    return db.execute(stmt).scalar_one_or_none()


def get_sessions_for_document(db: Session, document_id: int, user_id: int) -> Sequence[ChatSession]:
    stmt = (
        select(ChatSession)
        .where(ChatSession.document_id == document_id, ChatSession.user_id == user_id)
        .order_by(ChatSession.updated_at.desc())
    )
    return db.execute(stmt).scalars().all()


def update_session_title(db: Session, session: ChatSession, data: ChatSessionUpdate) -> ChatSession:
    session.title = data.title
    db.commit()
    db.refresh(session)
    return session


def touch_session(db: Session, session: ChatSession) -> None:
    """Bump updated_at (e.g. after a new message) without changing other fields."""
    db.add(session)
    db.commit()


def delete_session(db: Session, session: ChatSession) -> None:
    db.delete(session)
    db.commit()


# ---------- ChatMessage ----------

def get_messages(db: Session, session_id: int, limit: int = 50) -> Sequence[ChatMessage]:
    stmt = (
        select(ChatMessage)
        .where(ChatMessage.session_id == session_id)
        .order_by(ChatMessage.created_at.asc())
        .limit(limit)
    )
    return db.execute(stmt).scalars().all()


def add_message(
    db: Session,
    *,
    session_id: int,
    role: str,
    content: str,
    model: Optional[str] = None,
    prompt_tokens: Optional[int] = None,
    completion_tokens: Optional[int] = None,
    error_message: Optional[str] = None,
) -> ChatMessage:
    message = ChatMessage(
        session_id=session_id,
        role=role,
        content=content,
        model=model,
        prompt_tokens=prompt_tokens,
        completion_tokens=completion_tokens,
        error_message=error_message,
    )
    db.add(message)
    db.commit()
    db.refresh(message)
    return message