from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from starlette.concurrency import run_in_threadpool

from app.database.connection import get_db
from app.api.deps import get_current_user  # adjust import to match your auth dependency
from app.database.models import User
from app.database.models import ChatSession

import app.crud.chat as chat_crud
import app.crud.document as document_crud  # assumes crud/document.py exposes get_document(db, document_id)
from app.services.ai_service import answer_question
from app.services.ollama_service import OllamaError

from app.schemas.chat import (
    ChatSessionCreate,
    ChatSessionOut,
    ChatSessionUpdate,
    ChatSessionWithMessages,
    ChatMessageCreate,
    ChatAskResponse,
)

router = APIRouter(tags=["chat"])


# ---------- helpers ----------

def _get_owned_document(db: Session, document_id: int, user: User):
    document = document_crud.get_document(db, document_id)
    if document is None or document.user_id != user.id:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Document not found")
    return document


def _get_owned_session(db: Session, session_id: int, user: User) -> ChatSession:
    session = chat_crud.get_session(db, session_id)
    if session is None or session.user_id != user.id:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Chat session not found")
    return session


# ---------- sessions ----------

@router.post(
    "/documents/{document_id}/chat/sessions",
    response_model=ChatSessionOut,
    status_code=status.HTTP_201_CREATED,
)
def create_chat_session(
    document_id: int,
    payload: ChatSessionCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    document = _get_owned_document(db, document_id, current_user)

    if document.status != "ready":
        raise HTTPException(
            status.HTTP_409_CONFLICT,
            detail=f"Document is not ready for chat yet (status: {document.status}).",
        )

    return chat_crud.create_session(db, document_id=document.id, user_id=current_user.id, data=payload)


@router.get(
    "/documents/{document_id}/chat/sessions",
    response_model=list[ChatSessionOut],
)
def list_chat_sessions(
    document_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _get_owned_document(db, document_id, current_user)
    return chat_crud.get_sessions_for_document(db, document_id=document_id, user_id=current_user.id)


@router.get(
    "/chat/sessions/{session_id}",
    response_model=ChatSessionWithMessages,
)
def get_chat_session(
    session_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    session = chat_crud.get_session_with_messages(db, session_id)
    if session is None or session.user_id != current_user.id:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Chat session not found")
    return session


@router.patch(
    "/chat/sessions/{session_id}",
    response_model=ChatSessionOut,
)
def rename_chat_session(
    session_id: int,
    payload: ChatSessionUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    session = _get_owned_session(db, session_id, current_user)
    return chat_crud.update_session_title(db, session, payload)


@router.delete(
    "/chat/sessions/{session_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_chat_session(
    session_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    session = _get_owned_session(db, session_id, current_user)
    chat_crud.delete_session(db, session)


# ---------- messages ----------

@router.post(
    "/chat/sessions/{session_id}/messages",
    response_model=ChatAskResponse,
    status_code=status.HTTP_201_CREATED,
)
async def ask_question(
    session_id: int,
    payload: ChatMessageCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    session = _get_owned_session(db, session_id, current_user)
    document = document_crud.get_document(db, session.document_id)
    if document is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Underlying document no longer exists")

    history = chat_crud.get_messages(db, session_id)

    # Persist the user's message first, regardless of what happens with Ollama
    user_message = chat_crud.add_message(db, session_id=session_id, role="user", content=payload.content)

    try:
        # ai_service.answer_question is sync (ollama_service uses `requests`),
        # so it's run off the event loop.
        answer = await run_in_threadpool(
            answer_question,
            document_text=document.extracted_text,
            document_title=document.title,
            question=payload.content,
            history=history,
        )
    except OllamaError as exc:
        # Persist the failure as an assistant message so it shows up in the thread,
        # instead of silently losing the user's question.
        assistant_message = chat_crud.add_message(
            db,
            session_id=session_id,
            role="assistant",
            content="Sorry, I couldn't generate a response.",
            error_message=str(exc),
        )
        chat_crud.touch_session(db, session)
        raise HTTPException(status.HTTP_502_BAD_GATEWAY, detail=str(exc)) from exc

    assistant_message = chat_crud.add_message(
        db,
        session_id=session_id,
        role="assistant",
        content=answer,
    )
    chat_crud.touch_session(db, session)

    return ChatAskResponse(user_message=user_message, assistant_message=assistant_message)