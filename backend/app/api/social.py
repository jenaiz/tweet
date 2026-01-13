"""
Follow/Social endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User
from app.schemas.follow import FollowResponse, FollowerInfo, FollowListResponse
from app.dependencies import get_current_user
from app.services.follow_service import FollowService

router = APIRouter(prefix="/social", tags=["Social"])


@router.post("/follow/{username}", response_model=FollowResponse)
async def follow_user(
    username: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Follow a user
    
    - **username**: Username to follow
    """
    success, message = FollowService.follow_user(
        db=db,
        follower_id=str(current_user.id),
        followed_username=username
    )
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return FollowResponse(
        success=True,
        message=message,
        following=True
    )


@router.delete("/follow/{username}", response_model=FollowResponse)
async def unfollow_user(
    username: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Unfollow a user
    
    - **username**: Username to unfollow
    """
    success, message = FollowService.unfollow_user(
        db=db,
        follower_id=str(current_user.id),
        followed_username=username
    )
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return FollowResponse(
        success=True,
        message=message,
        following=False
    )


@router.get("/followers/{username}", response_model=FollowListResponse)
async def get_followers(
    username: str,
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User | None = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get list of users following the specified user
    
    - **username**: Username to get followers for
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    """
    results, total = FollowService.get_followers(
        db=db,
        username=username,
        page=page,
        page_size=page_size,
        current_user_id=str(current_user.id) if current_user else None
    )
    
    # Check if current user follows each follower
    users = []
    for user, profile in results:
        is_following = None
        if current_user:
            is_following = FollowService.is_following(
                db, str(current_user.id), str(user.id)
            )
        
        users.append(FollowerInfo(
            username=user.username,
            display_name=profile.display_name,
            bio=profile.bio,
            avatar_url=profile.avatar_url,
            is_verified=user.is_verified,
            followers_count=profile.followers_count,
            is_following=is_following
        ))
    
    has_more = (page * page_size) < total
    
    return FollowListResponse(
        users=users,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )


@router.get("/following/{username}", response_model=FollowListResponse)
async def get_following(
    username: str,
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User | None = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get list of users that the specified user is following
    
    - **username**: Username to get following for
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    """
    results, total = FollowService.get_following(
        db=db,
        username=username,
        page=page,
        page_size=page_size,
        current_user_id=str(current_user.id) if current_user else None
    )
    
    # Check if current user follows each user
    users = []
    for user, profile in results:
        is_following = None
        if current_user:
            is_following = FollowService.is_following(
                db, str(current_user.id), str(user.id)
            )
        
        users.append(FollowerInfo(
            username=user.username,
            display_name=profile.display_name,
            bio=profile.bio,
            avatar_url=profile.avatar_url,
            is_verified=user.is_verified,
            followers_count=profile.followers_count,
            is_following=is_following
        ))
    
    has_more = (page * page_size) < total
    
    return FollowListResponse(
        users=users,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )
