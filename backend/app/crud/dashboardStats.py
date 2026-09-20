from typing import Optional, Sequence

from sqlalchemy import select , func
from sqlalchemy.orm import Session
from passlib.context import CryptContext

from app.database.models import User , Document
from app.schemas.user import UserCreate, UserUpdate , AdminUserUpdate


def get_dashboard_stats(db: Session):

    total_users = db.scalar(
        select(func.count(User.id))
    )

    total_analyses = db.scalar(
        select(func.count(Document.id))
    )

    failed_analyses = db.scalar(
        select(func.count(Document.id))
        .where(Document.status == "failed")
    )

    successful_analyses = db.scalar(
        select(func.count(Document.id))
        .where(Document.status == "ready")
    )

    return {
        "total_users": total_users,
        "total_analyses": total_analyses,
        "failed_analyses": failed_analyses,
        "successful_analyses": successful_analyses,
    }


