import os

from alembic import command
from alembic.config import Config
from sqlalchemy import create_engine, inspect

from app.database.connection import Base
from app.database import models  # registers the tables

engine = create_engine(os.environ["DATABASE_URL"])
alembic_cfg = Config("alembic.ini")

if inspect(engine).has_table("alembic_version"):
    command.upgrade(alembic_cfg, "head")
else:
    Base.metadata.create_all(engine)
    command.stamp(alembic_cfg, "head")