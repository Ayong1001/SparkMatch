import math
from sqlalchemy.orm import Session
from sqlalchemy import text
from . import models

def calculate_match_score(user_a: models.User, user_b: models.User, interest_similarity: float) -> float:
    """
    Algorithm: 
    Match Score = (1 / |Neuroticism_Me - Neuroticism_Him|) * 0.5 + Interest_Similarity * 0.5
    
    Note: We add a small epsilon to the denominator to prevent division by zero.
    We assume neuroticism is on a scale (e.g., 0-1 or 0-100).
    """
    
    # Calculate neuroticism difference
    n_diff = abs(user_a.trait_neuroticism - user_b.trait_neuroticism)
    
    # Epsilon to avoid division by zero (e.g., if both have exact same score)
    epsilon = 0.1 # This constant can be tuned. If n_diff is 0, score component is 10. 
                  # If n_diff is large (e.g. 1.0), score component is ~1.
    
    neuroticism_score = 1 / (n_diff + epsilon)
    
    # Normalize/Cap neuroticism score?
    # If the user wants strictly the formula provided:
    final_score = (neuroticism_score * 0.5) + (interest_similarity * 0.5)
    
    return final_score

def get_matches_for_user(db: Session, user_id: int, limit: int = 10):
    current_user = db.query(models.User).filter(models.User.id == user_id).first()
    if not current_user:
        return []

    # Get potential matches (excluding self)
    # In a real app, we would filter by location, age preference, etc.
    # Here we just get everyone else.
    
    # Levering pgvector for interest similarity if embedding exists
    # If using cosine distance operator <=>, 1 - distance = cosine similarity
    if current_user.interest_embedding is not None:
        # Order by interest similarity first to get candidates? 
        # Or just fetch all and re-rank in python (better for complex formula)
        # For scalability with millions of users, we'd want to use the vector index + some filter.
        # Since the formula involves a non-vector component (neuroticism) deeply, 
        # hybrid search or re-ranking is needed.
        
        # Let's fetch top 50 by vector similarity first to narrow down candidates
        candidates = db.query(models.User).filter(models.User.id != user_id)\
            .order_by(models.User.interest_embedding.cosine_distance(current_user.interest_embedding))\
            .limit(50).all()
    else:
        candidates = db.query(models.User).filter(models.User.id != user_id).limit(50).all()

    matches = []
    for candidate in candidates:
        # Calculate Interest Similarity
        # If we used the database sort, we might want to grab the distance from the query, 
        # but recalculating manually here is fine for prototype.
        interest_sim = 0.0
        if current_user.interest_embedding is not None and candidate.interest_embedding is not None:
            # Simple cosine similarity manual calc if needed, or rely on what DB gave.
            # Ideally, we pass the distance from the SQL query.
            # Let's do a simple set intersection for interests if embeddings are missing/mocked
            # or if we want a fallback.
            pass

        # Use mock similarity for now if embeddings aren't fully set up in this snippet
        # In production, use: 1 - cosine_distance
        # For this prototype without a live vector model running to generate embeddings from text,
        # we might just simulate interest similarity or use set overlap of the strings.
        
        # Fallback to Jaccard index on interest strings if embeddings are empty
        s1 = set(current_user.interests)
        s2 = set(candidate.interests)
        if s1 or s2:
            interest_sim = len(s1.intersection(s2)) / len(s1.union(s2))
        
        score = calculate_match_score(current_user, candidate, interest_sim)
        
        matches.append({
            "user": candidate,
            "score": score,
            "similarity_breakdown": {
                "neuroticism_diff": abs(current_user.trait_neuroticism - candidate.trait_neuroticism),
                "interest_similarity": interest_sim
            }
        })
    
    # Sort by final score descending
    matches.sort(key=lambda x: x["score"], reverse=True)
    
    return matches[:limit]
