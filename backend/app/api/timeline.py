"""
Timeline endpoints
"""
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User
from app.schemas.post import PostListResponse
from app.dependencies import get_current_user
from app.services.timeline_service import TimelineService
from app.api.posts import _post_to_response

router = APIRouter(prefix="/timeline", tags=["Timeline"])


@router.get("/home", response_model=PostListResponse)
async def get_home_timeline(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get home timeline (feed)
    
    Shows posts from users you follow, plus your own posts.
    Ordered by creation time (newest first).
    
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    """
    results, total = TimelineService.get_home_timeline(
        db=db,
        user_id=str(current_user.id),
        page=page,
        page_size=page_size
    )
    
    posts = [
        _post_to_response(post, user, profile, str(current_user.id), db)
        for post, user, profile in results
    ]
    
    has_more = (page * page_size) < total
    
    return PostListResponse(
        posts=posts,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )


@router.get("/discover", response_model=PostListResponse)
async def get_discover_timeline(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get discover timeline (for you)
    
    Shows posts from all users to discover new people to follow.
    Ordered by creation time (newest first).
    Excludes posts from blocked and muted users.
    
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    """
    results, total = TimelineService.get_discover_timeline(
        db=db,
        user_id=str(current_user.id),  # Added user_id for filtering
        page=page,
        page_size=page_size
    )
    
    posts = [
        _post_to_response(post, user, profile, str(current_user.id), db)
        for post, user, profile in results
    ]
    
    has_more = (page * page_size) < total
    
    return PostListResponse(
        posts=posts,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )


@router.get("/user/{username}", response_model=PostListResponse)
async def get_user_timeline(
    username: str,
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    include_replies: bool = Query(True, description="Include reply posts"),
    include_reposts: bool = Query(True, description="Include reposts"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get user timeline
    
    Shows posts by a specific user.
    
    - **username**: Username to get timeline for
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    - **include_replies**: Whether to include reply posts
    - **include_reposts**: Whether to include reposts
    """
    results, total = TimelineService.get_user_timeline(
        db=db,
        username=username,
        page=page,
        page_size=page_size,
        include_replies=include_replies,
        include_reposts=include_reposts
    )
    
    posts = [
        _post_to_response(post, user, profile, str(current_user.id), db)
        for post, user, profile in results
    ]
    
    has_more = (page * page_size) < total
    
    return PostListResponse(
        posts=posts,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )
