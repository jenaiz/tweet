"""
Follow schemas
"""
from pydantic import BaseModel
from datetime import datetime


class FollowResponse(BaseModel):
    """Response after follow/unfollow action"""
    success: bool
    message: str
    following: bool


class FollowerInfo(BaseModel):
    """Follower/Following user info"""
    username: str
    display_name: str
    bio: str | None
    avatar_url: str | None
    is_verified: bool
    followers_count: int
    is_following: bool | None = None  # Optional, indicates if current user follows this user
    
    class Config:
        from_attributes = True


class FollowListResponse(BaseModel):
    """List of followers/following with pagination"""
    users: list[FollowerInfo]
    total: int
    page: int
    page_size: int
    has_more: bool
