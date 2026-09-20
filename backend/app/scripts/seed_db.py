from app.database.connection import SessionLocal
from app.database.models import User
from app.core.security import hash_password


def seed_user(db, username, email, password, full_name, is_admin):
    if db.query(User).filter(User.username == username).first():
        print(f"[seed] '{username}' already exists — skipping.")
        return
    db.add(User(
        username=username,
        email=email,
        full_name=full_name,
        hashed_password=hash_password(password),
        is_active=True,
        is_verified=True,
        is_admin=is_admin,
    ))
    db.commit()
    print(f"[seed] Created '{username}'.")


def main():
    db = SessionLocal()
    try:
        seed_user(db, "admin", "rida@example.com", "admin123", "Rida", is_admin=True)
        seed_user(db, "mona", "mona@example.com", "mona1234", "Mona", is_admin=False)
    finally:
        db.close()


if __name__ == "__main__":
    main()