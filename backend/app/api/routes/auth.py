from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import create_access_token
from app.database.connection import get_db
import app.crud.user as crud_user
from app.schemas.user import UserCreate , UserOut  # use the actual schema class
from app.api.deps import get_current_user


router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/token")
def login(
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db),
):
    db_user = crud_user.get_user_by_username(db, form_data.username)

    if db_user is None or not crud_user.verify_password(form_data.password, db_user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    if not db_user.is_active:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Inactive user")

    access_token = create_access_token(data={"sub": db_user.username , "is_admin": db_user.is_admin})
    return {"access_token": access_token, "token_type": "bearer"}


@router.post("/register", status_code=status.HTTP_201_CREATED)
def register(
    payload: UserCreate,
    db: Session = Depends(get_db),
):
    if crud_user.get_user_by_username(db, payload.username) is not None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Username already registered",
        )

    if crud_user.get_user_by_email(db, payload.email) is not None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered",
        )

    new_user = crud_user.create_user(db, payload)  # ensure this hashes the password

    access_token = create_access_token(data={"sub": new_user.username ,"is_admin": new_user.is_admin })
    return {"access_token": access_token, "token_type": "bearer"}



@router.get("/me", response_model=UserOut)
def get_me(current_user = Depends(get_current_user)):
    return current_user