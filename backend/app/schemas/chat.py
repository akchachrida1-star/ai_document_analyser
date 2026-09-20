from datetime import datetime
from typing import Optional, Literal
from pydantic import BaseModel, Field, ConfigDict


# ---------- ChatMessage ----------

class ChatMessageBase(BaseModel):
    content: str = Field(..., min_length=1, max_length=8000)


class ChatMessageCreate(ChatMessageBase):
    """What the client sends to ask a question."""
    pass


class ChatMessageOut(ChatMessageBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    role: Literal["user", "assistant"]
    model: Optional[str] = None
    prompt_tokens: Optional[int] = None
    completion_tokens: Optional[int] = None
    error_message: Optional[str] = None
    created_at: datetime


# ---------- ChatSession ----------

class ChatSessionBase(BaseModel):
    title: Optional[str] = Field(None, max_length=255)


class ChatSessionCreate(ChatSessionBase):
    """Body for POST /documents/{document_id}/chat/sessions (title optional)."""
    pass


class ChatSessionUpdate(BaseModel):
    title: str = Field(..., max_length=255)


class ChatSessionOut(ChatSessionBase):
    model_config = ConfigDict(from_attributes=True)

    id: int
    document_id: int
    user_id: int
    created_at: datetime
    updated_at: datetime


class ChatSessionWithMessages(ChatSessionOut):
    messages: list[ChatMessageOut] = []


# ---------- Ask endpoint response ----------

class ChatAskResponse(BaseModel):
    """
    Returned by POST /chat/sessions/{session_id}/messages.
    Includes both the persisted user message and the assistant's reply,
    so the frontend doesn't need a second round trip.
    """
    user_message: ChatMessageOut
    assistant_message: ChatMessageOut