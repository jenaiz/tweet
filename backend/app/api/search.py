"""
Search API endpoints - full-text search and trending
"""
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import List, Optional

from app.database import get_db
from app.models import Hashtag, PostHashtag, Post, User, Profile
from app.schemas.post import PostResponse
from app.schemas.user import UserResponse
from app.schemas.hashtag import HashtagResponse
from app.schemas.search import (
    SearchResultsResponse,
    PostSearchResponse,
    UserSearchResponse,
    HashtagSearchResponse,
    TrendingHashtagsResponse,
    TrendingPostsResponse
)
from app.api.posts import _post_to_response
from app.dependencies.auth import get_current_user_optional
from app.middleware.auth import get_current_user
from app.services import search_service

router = APIRouter(prefix="/search", tags=["search"])


# New full-text search endpoints

@router.get("", response_model=SearchResultsResponse)
def search_all(
    q: str = Query(..., min_length=1, description="Search query"),
    limit: int = Query(5, ge=1, le=20, description="Results per category"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Global search across posts, users, and hashtags.
    Returns limited results from each category.
    """
    # Search in all categories with limit
    posts = search_service.search_posts(db, q, page=1, page_size=limit, current_user_id=current_user.id)
    users = search_service.search_users(db, q, page=1, page_size=limit)
    hashtags = search_service.search_hashtags(db, q, page=1, page_size=limit)
    
    # Convert to response schemas
    posts_response = [PostResponse.model_validate(p) for p in posts]
    users_response = [UserResponse.model_validate(u) for u in users]
    hashtags_response = [HashtagResponse.model_validate(h) for h in hashtags]
    
    return SearchResultsResponse(
        posts=posts_response,
        users=users_response,
        hashtags=hashtags_response,
        total_results=len(posts) + len(users) + len(hashtags),
        query=q
    )


@router.get("/posts", response_model=PostSearchResponse)
def search_posts_endpoint(
    q: str = Query(..., min_length=1, description="Search query"),
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Search posts using full-text search.
    Returns paginated results ordered by relevance.
    """
    posts = search_service.search_posts(
        db, q, page=page, page_size=page_size, current_user_id=current_user.id
    )
    
    posts_response = [PostResponse.model_validate(p) for p in posts]
    
    return PostSearchResponse(
        posts=posts_response,
        total=len(posts),
        page=page,
        page_size=page_size,
        has_more=len(posts) == page_size
    )


@router.get("/users", response_model=UserSearchResponse)
def search_users_endpoint(
    q: str = Query(..., min_length=1, description="Search query"),
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Search users by username or display name.
    Returns paginated results ordered by relevance.
    """
    users = search_service.search_users(db, q, page=page, page_size=page_size)
    
    users_response = [UserResponse.model_validate(u) for u in users]
    
    return UserSearchResponse(
        users=users_response,
        total=len(users),
        page=page,
        page_size=page_size,
        has_more=len(users) == page_size
    )


# Legacy hashtag endpoints (keep for backward compatibility)

@router.get("/hashtags", response_model=HashtagSearchResponse)
async def search_hashtags_endpoint(
    q: str = Query(..., min_length=1, description="Search query"),
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=50, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Search hashtags by tag name.
    Returns paginated results ordered by usage count.
    """
    hashtags = search_service.search_hashtags(db, q, page=page, page_size=page_size)
    
    hashtags_response = [HashtagResponse.model_validate(h) for h in hashtags]
    
    return HashtagSearchResponse(
        hashtags=hashtags_response,
        total=len(hashtags),
        page=page,
        page_size=page_size,
        has_more=len(hashtags) == page_size
    )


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


@router.get("/trending", response_model=TrendingHashtagsResponse)
async def get_trending_hashtags(
    limit: int = Query(10, ge=1, le=50),
    min_usage: int = Query(2, ge=1, description="Minimum usage count"),
    current_user: Optional[User] = Depends(get_current_user_optional),
    db: Session = Depends(get_db)
):
    """
    Get trending hashtags ordered by usage count.
    """
    hashtags = search_service.get_trending_hashtags(db, limit=limit, min_usage=min_usage)
    
    hashtags_response = [HashtagResponse.model_validate(h) for h in hashtags]
    
    return TrendingHashtagsResponse(hashtags=hashtags_response)


@router.get("/trending/posts", response_model=TrendingPostsResponse)
async def get_trending_posts(
    limit: int = Query(20, ge=1, le=100, description="Number of trending posts"),
    hours: int = Query(24, ge=1, le=168, description="Time window in hours"),
    current_user: Optional[User] = Depends(get_current_user_optional),
    db: Session = Depends(get_db)
):
    """
    Get trending posts based on engagement (likes + replies + reposts).
    Posts are ranked by engagement score within the specified time window.
    """
    posts = search_service.get_trending_posts(db, limit=limit, hours=hours)
    
    posts_response = [PostResponse.model_validate(p) for p in posts]
    
    return TrendingPostsResponse(posts=posts_response, hours=hours)

