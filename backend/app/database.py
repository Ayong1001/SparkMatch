from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import os

# Use a default URL for local development if env var not set
# Ensure the user knows to set this or use docker-compose
DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://user:password@localhost:5432/dating_db")

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
