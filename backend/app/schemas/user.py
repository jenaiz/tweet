"""
User schemas
"""
from pydantic import BaseModel, Field, HttpUrl
from datetime import datetime


class UserProfileResponse(BaseModel):
    """Public user profile information"""
    id: str
    username: str
    display_name: str
    bio: str | None = None
    location: str | None = None
    website: str | None = None
    avatar_url: str | None = None
    banner_url: str | None = None
    followers_count: int
    following_count: int
    posts_count: int
    is_verified: bool
    is_followed_by_user: bool = False
    is_following_user: bool = False
    created_at: datetime
    
    class Config:
        from_attributes = True


class UserProfileUpdate(BaseModel):
    """Schema for updating user profile"""
    display_name: str | None = Field(None, min_length=1, max_length=100)
    bio: str | None = Field(None, max_length=500)
    location: str | None = Field(None, max_length=100)
    website: str | None = Field(None, max_length=200)
    avatar_url: str | None = Field(None, max_length=500)
    banner_url: str | None = Field(None, max_length=500)
    
    class Config:
        json_schema_extra = {
            "example": {
                "display_name": "John Doe",
                "bio": "Software developer | Coffee enthusiast ☕",
                "location": "San Francisco, CA",
                "website": "https://johndoe.com"
            }
        }


class UserSearchResult(BaseModel):
    """User search result item"""
    username: str
    display_name: str
    bio: str | None = None
    avatar_url: str | None = None
    is_verified: bool
    followers_count: int
    
    class Config:
        from_attributes = True


class UserSearchResponse(BaseModel):
    """User search response with pagination"""
    users: list[UserSearchResult]
    total: int
    page: int
    page_size: int
    has_more: bool


# Alias for backward compatibility and search module
UserResponse = UserProfileResponse
