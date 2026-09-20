from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
 
from app.database.connection import get_db
from app.database.models import User
import app.crud.document as crud_document
from app.services import ai_service
from app.services.ollama_service import OllamaError
from app.api.deps import get_current_user  # adjust to your actual path
from app.schemas.summary import SummaryResponse
from app.schemas.translation import TranslationResponse
router = APIRouter(prefix="/analyse", tags=["analyses"])
 
 
@router.post("/{document_id}/summarize",response_model=SummaryResponse)
def summarize_document(
    document_id: int,
    force: bool = False,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    db_doc = crud_document.get_document(db, document_id)
    if db_doc is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Document not found")
    if db_doc.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Not authorized")
 
    # Text must be extracted first -> summarize depends on /analyse having run
    if db_doc.status != "ready" or not db_doc.extracted_text:
        raise HTTPException(
            status.HTTP_400_BAD_REQUEST,
            "Document text hasn't been extracted yet. Call /analyse first.",
        )
 
    # Already summarized -> return cached result unless forced
    if db_doc.summary and not force:
        return SummaryResponse(
        id=db_doc.id,
        summary=db_doc.summary,
        cached=True
    )
 
    try:
        summary = ai_service.summarize_text(db_doc.extracted_text)
    except OllamaError as exc:
        raise HTTPException(status.HTTP_503_SERVICE_UNAVAILABLE, str(exc))
 
    db_doc = crud_document.save_summary(db, db_doc, summary)
 
    return SummaryResponse(
        id=db_doc.id,
        summary=db_doc.summary,
        cached=False
    )


@router.post("/{document_id}/translate",response_model=TranslationResponse)
def translate_document(
    document_id: int,
    target_language: str = "Arabic",
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    db_doc = crud_document.get_document(db, document_id)
    if db_doc is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Document not found")
    if db_doc.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(status.HTTP_403_FORBIDDEN, "Not authorized")
    if db_doc.status != "ready" or not db_doc.extracted_text:
        raise HTTPException(status.HTTP_400_BAD_REQUEST, "Extract text first via /analyse")

    try:
        translation = ai_service.translate_text(db_doc.extracted_text, target_language)
    except OllamaError as exc:
        raise HTTPException(status.HTTP_503_SERVICE_UNAVAILABLE, str(exc))

    return TranslationResponse(
        id=db_doc.id,
        target_language=target_language,
        translation=translation
    )