from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict


class DocumentOut(BaseModel):
    """Used for list/get endpoints — no extracted_text, keeps responses light."""
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    filename: str
    path: str
    type: str
    size: int
    pages: int | None
    status: str
    created_at: datetime
    user_id: int


class DocumentAnalyseOut(BaseModel):
    """Used specifically by /analyse — includes the extracted text and any error."""
    model_config = ConfigDict(from_attributes=True)

    id: int
    status: str
    extracted_text: Optional[str] = None
    error_message: Optional[str] = None
    char_count: int = 0

