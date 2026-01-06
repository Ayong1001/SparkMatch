import time

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session

from . import database, matching, models, schemas

app = FastAPI(title="SparkMatch Backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def on_startup() -> None:
    # Initialize DB tables with retry (Postgres may still be starting up)
    last_exc: Exception | None = None
    for _ in range(30):
        try:
            models.Base.metadata.create_all(bind=database.engine)
            return
        except Exception as exc:  # noqa: BLE001
            last_exc = exc
            time.sleep(1)

    # If we still cannot connect after retries, fail fast with a clear error.
    raise RuntimeError("Database not ready after waiting") from last_exc

@app.get("/")
def read_root():
    return {"message": "Welcome to SparkMatch API"}

@app.post("/users/", response_model=schemas.UserResponse)
def create_user(user: schemas.UserCreate, db: Session = Depends(database.get_db)):
    db_user = db.query(models.User).filter(models.User.email == user.email).first()
    if db_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    # In a real app, hash the password!
    fake_hashed_password = user.password + "notreallyhashed"
    
    # Generate dummy embedding for interests (random or zero for now since we don't have an ML model loaded)
    # In production, call an embedding service here.
    import numpy as np
    dummy_embedding = np.random.rand(384).tolist()
    
    new_user = models.User(
        email=user.email,
        hashed_password=fake_hashed_password,
        name=user.name,
        age=user.age,
        bio=user.bio,
        photo_url=user.photo_url,
        interests=user.interests,
        trait_openness=user.trait_openness,
        trait_conscientiousness=user.trait_conscientiousness,
        trait_extraversion=user.trait_extraversion,
        trait_agreeableness=user.trait_agreeableness,
        trait_neuroticism=user.trait_neuroticism,
        interest_embedding=dummy_embedding
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@app.get("/users/{user_id}", response_model=schemas.UserResponse)
def read_user(user_id: int, db: Session = Depends(database.get_db)):
    db_user = db.query(models.User).filter(models.User.id == user_id).first()
    if db_user is None:
        raise HTTPException(status_code=404, detail="User not found")
    return db_user

@app.get("/users/{user_id}/matches", response_model=list[schemas.MatchResponse])
def get_matches(user_id: int, db: Session = Depends(database.get_db)):
    matches = matching.get_matches_for_user(db, user_id)
    return matches
