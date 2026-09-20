import os
import shutil
import uuid
from typing import List

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from sqlalchemy.orm import Session

from app.database.connection import get_db
from app.database.models import User
import app.crud.document as crud_document
from app.schemas.document import DocumentOut
from app.api.deps import get_current_user  
from app.core.config import settings  
import hashlib

router = APIRouter(prefix="/documents", tags=["documents"])


@router.post("/", response_model=DocumentOut, status_code=status.HTTP_201_CREATED)
def upload_document(
    title: str = Form(...),
    pages: int | None = Form(None),
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    ext = os.path.splitext(file.filename)[1].lower()
    if ext not in settings.ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unsupported file type '{ext}'. Allowed: {', '.join(sorted(settings.ALLOWED_EXTENSIONS))}",
        )

    # Read + hash in one pass, enforcing the size cap as we go — this way
    # we never write anything to disk before confirming the file is new.
    hasher = hashlib.sha256()
    content = bytearray()
    size = 0
    while chunk := file.file.read(1024 * 1024):
        size += len(chunk)
        if size > settings.MAX_FILE_SIZE:
            raise HTTPException(
                status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
                detail="File exceeds maximum allowed size",
            )
        hasher.update(chunk)
        content.extend(chunk)

    file_hash = hasher.hexdigest()

    existing = crud_document.get_by_hash(db, user_id=current_user.id, file_hash=file_hash)
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"You've already uploaded this file as document {existing.id} ('{existing.title}')",
        )

    user_dir = os.path.join(settings.UPLOAD_DIR, str(current_user.id))
    os.makedirs(user_dir, exist_ok=True)

    stored_name = f"{uuid.uuid4().hex}{ext}"
    file_path = os.path.join(user_dir, stored_name)

    with open(file_path, "wb") as buffer:
        buffer.write(content)

    return crud_document.create_document(
        db,
        title=title,
        filename=file.filename,
        path=file_path,
        doc_type=ext.lstrip("."),
        size=size,
        pages=pages,
        user_id=current_user.id,
        file_hash=file_hash,
    )


@router.get("/", response_model=List[DocumentOut])
def list_documents(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    # Scoped to the logged-in user; admins seeing everyone's docs would be a
    # separate endpoint/flag, not the default here.
    return crud_document.get_documents(db, user_id=current_user.id, skip=skip, limit=limit)


@router.get("/AnalysisStats")
def get_analysis_stats(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return crud_document.analysis_stats(db)


@router.get("/{document_id}", response_model=DocumentOut)
def get_document(
    document_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    db_doc = crud_document.get_document(db, document_id)
    if db_doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")
    if db_doc.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not authorized")
    return db_doc


@router.delete("/{document_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_document(
    document_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    db_doc = crud_document.get_document(db, document_id)
    if db_doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")
    if db_doc.user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not authorized")

    if os.path.exists(db_doc.path):
        os.remove(db_doc.path)

    crud_document.delete_document(db, db_doc)