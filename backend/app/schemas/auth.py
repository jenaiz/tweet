"""
Authentication schemas (Pydantic models)
"""
from pydantic import BaseModel, EmailStr, Field
from typing import Optional
from datetime import datetime


class ProfileResponse(BaseModel):
    """Schema for profile information in user response"""
    display_name: Optional[str] = None
    bio: Optional[str] = None
    location: Optional[str] = None
    website: Optional[str] = None
    avatar_url: Optional[str] = None
    banner_url: Optional[str] = None
    followers_count: int = 0
    following_count: int = 0
    posts_count: int = 0
    is_followed_by_user: bool = False
    is_following_user: bool = False


class UserRegister(BaseModel):
    """Schema for user registration"""
    email: EmailStr
    username: str = Field(..., min_length=3, max_length=50, pattern="^[a-zA-Z0-9_]+$")
    password: str = Field(..., min_length=8, max_length=100)
    display_name: str | None = Field(None, max_length=100)


class UserLogin(BaseModel):
    """Schema for user login"""
    email: EmailStr
    password: str


class Token(BaseModel):
    """Schema for token response"""
    access_token: str
    refresh_token: str
    token_type: str = "bearer"


class TokenRefresh(BaseModel):
    """Schema for token refresh request"""
    refresh_token: str


class UserResponse(BaseModel):
    """Schema for user response"""
    id: str
    email: str
    username: str
    display_name: str | None
    is_verified: bool
    profile: Optional[ProfileResponse] = None
    created_at: datetime
    
    class Config:
        from_attributes = True
