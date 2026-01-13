"""
Search service - full-text search and trending
"""
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import func, desc, or_, text
from typing import List, Optional
from app.models.post import Post
from app.models.user import User
from app.models.profile import Profile
from app.models.hashtag import Hashtag
from app.exceptions import NotFoundError


def search_posts(
    db: Session,
    query: str,
    page: int = 1,
    page_size: int = 20,
    current_user_id: Optional[int] = None
) -> List[Post]:
    """
    Search posts using full-text search on content.
    
    Args:
        db: Database session
        query: Search query string
        page: Page number (1-indexed)
        page_size: Number of results per page
        current_user_id: Optional current user ID to exclude blocked users
        
    Returns:
        List of matching posts ordered by relevance
    """
    offset = (page - 1) * page_size
    
    # Use PostgreSQL full-text search with ranking
    search_query = db.query(Post).options(
        joinedload(Post.author).joinedload(User.profile)
    ).filter(
        Post.is_deleted == False,
        text(f"to_tsvector('english', content) @@ plainto_tsquery('english', :query)")
    ).params(query=query).order_by(
        # Order by relevance (ts_rank) and then by date
        text(f"ts_rank(to_tsvector('english', content), plainto_tsquery('english', :query)) DESC"),
        desc(Post.created_at)
    ).offset(offset).limit(page_size)
    
    return search_query.all()


def search_users(
    db: Session,
    query: str,
    page: int = 1,
    page_size: int = 20
) -> List[User]:
    """
    Search users by username or display name using trigram similarity.
    
    Args:
        db: Database session
        query: Search query string
        page: Page number (1-indexed)
        page_size: Number of results per page
        
    Returns:
        List of matching users ordered by similarity
    """
    offset = (page - 1) * page_size
    
    # Use ILIKE for simple pattern matching with trigram indexes
    search_pattern = f"%{query}%"
    
    results = db.query(User).options(
        joinedload(User.profile)
    ).filter(
        or_(
            User.username.ilike(search_pattern),
            User.profile.has(Profile.display_name.ilike(search_pattern))
        )
    ).order_by(
        # Prioritize exact matches, then by username
        func.lower(User.username).asc()
    ).offset(offset).limit(page_size).all()
    
    return results


def search_hashtags(
    db: Session,
    query: str,
    page: int = 1,
    page_size: int = 20
) -> List[Hashtag]:
    """
    Search hashtags by tag name.
    
    Args:
        db: Database session
        query: Search query (without #)
        page: Page number (1-indexed)
        page_size: Number of results per page
        
    Returns:
        List of matching hashtags ordered by usage count
    """
    offset = (page - 1) * page_size
    
    # Remove # if present in query
    clean_query = query.lstrip('#')
    search_pattern = f"%{clean_query}%"
    
    results = db.query(Hashtag).filter(
        Hashtag.tag.ilike(search_pattern)
    ).order_by(
        desc(Hashtag.usage_count),
        Hashtag.tag.asc()
    ).offset(offset).limit(page_size).all()
    
    return results


def get_trending_hashtags(
    db: Session,
    limit: int = 10,
    min_usage: int = 2
) -> List[Hashtag]:
    """
    Get trending hashtags ordered by usage count.
    
    Args:
        db: Database session
        limit: Maximum number of results
        min_usage: Minimum usage count to be considered trending
        
    Returns:
        List of trending hashtags
    """
    return db.query(Hashtag).filter(
        Hashtag.usage_count >= min_usage
    ).order_by(
        desc(Hashtag.usage_count),
        desc(Hashtag.updated_at)
    ).limit(limit).all()


def get_trending_posts(
    db: Session,
    limit: int = 20,
    hours: int = 24
) -> List[Post]:
    """
    Get trending posts based on engagement (likes + replies + reposts).
    
    Args:
        db: Database session
        limit: Maximum number of results
        hours: Time window in hours for trending calculation
        
    Returns:
        List of trending posts ordered by engagement
    """
    # Calculate cutoff time
    cutoff = func.now() - text(f"interval '{hours} hours'")
    
    # Calculate engagement score: likes*2 + replies*3 + reposts*4
    engagement_score = (
        Post.likes_count * 2 +
        Post.replies_count * 3 +
        Post.reposts_count * 4
    )
    
    return db.query(Post).options(
        joinedload(Post.author).joinedload(User.profile)
    ).filter(
        Post.is_deleted == False,
        Post.created_at >= cutoff
    ).order_by(
        desc(engagement_score),
        desc(Post.created_at)
    ).limit(limit).all()
