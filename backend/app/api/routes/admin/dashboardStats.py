from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database.connection import get_db
import app.crud.dashboardStats as crud


router = APIRouter(tags=["Admin users"])


@router.get("/stats")
def get_stats(
    db: Session = Depends(get_db),
):
    return crud.get_dashboard_stats(db)