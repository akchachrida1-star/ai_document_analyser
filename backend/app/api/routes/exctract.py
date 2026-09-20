from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database.connection import get_db
from app.database.models import User
import app.crud.document as crud_document
from app.crud.document import save_extraction_result, save_extraction_failure
from app.schemas.document import DocumentAnalyseOut
from app.services import pdf_service, docx_service, ocr_service
from app.api.deps import get_current_user 
router = APIRouter(prefix="/extract", tags=["extracts"])

EXTRACTORS = {
    "pdf": pdf_service.extract_text,
    "docx": docx_service.extract_text,
    "png": ocr_service.extract_text,
    "jpg": ocr_service.extract_text,
    "jpeg": ocr_service.extract_text,
}


@router.post("/{document_id}/analyse", response_model=DocumentAnalyseOut)
def analyse_document(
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

    # Already extracted -> return the cached result instead of redoing the work.
    # `force=true` lets the caller bypass the cache deliberately (e.g. re-upload, retry).
    if db_doc.status == "ready" and not force:
        return DocumentAnalyseOut(
            id=db_doc.id,
            status=db_doc.status,
            extracted_text=db_doc.extracted_text,
            error_message=None,
            char_count=len(db_doc.extracted_text or ""),
        )

    # The underlying file is deleted from disk once extraction succeeds
    # (see save_extraction_result) — extracted_text is the durable copy.
    # If someone passes force=true on a doc whose file is already gone,
    # fail clearly instead of letting the extractor hit a missing path.
    if db_doc.file_deleted:
        raise HTTPException(
            status.HTTP_400_BAD_REQUEST,
            "Original file was deleted after extraction. Re-upload the document to force a fresh extraction.",
        )

    extractor = EXTRACTORS.get(db_doc.type)
    if extractor is None:
        raise HTTPException(
            status.HTTP_400_BAD_REQUEST,
            f"No extraction method available for file type '{db_doc.type}'",
        )

    # PDFs might be scanned (no embedded text layer) -> fall back to OCR
    try:
        text = extractor(db_doc.path)
        if db_doc.type == "pdf" and not text.strip():
            text = ocr_service.extract_text(db_doc.path)
    except Exception as exc:
        db_doc = save_extraction_failure(db, db_doc, str(exc))
        raise HTTPException(
            status.HTTP_422_UNPROCESSABLE_ENTITY,
            f"Text extraction failed: {exc}",
        )

    db_doc = save_extraction_result(db, db_doc, text)

    return DocumentAnalyseOut(
        id=db_doc.id,
        status=db_doc.status,
        extracted_text=db_doc.extracted_text,
        error_message=None,
        char_count=len(text),
    )