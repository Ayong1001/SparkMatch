from sqlalchemy import Column, Integer, String, Float, ARRAY, ForeignKey
from sqlalchemy.orm import relationship
from pgvector.sqlalchemy import Vector
from .database import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    email = Column(String, unique=True, index=True)
    hashed_password = Column(String)
    name = Column(String)
    age = Column(Integer)
    bio = Column(String)
    photo_url = Column(String)
    
    # Big Five Personality Traits (0.0 to 1.0 or 0-100, assuming 0-100 based on standard tests, but normalized for calc)
    # Openness, Conscientiousness, Extraversion, Agreeableness, Neuroticism
    trait_openness = Column(Float, default=0.0)
    trait_conscientiousness = Column(Float, default=0.0)
    trait_extraversion = Column(Float, default=0.0)
    trait_agreeableness = Column(Float, default=0.0)
    trait_neuroticism = Column(Float, default=0.0)

    # Interest Embedding (using pgvector)
    # Assuming a 384-dim vector (common for small text models) or similar. 
    # For simplicity, we might generate this from a list of interest strings.
    interest_embedding = Column(Vector(384)) 
    
    # Raw interests for display
    interests = Column(ARRAY(String))
