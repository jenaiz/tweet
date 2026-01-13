"""
Search API endpoints
"""
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import List

from app.database import get_db
from app.models import Hashtag, PostHashtag, Post, User, Profile
from app.schemas.post import PostResponse
from app.api.posts import _post_to_response
from app.dependencies.auth import get_current_user_optional

router = APIRouter(prefix="/search", tags=["search"])


@router.get("/hashtags", response_model=List[dict])
async def search_hashtags(
    q: str = Query(..., min_length=1, description="Search query"),
    limit: int = Query(20, ge=1, le=50),
    db: Session = Depends(get_db)
):
    """
    Search hashtags by prefix
    
    Returns top hashtags matching the query, ordered by usage count.
    """
    hashtags = db.query(Hashtag).filter(
        Hashtag.tag.like(f"{q.lower()}%")
    ).order_by(
        Hashtag.usage_count.desc()
    ).limit(limit).all()
    
    return [
        {
            "tag": hashtag.tag,
            "usage_count": hashtag.usage_count
        }
        for hashtag in hashtags
    ]


@router.get("/hashtags/{tag}/posts", response_model=dict)
async def get_posts_by_hashtag(
    tag: str,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    current_user: User | None = Depends(get_current_user_optional),
    db: Session = Depends(get_db)
):
    """
    Get posts containing a specific hashtag
    
    Returns posts ordered by creation date (newest first).
    """
    # Find hashtag
    hashtag = db.query(Hashtag).filter(Hashtag.tag == tag.lower()).first()
    if not hashtag:
        return {
            "posts": [],
            "total": 0,
            "page": page,
            "page_size": page_size,
            "hashtag": tag
        }
    
    # Get posts with this hashtag
    query = db.query(Post, User, Profile).join(
        PostHashtag, Post.id == PostHashtag.post_id
    ).filter(
        PostHashtag.hashtag_id == hashtag.id,
        Post.is_deleted == False
    ).join(
        User, Post.user_id == User.id
    ).join(
        Profile, User.id == Profile.user_id
    )
    
    # Count total
    total = query.count()
    
    # Apply pagination
    offset = (page - 1) * page_size
    results = query.order_by(
        Post.created_at.desc()
    ).offset(offset).limit(page_size).all()
    
    # Convert to responses
    user_id = str(current_user.id) if current_user else None
    posts = [
        _post_to_response(post, user, profile, user_id, db)
        for post, user, profile in results
    ]
    
    return {
        "posts": posts,
        "total": total,
        "page": page,
        "page_size": page_size,
        "hashtag": tag
    }


@router.get("/trending", response_model=List[dict])
async def get_trending_hashtags(
    limit: int = Query(10, ge=1, le=50),
    db: Session = Depends(get_db)
):
    """
    Get trending hashtags
    
    Returns top hashtags ordered by usage count.
    """
    hashtags = db.query(Hashtag).order_by(
        Hashtag.usage_count.desc()
    ).limit(limit).all()
    
    return [
        {
            "tag": hashtag.tag,
            "usage_count": hashtag.usage_count
        }
        for hashtag in hashtags
    ]
