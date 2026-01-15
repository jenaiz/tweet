"""
User endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query, UploadFile, File
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User, Profile
from app.schemas.user import (
    UserProfileResponse,
    UserProfileUpdate,
    UserSearchResult,
    UserSearchResponse
)
from app.dependencies import get_current_user
from app.services.user_service import UserService
from app.services.image_service import ImageService

router = APIRouter(prefix="/users", tags=["Users"])


@router.get("/{username}", response_model=UserProfileResponse)
async def get_user_profile(
    username: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get public user profile by username
    
    - **username**: Username to look up
    """
    user, profile = UserService.get_user_by_username(db, username)
    
    if not user or not profile:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"User @{username} not found"
        )
    
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"User @{username} not found"
        )
    
    # Check follow status
    from app.models import Follow
    is_following = db.query(Follow).filter(
        Follow.follower_id == current_user.id,
        Follow.followed_id == user.id
    ).first() is not None
    
    is_followed_by = db.query(Follow).filter(
        Follow.follower_id == user.id,
        Follow.followed_id == current_user.id
    ).first() is not None
    
    return UserProfileResponse(
        id=str(user.id),
        username=user.username,
        display_name=profile.display_name,
        bio=profile.bio,
        location=profile.location,
        website=profile.website,
        avatar_url=user.avatar_url,
        banner_url=profile.banner_url,
        followers_count=profile.followers_count,
        following_count=profile.following_count,
        posts_count=profile.posts_count,
        is_verified=user.is_verified,
        is_following_user=is_following,
        is_followed_by_user=is_followed_by,
        created_at=user.created_at
    )


@router.put("/me", response_model=UserProfileResponse)
async def update_my_profile(
    profile_update: UserProfileUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Update current user's profile
    
    Only provided fields will be updated. Omitted fields remain unchanged.
    """
    # Convert to dict, excluding None values
    update_data = profile_update.model_dump(exclude_unset=True)
    
    if not update_data:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="No fields to update"
        )
    
    # Update profile
    profile = UserService.update_profile(db, str(current_user.id), update_data)
    
    # Refresh user to get updated avatar_url if it was changed
    db.refresh(current_user)
    
    return UserProfileResponse(
        id=str(current_user.id),
        username=current_user.username,
        display_name=profile.display_name,
        bio=profile.bio,
        location=profile.location,
        website=profile.website,
        avatar_url=current_user.avatar_url,
        banner_url=profile.banner_url,
        followers_count=profile.followers_count,
        following_count=profile.following_count,
        posts_count=profile.posts_count,
        is_verified=current_user.is_verified,
        created_at=current_user.created_at
    )


@router.get("/", response_model=UserSearchResponse)
async def search_users(
    q: str = Query(..., min_length=1, max_length=100, description="Search query"),
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    db: Session = Depends(get_db)
):
    """
    Search users by username or display name
    
    - **q**: Search query (minimum 1 character)
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    
    Returns users ordered by follower count (most popular first).
    """
    results, total = UserService.search_users(db, q, page, page_size)
    
    users = [
        UserSearchResult(
            username=user.username,
            display_name=profile.display_name,
            bio=profile.bio,
            avatar_url=profile.avatar_url,
            is_verified=user.is_verified,
            followers_count=profile.followers_count
        )
        for user, profile in results
    ]
    
    has_more = (page * page_size) < total
    
    return UserSearchResponse(
        users=users,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )


@router.post("/me/avatar", response_model=UserProfileResponse)
async def upload_avatar(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Upload/update user avatar image
    
    - **file**: Image file (JPEG, PNG, WEBP, max 5MB)
    
    Returns updated user profile with new avatar URL.
    """
    # Validate file
    if not file.content_type or not file.content_type.startswith('image/'):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File must be an image"
        )
    
    # Upload image
    image_url = await ImageService.upload_image(file, image_type="avatar")
    
    # Update user with new avatar URL
    profile = UserService.update_profile(
        db, 
        str(current_user.id), 
        {"avatar_url": image_url}
    )
    
    # Refresh user to get updated avatar_url
    db.refresh(current_user)
    
    return UserProfileResponse(
        id=str(current_user.id),
        username=current_user.username,
        display_name=profile.display_name,
        bio=profile.bio,
        location=profile.location,
        website=profile.website,
        avatar_url=current_user.avatar_url,
        banner_url=profile.banner_url,
        followers_count=profile.followers_count,
        following_count=profile.following_count,
        posts_count=profile.posts_count,
        is_verified=current_user.is_verified,
        created_at=current_user.created_at
    )


@router.post("/me/banner", response_model=UserProfileResponse)
async def upload_banner(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Upload/update user banner image
    
    - **file**: Image file (JPEG, PNG, WEBP, max 5MB)
    
    Returns updated user profile with new banner URL.
    """
    # Validate file
    if not file.content_type or not file.content_type.startswith('image/'):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="File must be an image"
        )
    
    # Upload image
    image_url = await ImageService.upload_image(file, image_type="banner")
    
    # Update profile with new banner URL
    profile = UserService.update_profile(
        db, 
        str(current_user.id), 
        {"banner_url": image_url}
    )
    
    # Refresh user to get updated info
    db.refresh(current_user)
    
    return UserProfileResponse(
        id=str(current_user.id),
        username=current_user.username,
        display_name=profile.display_name,
        bio=profile.bio,
        location=profile.location,
        website=profile.website,
        avatar_url=current_user.avatar_url,
        banner_url=profile.banner_url,
        followers_count=profile.followers_count,
        following_count=profile.following_count,
        posts_count=profile.posts_count,
        is_verified=current_user.is_verified,
        created_at=current_user.created_at
    )

