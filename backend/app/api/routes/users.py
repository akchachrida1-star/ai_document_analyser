from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database.connection import get_db
import app.crud.user as crud_user
from app.schemas.user import UserCreate, UserOut, UserUpdate 
from app.database.models import User
from app.api.deps import get_current_user
router = APIRouter(prefix="/users", tags=["users"])


@router.post("/", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def create_user(user_in: UserCreate, db: Session = Depends(get_db)):
    if crud_user.get_user_by_username(db, user_in.username):
        raise HTTPException(status_code=400, detail="Username already registered")
    if crud_user.get_user_by_email(db, user_in.email):
        raise HTTPException(status_code=400, detail="Email already registered")
    return crud_user.create_user(db, user_in)


@router.get("/{user_id}", response_model=UserOut)
def get_user(user_id: int, db: Session = Depends(get_db)):
    db_user = crud_user.get_user(db, user_id)
    if db_user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return db_user


@router.put("/{user_id}", response_model=UserOut)
def update_user(user_id: int, user_in: UserUpdate, db: Session = Depends(get_db) , current_user : User = Depends(get_current_user) ):
    if user_id != current_user.id and not current_user.is_admin:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not authorized to update this user")
    
    db_user = crud_user.get_user(db, user_id)

    if db_user is None:
        raise HTTPException(status_code=404, detail="User not found")

    if user_in.username and user_in.username != db_user.username:
        if crud_user.get_user_by_username(db, user_in.username):
            raise HTTPException(status_code=400, detail="Username already taken")
        
    if user_in.email and user_in.email != db_user.email:
        if crud_user.get_user_by_email(db, user_in.email):
            raise HTTPException(status_code=400, detail="Email already taken")

    return crud_user.update_user(db, db_user, user_in)

