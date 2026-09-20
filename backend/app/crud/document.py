from typing import Optional, Sequence

from sqlalchemy import select , func
from sqlalchemy.orm import Session

from app.database.models import Document


def create_document(
    db: Session,
    title: str,
    filename: str,
    path: str,
    doc_type: str,
    size: int,
    user_id: int,
    pages: int | None = None,
    file_hash: str | None = None,
) -> Document:
    db_doc = Document(
        title=title,
        filename=filename,
        path=path,
        type=doc_type,
        size=size,
        pages=pages,
        user_id=user_id,
        file_hash=file_hash,
    )
    db.add(db_doc)
    db.commit()
    db.refresh(db_doc)
    return db_doc


def get_by_hash(db: Session, user_id: int, file_hash: str) -> Optional[Document]:
    stmt = select(Document).where(Document.user_id == user_id, Document.file_hash == file_hash)
    return db.scalars(stmt).first()


def get_document(db: Session, document_id: int ) -> Optional[Document]:
    return db.get(Document, document_id)



def get_documents(
    db: Session,
    user_id: Optional[int] = None,
    skip: int = 0,
    limit: int = 100,
) -> Sequence[Document]:
    stmt = select(Document)
    if user_id is not None:
        stmt = stmt.where(Document.user_id == user_id)
    stmt = stmt.order_by(Document.created_at.desc()).offset(skip).limit(limit)
    return db.scalars(stmt).all()


def analysis_stats(db):
    total_analyses = db.scalar(
            select(func.count(Document.id))
        )
    successful_analyses = db.scalar(
            select(func.count(Document.id))
            .where(Document.status == "ready")
        )
    return {"total_analyses": total_analyses , "successful_analyses": successful_analyses} 



def delete_document(db: Session, db_doc: Document) -> None:
    db.delete(db_doc)
    db.commit()


# ---------- Extraction result (used by /analyse) ----------

import os  # add to crud/document.py imports

def save_extraction_result(db: Session, db_doc: Document, text: str) -> Document:
    """Extraction succeeded — persist the text, mark ready, and delete the
    stored file from disk since extracted_text is now the durable copy."""
    db_doc.extracted_text = text
    db_doc.status = "ready"
    db_doc.error_message = None

    if db_doc.path and not db_doc.file_deleted and os.path.exists(db_doc.path):
        try:
            os.remove(db_doc.path)
            db_doc.file_deleted = True
        except OSError as exc:
            print(f"Warning: failed to delete {db_doc.path}: {exc}")

    db.commit()
    db.refresh(db_doc)
    return db_doc


def save_extraction_failure(db: Session, db_doc: Document, error: str) -> Document:
    """Extraction failed — mark the doc failed and record why, instead of crashing."""
    db_doc.status = "failed"
    db_doc.error_message = error[:500]  # matches column length
    db.commit()
    db.refresh(db_doc)
    return db_doc

def save_summary(db, db_doc, summary: str):
    db_doc.summary = summary
    db.commit()
    db.refresh(db_doc)
    return db_doc


