from typing import Optional, Sequence

from sqlalchemy import select
from sqlalchemy.orm import Session
from passlib.context import CryptContext

from app.database.models import User
from app.schemas.user import UserCreate, UserUpdate , AdminUserUpdate

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def hash_password(password: str) -> str:
    # Truncate by bytes, not characters — bcrypt's limit is 72 bytes
    truncated = password.encode("utf-8")[:72].decode("utf-8", errors="ignore")
    print("Truncated bytes:", len(truncated.encode("utf-8")))
    return pwd_context.hash(truncated)


def verify_password(plain: str, hashed: str) -> bool:
    truncated = plain.encode("utf-8")[:72].decode("utf-8", errors="ignore")
    
    return pwd_context.verify(truncated, hashed)


# ---------- READ ----------

def get_user(db: Session, user_id: int) -> Optional[User]:
    return db.get(User, user_id)


def get_user_by_username(db: Session, username: str) -> Optional[User]:
    return db.scalar(select(User).where(User.username == username))


def get_user_by_email(db: Session, email: str) -> Optional[User]:
    return db.scalar(select(User).where(User.email == email))


def get_users(db: Session, skip: int = 0, limit: int = 100) -> Sequence[User]:
    return db.scalars(select(User).order_by(User.created_at.desc()).offset(skip).limit(limit)).all()


# ---------- CREATE ----------

def create_user(db: Session, user_in: UserCreate) -> User:
    db_user = User(
        username=user_in.username,
        email=user_in.email,
        full_name=user_in.full_name,
        hashed_password=hash_password(user_in.password),
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user


# ---------- UPDATE ----------

def update_user(db: Session, db_user: User, user_in: UserUpdate) -> User:
    update_data = user_in.model_dump(exclude_unset=True)

    if "password" in update_data:
        update_data["hashed_password"] = hash_password(update_data.pop("password"))

    for field, value in update_data.items():
        setattr(db_user, field, value)

    db.commit()
    db.refresh(db_user)
    return db_user

#---------admin---------
def admin_update_user(db: Session, db_user: User, user_in: AdminUserUpdate) -> User:
    update_data = user_in.model_dump(exclude_unset=True)


    for field, value in update_data.items():
        setattr(db_user, field, value)

    db.commit()
    db.refresh(db_user)
    return db_user




# ---------- DELETE ----------

def delete_user(db: Session, db_user: User) -> None:
    db.delete(db_user)
    db.commit()