from pydantic import BaseModel
from typing import List, Optional

class UserBase(BaseModel):
    email: str
    name: str
    age: int
    bio: Optional[str] = None
    photo_url: Optional[str] = None
    interests: List[str] = []
    
    trait_openness: float
    trait_conscientiousness: float
    trait_extraversion: float
    trait_agreeableness: float
    trait_neuroticism: float

class UserCreate(UserBase):
    password: str

class UserResponse(UserBase):
    id: int
    
    class Config:
        from_attributes = True

class MatchResponse(BaseModel):
    user: UserResponse
    score: float
    similarity_breakdown: dict
