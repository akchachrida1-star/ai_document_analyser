from pydantic import BaseModel


class TranslationResponse(BaseModel):
    id: int
    target_language: str
    translation: str