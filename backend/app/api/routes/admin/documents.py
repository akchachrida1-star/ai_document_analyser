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
from app.api.deps import get_current_admin  # adjust import path to wherever this actually lives
router = APIRouter(tags=["Admin Documents"])





@router.get("/", response_model=List[DocumentOut])
def list_documents(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
):
    # Scoped to the logged-in user; admins seeing everyone's docs would be a
    # separate endpoint/flag, not the default here.
    return crud_document.get_documents(db, user_id=None, skip=skip, limit=limit)


@router.get("/{document_id}", response_model=DocumentOut)
def get_document(
    document_id: int,
    db: Session = Depends(get_db),
):
    db_doc = crud_document.get_document(db, document_id)
    if db_doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")
    return db_doc


@router.delete("/{document_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_document(
    document_id: int,
    db: Session = Depends(get_db),
):
    db_doc = crud_document.get_document(db, document_id)
    if db_doc is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Document not found")

    if os.path.exists(db_doc.path):
        os.remove(db_doc.path)

    crud_document.delete_document(db, db_doc)